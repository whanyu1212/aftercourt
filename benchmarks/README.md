# Aftercourt desktop UI benchmark

This is a macOS microbenchmark of the shot review window. It leaves video decoding, pose estimation, 3D graphics, and persistence out of the process. It exercises the cost of refreshing a fixed viewport. It cannot tell us how fast a framework's native list handles 10,000 views.

## First Mac run

**Keep SwiftUI with an AppKit host as the baseline and GPUI Fast as the challenger.** GPUI Fast used 44% less process CPU time than SwiftUI here, but the difference in peak RSS favored SwiftUI by about 6 MiB. The next test should check whether that CPU saving improves input response with a video surface competing for resources.

Apple M2 MacBook Air, 16 GB, macOS 27.0.1, arm64 release builds. The table gives medians of three measured runs, except the last two columns which cover all three. See the [per-run measurements](results/m2-air.csv) for warm-ups and variability. Every framework had a median 95th-percentile callback gap of 16.7 ms.

| Adapter | Window detected (ms) | CPU (s) | Peak RSS (MiB) | States sampled / 1,620 | Longest gap (ms) |
|---|---:|---:|---:|---:|---:|
| AppKit | 229.3 | 2.169 | 97.8 | 1,620 | 16.8 |
| SwiftUI | 235.0 | 2.738 | 91.6 | 1,620 | 16.8 |
| GPUI Kit 0.11.0 | 235.5 | 2.235 | 94.9 | 1,620 | 18.9 |
| GPUI Kit with GPUI Fast | 241.1 | 1.528 | 97.5 | 1,619 | 33.2 |
| NSH 0.11.1 | 253.9 | 1.651 | 129.5 | 1,619 | 18.5 |
| CPUI 0.4.3 | 230.1 | 1.716 | 130.3 | 1,620 | 17.0 |

GPUI Fast had the only callback gap above 25 ms, during scrolling in round three. NSH missed one cursor state in that round despite receiving 540 callbacks. These are isolated observations on one machine. The preliminary NSH integration used an invisible host and failed window detection. After declaring a visible window we restarted the whole suite. The CSV contains only the complete suite.

## Protocol

- A single generated fixture contains 10,000 synthetic shots and 600 viewport states. Every adapter reads it into memory, then samples the same script using a monotonic clock. No player data or external media is needed.
- The target window is 1000 × 720 points. Each view draws a changing header, a 60-cell timeline and 20 visible rows. The timeline advances at 60 states per second. After one second of warm-up, the first three seconds change only the timeline and header. The next three move the viewport by 35 shots per step. The last three jump between distant selections. Each measured phase has 180 possible states.
- AppKit reuses fixed labels and updates changed values. SwiftUI uses observable state in an AppKit host. Both are driven by the view's display link. The GPUI Kit adapters share a render implementation and request animation frames. NSH schedules on its engine's next frame. CPUI requests repaints and deduplicates layout passes by frame time. These are practical integration choices and affect the results.
- A separate observer checks for a normal on-screen window owned by the child process, polling about every 10 ms. Window time starts just before process launch and ends at detection. It does not measure first content or interactivity. CPU seconds and peak RSS cover the entire child process including startup. GPU and WindowServer costs are excluded.
- Callback gaps and distinct script states measure opportunities to update. They do not prove the display presented those frames. A callback near a clock boundary can repeat or miss a state even with regular display refresh. A high callback count can also mean redundant work. Compare long gaps, CPU and memory together. No real pointer input is injected.
- Round zero primes all six binaries. The next three rounds rotate the starting adapter. All runs are sequential. Use medians of rounds 1–3. Treat small differences as noise.

## Reproduce locally

Use a logged-in Mac with a visible desktop, recent Xcode, Rust supporting edition 2024, and GNU `timeout` on PATH. Run from the repository root. Keep the screen awake and avoid interacting with the windows. The suite opens and closes 24 windows over about four minutes, one at a time. It is excluded from CI.

Use a fresh capped APFS sparse image for dependencies, builds, temporary files, and logs. The 11,500 MiB logical maximum is about 12.06 decimal GB. Reserve the balance of 15 GB for source and tool overhead outside the image. Avoid paths with spaces.

```bash
base=$(mktemp -d /private/tmp/aftercourt-bench.XXXXXXXX)
export WORK="$base/work"
mkdir "$WORK"
hdiutil create -size 11500m -type SPARSE -fs APFS -volname AftercourtBench -nospotlight "$base/bench"
hdiutil attach -nobrowse -mountpoint "$WORK" "$base/bench.sparseimage"
timeout 15 benchmarks/test.sh
timeout 3900 benchmarks/build.sh
timeout 600 benchmarks/run.sh
```

The build script uses release profiles, separate lockfiles and a shared target directory. It can use a copy of an existing Cargo registry under `$WORK/cargo/registry`. The first build needs network access for uncached packages. The runner prints the directory containing results.csv and individual logs. It stops on a missing window, incomplete trace, failed process or timeout. Keep the CSV before detaching the volume with `hdiutil detach "$WORK"`. Detaching leaves the sparse image in place.
