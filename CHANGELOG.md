# Changelog

All notable changes to `hasu-motion` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and versioning follows [Semantic Versioning](https://semver.org/).

## Versioning Proposal

- **Current repository version**: `0.2.0-alpha.1` (CMake project `0.2.0`, QML module `Hasu.Motion 1.0`).
- **Proposed integration candidate**: `0.2.0-rc.1` once Desktop (`devinty/hasu`) validates the candidate commit SHA from `stabilize/release-readiness`.
- **Proposed first stable release**: `1.0.0` (or `0.2.0` if Hasu prefers keeping minor alignment with `hasu` and `hasu-kernel` during beta) after physical GPU/display visual verification and cross-repository sign-off.
- No final stable release tag is published until cross-repository integration validation is complete.

## [Unreleased] — Next-Gen Expressive Design System (`feature/next-gen-motion`)

### Added (23 new public components — 51 total, 100% backward compatible)

- **Theme 2.0 (`Theme.qml`)**: 6 appearance profiles (`legacy`, `aurora`, `studio`, `expressive`, `calm`, `highContrast`), 3 density modes (`compact`, `comfortable`, `spacious`), independent `fontScale` (`0.8..2.0`), semantic surface/foreground/interaction/accent/shape/spacing/typography role tokens, `ambientEffectsEnabled`, `profileMotionScale`, and `motionPolicyParams()`.
- **Upgraded existing components**: Extended `Surface.tone`, opt-in `Action.variant` (`primary`, `secondary`, `outlined`, `text`, `destructive`, `compact`, `icon`) + `loading` + `iconText` (keeping `contentItem: Label`), and `ExpressiveText` `maxAnimatedTokens` + `tabularNums` + `selectable` + extended typography roles.
- **Adaptive layouts (5)**: `PanelHeader`, `SectionHeader`, `AdaptiveSplit`, `AdaptiveGrid`, `AdaptiveToolbar`.
- **Controls, forms, chips (6)**: `ChoiceCard`, `SelectableRow`, `ExpressiveField`, `SearchField`, `ExpressiveTextArea`, `FilterChip`.
- **Navigation, overlays & feedback (6)**: `NavigationRail`, `TabStrip`, `BreadcrumbBar`, `MotionDialog`, `InlineMessage`, `NotificationStack`.
- **Generic data visualization (6, zero Qt Charts dependency)**: `MetricDisplay`, `ProgressRing`, `SegmentedRing`, `DistributionBar`, `BarSeries`, `Sparkline` (genuine missing-data gaps).
- **Gallery (16 pages)**: Upgraded shell to `NavigationRail` + diagnostics strip + CLI flags (`--page`, `--theme`, `--profile`, `--density`, `--reduced-motion`, `--width`, `--height`, `--stress`). Added `Foundations`, `Controls`, `Studio Workspace`, `Insights Overview`, and `Focused Workflow`.
- **Documentation**: Added `HARDWARE_TESTING.md` (Fish/NixOS/Hyprland/Docker restricted GPU script), `CONSUMER_GUIDE.md`, and `BENCHMARKS.md`.
- **Tests**: Expanded from 35 → **45 tests** covering all 6 profiles' WCAG contrast, density/fontScale, Action variants/loading, adaptive layouts, `ChoiceCard` 5k-char dynamic heights, `FilterChip` remove isolation, `TabStrip`/`MotionDialog`/`NotificationStack`, all 6 visualization primitives, 10k-row virtualized `ListView`, and 100x dialog/chip lifecycle stress.
- **Additional generic components (7 new — 58 total)**: `StateView` (`loading`/`empty`/`error`/`unavailable` with retry), `CheckControl`, `RadioControl`, `ValueSlider`, `MotionPopover`, `DragHandle`, `DropIndicator`.
- **Optional CMake package install (`HASU_MOTION_INSTALL=ON`)**: Added `cmake/HasuMotionConfig.cmake.in`, `GNUInstallDirs`, and `CMakePackageConfigHelpers` exporting `Hasu::Motion` + plugin/resource object targets; verified via standalone installed consumer build with zero source-checkout references.
- **Eliminated all `Qt Quick Layouts: Detected recursive rearrange` warnings**: Refactored `AdaptiveGrid` to wrap `GridLayout` inside an `Item` (computes `columns` strictly from parent-assigned width). Fixed `TabStrip` keyboard navigation skipping disabled tabs and `WorkflowPage` slicing `BreadcrumbBar` to the active step.
- **Expanded verification (45 → 54 tests)**: Added independent C++ reference analytical spring solver (24–240 Hz + irregular `dt` + empirical preset settle/overshoot/peak velocity), 1,000-item bounded stagger check, rapid `A→B→C→D→A` + 5x `reducedMotion` cycles, 9-resolution responsive matrix (`320x568` → `2560x1440`), 5-level font-scale matrix (`1.0` → `2.0`), idle animation gating audit, `QPointer` destruction checks, and tests for all 7 new components. Added [VERIFICATION.md](VERIFICATION.md) and documented all 58 components in [API.md](API.md).
- **Zero `qmllint` warnings** across all 58 components (resolved remaining warnings including `FocusRing.qml` and `DragHandle.qml`).
- **Final verification & visual-audit correction pass (54 → 57 tests)**:
  - Fixed `ExpressiveText._exceedsTokenLimit` to enforce exact grapheme/word token counts via cached `_candidateTokens` (preserving O(1) pre-check for huge strings) instead of a coarse length heuristic.
  - Fixed `NavigationHost` `transitionSpring` resting state (`target: 1.0; value: 1.0`) so `SpringDynamics.onCompleted` cannot clobber mounted views back to `opacity: 0.25` when `motionEnabled` is `true` (resolved dimmed initial panes on `StudioWorkspacePage` and `WorkflowPage`).
  - Fixed `PanelHeader` narrow-width `StateBadge` overlap (`Text.WrapAtWordBoundaryOrAnywhere` + stacked badge row) and action-row wrapping at `1024x768` (explicit unwrapped `_unwrappedWidth` allocation).
  - Replaced fullwidth `＋` glyph on `ControlsPage` with universal ASCII `+`, made `StudioWorkspacePage` `SearchField` responsive, auto-collapsed the gallery `NavigationRail` below `820 px`, added footer elision, and expanded `--capture-dir` to all **16 gallery pages** (21 screenshots, 0 warnings).
  - Strengthened `responsiveMatrixBreakpoints()` and `fontScaleMatrixZeroClipping()`, and added `themeProfileDensityModeFontMatrix()` (108 combos), `longMultilineBidiCjkEmojiStress()`, and `runtimeTelemetryAnd10kScroll()` (57/57 Debug, Release, ASan+UBSan; 9/9 targeted LSan).

## [Unreleased] — Stabilization (`stabilize/release-readiness`)

### Compatibility

- **Zero breaking changes** to `Hasu.Motion 1.0` public API, property names, defaults, theme color tokens, or CMake target (`Hasu::Motion`).
- `VERSION.cmake` remains `0.2.0-alpha.1` during concurrent Desktop development; bump to `0.2.0-rc.1` after integration alignment.

### Fixed

- **Hardware-validation correction pass (following physical NixOS Hyprland / AMD Radeon Renoir / Wayland / OpenGL RHI testing of `672f65e`)**:
  - **`ExpressiveText` unnecessary heading wrapping at `1920x1080`**: Replaced circular `implicitWidth: tokenFlow.implicitWidth` / `Flow.width: implicitWidth` (which collapsed headings to the widest single word when `width` started at `0`) with unwrapped width computed from `baseText.implicitWidth` and `tokenRepeater` delegates, plus `Layout.fillWidth: true` on gallery headings (`Overview`, `Springs`, `Feedback`, `Morph & Hero`, `Choreography`, `Shaders`).
  - **`ChoreographyPage` all 8 tiles displaying `Tile #1` / `delay 0 ms`**: In Qt 6 QML, declaring `required property int index` directly on a `StaggerItem` delegate (plus `index: index`) shadowed `StaggerItem`'s own `property int index`, leaving every tile at `index = 0` (`_highestIndex = 0`, zero stagger delay). Wrapped the delegate in `Item { id: tileSlot; required property int index; StaggerItem { index: tileSlot.index } }`, added `onGroupChanged` registration in `StaggerItem.qml`, and updated `API.md`'s example accordingly.
  - **`ExpressiveText` disconnected/reversed Arabic & complex Unicode shaping**: Added `_hasBidiOrRtl` and `_hasComplexShaping` guards so RTL/bidirectional text (Arabic, Hebrew, Syriac, etc., in both `"chars"` and `"words"` modes) and complex shaping scripts (Indic, Thai, Lao, Tibetan, Myanmar, Khmer, Mongolian in `"chars"` mode) automatically fall back to native whole-text HarfBuzz/FriBidi shaping. Upgraded `_splitCodePoints` to preserve full grapheme clusters including emoji ZWJ sequences (`\u200D`), skin-tone modifiers, regional indicator flag pairs, variation selectors, and keycaps.
  - **`MorphPage` `Open Composer` label alignment & card headers**: Wrapped `compactContent`'s `RowLayout` in an `Item` (since `ContainerTransform`'s `Loader` resizes its direct root item to fill `compactWidth x compactHeight`) so `"Open Composer"` centers cleanly. Added `Layout.fillWidth: true` on `MorphPage` and `SpringsPage` header `Label`s so trailing buttons align flush right.
  - **`ShadersPage` `LiquidBackdrop` text contrast**: Placed the title/subtitle caption in a `Qt.rgba(Theme.surface, 0.86)` pill over the vivid `intensity: 0.65` Aurora shader so foreground `ink` and `inkMuted` stay well above WCAG `4.5:1` across peak lobe overlaps in both dark and light themes without altering `Theme.qml` opaque surface defaults.
  - **Regression suite (30 → 35 tests)**: Added `expressiveTextSingleLineHeadingGeometry`, `staggerRepeaterUniqueIndicesAndDelays`, `expressiveTextBidiAndGraphemeShaping`, `containerTransformCompactCentering`, and `liquidBackdropReadabilityContrast`. Expanded `gallery/main.cpp` `--capture-dir` to capture live-motion (`reducedMotion: false`) screenshots across all core pages at `1920x1080`, `1024x768`, and `560x760`.

