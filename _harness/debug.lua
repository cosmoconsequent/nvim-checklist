-- Starts a real debug configuration, and passes if it stops at the breakpoint with that line on top of
-- the stack. Writes "ok" or the reason for failure to $OUT.
-- Run by check.sh with: OUT, LINE (breakpoint), CONFIG (configuration name, or "debuggables" for
-- Rust), INPUT (answer to vim.fn.input prompts), PICK (text to choose in vim.ui.select menus).
local TIMEOUT_MS = 60000
local line = assert(tonumber(vim.env.LINE))
local dap = require("dap")

local done = false
local function finish(result)
  if done then
    return
  end
  done = true
  local f = assert(io.open(vim.env.OUT, "w"))
  f:write(result, "\n")
  f:close()
  dap.terminate()
  vim.defer_fn(function()
    vim.cmd("qa!")
  end, 1500)
end

vim.fn.input = function()
  return vim.env.INPUT or ""
end

vim.ui.select = function(items, opts, on_choice)
  local format = opts.format_item or tostring
  for i, item in ipairs(items) do
    if format(item):find(vim.env.PICK or "", 1, true) then
      return on_choice(item, i)
    end
  end
  finish("no menu entry matches " .. tostring(vim.env.PICK))
end

dap.listeners.after.stackTrace["check"] = function(_, err, body)
  if err or not body then
    return finish("stackTrace failed: " .. tostring(err))
  end
  local top = body.stackFrames[1]
  if top and top.line == line then
    finish("ok")
  else
    finish(("stopped at line %s, expected %d"):format(top and top.line or "?", line))
  end
end
dap.listeners.after.event_terminated["check"] = function()
  finish("program ended without stopping at the breakpoint")
end

vim.api.nvim_win_set_cursor(0, { line, 0 })
dap.set_breakpoint()

if vim.env.CONFIG == "debuggables" then
  -- rust-analyzer has to finish loading before it can list targets
  local timer = assert(vim.uv.new_timer())
  timer:start(
    1000,
    1000,
    vim.schedule_wrap(function()
      local client = vim.lsp.get_clients({ bufnr = 0, name = "rust-analyzer" })[1]
      if not timer:is_closing() and client and next(client.progress.pending) == nil then
        timer:close()
        vim.defer_fn(function()
          vim.cmd.RustLsp("debuggables")
        end, 3000)
      end
    end)
  )
else
  local found
  for _, config in ipairs(dap.configurations[vim.bo.filetype] or {}) do
    if config.name == vim.env.CONFIG then
      found = config
    end
  end
  if found then
    dap.run(found)
  else
    finish("no configuration named " .. vim.env.CONFIG)
  end
end

vim.defer_fn(function()
  finish("timed out")
end, TIMEOUT_MS)
