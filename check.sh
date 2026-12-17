#!/usr/bin/env bash
# Regression check for the editor toolchain. Run it after upgrading packages, plugins or Mason tools,
# or after changing the nvim config.
#
#   ./check.sh                  run everything
#   ./check.sh sweep            LSP, diagnostics and formatting, compared with _harness/expected.txt
#   ./check.sh projects         build, lint and test the working projects
#   ./check.sh debug            hit a breakpoint with each debug adapter
#   ./check.sh neotest          run, run nearest and debug nearest with each test adapter, from the repo root
#   ./check.sh sweep --update   accept the current sweep results as the new expected.txt
set -uo pipefail
cd "$(dirname "$0")" || exit 1

readonly ROOT=$PWD
readonly HARNESS=$ROOT/_harness
readonly EXPECTED=$HARNESS/expected.txt
readonly JOBS=${JOBS:-4}

# Files for the sweep. Each opens with nvim started in the listed project directory.
readonly FIXTURES=(
  "c main.c"
  "c-tidy main.c"
  "cpp main.cpp"
  "cmake CMakeLists.txt"
  "rust src/lib.rs"
  "rust-clippy src/lib.rs"
  "go main.go"
  "go-lint main.go"
  "python main.py"
  "python-typed main.py"
  "lua init.lua"
  "bash script.sh"
  "web a.ts"
  "web App.tsx"
  "web a.js"
  "web index.html"
  "web page.html"
  "web style.css"
  "web/bad package.json"
  "proto chain.proto"
  "yaml .github/workflows/ci.yml"
  "yaml compose.yaml"
  "yaml plain.yaml"
  "toml Cargo.toml"
  "docker Dockerfile"
  "tf main.tf"
  "tf empty.tf"
  "md README.md"
)

tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
failures=0

pass() { printf '  ok    %s\n' "$1"; }
fail() {
  printf '  FAIL  %s\n' "$1"
  failures=$((failures + 1))
}

# --- sweep ---------------------------------------------------------------------------------------

# result_file "<dir> <file>": where that fixture's result goes
result_file() {
  local name=${1/ /__}
  echo "$SWEEP_DIR/${name//\//_}"
}

sweep_one() {
  local dir=$1 file=$2 out
  out=$(result_file "$dir $file")
  rm -f "$out"
  (
    cd "$ROOT/$dir" || exit 1
    OUT=$out NAME=$dir/$file QUIET_MS=${QUIET_MS:-4000} timeout 150 nvim --headless -n -i NONE "$file" \
      -c "luafile $HARNESS/sweep.lua" >/dev/null 2>&1 </dev/null
  )
  [[ -s $out ]] || printf '== %s/%s\n  NO RESULT: nvim failed or hung\n' "$dir" "$file" >"$out"
}

sweep_files() {
  # shellcheck disable=SC2016  # expanded by the inner bash
  printf '%s\n' "$@" | xargs -P "$JOBS" -L 1 bash -c 'sweep_one "$1" "$2"' _
}

# expected_section <dir/file>: that fixture's part of expected.txt
expected_section() {
  awk -v name="$1" '/^== / { on = ($2 == name) } on' "$EXPECTED" 2>/dev/null
}