- **Product-quality refinement pass (`stabilize/release-readiness`)**:
  - **`TogglePill` double-counted `implicitWidth` & `leftPadding` (caught via screenshot inspection)**: Fixed `TogglePill.implicitWidth` double-counting `track.width + control.spacing` and fixed `contentItem.leftPadding` double-adding `control.leftPadding`, eliminating premature truncation (`"P..."`, `"Sw..."`, `"Wide trac..."`) on inline toggles in `ShadersPage` and `TypographyPage`. Also synchronized `Behavior.enabled` before `complete()` on `reducedMotion` toggles.
  - **`SpringDynamics` overdamped Vieta root formulation**: Replaced `zeta - sqrt(zeta^2 - 1)` with `r2 = -omega0 * (zeta + sqrt(zeta^2 - 1)); r1 = (omega0 * omega0) / r2` to avoid floating-point cancellation at very high damping ratios (e.g., `zeta = 1000`). Verified exact mid-flight analytical agreement across 30/60/90/120/144/240 Hz with nonzero initial velocity.
  - **`SharedElementScope` mid-flight target resize & hidden-scope guard**: Updated live `targetWidth`/`targetHeight` tracking inside the `FrameAnimation` loop so flights converge cleanly if a destination resizes mid-flight. Guarded queued `_startOrRetarget` against hidden scopes (`!scope.visible`) and added defensive `proxy` `Component.onDestruction` cleanup.
  - **`StateBadge` layout-loop hazard**: Changed `implicitWidth` to depend on `implicitHeight` instead of live `height`.
  - **`SegmentedControl` keyboard focus handoff & negative-width guard**: Left/Right arrow navigation now transfers focus to the newly selected segment so `FocusRing` follows the spring-sliding indicator pill; guarded `track.segWidth` and `cornerRadius`.
  - **`GestureCard` dismissed-card Tab hygiene**: Bound `activeFocusOnTab: !_isDismissed || activeFocus` so dismissed cards remain undoable via Escape while focused, never emit Qt's `Cannot set activeFocusOnTab to false` warning, and drop out of Tab traversal once focus leaves.
  - **`Reveal` exiting interaction guard**: Disabled `container` when `!root.shown` so exiting/hidden content cannot accept accidental clicks or keyboard focus.
  - **`ExpressiveText` combining marks & hidden wave stop**: Grouped trailing Unicode combining marks/variation selectors with their base code point in `_splitCodePoints` and stopped `_waveActive` when hidden.
  - **Shader edge fade, aspect compensation & uniform guards**: Changed `assets/glow.frag` radial falloff end from `0.72` to `0.5` so glow fades smoothly to `0.0` at quad edges (no square clip seam). Added gentle clamped `sqrt(aspect)` lobe compensation and `uPointer`/`uBase`/`uPrimary` clamping in `assets/aurora.frag`. Gated `ShimmerEffect` animation on `width > 0 && height > 0` and guarded `softwareFallback` `bandWidth`; gated `LiquidBackdrop` `HoverHandler` on `root.enabled`.
  - **Finite/non-negative property guards across all primitives**: Guarded `Surface`, `InteractiveCard`, `FocusRing`, `InkHalo`, `MagneticArea`, `BrandMark`, `ProgressTrack`, `SkeletonPlaceholder`, `Reveal`, `ContainerTransform`, `NavigationHost`, `LiquidBackdrop`, `ShimmerEffect`, `GestureCard`, and `ElasticSheet` against negative/NaN/Infinity dimensions, radii, opacity, and offsets.
  - **Gallery fixes**: Fixed `GesturesPage` `parent.parent` bug inside `GestureCard` (`Pane` reparents children into `contentItem`) by referencing `elasticCard` directly; removed forced `focus: true` on `FeedbackPage`'s `magneticSurface`; converted `ChoreographyPage` Reveal Mode row to `Flow`; added equal-share `Layout.preferredWidth: 0; Layout.minimumWidth: 0` and responsive swatch columns on `OverviewPage`.
  - **Regression suite expansion (23 → 30 tests)**: Added `invalidAndZeroSizeGuards`, `springDynamicsExtendedStability` (30/60/90/120/144/240 Hz + `zeta = 1000`), `dynamicLifecycleLoaderAndViews` (`Loader`, `ListView`, `Popup`, `Dialog`), `sharedElementTargetResizeAndHiddenScope`, `expressiveTextCombiningAndEdgeCases`, `gestureDismissedFocusAndTogglePadding`, and `benchmarkExtendedWorkloads`. Verified with Debug, Release, ASan+UBSan, targeted LeakSanitizer (`detect_leaks=1`), external `add_subdirectory` consumer build, and QSB compilation.

