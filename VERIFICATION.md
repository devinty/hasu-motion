# Verification Ledger

Exact candidate branch: `feature/next-gen-motion` (58 public QML components, 16 gallery pages, 3 GLSL shaders compiled to 6 QSB targets each).

## Automated Headless Verification (Debian 13, Qt 6.8.2, GCC 14.2.0, `offscreen` + `software`)

| Check | Result | Details |
| --- | --- | --- |
| Clean Debug build + CTest | **PASS** | `motion_interaction` **54/54**, `motion_gallery` (16 pages) PASS |
| Clean Release build + CTest | **PASS** | `motion_interaction` **54/54** (9.07 s), `motion_gallery` (16 pages) PASS (0.45 s) |
| `hasu_motion_qmllint` | **PASS** | **0 warnings, 0 errors** across all 58 components |
| ASan + UBSan (`detect_leaks=0`) | **PASS** | **54/54** (10.71 s), zero findings |
| Targeted LeakSanitizer (`detect_leaks=1`) | **PASS** | **7/7** (1.51 s) on destruction, resize, 10k-row list, 100x dialog/chip/popover tests, zero leaks |
| Gallery layout recursion check | **PASS** | **0** `Detected recursive rearrange` messages across `--capture-dir` |
| Gallery CLI flags (`--page`, `--theme`, `--profile`, `--density`, `--reduced-motion`, `--width`, `--height`, `--smoke`) | **PASS** | Exit 0 |
| External `add_subdirectory` consumer | **PASS** | Links `Hasu::Motion`, `Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)`, exit 0 |
| Standalone installed consumer (`HASU_MOTION_INSTALL=ON`, `find_package(HasuMotion REQUIRED)`) | **PASS** | Zero reference to source checkout, exit 0 |
| QSB shader compilation & reflection | **PASS** | `aurora.frag`, `glow.frag`, `sheen.frag` × 6 targets (SPIR-V 100, GLSL 100 es / 120 / 150, HLSL 50, MSL 12) |
| Independent C++ analytical spring reference | **PASS** | Exact match (`< 1e-4` pos, `< 1e-3` vel) across 24/30/60/90/120/144/165/240 Hz + irregular jittered `dt` |
| Responsive matrix (`320x568` → `2560x1440`, 9 sizes) | **PASS** | Finite, non-negative bounds across `PanelHeader`, `AdaptiveToolbar`, `AdaptiveSplit`, `AdaptiveGrid`, `ChoiceCard` |
| Font scale matrix (`1.0`, `1.1`, `1.25`, `1.5`, `2.0`) | **PASS** | Finite positive growth, zero clipping |
| `Theme` WCAG 2.1 contrast (6 profiles × dark/light) | **PASS** | `>= 4.5:1` text, `>= 3.0:1` boundaries, `highContrast` `>= 7.0:1` primary text |
| Screenshot visual inspection | **PASS** | Inspected `foundations` (aurora dark, studio light, highContrast dark), `controls`, `studio`, `insights`, `workflow`, `choreography`, `shaders` |
| `git diff --check` | **PASS** | Zero whitespace defects |

## Not Yet Verified (Honest Status)
- **OpenGL RHI on physical AMD Radeon Renoir / Wayland / Hyprland**: GPU shader path was confirmed on `672f65e`; full visual re-check of `feature/next-gen-motion` via [HARDWARE_TESTING.md](HARDWARE_TESTING.md) is pending.
- **Vulkan / Metal / Direct3D 11 RHI**: Offline `.qsb` shader compilation verified only; runtime hardware testing unverified.
- **Native assistive technologies (Orca / VoiceOver / Narrator)**: Qt `Accessible` roles, names, states, and keyboard traversal are verified; live screen-reader testing has not been performed.
- **High-refresh physical frame pacing (`QSG_RENDER_TIMING=1`) & touch/trackpad flick feel**: Requires physical display/input hardware.
