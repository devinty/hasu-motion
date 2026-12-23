# Verification Ledger

Exact candidate branch: `feature/next-gen-motion` (58 public QML components, 16 gallery pages, 3 GLSL shaders compiled to 6 QSB targets each).

## Automated Headless Verification (Debian 13, Qt 6.8.2, GCC 14.2.0, `offscreen` + `software`)

| Check | Result | Details |
| --- | --- | --- |
| Clean Debug build + CTest | **PASS** | `motion_interaction` **57/57** (9.96 s), `motion_gallery` (16 pages) PASS (0.45 s) |
| Clean Release build + CTest | **PASS** | `motion_interaction` **57/57** (9.77 s), `motion_gallery` (16 pages) PASS (0.44 s) |
| `hasu_motion_qmllint` | **PASS** | **0 warnings, 0 errors** across all 58 components |
| ASan + UBSan (`detect_leaks=0`) | **PASS** | **57/57** (11.49 s), zero findings |
| Targeted LeakSanitizer (`detect_leaks=1`) | **PASS** | **9/9** (2.39 s) on destruction, resize, 10k-row list, 100x dialog/chip/popover, and runtime telemetry tests, zero leaks |
| Gallery layout recursion check | **PASS** | **0** `Detected recursive rearrange` / QML warnings across all 21 `--capture-dir` shots (all 16 pages) |
| Gallery CLI flags (`--page`, `--theme`, `--profile`, `--density`, `--reduced-motion`, `--width`, `--height`, `--smoke`) | **PASS** | Exit 0 |
| External `add_subdirectory` consumer | **PASS** | Links `Hasu::Motion`, `Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)`, exit 0 |
| Standalone installed consumer (`HASU_MOTION_INSTALL=ON`, `find_package(HasuMotion REQUIRED)`) | **PASS** | Zero reference to source checkout, exit 0 |
| QSB shader compilation & reflection | **PASS** | `aurora.frag`, `glow.frag`, `sheen.frag` × 6 targets (SPIR-V 100, GLSL 100 es / 120 / 150, HLSL 50, MSL 12) |
| Independent C++ analytical spring reference | **PASS** | Exact match (`< 1e-4` pos, `< 1e-3` vel) across 24/30/60/90/120/144/165/240 Hz + irregular jittered `dt` |
| Responsive matrix (`320x568` → `2560x1440`, 9 sizes) | **PASS** | Viewport X containment, vertical sibling non-overlap, reachable controls, stacking, usable pane widths, and pane non-overlap across all 9 sizes |
| Font scale matrix (`1.0`, `1.1`, `1.25`, `1.5`, `2.0`) | **PASS** | Rendered `contentItem` bounds, zero clipping, no unintended truncation on `Action`/`TogglePill`, monotonic height growth on `FilterChip`/`ChoiceCard` |
| Profile × density × mode × fontScale matrix | **PASS** | **108 combinations** (6 profiles × 3 densities × 2 modes × 3 font scales) pass WCAG contrast & finite geometry |
| Unicode / bidi / CJK / emoji / long-text stress | **PASS** | Arabic/mixed whole-text shaping, CJK exact `maxAnimatedTokens` fallback, emoji ZWJ/skin-tone/flag/VS16 clusters, 5,000-char unbroken & multiline `ChoiceCard` |
| Runtime telemetry & 10k scroll | **PASS** | Idle CPU 3.20 ms/500 ms (Debug), 30× nav 1 ms, cancel 1.17 ms, 10k scroll 22 ms (9 live delegates), RSS delta +3,740 KB (see [BENCHMARKS.md](BENCHMARKS.md)) |
| `Theme` WCAG 2.1 contrast (6 profiles × dark/light) | **PASS** | `>= 4.5:1` text, `>= 3.0:1` boundaries, `highContrast` `>= 7.0:1` primary text |
| Screenshot visual inspection | **PASS** | All **16 gallery pages** (21 shots) inspected; fixed `NavigationHost` mount opacity, `PanelHeader` narrow stacking & action-row wrapping, `ControlsPage` `+` icon glyph, `StudioWorkspacePage` narrow `SearchField`, and auto-collapsing narrow rail |
| Branch divergence audit (`origin/main` vs HEAD) | **PASS** | `merge-base` = `672f65e`; `git diff --stat 672f65e origin/main` is empty (only PR merge commits on `origin/main`). All hardware fixes preserved. |
| `git diff --check` | **PASS** | Zero whitespace defects |

## Not Yet Verified (Honest Status)
- **OpenGL RHI on physical AMD Radeon Renoir / Wayland / Hyprland**: GPU shader path was confirmed on `672f65e`; full visual re-check of `feature/next-gen-motion` via [HARDWARE_TESTING.md](HARDWARE_TESTING.md) is pending.
- **Vulkan / Metal / Direct3D 11 RHI**: Offline `.qsb` shader compilation verified only; runtime hardware testing unverified.
- **Native assistive technologies (Orca / VoiceOver / Narrator)**: Qt `Accessible` roles, names, states, and keyboard traversal are verified; live screen-reader testing has not been performed.
- **High-refresh physical frame pacing (`QSG_RENDER_TIMING=1`) & touch/trackpad flick feel**: Requires physical display/input hardware.