- **Critical — Qt 6.8 `Theme.onAccent` / `Theme.onAccentSecondary` evaluating to `#000000`**: Caught by our new `themeWcagContrastGuard` test! Declaring `readonly property color onAccent: ...` alongside `accent` collided with Qt 6.8's `on<Property>` signal-handler naming, rendering black text on dark purple `#713586` buttons (`2.56:1` contrast) in light mode. Fixed 100% backward-compatibly via internal backing properties (`_accentFg`, `_accentSecondaryFg`) and `readonly property alias onAccent` / `onAccentSecondary`, restoring exact `#30123d` / `#0f2925` (dark) and `#ffffff` / `#ffffff` (light).
- **Dark `outlineStrong` WCAG 1.4.11 contrast**: Raised dark `outlineStrong` from `#7662a4` (`2.93:1` on `surface`) to `#907bc2` (`4.19:1` on `surface`, `3.70:1` on `surfaceElevated`, `3.16:1` on `surfaceHigh`).
- **`ExpressiveText` surrogate-pair safety & numeric overshoot**: Replaced `text.split("")` with an explicit UTF-16 surrogate-pair-safe code-point splitter (`_splitCodePoints`) so emoji/supplementary Unicode characters stay intact in `mode: "chars"`. Replaced underdamped numeric spring with a critically damped `SpringDynamics` clamped to `[from, to]` so percentages/counters never overshoot (e.g., never flash `> 100%` or `< 0`).
- **Gallery layout & renderer diagnostic fixes (found via screenshot inspection)**: Replaced 10 invalid `parent.availableWidth` references inside `Surface` children with `parent.width`; moved `GraphicsInfo.api` probe from `ApplicationWindow` to a scene-graph `Item` so the sidebar badge accurately reports `Software Fallback` vs `GPU RHI Shaders`; made `LayoutsPage` header responsive below `520 px`; increased `TypographyPage` morph/numeric card height and added `elide` on `TypographyPage`/`ShadersPage` headers; gave KPI `Surface`s equal height (`Layout.fillHeight: true`).
- **`ProgressTrack` initial non-zero value**: Bound `valueSpring.target: root.clampedValue` so mounting `ProgressTrack { value: 0.78 }` preserves its initial fill instead of resetting to `0.0`.
- **Exact SDF rounded-corner masking in shaders**: Added branchless `sdRoundedBox` corner masking (`uSize`, `uRadius`) to `assets/aurora.frag` and `assets/sheen.frag` (with transparent backing `Rectangle` in `LiquidBackdrop` when shader is active) so rounded corners render anti-aliased on OpenGL 4.6, Vulkan, Metal, and D3D11 with zero extra render passes.
- **`TogglePill` font forwarding & elision**: Forwarded `font: control.font` (defaulting to `Theme.bodySize`) and added `elide: Text.ElideRight` to `TogglePill`'s label.
- **`Action` text elision, font forwarding, height floor, and disabled contrast**: Forwarded `font: control.font` to `Action`'s `contentItem: Label` (moving default `font.bold: true` to `Action` so consumer `font.pixelSize`/accessibility scaling works); added `elide: Text.ElideRight` so constrained buttons elide instead of overflowing their pill; changed `implicitHeight` to `Math.max(48, implicitContentHeight + topPadding + bottomPadding)` to avoid vertical clipping with large fonts or wrapped labels; dimmed disabled `contentItem` opacity (`0.55`) alongside `background` (`0.5`).
- **`ShimmerEffect` finite width guard**: Guarded `uWidth` passed to `sheen.frag.qsb` with `isFinite(root.bandWidth) ? Math.max(0.02, root.bandWidth) : 0.22` to avoid undefined GLSL `smoothstep` behavior.
- **Gallery equal-share layouts**: Added `Layout.preferredWidth: 0; Layout.minimumWidth: 0` on side-by-side `Surface` siblings across `FeedbackPage`, `TypographyPage`, `ShadersPage`, and `GesturesPage`.
- **Binding loss on `Theme.reducedMotion` toggle**: Fixed a critical defect in `Reveal`, `FocusRing`, `ContainerTransform`, and `ExpressiveText` where toggling `Theme.reducedMotion` from `false -> true -> false` permanently overwrote declarative QML bindings (`progress`, `_progress`, `_animatedValue`, `_simpleProgress`, `_tracking`). Now restores bindings cleanly via `Qt.binding(...)` while disabling the `Behavior` synchronously during snap.
- **`Action` reduced-motion ordering**: Synchronized `Behavior.enabled` updates across all animated properties (`scale`, `radius`, magnetic `offset`, glow `scale`, state-layer `opacity`, label `color`) before completing running animations so `scale` always resolves immediately to `1.0` under reduced motion.
- **`SpringDynamics` numerical stability & frame-rate independence**: Replaced the fixed-step semi-implicit Euler loop with an exact closed-form analytical damped harmonic oscillator covering underdamped, critically damped, and overdamped regimes. Guarantees identical trajectories across 30/60/120/240 Hz and irregular frame jitter, unconditional stability for extreme stiffness/mass, O(1) step cost, and finite-value guards on `impulse`, `retarget`, `snap`, and `target`.
- **`SpringDynamics` spurious `settled()` & double-triggering**: Prevented duplicate `onTargetChanged` activation inside `retarget()` and avoided emitting `settled()` when already at rest. Added `Component.onDestruction` cleanup.
- **`SharedElementScope` & `SharedElement` lifecycle and memory leaks**:
  - Added immediate flight cancellation when a `targetElement` is destroyed mid-flight (`elementDestroyed()`).
  - Cleaned up active flights, pending targets, and snapshots when `SharedElementScope` is destroyed or hidden.
  - Added an LRU cap (`64` entries) for `_snapshots` and cleared `contentDelegate` references on element destruction to prevent unbounded memory retention in long-lived lists.
  - Prevented rapid same-turn flips from overwriting valid snapshots with never-shown elements or active flying proxies.
  - Replaced `16 ms` polling `Timer` with a frame-aligned `FrameAnimation` that also tracks live target layout changes mid-flight.
  - Disabled pointer/keyboard input on flying proxy `Loader`s.
