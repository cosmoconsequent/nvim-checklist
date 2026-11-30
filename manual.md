# manual pass

Two kinds of fixture:

- **Issue fixtures** (top-level dirs): broken on purpose, with a planted type error, a lint violation and messy
  formatting. They're the baseline for LSP / lint / format. Edit them freely during a pass, then restore them
  with `git restore .` so the next pass starts from the same state.
- **Working fixtures** (`run/`): code that builds and passes, for debug and test. See
  [`run/README.md`](run/README.md).

The headless sweep (`_harness/check.lua`, reports in `_harness/report*.txt`) covers attach, diagnostic sources,
formatter choice and "format changes the file". This pass is the interactive part.

## LSP / lint / format

Per file: `K` · `grd` · `grr` · `grn` · completion → see the planted diagnostics (`[d` shows the source) →
fix the type error → `:w` (format on save, `:ConformInfo`). Start nvim **inside each project dir**.

| Row | Files |
| --- | --- |
| C | `c/main.c` (`c2/` has `.clang-tidy`: misc-use-internal-linkage) |
| C++ | `cpp/main.cpp` |
| CMake | `cmake/CMakeLists.txt` (neocmake hover on `add_executable`, gersemi on save) |
| Rust | `rust/src/lib.rs` (type error), `rust2/` (clippy needless_return) |
| Go | `go/main.go` (save adds imports via goimports), `go2/` (errcheck) |
| Python | `python/main.py` (`py2/` has `[tool.pyrefly]`, so type errors show) |
| Lua | `lua/init.lua` (no root: lua_ls silent), `lua2/` (has `.luarc.json`) |
| Bash | `bash/script.sh` |
| TS / JS | `web/a.ts`, `web/App.tsx`, `web/a.js` |
| HTML / CSS / JSON | `web/index.html`, `web/style.css`, `web/bad/package.json` |
| Protobuf | `proto/chain.proto` |
| YAML | `yaml/.github/workflows/ci.yml`, `yaml/compose.yaml`, `yaml/plain.yaml` |
| TOML | `toml/Cargo.toml` |
| Dockerfile | `docker/Dockerfile` |
| Terraform | `tf/main.tf`, `tf/empty.tf` (ft=terraform) |
| Markdown | `md/README.md` |
