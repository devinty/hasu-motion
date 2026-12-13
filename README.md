# Hasu Motion

Hasu Motion is a reusable desktop QML component module with responsive surfaces, spring behavior, light and dark tokens and a reduced-motion setting. See [public component contract](API.md).

    cmake -S . -B build -G Ninja
    cmake --build build
    ctest --test-dir build --output-on-failure
    ./build/hasu-gallery

Requires Qt 6.8.2 with Quick, Quick Controls, Shader Tools and matching QML runtime modules. Consumers link Hasu::Motion, statically register Hasu_MotionPlugin, and import Hasu.Motion 1.0.

MIT licensed. Material 3 Expressive, end-4 springs and Flutter-style transformations inform the design direction. Source and assets are original.