- **`StaggerGroup` & `StaggerItem` interruption & mount bugs**:
  - Fixed `StaggerItem` with `animateOnMount: false` animating from `0` to `1` on mount.
  - Stopped pending `restart()` timers on external `shown` changes, destruction, and reduced motion.
  - Used `count - 1` when `count > 0` so shrinking dynamic lists do not inherit stale high exit delays from `_highestIndex`.
- **`ExpressiveText` morph & scaling defects**:
  - Replaced broken synchronous `0.0 -> 1.0` `Behavior` reset in `mode: "morph"` with an interruptible `SpringDynamics` transition.
  - Replaced per-character/per-word `Timer` + dual `Connections` allocations with a single frame-synchronized wave driver on the root item (skipping springs for pure whitespace tokens).
  - Guarded `decimals` (`0..20`) and non-finite `value` to prevent `RangeError` / `NaN` display text.
- **`InkHalo` cancellation & guards**: Cancelled running `burstAnim`/`fadeAnim` when `!Theme.motionEnabled` or `!visible`, and guarded `burst(x, y)` against non-finite coordinates.
- **`GestureCard` & `ElasticSheet` interaction & binding fixes**:
  - Removed unconditional `focus: true` (kept `activeFocusOnTab: true`) to prevent stealing focus from sibling controls.
  - Clamped `centroid.velocity` to finite `±4000 px/s` to avoid runaway flick spikes.
  - Eliminated conflicting `target` binding + imperative `retarget()` on `ElasticSheet`'s `heightSpring`; fixed `onDetentChanged` reading stale `_targetHeight`.
  - Disabled/hidden `ElasticSheet` body container when collapsed to prevent hidden controls trapping Tab focus or clicks.
  - Added smooth opacity fade-in when resetting a dismissed `GestureCard`.
