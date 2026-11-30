# run: debug and test fixtures

Working code for the Debug and Test columns. Each directory is its own project: start nvim inside it.
Debug keys follow `debug.lua` (`:DapNew` / your launch key, breakpoint, step, dap-view).
Test keys: `<leader>tn` nearest · `<leader>tf` file · `<leader>td` debug nearest · `<leader>to` output.

## Setup (once per clone)

```sh
(cd c && ./build.sh)
(cd cpp && cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug && cmake --build build)
(cd python && uv sync)
(cd vite && pnpm install)
(cd ../vitest && pnpm install) && (cd ../jest && pnpm install)
```

A `.venv` records its absolute path, so after moving the repo, run `uv sync` again (here and in `../python`).

## C (`c/`, lldb-dap)

| Cell | Do |
| --- | --- |
| Launch file | `build/app-asan`; breakpoint in `sum`, step, inspect `values` / `total` in dap-view |
| Launch file (args) | args `"out dir/run.csv" x`; `argv[1]` prints with its space intact |
| ASan stop | Launch `build/app-asan` with arg `--oob`; stops at `main.c` `values[n]` |
| Attach | terminal: `build/app --forever` (prints pid); Attach to process, pick it; breakpoint in `sum` hits each tick. Needs `ptrace_scope` 0, or attach as root |
| Coredump | `build/app --segv`, then `coredumpctl dump -o core build/app`; Load coredump: program `build/app`, core `core`. Frames + REPL (`p p`) |

## C++ (`cpp/`, gtest)

- Launch file: `build/app`, breakpoint in `Stack::pop`.
- neotest: nearest in each `TEST`, file, debug nearest. All 3 pass.
- clangd finds `build/compile_commands.json` itself: no fallback flags.

## Rust (`rust/`, codelldb, nextest)

- `:RustLsp debuggables`: pick the bin (`run_rust`) or a test; breakpoint in `longest_word` hits.
- neotest: nearest / file / debug nearest on the tests in `src/lib.rs`. Output should show nextest.
  The doctest on `word_count`: see what neotest does with it (`cargo test --doc` runs it on the CLI).

## Go (`go/`, delve via dap-go)

- Launch `main.go`; breakpoint in `Reverse`.
- neotest: `TestReverse` subtests (table test), file, debug nearest.

## Python (`python/`, debugpy via uv)

- Launch `stats.py`: the first line printed is `sys.executable`, which should be `python/.venv/bin/python`.
- neotest: nearest / debug nearest in `test_stats.py`.

## Node (`node/`, js-debug-adapter)

- Launch file: `fib.js`, then `fib.ts` (node strips the types). Breakpoint in `fib`.
- Attach: terminal `node --inspect server.js`; Attach to process; breakpoint in `tick` hits every second.

## Chrome (`vite/`)

- `pnpm dev` (port 5173), then Launch Chrome (port 5173). Breakpoint in `increment` in `src/App.tsx`, click.
- Attach: start Chrome with the command in the `debug.lua` comment, then Attach to Chrome (port 9222).

## vitest / jest (`../vitest`, `../jest`)

- `<leader>tn` and `<leader>td` in each. Each project runs only its own adapter.
- `../gtest` has `Add.Fails`, which fails on purpose, to see a red test.
