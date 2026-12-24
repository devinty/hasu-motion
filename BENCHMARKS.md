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
| `ListView` 10,000 `SelectableRow` init | **7 ms (9 live delegates)** | Full virtualization |
| `MotionDialog` create/destroy x100 | 220.84 ms (2.21 ms/op) | Zero leaks (LSan verified) |
| `FilterChip` create/destroy x100 | 59.29 ms (0.59 ms/op) | Zero leaks (LSan verified) |
| 1,000 progress updates (`ProgressTrack` + `ProgressRing`) | **15 ms** | `snapOnDecrease: true` |
| 50× `OperationPanel` state transitions | **< 1 ms (0 ms)** | Single-tree transition, preserves focus |
| 50× `ConfirmationSheet` create/open/destroy | **222 ms** (4.44 ms/op) | Zero leaks (LSan verified) |
| `ListView` 1,000 `OperationHistoryRow` init | **51 ms** | Lightweight virtualized row |

## Runtime Telemetry (Debug, `offscreen` + `software`, single run)

| Metric | Debug | ASan + UBSan | Notes |
| --- | --- | --- | --- |
| Idle CPU (500 ms window) | **4.74 ms** (0.95% of 1 core) | 16.57 ms | `CLOCK_PROCESS_CPUTIME_ID`, settled components |
| 30× `NavigationHost` transitions | **0 ms** | 1 ms | Single-view retargeting |
| Mid-flight cancellation (`reducedMotion`) | **0.70 ms** | 1.96 ms | Snaps cleanly to rest |
| 10,000-row `ListView` jump-scroll | **18 ms (9 live delegates)** | 248 ms (9 live delegates) | `0 → 2500 → 5000 → 7500 → 9999 → 0` |
| Process RSS (`rss0 → rss1`, delta) | `64,884 → 66,180 KB` (**+1,296 KB**) | `612,308 → 613,000 KB` (+692 KB) | One-time QML/model allocation; 0 leaks under LSan |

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