- **Shader & idle animation efficiency**:
  - Gated `AuroraGlow`, `LiquidBackdrop`, `ShimmerEffect`, and `BrandMark` animations on visibility, opacity, and non-zero intensity/speed.
  - Wrapped `AuroraGlow._phase` (`2π`), `BrandMark._phase` (`4π`), and `LiquidBackdrop._time` (`200π`, exact common period of all 6 shader frequencies) to eliminate float32 precision drift over long uptimes.
  - Clamped shader outputs and intensities in `aurora.frag`, `glow.frag`, and `sheen.frag` to `[0, 1]` for clean premultiplied-alpha blending.
  - Reset stale hover/pointer state when disabling `Action`, `MagneticArea`, or `LiquidBackdrop`.
- **`Theme` non-finite guards**: Guarded `effectiveIntensity`, `scaledSpring`, `scaledDuration`, and `staggerDelay` against `NaN`/`Infinity`/negative step inputs.
- **Gallery & build hygiene**:
  - Replaced heap-allocated `new int(0)` with `std::make_shared<int>(0)` in `gallery/main.cpp` `--smoke` mode and raised the smoke watchdog to `15 s`.
  - Tightened `tests/gallery.cmake` to reject binding loops and QML assignment/undefined errors.
  - Added `-Wall -Wextra -Wpedantic` (`/W4` on MSVC) to top-level `hasu-gallery` and `motion_interaction` targets.
  - Added `pragma ComponentBehavior: Bound` across nested-component QML files and removed all unqualified-access and missing-property `qmllint` warnings in shader components.

