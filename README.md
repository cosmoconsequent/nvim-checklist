# nvim-checklist

A regression check for a Neovim development setup: language servers, linters, formatters, debug adapters and
test runners across a dozen languages and formats. Run it after upgrading packages or plugins, or after changing
the config, and it reports what changed.

It tests the configuration in [cosmoconsequent/.dotfiles](https://github.com/cosmoconsequent/.dotfiles)
(`~/.config/nvim`), and its baseline is specific to that setup and tool versions. Pointed at another config,
it will report many differences. The approach should carry over though: copy `check.sh` and `_harness/`,
then record a new baseline.

## Usage

```sh
./check.sh                  # everything, circa 2 minutes
./check.sh sweep            # or one part: sweep, projects, debug, neotest
./check.sh sweep --update   # accept the current results as the new baseline
```

| Part | What it does |
| --- | --- |
| `sweep` | Opens each issue fixture headlessly with the real config. Records the attached servers, diagnostics (source, severity, rule, line), the formatter, and the formatted text, then diffs against `_harness/expected.txt`. |
| `projects` | Builds, lints and tests every working project. |
| `debug` | Starts each debug adapter through its real configuration and checks it stops at a breakpoint. |
| `neotest` | With Neovim started at the repo root, runs each test adapter's file, nearest test and debug nearest, and checks that only that adapter claims the file and the tests pass. |

No output from the diff means nothing changed. When an upgrade changes something on purpose, such as a renamed
rule, review the diff, run `--update`, and commit the new baseline.

Some schemas (YAML, JSON, TOML) are downloaded when the servers start, so the sweep needs a network connection.
A file that differs is checked again with a longer wait before it counts, so a slow download doesn't fail the run.

## Layout

- **Issue fixtures**, the top-level directories: **broken on purpose**. Each has a planted type error, a lint
  violation and messy formatting, so every tool has something to report. Directories with a suffix isolate a
  single check that the main fixture would hide:
  - `c-tidy` has a `.clang-tidy`.
  - `rust-clippy` and `go-lint` compile, so their linters' own checks run.
  - `python-typed` has `[tool.pyrefly]`, which pyrefly needs before it reports type errors.
- **Working fixtures** in `run/`: one small project per language that builds and passes, for the debug and test
  checks. Its [README](run/README.md) lists the manual steps for each.
- **`_harness/`**: `sweep.lua`, `debug.lua` and `neotest.lua`, which `check.sh` runs inside headless Neovim, and the baseline.
- **[`manual.md`](manual.md)**: what can't be automated, such as keymaps, completion, rename and the debugger and
  test UIs. Worth a pass after a major Neovim or plugin upgrade.

The sweep refuses to run while fixtures have uncommitted edits. During a manual pass they can be edited freely,
then restored with `git restore .`.

## Requirements

Neovim with the configuration above, and the toolchains it uses: clang/LLVM, CMake and Ninja, Rust with
cargo-nextest, Go with golangci-lint, Python with uv and ruff, Node with pnpm.

Debug adapters: lldb-dap (with LLVM), codelldb, delve and js-debug-adapter (through Mason), and debugpy
(fetched through uv by nvim-dap-python).

## License

[MIT](LICENSE)
