# Hasu Motion

A reusable, domain-agnostic Qt Quick design system and motion library (**`Hasu.Motion 1.0`**, **67 public QML components**, **17 interactive gallery pages**, **3 GLSL shaders**) requiring **Qt 6.8.2+** (verified on **Qt 6.8.2**).

Hasu Motion pairs **Aurora**, **Studio**, and **Radical Expressive** visual language with frame-rate-independent analytical physics springs, adaptive layouts, accessible non-color-only status primitives, virtualized-list performance, and automatic software-rendering fallbacks.

- **Module URI:** `Hasu.Motion 1.0`
- **CMake Target:** `Hasu::Motion` (static plugin `Hasu_MotionPlugin`)
- **Release:** `0.2.0-alpha.1` (project version `0.2.0`)
- **Qt Requirement:** `Qt6 >= 6.8.2` (`Quick`, `QuickControls2`, `ShaderTools` to build; `Quick`, `QuickControls2` for installed-package consumers) — verified on **Qt 6.8.2** only
- **License:** [MIT](LICENSE)

---

## Scope & Boundaries

Hasu Motion strictly owns generic UI controls, theme tokens, spring motion, rendering resources, and the standalone gallery.

It has **zero dependencies** on Hasu Desktop, Hasu Kernel, GitHub APIs, networking, filesystems, databases, package managers, or application-specific business logic.

---

## Highlights

- **Theme 2.0:** 6 appearance profiles (`aurora`, `studio`, `expressive`, `calm`, `highContrast`, `legacy`), independent dark/light modes, 3 densities (`compact`, `comfortable`, `spacious`), and reactive `fontScale` (`0.8`–`2.0`). All palettes are verified against WCAG 2.1 contrast thresholds in CTest.
- **Analytical Physics Springs:** `SpringDynamics` solves damped harmonic motion in closed form (underdamped, critically damped, overdamped) for frame-rate independence, smooth mid-flight retargeting, impulse injection, and instant reduced-motion settling.
- **Operation & Release Primitives:** Domain-agnostic building blocks for multi-stage workflows, truthful determinate/indeterminate progress, non-color status communication, release notes, history rows, persistent banners, and confirmation/recovery dialogs.
- **Adaptive Layouts & i18n:** Responsive geometry tested from `320×568` to `2560×1440` with long identifiers, full commit SHAs, unbroken strings, multiline text, Arabic/RTL, CJK, and emoji.
- **Accessibility:** Semantic `Accessible` roles, names, and descriptions, keyboard navigation, Enter/Space activation, Escape cancellation, dialog focus restoration, high-contrast outlines, and status glyphs/vector icons beyond color alone.
- **Software-Safe Rendering:** `aurora.frag`, `glow.frag`, and `sheen.frag` compile via `ShaderTools` to SPIR-V, GLSL (`100 es`, `120`, `150`), HLSL 50, and MSL 12, with automatic `GraphicsInfo.Software` fallbacks. Hidden, inactive, and reduced-motion animations stop immediately.

---

## Component Overview (67 Public QML Types)

