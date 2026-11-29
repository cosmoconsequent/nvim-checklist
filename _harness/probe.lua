vim.defer_fn(function()
  local lint = require("lint")
  local out = io.open("/tmp/claude-biome/out.txt", "a")
  for _, x in ipairs(vim.diagnostic.get(0, { namespace = lint.get_namespace("biomejs") })) do
    out:write(("%s %d:%d-%d:%d sev=%d %s | %s\n"):format(vim.fn.expand("%"), x.lnum + 1, x.col, x.end_lnum + 1, x.end_col, x.severity, x.code, x.message))
  end
  out:close()
  vim.cmd("qa!")
end, 6000)
