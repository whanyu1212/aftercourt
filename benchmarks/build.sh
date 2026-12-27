#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
: "${WORK:?Set WORK to the benchmark disk mount point}"
[[ "$WORK" = /* && "$(df -k "$WORK" | awk 'END {print $NF}')" = "$WORK" ]] || {
    echo "Use a dedicated mounted volume (path without spaces)." >&2
    exit 1
}
if (( $(df -k "$WORK" | awk 'END {print $2}') > 12000000 )); then
    echo "Benchmark volume exceeds budget." >&2
    exit 1
fi
export CARGO_HOME="$WORK/cargo" CARGO_TARGET_DIR="$WORK/target" TMPDIR="$WORK/tmp/"
export CLANG_MODULE_CACHE_PATH="$WORK/modules" CARGO_BUILD_JOBS=5 CARGO_INCREMENTAL=0
mkdir -p "$WORK"/{bin,cargo,tmp,modules}
awk -f fixture.awk > "$WORK/fixture.txt"
swift_build() {
    timeout 120 xcrun swiftc -swift-version 6 -O -whole-module-optimization \
        -module-cache-path "$WORK/modules" "$@"
}
swift_build Observe.swift -o "$WORK/bin/observe"
for name in AppKit SwiftUI; do
    swift_build -module-name "Bench$name" -parse-as-library apple/Bench.swift "apple/$name.swift" -o "$WORK/bin/$name"
done
for name in gpui gpui-fast nsh cpui; do
    adapter=${name%-fast}
    set --
    if [[ "$name" = gpui-fast ]]; then set -- --features fast; fi
    timeout 900 cargo build --release --locked --manifest-path "rust/$adapter/Cargo.toml" "$@"
    cp "$CARGO_TARGET_DIR/release/bench-$adapter" "$WORK/bin/$name"
    df -k "$WORK"
done