| Category | Components |
| --- | --- |
| **Theme & Physics** | `Theme` (singleton), `Spring`, `SpringDynamics` |
| **Surfaces & Adaptive Layouts** | `Surface`, `PanelHeader`, `SectionHeader`, `AdaptiveSplit`, `AdaptiveGrid`, `AdaptiveToolbar` |
| **Controls & Forms** | `Action`, `TogglePill`, `CheckControl`, `RadioControl`, `ValueSlider`, `ExpressiveField`, `SearchField`, `ExpressiveTextArea`, `FilterChip`, `ChoiceCard`, `SelectableRow`, `InteractiveCard`, `StateView` |
| **Navigation & Overlays** | `NavigationRail`, `NavigationHost`, `TabStrip`, `BreadcrumbBar`, `SegmentedControl`, `MotionDialog`, `MotionPopover`, `ElasticSheet`, `InlineMessage`, `NotificationStack` |
| **Operations & Releases** | `OperationPanel`, `OperationStepper`, `StatusIndicator`, `VersionBadge`, `ExpandableSection`, `AnnouncementBanner`, `ActivityIndicator`, `OperationHistoryRow`, `ConfirmationSheet` |
| **Data Visualization** | `MetricDisplay`, `ProgressTrack`, `ProgressRing`, `SegmentedRing`, `DistributionBar`, `BarSeries`, `Sparkline` |
| **Choreography & Interaction** | `Reveal`, `StaggerGroup`, `StaggerItem`, `ContainerTransform`, `SharedElementScope`, `SharedElement`, `FocusRing`, `InkHalo`, `MagneticArea`, `GestureCard`, `DragHandle`, `DropIndicator` |
| **Typography, Branding & Shaders** | `ExpressiveText`, `BrandMark`, `StateBadge`, `SkeletonPlaceholder`, `AuroraGlow`, `LiquidBackdrop`, `ShimmerEffect` |

For exact properties, signals, defaults, and layout sizing rules, see [API.md](API.md).

---

## Quick Start

### Prerequisites

- CMake `>= 3.24`
- Ninja (recommended) or another CMake generator
- C++17+ compiler (tested with GCC 14.2.0)
- **Qt >= 6.8.2** with `Quick`, `QuickControls2`, `ShaderTools`, and `Test` (for running CTest). Verified on **Qt 6.8.2**; newer Qt 6 releases (including Qt 6.12.1) are unverified.

### Build & Test

```bash
# Debug build + CTest (motion_interaction + motion_gallery)
cmake -S . -B build-debug -G Ninja -DCMAKE_BUILD_TYPE=Debug
cmake --build build-debug
ctest --test-dir build-debug --output-on-failure

# Release build + CTest
cmake -S . -B build-release -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build-release
ctest --test-dir build-release --output-on-failure

# QML static check (0 warnings / 0 errors across all 67 components)
cmake --build build-debug --target hasu_motion_qmllint
```

### Run the Interactive Gallery

```bash
./build-release/hasu-gallery
```

Useful CLI flags:

```bash
./build-release/hasu-gallery \
  --page operations \
  --theme light \
  --profile studio \
  --density compact \
  --width 1280 --height 720 \
  --reduced-motion
```

| Flag | Description |
| --- | --- |
| `--page <id\|title\|index>` | Open a specific gallery page (e.g. `overview`, `foundations`, `controls`, `operations`, `springs`, `shaders`) |
| `--theme dark\|light` | Override `Theme.dark` |
| `--profile <name>` | `aurora`, `studio`, `expressive`, `calm`, `highContrast`, or `legacy` |
| `--density <name>` | `compact`, `comfortable`, or `spacious` |
| `--reduced-motion` | Enable `Theme.reducedMotion` immediately |
| `--width <px> --height <px>` | Set initial window dimensions (minimum `320×240`) |
| `--smoke` | Cycle all 17 gallery pages and exit `0` |
| `--stress` | Rapidly cycle pages for interactive soak testing |
| `--capture-dir <path>` | Render and save reference PNG screenshots (24 shots) |

---

## Consumer Integration

### Option A: `add_subdirectory`

```cmake
find_package(Qt6 6.8.2 REQUIRED COMPONENTS Quick QuickControls2 ShaderTools)
qt_standard_project_setup(REQUIRES 6.8)

add_subdirectory(external/hasu-motion hasu-motion)
target_link_libraries(my_app PRIVATE Hasu::Motion Qt6::Quick Qt6::QuickControls2)
```

### Option B: Installed CMake Package

```bash
cmake -S . -B build-install -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DHASU_MOTION_INSTALL=ON -DCMAKE_INSTALL_PREFIX=/path/to/prefix -DBUILD_TESTING=OFF
cmake --build build-install
cmake --install build-install
```

