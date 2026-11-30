#!/usr/bin/env bash
# Builds the ASan and plain debug binaries, plus compile_commands.json for clangd.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build

flags=(-std=c23 -Wall -Wextra -Wpedantic -g -O0)
clang "${flags[@]}" -fsanitize=address,undefined -fno-omit-frame-pointer -o build/app-asan main.c
clang "${flags[@]}" -o build/app main.c

cat >compile_commands.json <<EOF
[{"directory": "$PWD", "file": "main.c",
  "command": "clang ${flags[*]} -c main.c"}]
EOF
echo "built build/app-asan and build/app"
