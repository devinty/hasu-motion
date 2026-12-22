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

## Remaining Before Final Stable Release
- Validate `.qsb` shader rendering, VSync pacing, and touch/trackpad gestures visually on physical GPU hardware (OpenGL / Vulkan / Metal / D3D11 RHI).
- Complete cross-repository integration validation with `devinty/hasu` (Desktop) against the candidate commit SHA.
- Bump `VERSION.cmake` to `0.2.0-rc.1` (and then `0.2.0` / `1.0.0`) after cross-repo sign-off.
