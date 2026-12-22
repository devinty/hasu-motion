# Motion roadmap

## Phase 1: Radical Expressive (Merged to `main`)
- Physics springs (`Spring`, `SpringDynamics`) with presets, velocity handoff, and adaptive `Theme.motionIntensity` / `Theme.reducedMotion`.
- Interruptible and reversible transitions (`Reveal`, `ContainerTransform`, `SharedElementScope` / `SharedElement`).
- Staggered choreography (`StaggerGroup`, `StaggerItem`) and animated typography (`ExpressiveText`).
- Expressive hover, press, and focus feedback (`Action`, `Surface`, `FocusRing`, `InkHalo`, `TogglePill`, `MagneticArea`).
- Reusable GLSL shaders (`AuroraGlow`, `LiquidBackdrop`, `ShimmerEffect`) with software-rendering fallbacks.
- Gesture-driven interactions (`GestureCard`, `ElasticSheet`).
- Interactive 8-page showcase gallery and automated offscreen/software interaction tests.

## Stabilization (`stabilize/release-readiness`)
- Exact analytical damped harmonic oscillator for frame-rate independence and unconditional stability.
- Binding preservation across `Theme.reducedMotion` toggles, NaN/Infinity input guards, and idle-off shader/animation gating.
- Lifecycle-safe `SharedElementScope` with immediate target-destruction cleanup, 64-entry LRU snapshot cap, and live target layout tracking.
- Single-wave `ExpressiveText` driver eliminating per-token `Timer`/`Connections` allocations; interruptible `morph` mode.
- Expanded regression test suite (30 tests), Debug/Release/ASan+UBSan/LSan verification, external `add_subdirectory` consumer build, and updated API/architecture/design-system/changelog docs.
- Product-quality refinement: `TogglePill` exact `implicitWidth`/`leftPadding` fix, `SpringDynamics` Vieta overdamped stability, `SharedElementScope` mid-flight resize convergence & hidden-scope guard, `glow.frag` edge fade fix, `aurora.frag` aspect compensation, `GestureCard` dismissed-card Tab hygiene, and finite/non-negative guards across primitives.

## Next-Gen Expressive Design System (`feature/next-gen-motion`)
- Theme 2.0: 6 appearance profiles (`legacy`, `aurora`, `studio`, `expressive`, `calm`, `highContrast`), 3 density modes, independent `fontScale` (`0.8..2.0`), full semantic token roles, and `motionPolicyParams()`.
- 58 public QML components: adaptive layouts (`PanelHeader`, `SectionHeader`, `AdaptiveSplit`, `AdaptiveGrid`, `AdaptiveToolbar`), native-first controls/forms/chips/navigation/overlays/feedback, `StateView`, `CheckControl`, `RadioControl`, `ValueSlider`, `MotionPopover`, `DragHandle`, `DropIndicator`, and 6 generic data visualization primitives (zero Qt Charts dependency).
- Optional `HASU_MOTION_INSTALL=ON` CMake package export verified with a standalone installed consumer.
- 16-page gallery with `NavigationRail`, diagnostics bar, CLI flags, and 3 generic application demos (`Studio App`, `Insights`, `Workflow`).
- 54/54 tests in Debug, Release, and ASan+UBSan, 7/7 LeakSanitizer, **0 `qmllint` warnings**, **0 layout recursion warnings**, independent C++ spring reference (`24–240 Hz`), and restricted Fish/NixOS/Hyprland Docker script (`HARDWARE_TESTING.md`).

## Remaining Before Final Stable Release
- Validate `.qsb` shader rendering, VSync pacing, and touch/trackpad gestures visually on physical GPU hardware (OpenGL / Vulkan / Metal / D3D11 RHI).
- Complete cross-repository integration validation with `devinty/hasu` (Desktop) against the candidate commit SHA.
- Bump `VERSION.cmake` to `0.2.0-rc.1` (and then `0.2.0` / `1.0.0`) after cross-repo sign-off.
