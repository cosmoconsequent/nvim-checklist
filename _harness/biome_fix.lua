local lint = require("lint")
local biome = lint.linters.biomejs
biome.args = { "lint", "--reporter=github" }
biome.parser = require("lint.parser").from_pattern(
  "::(%a+) title=([^,]+),file=[^,]+,line=(%d+),endLine=(%d+),col=(%d+),endColumn=(%d+)::(.+)",
  { "severity", "code", "lnum", "end_lnum", "col", "end_col", "message" },
  {
    error = vim.diagnostic.severity.ERROR,
    warning = vim.diagnostic.severity.WARN,
    notice = vim.diagnostic.severity.INFO,
  },
  { source = "biomejs" }
)
