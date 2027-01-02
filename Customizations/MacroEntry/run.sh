#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
root=$(pwd)
algo=${1:-../../LoopAlgorithm}
pin=aa0be3e36a9d0095368c6112ef87482ad22e09d6
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git -C "$algo" archive "$pin" Sources/LoopAlgorithm | tar -x -C "$tmp"
cd "$tmp"
find Sources -name '*.swift' > files
swiftc -emit-library -emit-module -module-name LoopAlgorithm @files -o libLoopAlgorithm.dylib
swiftc "$root/Macro.swift" "$root/main.swift" -I . -L . -lLoopAlgorithm -Xlinker -rpath -Xlinker "$PWD" -o test
./test