sweep() {
  local update=$1 dirty fixture differing=()
  echo "sweep (${#FIXTURES[@]} files, $JOBS at a time)"

  # Edited fixtures would show up as differences that have nothing to do with the tools.
  dirty=$(git status --porcelain -- "${FIXTURES[@]%% *}")
  if [[ -n $dirty ]]; then
    printf '%s\n' "$dirty"
    fail "fixtures have uncommitted changes: commit them, or restore them with 'git restore'"
    return
  fi

  export ROOT HARNESS SWEEP_DIR=$tmp/sweep
  export -f sweep_one result_file
  mkdir -p "$SWEEP_DIR"
  sweep_files "${FIXTURES[@]}"

  # Some servers download schemas when they start, and a slow download can arrive after the sweep has
  # moved on. So check anything that differs again, with a longer wait, before believing it.
  for fixture in "${FIXTURES[@]}"; do
    expected_section "${fixture/ //}" | cmp -s - "$(result_file "$fixture")" || differing+=("$fixture")
  done
  if ((${#differing[@]})); then
    echo "  checking ${#differing[@]} again, more slowly: ${differing[*]/ //}"
    QUIET_MS=15000 sweep_files "${differing[@]}"
  fi

  for fixture in "${FIXTURES[@]}"; do
    cat "$(result_file "$fixture")"
  done >"$tmp/actual.txt"

  if grep -qE 'TIMED OUT|NO RESULT' "$tmp/actual.txt"; then
    grep -B 1 -E 'TIMED OUT|NO RESULT' "$tmp/actual.txt"
    fail "some files did not finish"
  elif [[ $update == true ]]; then
    cp "$tmp/actual.txt" "$EXPECTED"
    pass "wrote _harness/expected.txt; review it with 'git diff' and commit it"
  elif diff -U 4 --label expected --label actual "$EXPECTED" "$tmp/actual.txt"; then
    pass "matches expected.txt"
  else
    fail "differs from expected.txt; if the change is wanted, run './check.sh sweep --update'"
  fi
}

# --- projects ------------------------------------------------------------------------------------

project_c() {
  local out
  ./build.sh && build/app-asan "a b" || return 1
  # ASan has to catch the planted out-of-bounds read, which makes the program exit non-zero
  out=$(build/app-asan --oob 2>&1)
  [[ $out == *heap-buffer-overflow* ]]
}
project_cpp() {
  cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug && cmake --build build &&
    ctest --test-dir build --output-on-failure
}
project_rust() {
  cargo build && cargo nextest run && cargo test --doc && cargo clippy --all-targets -- -D warnings
}
project_go() { go vet ./... && go test ./... && golangci-lint run ./...; }
project_python() { uv sync && uv run pytest -q && ruff check .; }
project_node() { node fib.js && node fib.ts; }
project_vite() { node_install && pnpm run build; }
project_vitest() { node_install && node_modules/.bin/vitest run; }

# pnpm exits non-zero when it skips a dependency's build script, so the tests decide instead.
node_install() { [[ -d node_modules ]] || pnpm install --frozen-lockfile || true; }

project() {
  local name=$1 dir=$2
  if (cd "$ROOT/$dir" && "project_$name") >"$tmp/$name.log" 2>&1 </dev/null; then
    pass "$dir"
  else
    fail "$dir"
    tail -n 15 "$tmp/$name.log" | sed 's/^/        /'
  fi
}

projects() {
  local name
  echo "projects"
  for name in c cpp rust go python node vite vitest; do
    project "$name" "run/$name"
  done
}

# --- debug ---------------------------------------------------------------------------------------

# debug_one <label> <dir> <file> <configuration> <text on the breakpoint line>
debug_one() {
  local label=$1 dir=$2 file=$3 config=$4 text=$5 line result
  line=$(grep -nF -m 1 -- "$text" "$ROOT/$dir/$file" | cut -d: -f1)
  (
    cd "$ROOT/$dir" || exit 1
    OUT=$tmp/debug LINE=$line CONFIG=$config INPUT=$ROOT/run/c/build/app PICK=finds_longest_word \
      timeout 90 nvim --headless -n -i NONE "$file" \
      -c "luafile $HARNESS/debug.lua" >/dev/null 2>&1 </dev/null
  )
  result=$(cat "$tmp/debug" 2>/dev/null || echo "no result: nvim failed or hung")
  rm -f "$tmp/debug"
  if [[ $result == ok ]]; then
    pass "$label"
  else
    fail "$label: $result"
  fi
}

debug() {
  echo "debug"
  # these need a binary or an environment to exist first
  if ! { run/c/build.sh && (cd run/python && uv sync); } >"$tmp/debug-setup.log" 2>&1; then
    fail "setup"
    tail -n 15 "$tmp/debug-setup.log" | sed 's/^/        /'
    return
  fi
  debug_one "c (lldb-dap)" run/c main.c "Launch file" "total += values[i];"
  debug_one "rust (codelldb)" run/rust src/lib.rs debuggables "text.split_whitespace().max_by_key"
  debug_one "go (delve)" run/go main.go Debug "runes[i], runes[j] ="
  debug_one "python (debugpy)" run/python stats.py file '"min": min(values)'
  debug_one "node js (js-debug)" run/node fib.js "Launch file" "[a, b] = [b, a + b];"
  debug_one "node ts (js-debug)" run/node fib.ts "Launch file" "[a, b] = [b, a + b];"
}

# --- neotest -------------------------------------------------------------------------------------

# neotest_one <adapter> <file> <mode> <text on the cursor line> <count> [<status>, default passed]
# Starts nvim at the repo root, as for a monorepo, so each adapter has to find its own project.
# The count includes parent positions (a gtest suite, a Rust module, a Go table test).
neotest_one() {
  local adapter=$1 file=$2 mode=$3 text=$4 want=$5 status=${6:-passed} line result
  line=$(grep -nF -m 1 -- "$text" "$ROOT/$file" | cut -d: -f1)
  OUT=$tmp/neotest ADAPTER=$adapter MODE=$mode LINE=$line PASS=$want STATUS=$status \
    timeout 120 nvim --headless -n -i NONE "$file" \
    -c "luafile $HARNESS/neotest.lua" >/dev/null 2>&1 </dev/null
  result=$(cat "$tmp/neotest" 2>/dev/null || echo "no result: nvim failed or hung")
  rm -f "$tmp/neotest"
  if [[ $result == ok ]]; then
    pass "$adapter $mode"
  else
    fail "$adapter $mode: $result"
  fi
}

# neotest_each <adapter> <file> <text on a test's first line> <count passing for the file>
#   [<status of a debugged test>, default passed]
neotest_each() {
  neotest_one "$1" "$2" file "$3" "$4"
  neotest_one "$1" "$2" nearest "$3" 1
  neotest_one "$1" "$2" debug "$3" 1 "${5:-passed}"
}

neotest() {
  echo "neotest"
  # these need a binary, an environment or node_modules to exist first
  if ! {
    (cd run/cpp && cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Debug && cmake --build build) &&
      (cd run/python && uv sync) && (cd run/vitest && node_install)
  } >"$tmp/neotest-setup.log" 2>&1; then
    fail "setup"
    tail -n 15 "$tmp/neotest-setup.log" | sed 's/^/        /'
    return
  fi
  GTEST_EXE=$ROOT/run/cpp/build/stack_test neotest_each neotest-gtest run/cpp/stack_test.cpp \
    "TEST(Stack, PopsInReverseOrder)" 4
  WAIT_LSP=rust-analyzer neotest_each rustaceanvim run/rust/src/lib.rs "fn counts_words" 5
  # neotest-golang doesn't read the results of a debug run, and reports it as skipped
  neotest_each neotest-golang run/go/main_test.go "func TestIsPalindrome" 5 skipped
  neotest_each neotest-python run/python/test_stats.py "def test_summarize" 2
  neotest_each neotest-vitest run/vitest/add.test.ts 'test("adds"' 1
}

# --- main ----------------------------------------------------------------------------------------

usage() {
  sed -n '2,/^set /{/^#/s/^# \{0,1\}//p}' "$0"
  exit 2
}

update=false
parts=()
for arg in "$@"; do
  case $arg in
    sweep | projects | debug | neotest) parts+=("$arg") ;;
    --update) update=true ;;
    *) usage ;;
  esac
done
if [[ $update == true && ${parts[*]} != sweep ]]; then
  usage
fi
((${#parts[@]})) || parts=(sweep projects debug neotest)

for part in "${parts[@]}"; do
  case $part in
    sweep) sweep "$update" ;;
    *) "$part" ;;
  esac
done

if ((failures)); then
  printf '\n%d failed\n' "$failures"
  exit 1
fi
printf '\nall passed\n'
