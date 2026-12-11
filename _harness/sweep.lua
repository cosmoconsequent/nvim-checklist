-- Opens one fixture with the real config and writes a stable summary to $OUT: filetype, attached
-- servers, diagnostics, formatter, and the formatted text. Never writes the buffer.
-- Run by check.sh: OUT=<file> NAME=<label> nvim --headless -n -i NONE <fixture> -c 'luafile sweep.lua'
local QUIET_MS = tonumber(vim.env.QUIET_MS or "4000") -- nothing has changed for this long
local MIN_MS = 6000 -- never finish sooner than this
local MAX_MS = tonumber(vim.env.MAX_MS or "90000")

local buf = vim.api.nvim_get_current_buf()
local busy = {} -- LSP progress tokens still running
vim.api.nvim_create_autocmd("LspProgress", {
  callback = function(ev)
    local params = ev.data.params
    local key = ev.data.client_id .. ":" .. tostring(params.token)
    busy[key] = params.value.kind ~= "end" or nil
  end,
})

local function diagnostics()
  local lines = {}
  for _, d in ipairs(vim.diagnostic.get(buf)) do
    -- rule codes are stable across versions; messages aren't, so only use one when there's no code
    local rule = d.code and tostring(d.code) or d.message:gsub("%s+", " "):sub(1, 50)
    local severity = ({ "error", "warn", "info", "hint" })[d.severity]
    lines[#lines + 1] = ("  diag   L%03d %-5s %s: %s"):format(d.lnum + 1, severity, d.source or "?", vim.trim(rule))
  end
  table.sort(lines)
  return lines
end

local function clients()
  local names = vim.tbl_map(function(c)
    return c.name
  end, vim.lsp.get_clients({ bufnr = buf }))
  table.sort(names)
  return names
end

local function report(timed_out)
  local out = { ("== %s [%s]"):format(vim.env.NAME, vim.bo[buf].filetype) }
  if timed_out then
    out[#out + 1] = "  TIMED OUT before settling"
  end
  out[#out + 1] = "  lsp    " .. table.concat(clients(), ", ")
  vim.list_extend(out, diagnostics())

  for line in vim.gsplit(vim.api.nvim_exec2("messages", { output = true }).output, "\n") do
    if line:match("^E%d+:") or line:match("[Ee]rror") then
      out[#out + 1] = "  message " .. line:gsub(vim.env.HOME, "~"):sub(1, 120)
    end
  end

  local conform = require("conform")
  local formatters, uses_lsp = conform.list_formatters_to_run(buf)
  local names = vim.tbl_map(function(f)
    return f.name
  end, formatters)
  if uses_lsp then
    names[#names + 1] = "lsp"
  end
  local err
  conform.format({ bufnr = buf, async = false, timeout_ms = 15000, quiet = true }, function(e)
    err = e
  end)
  out[#out + 1] = "  format " .. table.concat(names, ", ") .. (err and " (failed)" or "")
  for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
    out[#out + 1] = "  | " .. line
  end

  local f = assert(io.open(vim.env.OUT, "w"))
  f:write(table.concat(out, "\n"), "\n")
  f:close()
  vim.cmd("qa!")
end

local start = vim.uv.now()
local last, changed_at = nil, start
local timer = assert(vim.uv.new_timer())
timer:start(
  250,
  250,
  vim.schedule_wrap(function()
    if timer:is_closing() then
      return
    end
    local now = vim.uv.now()
    local state = table.concat(clients(), ",") .. "\n" .. table.concat(diagnostics(), "\n")
    local active = next(busy) ~= nil or #require("lint").get_running(buf) > 0
    if state ~= last or active then
      last, changed_at = state, now
    end
    local settled = now - start > MIN_MS and now - changed_at > QUIET_MS
    local timed_out = now - start > MAX_MS
    if settled or timed_out then
      timer:close()
      report(not settled)
    end
  end)
)
