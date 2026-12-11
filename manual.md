# manual pass

Two kinds of fixture:

- **Issue fixtures** (top-level dirs): broken on purpose, with a planted type error, a lint violation and messy
  formatting. They're the baseline for LSP / lint / format. Edit them freely during a pass, then restore them
  with `git restore .` so the next pass starts from the same state.
- **Working fixtures** (`run/`): code that builds and passes, for debug and test. See
  [`run/README.md`](run/README.md).

Run `./check.sh` first, after any upgrade or config change. It compares servers, diagnostics and formatting
with `_harness/expected.txt`, builds and tests the working projects, and hits a breakpoint with each debug
adapter. This pass covers what it can't: keymaps, completion, rename, dap-view, the neotest UI and Chrome.

## LSP / lint / format

Per file: `K` · `grd` · `grr` · `grn` · completion → see the planted diagnostics (`[d` shows the source) →
fix the type error → `:w` (format on save, `:ConformInfo`). Start nvim **inside each project dir**.

| Row | Files |
| --- | --- |
| C | `c/main.c` (`c-tidy/` has `.clang-tidy`: misc-use-internal-linkage) |
| C++ | `cpp/main.cpp` |
| CMake | `cmake/CMakeLists.txt` (neocmake hover on `add_executable`, gersemi on save) |
| Rust | `rust/src/lib.rs` (type error), `rust-clippy/` (clippy needless_return) |
| Go | `go/main.go` (save adds imports via goimports), `go-lint/` (errcheck) |
| Python | `python/main.py` (`python-typed/` has `[tool.pyrefly]`, so type errors show) |
| Lua | `lua/init.lua` |
| Bash | `bash/script.sh` |
| TS / JS | `web/a.ts`, `web/App.tsx`, `web/a.js` |
| HTML / CSS / JSON | `web/index.html` (parse errors, so no formatting), `web/page.html`, `web/style.css`, `web/bad/package.json` |
| Protobuf | `proto/chain.proto` |
| YAML | `yaml/.github/workflows/ci.yml`, `yaml/compose.yaml`, `yaml/plain.yaml` |
| TOML | `toml/Cargo.toml` |
| Dockerfile | `docker/Dockerfile` |
| Terraform | `tf/main.tf`, `tf/empty.tf` (ft=terraform) |
| Markdown | `md/README.md` |
