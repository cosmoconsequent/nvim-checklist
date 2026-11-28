-- Headless sweep: report LSP clients, diagnostics by source, and conform result.
-- Usage: WAIT=ms nvim --headless -n <file> -c 'luafile check.lua'
-- Never writes the buffer.
local out = {}
local function p(s) out[#out + 1] = s end
local notes = {}
vim.notify = function(msg, level) notes[#notes + 1] = (level or 0) .. ": " .. tostring(msg) end

local wait = tonumber(vim.env.WAIT or "8000")
local file = vim.api.nvim_buf_get_name(0)

local function finish()
  local buf = vim.api.nvim_get_current_buf()
  p(("== %s  [ft=%s]"):format(file:gsub(vim.env.HOME, "~"), vim.bo[buf].filetype))
  for _, c in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
    p(("  lsp    %s  root=%s"):format(c.name, tostring(c.root_dir):gsub(vim.env.HOME, "~")))
  end
  for _, d in ipairs(vim.diagnostic.get(buf)) do
    local ns = vim.diagnostic.get_namespace(d.namespace)
    local sev = ({"E","W","I","H"})[d.severity] .. (d._tags and d._tags.unnecessary and "~" or "")
    local msg = d.message:gsub("%s+", " "):sub(1, 90)
    p(("  diag %s [%s|%s] L%d %s: %s"):format(sev, tostring(d.source), ns and ns.name or "?", d.lnum + 1, tostring(d.code), msg))
  end
  local conform = require("conform")
  local fmts, uses_lsp = conform.list_formatters_to_run(buf)
  local names = vim.tbl_map(function(f) return f.name end, fmts)
  local before = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
  local ok, err = pcall(conform.format, { bufnr = buf, async = false, timeout_ms = 15000 })
  local after = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
  p(("  format [%s] lsp=%s ok=%s changed=%s %s"):format(
    table.concat(names, ","), tostring(uses_lsp), tostring(ok), tostring(before ~= after), ok and "" or tostring(err)))
  for _, n in ipairs(notes) do p("  notify " .. n:gsub("%s+", " "):sub(1, 160)) end
  local f = io.open(vim.env.REPORT, "a")
  f:write(table.concat(out, "\n") .. "\n")
  f:close()
  vim.cmd("qa!")
end

vim.defer_fn(function()
  pcall(function() require("lint").try_lint() end)
  vim.defer_fn(finish, 3000)
end, wait)
