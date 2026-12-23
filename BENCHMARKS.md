# Benchmarks & Performance Notes

Environment: Debian 13, Qt 6.8.2 (GCC 14.2.0), 12 cores, ~6.8 GiB available RAM, `QT_QPA_PLATFORM=offscreen`, `QT_QUICK_BACKEND=software` (single-run synthetic microbenchmarks — not end-to-end GPU frame pacing).

## Runtime Microbenchmarks (Debug)

| Workload | Result | Notes |
| --- | --- | --- |
| `SpringDynamics` (10,000 analytical steps) | 19.31 ms (1.93 us/step) | Exact closed-form, O(1) |
| `ExpressiveText` (100 chars create) | 1.27 ms | Single wave driver |
| `InteractiveCard` x12 create | 6.76 ms | Zero idle animations |
| `SkeletonPlaceholder` x12 create | 4.11 ms | Halts shimmer when loaded |
| `NavigationHost` x20 retargets | 0.34 ms | Single view, zero dual-Loader |
| Create/Destroy x50 (`Surface`+`Action`) | 37.23 ms (0.745 ms/op) | Clean destruction |
| `Theme.dark` toggle x100 | 16.68 ms (166.8 us/toggle) | Theme 2.0 palette lookup |
| `ListView` 10,000 `SelectableRow` init | **8 ms (15 live delegates)** | Full virtualization |
| `MotionDialog` create/destroy x100 | 166.29 ms (1.66 ms/op) | Zero leaks (LSan verified) |
| `FilterChip` create/destroy x100 | 56.91 ms (0.57 ms/op) | Zero leaks (LSan verified) |

## Runtime Telemetry (Debug, `offscreen` + `software`, single run)

| Metric | Debug | ASan + UBSan | Notes |
| --- | --- | --- | --- |
| Idle CPU (500 ms window) | **3.20 ms** (0.64% of 1 core) | 11.31 ms | `CLOCK_PROCESS_CPUTIME_ID`, settled components |
| 30× `NavigationHost` transitions | **1 ms** | 1 ms | Single-view retargeting |
| Mid-flight cancellation (`reducedMotion`) | **1.17 ms** | 1.53 ms | Snaps cleanly to rest |
| 10,000-row `ListView` jump-scroll | **22 ms (9 live delegates)** | 40 ms (9 live delegates) | `0 → 2500 → 5000 → 7500 → 9999 → 0` |
| Process RSS (`rss0 → rss1`, delta) | `58,212 → 61,952 KB` (**+3,740 KB**) | `353,312 → 364,020 KB` (+10,708 KB) | One-time QML/model allocation; 0 leaks under LSan |

> Note: Offscreen software measurements do not capture real GPU scene-graph rendering, compositor frame pacing, or high-refresh display VSync. Physical OpenGL RHI timings must be collected via [HARDWARE_TESTING.md](HARDWARE_TESTING.md) (`QSG_RENDER_TIMING=1`).

## Empirical `SpringDynamics` Preset Characteristics (0 → 100, 120 Hz)

| Preset | Settle Time | Overshoot | Peak Velocity |
| --- | --- | --- | --- |
| `expressive` | 941.7 ms | 8.35% | 789.2 u/s |
| `snappy` | 641.7 ms | 1.99% | 880.9 u/s |
| `bouncy` | 1183.3 ms | 20.50% | 991.1 u/s |
| `gentle` | 875.0 ms | 0.50% | 513.0 u/s |
| `crisp` | 516.7 ms | 0.06% | 883.2 u/s |

Physical GPU frame budgets (`60/90/120/144/165/240 Hz`) must be measured on real hardware via `HARDWARE_TESTING.md` (`QSG_RENDER_TIMING=1`).
