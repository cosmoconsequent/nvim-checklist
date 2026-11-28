# manual pass

The headless sweep already covered attach, diagnostic sources, formatter choice and "format changes the file"
(`_harness/report*.txt`). This pass is the interactive part. Every fixture has a planted type error, a lint
violation and messy formatting.

Per file: `K` · `grd` · `grr` · `grn` · completion → see the planted diagnostics (`[d` shows the source) →
fix the type error → `:w` (format on save, `:ConformInfo`) → debug/test where the row has one.
Start nvim **inside each project dir**.

| Row | Files | Debug / test |
| --- | --- | --- |
| C | `c/main.c` (`c2/` has `.clang-tidy`: misc-use-internal-linkage) | fix `char *s = 42`, `clang -g main.c`, Launch file, breakpoint, step |
| C++ / gtest | `cpp/main.cpp`; `gtest/gt_test.cpp` (built in `build/`) | `<leader>tn` on each TEST, `<leader>tf`, `<leader>td`. `Add.Fails` fails on purpose |
| CMake | `cmake/CMakeLists.txt` | neocmake hover on `add_executable`, gersemi on save |
| Rust | `rust/src/lib.rs` (type error), `rust2/` (clippy needless_return) | `:RustLsp debuggables`, `<leader>tn` in `it_works` |
| Go | `go/main.go` (save adds imports via goimports), `go2/` (errcheck) | dap-go launch; `<leader>tn` in `main_test.go` |
| Python | `python/main.py`, `test_main.py` (`.venv` synced) | Launch file, `<leader>tn` / `<leader>td` in `test_add` |
| Lua | `lua/init.lua` (no root: lua_ls silent), `lua2/` (has `.luarc.json`) | |
| Bash | `bash/script.sh` | |
| TS / JS | `web/a.ts`, `web/App.tsx`, `web/a.js` | Node launch `a.js` and `a.ts` |
| vitest / jest | `vitest/add.test.ts`, `jest/add.test.js` | `<leader>tn`, `<leader>td`; each project runs only its own adapter |
| HTML / CSS / JSON | `web/index.html`, `web/style.css`, `web/bad/package.json` | |
| Protobuf | `proto/chain.proto` | |
| YAML | `yaml/.github/workflows/ci.yml`, `yaml/compose.yaml`, `yaml/plain.yaml` | |
| TOML | `toml/Cargo.toml` | |
| Dockerfile | `docker/Dockerfile` | |
| Terraform | `tf/main.tf`, `tf/empty.tf` (ft=terraform) | |
| Markdown | `md/README.md` | |
