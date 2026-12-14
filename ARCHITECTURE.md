# Motion architecture

Theme tokens feed generic QML controls and animation primitives. Motion owns generic controls, tokens, spring primitives, offline-compiled rendering resources, and the standalone showcase gallery. Kernel owns assessment and learning. Desktop owns its screens and integration. Motion is independently buildable and carries zero Kernel or Desktop dependencies.

## Layers

1. **Tokens & Adaptive Policy (`Theme.qml`)**: Provides dark/light natural-contrast tonal palettes, spacing/corner scales, typography scale, `reducedMotion`, `motionIntensity`, and adaptive spring/duration/stagger helpers.
2. **Physics & Choreography (`Spring`, `SpringDynamics`, `Reveal`, `StaggerGroup`, `StaggerItem`, `ContainerTransform`, `SharedElementScope`, `SharedElement`)**: Combines Qt Quick `SpringAnimation` behaviors for declarative properties with a `FrameAnimation`-driven, sub-stepped `SpringDynamics` oscillator for velocity-injected gesture handoff and interruptible trajectories.
3. **Expressive Controls & Typography (`Surface`, `Action`, `FocusRing`, `InkHalo`, `TogglePill`, `MagneticArea`, `BrandMark`, `ExpressiveText`)**: Preserves Qt Quick Controls focus, keyboard navigation, and `Accessible` metadata while adding physically connected hover/press/focus feedback and kinetic typography.
4. **Shaders & Software Fallbacks (`AuroraGlow`, `LiquidBackdrop`, `ShimmerEffect`)**: GLSL `#version 440` fragment shaders (`assets/glow.frag`, `assets/aurora.frag`, `assets/sheen.frag`) are compiled offline to `.qsb` via Qt Shader Tools. Each effect inspects `GraphicsInfo.api` and `ShaderEffect.status` and activates a pure Qt Quick fallback layer when running on `GraphicsInfo.Software` or non-shader backends.
5. **Gestures (`GestureCard`, `ElasticSheet`)**: `DragHandler` captures pointer translation and `centroid.velocity` without binding fights, snapping `SpringDynamics` on grab (mid-flight catch) and retargeting with live velocity on release.
6. **Gallery (`gallery/`)**: Standalone showcase exercising every public type across 8 interactive pages with live theme, reduced-motion, intensity, and renderer diagnostics.
