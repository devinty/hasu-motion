# Benchmarks & Performance Notes

Environment: Debian 13, Qt 6.8.2 (GCC 14.2.0), 12 cores, ~6.8 GiB available RAM, `QT_QPA_PLATFORM=offscreen`, `QT_QUICK_BACKEND=software` (single-run synthetic microbenchmarks — not end-to-end GPU frame pacing).

| Workload | Debug (`feature/next-gen-motion`) | Notes |
| --- | --- | --- |
| `SpringDynamics` (10,000 analytical steps) | 18.92 ms (1.89 us/step) | Exact closed-form, O(1) |
| `ExpressiveText` (100 chars create) | 7.60 ms | Single wave driver |
| `InteractiveCard` x12 create | 10.71 ms | Zero idle animations |
| `SkeletonPlaceholder` x12 create | 4.26 ms | Halts shimmer when loaded |
| `NavigationHost` x20 retargets | 0.36 ms | Single view, zero dual-Loader |
| Create/Destroy x50 (`Surface`+`Action`) | 38.43 ms (0.769 ms/op) | Clean destruction |
| `Theme.dark` toggle x100 | 18.50 ms (185.0 us/toggle) | Theme 2.0 palette lookup |
| `ListView` 10,000 `SelectableRow` init | **6 ms (9 live delegates)** | Full virtualization |
| `MotionDialog` create/destroy x100 | 183.95 ms (1.84 ms/op) | Zero leaks (LSan verified) |
| `FilterChip` create/destroy x100 | 60.15 ms (0.60 ms/op) | Zero leaks (LSan verified) |

Physical GPU frame timing (`60/90/120/144/165/240 Hz` VSync budgets) must be measured on real hardware using `HARDWARE_TESTING.md` (`QSG_RENDER_TIMING=1`).