```cmake
find_package(Qt6 6.8.2 REQUIRED COMPONENTS Quick QuickControls2)
find_package(HasuMotion REQUIRED)
target_link_libraries(my_app PRIVATE Hasu::Motion Qt6::Quick Qt6::QuickControls2)
```

### C++ & QML Setup

```cpp
// main.cpp
#include <QtQml/qqmlextensionplugin.h>
Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)
```

```qml
import QtQuick
import Hasu.Motion 1.0
```

See [CONSUMER_GUIDE.md](CONSUMER_GUIDE.md) for the Desktop adoption map, a full `OperationPanel` integration example, and layout contracts.

---

## Verification & Testing Status

Automated tests run headless under `QT_QPA_PLATFORM=offscreen` and `QT_QUICK_BACKEND=software`:

- **Debug & Release CTest:** `motion_interaction` **60/60**, `motion_gallery` (17 pages)
- **QML lint:** `hasu_motion_qmllint` **0 warnings, 0 errors, 0 info**
- **Sanitizers:** ASan + UBSan (**60/60**), targeted LeakSanitizer (**11/11**, zero leaks)
- **Consumers:** Both external `add_subdirectory` and standalone installed-package builds verified
- **Visual & geometry audit:** 24 gallery screenshots with zero QML/layout-recursion warnings

### Qt Version Status

| Status | Versions | Notes |
| --- | --- | --- |
| **Minimum Configured** | `Qt >= 6.8.2` | `find_package(Qt6 6.8.2 REQUIRED ...)` with `qt_standard_project_setup(REQUIRES 6.8)` (policies `QTP0001`/`QTP0003`/`QTP0004`/`QTP0005`). |
| **Verified** | **Qt 6.8.2** | Debian 13 (Trixie), GCC 14.2.0, `QT_QPA_PLATFORM=offscreen`, `QT_QUICK_BACKEND=software`. |
| **Not Yet Verified** | Qt 6.9.x – 6.12.x (incl. 6.12.1) | Not installed in this environment. Must be built and tested before claiming compatibility (including `Qt6::QmlPrivate` package discovery in Qt 6.10+ for installed CMake exports). |

Offscreen software testing does **not** substitute for real GPU testing. Live `.qsb` shader visuals, VSync frame pacing (`QSG_RENDER_TIMING=1`), fractional high-DPI scaling, native screen readers (Orca / VoiceOver / Narrator), and touch/trackpad flick feel require physical hardware — see [HARDWARE_TESTING.md](HARDWARE_TESTING.md) and [VERIFICATION.md](VERIFICATION.md).

---

## Documentation

| Document | Contents |
| --- | --- |
| [API.md](API.md) | Complete public contract for all 67 components and layout sizing rules |
| [CONSUMER_GUIDE.md](CONSUMER_GUIDE.md) | CMake setup, Desktop adoption map, and `OperationPanel` integration example |
| [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) | Visual language, tokens, WCAG contrast rules, and motion timing ranges |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Module design, layering, and dependency boundaries |
| [BENCHMARKS.md](BENCHMARKS.md) | Microbenchmarks, runtime telemetry, and spring preset characteristics |
| [VERIFICATION.md](VERIFICATION.md) | Full automated verification ledger and honest unverified status |
| [HARDWARE_TESTING.md](HARDWARE_TESTING.md) | Physical GPU testing guide (NixOS / Fish / Hyprland / Wayland / Docker) |
| [ROADMAP.md](ROADMAP.md) | Planned milestones and future work |
| [CHANGELOG.md](CHANGELOG.md) | Release and branch change history |
| [AGENTS.md](AGENTS.md) | Repository ownership and contribution guardrails |

---

## License & Attribution

[MIT License](LICENSE). Material 3 Expressive, end-4 springs, and Flutter-style transformations inform the design direction. All source code and assets are original.