### Added

- **`ProgressTrack` & `SegmentedControl` primitives (additive)**: Reusable determinate/indeterminate progress bar (zero overshoot, `Theme.outline` track, idle-gated) and spring-sliding segmented tab/filter control (Left/Right keyboard wrapping, `Accessible.PageTabList`).
- **Design-system & handoff guide (`DESIGN_SYSTEM.md`)**: Practical visual hierarchy, WCAG contrast tables, component handoff matrix, layout anti-patterns, and manual physical GPU validation checklist.
- **Gallery `--capture-dir` screenshot mode** (`gallery/main.cpp`) and expanded `WorkspacePage` (KPI strip, search/filter bar, loading/error/empty states, focused `Dialog`), `NavigationDemoPage` (using `SegmentedControl`), and `TypographyPage` (Unicode/non-Latin showcase).
- **Regression tests**: Added `progressTrackAndSegmentedControl`, `expressiveTextUnicodeAndNoOvershoot`, and `themeWcagContrastGuard` (23 tests total in `tests/interaction.cpp`).
- **Design-system primitives (additive, zero breaking changes)**:
  - `InteractiveCard` — composable clickable/selectable card wrapping `Surface`, `InkHalo`, and `FocusRing` with keyboard Space/Enter support and zero idle animations.
  - `StateBadge` — semantic status pill (`neutral`, `accent`, `info`, `success`, `warning`, `danger`) with high-contrast dark/light soft tonal tokens (`successSoft`, `warningSoft`, `dangerSoft`, `info`, `infoSoft`).
  - `SkeletonPlaceholder` — loading-state primitive wrapping `ShimmerEffect` that crossfades into real content and halts GPU/CPU shimmer completely when loaded or under reduced motion.
  - `NavigationHost` — interruptible directional navigation choreography container driven by `SpringDynamics` with zero dual-Loader overhead.
