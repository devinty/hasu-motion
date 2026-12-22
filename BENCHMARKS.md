# Benchmarks & Performance Notes

Environment: Debian 13, Qt 6.8.2 (GCC 14.2.0), 12 cores, ~6.8 GiB available RAM, `QT_QPA_PLATFORM=offscreen`, `QT_QUICK_BACKEND=software` (single-run synthetic microbenchmarks — not end-to-end GPU frame pacing).

## Runtime Microbenchmarks (Debug)

| Workload | Result | Notes |
| --- | --- | --- |
| `SpringDynamics` (10,000 analytical steps) | 19.47 ms (1.95 us/step) | Exact closed-form, O(1) |
| `ExpressiveText` (100 chars create) | 7.32 ms | Single wave driver |
| `InteractiveCard` x12 create | 7.20 ms | Zero idle animations |
| `SkeletonPlaceholder` x12 create | 4.19 ms | Halts shimmer when loaded |
| `NavigationHost` x20 retargets | 0.85 ms | Single view, zero dual-Loader |
| Create/Destroy x50 (`Surface`+`Action`) | 39.74 ms (0.795 ms/op) | Clean destruction |
| `Theme.dark` toggle x100 | 17.98 ms (179.8 us/toggle) | Theme 2.0 palette lookup |
| `ListView` 10,000 `SelectableRow` init | **6 ms (9 live delegates)** | Full virtualization |
| `MotionDialog` create/destroy x100 | 180.63 ms (1.81 ms/op) | Zero leaks (LSan verified) |
| `FilterChip` create/destroy x100 | 63.11 ms (0.63 ms/op) | Zero leaks (LSan verified) |

## Empirical `SpringDynamics` Preset Characteristics (0 → 100, 120 Hz)

| Preset | Settle Time | Overshoot | Peak Velocity |
| --- | --- | --- | --- |
| `expressive` | 941.7 ms | 8.35% | 789.2 u/s |
| `snappy` | 641.7 ms | 1.99% | 880.9 u/s |
| `bouncy` | 1183.3 ms | 20.50% | 991.1 u/s |
| `gentle` | 875.0 ms | 0.50% | 513.0 u/s |
| `crisp` | 516.7 ms | 0.06% | 883.2 u/s |

Physical GPU frame budgets (`60/90/120/144/165/240 Hz`) must be measured on real hardware via `HARDWARE_TESTING.md` (`QSG_RENDER_TIMING=1`).
