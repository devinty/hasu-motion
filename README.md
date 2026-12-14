# Hasu Motion

Hasu Motion is a reusable desktop QML motion toolkit (`Hasu.Motion 1.0`) with physics-based springs, interruptible transitions, shared-element and fluid container transformations, kinetic typography, gesture-driven interactions, GLSL shader effects with software-rendering fallbacks, and adaptive reduced-motion support. See [public component contract](API.md) and [architecture](ARCHITECTURE.md).

    cmake -S . -B build -G Ninja
    cmake --build build
    ctest --test-dir build --output-on-failure
    ./build/hasu-gallery

Requires Qt 6.8.2 with `Quick`, `QuickControls2`, `ShaderTools`, and matching QML runtime modules. Consumers link `Hasu::Motion`, statically register `Hasu_MotionPlugin`, and `import Hasu.Motion 1.0`.

MIT licensed. Material 3 Expressive, end-4 springs and Flutter-style transformations inform the design direction. Source and assets are original.
