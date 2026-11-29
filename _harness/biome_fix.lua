local lint = require("lint")

-- nvim-lint's biomejs parser scrapes biome's human-readable output and drops
-- warnings (mfussenegger/nvim-lint#874). Use the stable GitHub reporter instead:
--   ::warning title=lint/x/y,file=/abs/a.ts,line=2,endLine=2,col=5,endColumn=11::message
local severities = {
  error = vim.diagnostic.severity.ERROR,
  warning = vim.diagnostic.severity.WARN,
  notice = vim.diagnostic.severity.INFO,
}

-- GitHub workflow-command escaping: %25 %0D %0A everywhere, plus %3A %2C in properties.
local function unescape(s)
  return (s:gsub("%%(%x%x)", function(hex)
    return string.char(tonumber(hex, 16))
  end))
end

local biome = lint.linters.biomejs
biome.args = { "lint", "--reporter=github" }
biome.parser = function(output, bufnr)
  local bufname = vim.fs.normalize(vim.api.nvim_buf_get_name(bufnr))
  local diagnostics = {}
  for line in vim.gsplit(output, "\n", { plain = true }) do
    local level, props, message = line:match("^::(%a+) (.-)::(.*)$")
    if level and severities[level] then
      local p = {}
      for key, value in props:gmatch("(%w+)=([^,]*)") do
        p[key] = unescape(value)
      end
      -- skip diagnostics for other files, e.g. biome.json config warnings
      if p.file and p.line and vim.fs.normalize(vim.fn.fnamemodify(p.file, ":p")) == bufname then
        local lnum = tonumber(p.line) - 1
        local col = tonumber(p.col or 1) - 1
        table.insert(diagnostics, {
          source = "biomejs",
          severity = severities[level],
          code = p.title,
          message = unescape(message),
          lnum = lnum,
          col = col,
          end_lnum = tonumber(p.endLine or p.line) - 1,
          -- endColumn is 1-based exclusive; nvim wants 0-based exclusive
          end_col = p.endColumn and tonumber(p.endColumn) - 1 or col,
        })
      end
    end
  end
  return diagnostics
end
