# Hasu Motion

Hasu Motion is a reusable desktop QML expressive design system (`Hasu.Motion 1.0`, 67 public components) with Theme 2.0 profiles/density/font scaling, adaptive layouts, native-first controls/forms/chips/navigation/overlays, generic operation & release workflow primitives (`OperationPanel`, `OperationStepper`, `StatusIndicator`, `VersionBadge`, `ExpandableSection`, `AnnouncementBanner`, `ActivityIndicator`, `OperationHistoryRow`, `ConfirmationSheet`), generic data visualization, frame-rate-independent analytical physics springs, directional navigation choreography, shared-element and fluid container transformations, kinetic bidi-safe typography, gesture-driven interactions, SDF-masked GLSL shader effects with software-rendering fallbacks, and adaptive reduced-motion support. See [consumer guide](CONSUMER_GUIDE.md), [hardware testing (NixOS/Fish/Hyprland/Docker)](HARDWARE_TESTING.md), [benchmarks](BENCHMARKS.md), [design system & Desktop handoff](DESIGN_SYSTEM.md), [public component contract](API.md), [architecture](ARCHITECTURE.md), and [changelog](CHANGELOG.md).

## Build & Test

    # Debug build + regression tests + gallery smoke test
    cmake -S . -B build-debug -G Ninja -DCMAKE_BUILD_TYPE=Debug
    cmake --build build-debug
    ctest --test-dir build-debug --output-on-failure

    # Release build + tests
    cmake -S . -B build-release -G Ninja -DCMAKE_BUILD_TYPE=Release
    cmake --build build-release
    ctest --test-dir build-release --output-on-failure

    # Run the standalone interactive gallery
    ./build-release/hasu-gallery

    # QML static check
    cmake --build build-debug --target hasu_motion_qmllint

Requires Qt 6.8.2 with `Quick`, `QuickControls2`, `ShaderTools`, and matching QML runtime modules. Consumers integrate via `add_subdirectory(...)`, link `Hasu::Motion`, statically register `Hasu_MotionPlugin`, and `import Hasu.Motion 1.0`.

Automated tests run headless under `QT_QPA_PLATFORM=offscreen` and `QT_QUICK_BACKEND=software`. Visual validation of live `.qsb` GLSL shaders, VSync frame pacing, high-DPI scaling, and touch/trackpad flick feel requires a physical GPU and display backend (OpenGL / Vulkan / Metal / D3D11).

MIT licensed. Material 3 Expressive, end-4 springs and Flutter-style transformations inform the design direction. Source and assets are original.
