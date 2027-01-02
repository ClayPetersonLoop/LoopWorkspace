#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
swift -module-cache-path "$tmp/cache" main.swift
# Use the prepared checkout's actual LoopAlgorithm sources.
find ../../LoopAlgorithm/Sources/LoopAlgorithm -name '*.swift' > "$tmp/files"
swiftc -module-cache-path "$tmp/cache" -emit-library -emit-module -module-name LoopAlgorithm \
    -emit-module-path "$tmp/LoopAlgorithm.swiftmodule" @"$tmp/files" -o "$tmp/libLoopAlgorithm.dylib"
{
    sed '/^\/\/ Synthetic seconds/,$d' main.swift
    echo 'import LoopAlgorithm'
    sed -n '/^extension CarbWindowing {/,/^}/p' Panel.swift
    cat <<'SWIFT'
for grams in [24.99, 25, 39.99, 40, 80] {
    let route = try CarbWindowing.route(grams: grams, fast: 1800, medium: 10800, slow: 18000)
    let baseline = CarbWindowing.remaining(grams, 10800)
    switch route {
    case .original:
        precondition(grams < 25)
    case .windows(let parts):
        precondition(grams >= 25)
        let split = parts.reduce(0.0) { $0 + CarbWindowing.remaining($1.grams, $1.duration) }
        precondition(split.isFinite && split > 0 && split < baseline && baseline < grams)
        print("\(grams) g at +60 min, standard \(baseline) g, windowed \(split) g")
    case .fpuReview: fatalError("Unexpected FPU review")
    }
}
SWIFT
} > "$tmp/main.swift"
swiftc -module-cache-path "$tmp/cache" -I "$tmp" -L "$tmp" -lLoopAlgorithm \
    -Xlinker -rpath -Xlinker "$tmp" "$tmp/main.swift" -o "$tmp/check"
"$tmp/check"
