-- Runs tests through neotest, and passes if exactly one adapter claims the file and the expected number
-- of positions pass. Writes "ok" or the reason for failure to $OUT.
-- Run by check.sh with: OUT, ADAPTER (adapter name, e.g. neotest-vitest), MODE (file, nearest or debug),
-- LINE (cursor line for nearest and debug), PASS (number of positions expected to pass, counting parents),
-- and optionally STATUS (the status PASS counts instead of "passed"), WAIT_LSP (language server to wait
-- for before discovery) and GTEST_EXE (absolute path of the test executable).
local TIMEOUT_MS = 90000
local nio = require("nio")
local neotest = require("neotest")
local file = vim.api.nvim_buf_get_name(0)
local buf = vim.api.nvim_get_current_buf()
local want = assert(tonumber(vim.env.PASS))
local status = vim.env.STATUS or "passed"

local done = false
local function finish(result)
  if done then
    return
  end
  done = true
  local f = assert(io.open(vim.env.OUT, "w"))
  f:write(result, "\n")
  f:close()
  vim.defer_fn(function()
    vim.cmd("qa!")
  end, 1000)
end

-- the ids of the adapters that found tests in this buffer
local function claimants()
  local ids = {}
  for _, id in ipairs(neotest.state.adapter_ids()) do
    local tree = neotest.state.positions(id, { buffer = buf })
    if tree then
      for _, pos in tree:iter() do
        if pos.type == "test" then
          ids[#ids + 1] = id
          break
        end
      end
    end
  end
  return ids
end

-- the results as the status signs beside the tests and their parents show them
local function result_counts()
  local c = { passed = 0, failed = 0, skipped = 0, running = 0 }
  for _, sign in ipairs(vim.fn.sign_getplaced(buf, { group = "neotest-status" })[1].signs) do
    local sign_status = sign.name:match("^neotest_(%a+)$")
    if c[sign_status] then
      c[sign_status] = c[sign_status] + 1
    end
  end
  return c
end

-- the same calls as the <leader>tf, <leader>tn and <leader>td keys in the config
local started = false
local function start()
  started = true
  if vim.env.MODE == "file" then
    neotest.run.run(vim.fn.expand("%"))
  else
    vim.api.nvim_win_set_cursor(0, { assert(tonumber(vim.env.LINE)), 0 })
    neotest.run.run(vim.env.MODE == "debug" and { strategy = "dap" } or nil)
  end
end

local function poll()
  if done then
    return
  end
  if not started then
    local ids = claimants()
    if #ids > 1 then
      return finish("claimed by several adapters: " .. table.concat(ids, ", "))
    elseif #ids == 1 then
      if not vim.startswith(ids[1], vim.env.ADAPTER .. ":") then
        return finish("claimed by " .. ids[1])
      end
      start()
    end
  else
    local c = result_counts()
    if c.running == 0 and c.passed + c.failed + c.skipped > 0 then
      if c.failed == 0 and c[status] == want then
        return finish("ok")
      end
      local counts = ("passed %d, failed %d, skipped %d"):format(c.passed, c.failed, c.skipped)
      return finish(("%s; expected %d %s"):format(counts, want, status))
    end
  end
  vim.defer_fn(poll, 500)
end

-- Starting neotest's client discovers the tests.
local function discover()
  nio.run(function()
    -- neotest-gtest asks which executable runs a test file and saves the answer under
    -- stdpath("data"). Set it in memory only, so a missing or wrong saved answer can't affect the check.
    if vim.env.GTEST_EXE then
      local storage = require("neotest-gtest.storage"):for_directory(vim.fs.normalize(vim.uv.cwd()))
      storage:node2executable()[file] = vim.env.GTEST_EXE
    end
    neotest.run.get_tree_from_args({ file })
  end)
  poll()
end

if vim.env.WAIT_LSP then
  -- rustaceanvim asks rust-analyzer for the tests, so it has to finish loading first. (Interactively,
  -- neotest loads on the first test key, by which time it has.)
  local timer = assert(vim.uv.new_timer())
  timer:start(
    1000,
    1000,
    vim.schedule_wrap(function()
      local lsp = vim.lsp.get_clients({ bufnr = buf, name = vim.env.WAIT_LSP })[1]
      if not timer:is_closing() and lsp and next(lsp.progress.pending) == nil then
        timer:close()
        vim.defer_fn(discover, 3000)
      end
    end)
  )
else
  discover()
end

vim.defer_fn(function()
  local why = started and "no results" or "no adapter found tests"
  finish("timed out: " .. why)
end, TIMEOUT_MS)