- **Semantic theme & motion tokens**: Added `durationFast`, `durationMedium`, `durationSlow`, `themeTransitionMs`, `focusStrokeWidth`, `focusOutset`, and badge palette tokens to `Theme`, plus opt-in `Surface.animateTone` (default `false` preserves synchronous `Theme.dark` updates).
- **Complete-interface gallery demos**: Added `WorkspacePage.qml` and `NavigationDemoPage.qml` (11 total pages); wrapped gallery page switching in `NavigationHost` and stopped always-on sidebar pulse/breathing animations.
- **Design-system regression tests & benchmarks**: Added `designSystemPrimitives`, `surfaceAnimateToneAndTogglePillFont`, and `benchmarkDesignSystem` (20 tests total in `tests/interaction.cpp`).
- **`Layouts` gallery page (`gallery/pages/LayoutsPage.qml`)**: Adaptive Export/Import unequal-content `Surface` showcase with narrow-width column stacking, nested `Reveal` + `Surface`, disabled `Action`, and live width/click diagnostics.
- **Layout & sizing regression tests**: Added `adaptiveUnequalSurfacesLayout`, `actionElisionAndTallContent`, and `surfaceMatchesPaneSizingContract` (17 tests total in `tests/interaction.cpp`).
- `SharedElementScope.clearSnapshots()` helper (additive) for explicit cache clearing when leaving large views.
- Expanded automated regression suite in `tests/interaction.cpp` (14 test functions) covering frame-rate independence across 30/60/120/240 Hz, mid-flight destruction, binding preservation across reduced-motion toggles, rapid flips, LRU snapshot capping, non-finite input safety, idle-off animation gating, multi-engine singleton isolation, and micro-benchmarks.

## [0.2.0-alpha.1]

- Phase 1 ("Radical Expressive") toolkit: `SpringDynamics`, `Reveal`, `StaggerGroup`, `StaggerItem`, `ContainerTransform`, `SharedElementScope`, `SharedElement`, `FocusRing`, `InkHalo`, `TogglePill`, `MagneticArea`, `ExpressiveText`, `LiquidBackdrop`, `ShimmerEffect`, `GestureCard`, `ElasticSheet`, extended tonal tokens, and 8-page showcase gallery.

## [0.1.0-alpha.1]

- Initial standalone `Hasu.Motion 1.0` module with `Theme`, `Spring`, `Surface`, `Action`, `BrandMark`, `AuroraGlow`, and gallery.
