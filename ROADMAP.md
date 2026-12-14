# Motion roadmap

## Phase 1: Radical Expressive (Implemented on `feat/phase1-radical-expressive`)
- Physics springs (`Spring`, `SpringDynamics`) with presets, velocity handoff, and adaptive `Theme.motionIntensity` / `Theme.reducedMotion`.
- Interruptible and reversible transitions (`Reveal`, `ContainerTransform`, `SharedElementScope` / `SharedElement`).
- Staggered choreography (`StaggerGroup`, `StaggerItem`) and animated typography (`ExpressiveText`).
- Expressive hover, press, and focus feedback (`Action`, `Surface`, `FocusRing`, `InkHalo`, `TogglePill`, `MagneticArea`).
- Reusable GLSL shaders (`AuroraGlow`, `LiquidBackdrop`, `ShimmerEffect`) with software-rendering fallbacks.
- Gesture-driven interactions (`GestureCard`, `ElasticSheet`).
- Interactive 8-page showcase gallery and automated offscreen/software interaction tests.

## Next
- Validate `.qsb` shader components visually on hardware GPU backends (OpenGL / Vulkan / Metal / D3D11 RHI) in addition to offline `qsb` compilation and software fallback tests.
- Coordinate Desktop integration review of new additive tokens and components before merging.
- Add native C++ scene-graph renderers only if a future component exceeds QML/shader performance budgets.
