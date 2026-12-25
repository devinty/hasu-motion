# Verification Ledger

Exact candidate branch: `feature/update-experience` (branched from verified `71f1ed0c7e9ba009404ad4ac8cd999d6feaa9109`; **67** public QML components = 58 preserved + 9 reusable operation primitives, **17** gallery pages, 3 GLSL shaders compiled to 6 QSB targets each).

## Automated Headless Verification (Debian 13, Qt 6.8.2, GCC 14.2.0, `offscreen` + `software`)

| Check | Result | Details |
| --- | --- | --- |
| Clean Debug build + CTest | **PASS** | `motion_interaction` **60/60** (17.53 s), `motion_gallery` (17 pages) PASS (0.60 s) |
| Clean Release build + CTest | **PASS** | `motion_interaction` **60/60** (14.78 s), `motion_gallery` (17 pages) PASS (2.58 s) |
| `hasu_motion_qmllint` | **PASS** | **0 warnings, 0 errors, 0 info** across all 67 components |
| ASan + UBSan (`detect_leaks=0`) | **PASS** | **60/60** (22.91 s), zero findings |
| Targeted LeakSanitizer (`detect_leaks=1`) | **PASS** | **11/11** (9.13 s) including `operationPrimitivesAndContracts` and `operationPerformanceAndIdleAudit`, zero leaks |
| Gallery layout recursion check | **PASS** | **0** `Detected recursive rearrange` / QML warnings across all 24 `--capture-dir` shots (all 17 pages, including 3 `OperationsPage` shots) |
| Gallery CLI flags (`--page`, `--theme`, `--profile`, `--density`, `--reduced-motion`, `--width`, `--height`, `--smoke`) | **PASS** | Exit 0 |
| External `add_subdirectory` consumer | **PASS** | Links `Hasu::Motion`, `Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)`, instantiates all 9 new components, exit 0 |
| Standalone installed consumer (`HASU_MOTION_INSTALL=ON`, `find_package(HasuMotion REQUIRED)`) | **PASS** | Zero reference to source checkout, instantiates all 9 new components, exit 0 |
| Operation primitives & contracts (`operationPrimitivesAndContracts`) | **PASS** | Animation gating, non-color glyphs, `snapOnDecrease`, clamping (`NaN`/`>1`/`<0`), `ExpandableSection` reduced motion, identical `stateKey` no-restart, focus preservation, responsive stepper, `ConfirmationSheet` Escape & focus restoration, collapsed `NavigationRail` indicator dot |
| Operation responsive & i18n matrix (`operationResponsiveMatrixAndLongContent`) | **PASS** | All 9 sizes (`320×568`→`2560×1440`) with explicit margin containment & sibling non-overlap, font scale `0.8`–`2.0`, RTL `LayoutMirroring`, long versions/full SHAs/unbroken strings/Arabic/CJK/emoji, 6 profiles × 2 modes × 3 densities |
| Operation perf & idle audit (`operationPerformanceAndIdleAudit`) | **PASS** | 1,000 progress updates 15 ms, 50 state transitions 0 ms, 50 `ConfirmationSheet` cycles 222 ms (0 leaks), 1,000-row `OperationHistoryRow` `ListView` 51 ms, hidden `ActivityIndicator`s idle |
| QSB shader compilation & reflection | **PASS** | `aurora.frag`, `glow.frag`, `sheen.frag` × 6 targets (SPIR-V 100, GLSL 100 es / 120 / 150, HLSL 50, MSL 12) |
| Independent C++ analytical spring reference | **PASS** | Exact match (`< 1e-4` pos, `< 1e-3` vel) across 24/30/60/90/120/144/165/240 Hz + irregular jittered `dt` |
| Responsive matrix (`320x568` → `2560x1440`, 9 sizes) | **PASS** | Viewport X containment, vertical sibling non-overlap, reachable controls, stacking, usable pane widths, and pane non-overlap across all 9 sizes |
| Font scale matrix (`0.8`, `1.0`, `1.25`, `1.5`, `2.0`) | **PASS** | Rendered bounds, zero clipping, no unintended truncation on `Action`/`TogglePill`, monotonic height growth on `FilterChip`/`ChoiceCard`/`OperationPanel` |
| Profile × density × mode × fontScale matrix | **PASS** | **108 combinations** (6 profiles × 3 densities × 2 modes × 3 font scales) pass WCAG contrast & finite geometry |
| Unicode / bidi / CJK / emoji / long-text stress | **PASS** | Arabic/mixed whole-text shaping, CJK exact `maxAnimatedTokens` fallback, emoji ZWJ/skin-tone/flag/VS16 clusters, 5,000-char unbroken & multiline `ChoiceCard` |
| Runtime telemetry & 10k scroll | **PASS** | Idle CPU 4.74 ms/500 ms (Debug), 30× nav 0 ms, cancel 0.70 ms, 10k scroll 18 ms (9 live delegates), RSS delta +1,296 KB (see [BENCHMARKS.md](BENCHMARKS.md)) |
| `Theme` WCAG 2.1 contrast (6 profiles × dark/light) | **PASS** | `>= 4.5:1` text, `>= 3.0:1` boundaries, `highContrast` `>= 7.0:1` primary text |
| Screenshot visual inspection | **PASS** | All **17 gallery pages** (24 shots) rendered cleanly; fixed `OperationsPage` `FilterChip` `selected` binding, equal-width `AdaptiveGrid` cards, vector pause bars in `StatusIndicator`/`OperationHistoryRow`, `AnnouncementBanner` negative-width loop, and `OperationHistoryRow`/`ExpandableSection` `AbstractButton` padding |
| Base preservation (`71f1ed0c7e9ba009404ad4ac8cd999d6feaa9109`) | **PASS** | Branched cleanly from `71f1ed0`; all 58 existing components & prior fixes preserved |
| `git diff --check` | **PASS** | Zero whitespace defects |

## Not Yet Verified (Honest Status)
- **Qt 6.9.x – 6.12.x (including NixOS 26.11 Qt 6.12.1)**: Minimum CMake requirement relaxed from `6.8.2 EXACT` to `6.8.2` (`qt_standard_project_setup(REQUIRES 6.8)`), and installed `HasuMotionConfig.cmake` requires `Qt6 6.8.2` (`Quick`, `QuickControls2`). Only **Qt 6.8.2** is installed and verified here; newer Qt 6 releases (especially Qt 6.10+ `Qt6::QmlPrivate` package splitting for installed exports) remain unverified.
- **OpenGL RHI on physical AMD Radeon Renoir / Wayland / Hyprland**: GPU shader path was confirmed on `672f65e`; full visual re-check of `feature/next-gen-motion` via [HARDWARE_TESTING.md](HARDWARE_TESTING.md) is pending.
- **Vulkan / Metal / Direct3D 11 RHI**: Offline `.qsb` shader compilation verified only; runtime hardware testing unverified.
- **Native assistive technologies (Orca / VoiceOver / Narrator)**: Qt `Accessible` roles, names, states, and keyboard traversal are verified; live screen-reader testing has not been performed.
- **High-refresh physical frame pacing (`QSG_RENDER_TIMING=1`) & touch/trackpad flick feel**: Requires physical display/input hardware.
