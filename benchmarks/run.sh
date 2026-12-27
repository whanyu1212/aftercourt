#!/bin/bash
set -euo pipefail
base="$(cd "$(dirname "$0")" && pwd)"
cd "${WORK:?Set WORK to the volume used by build.sh}"
names=(AppKit SwiftUI gpui gpui-fast nsh cpui)
out="$(mktemp -d "$PWD/run.XXXXXXXX")"
echo "Logs in $out" >&2
echo "framework,round,window_ms,cpu_s,peak_rss_mib,callbacks,cursor_steps,scroll_steps,seek_steps,p95_ms,gaps_over_25ms,max_ms" | tee "$out/results.csv"
# Round zero primes each adapter. Shift the start by two places each round.
for round in 0 1 2 3; do
    for ((i=0; i<6; i++)); do
        name=${names[$(((i + 2 * round) % 6))]}
        log="$out/$name-$round.log"
        timeout -k 2 22 ./bin/observe "./bin/$name" > "$log" 2>&1
        awk -v name="$name" -v round="$round" -f "$base/metrics.awk" "$log" | tee -a "$out/results.csv"
    done
done
