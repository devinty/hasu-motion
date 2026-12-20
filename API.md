# Motion public contract

Module `Hasu.Motion 1.0`, release `0.2.0-alpha.1` (stabilization candidate; proposed next tag `0.2.0-rc.1`). Link `Hasu::Motion` and use `Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)` with Qt 6.8.2 (`Quick`, `QuickControls2`, `ShaderTools`) and the static Motion plugin.

All `0.1.0-alpha.1` and `0.2.0-alpha.1` APIs, property names, defaults, and theme color values remain 100% backward compatible. Phase 1 ("Radical Expressive") adds physics dynamics, interruptible transitions, shared-element transitions, fluid container transforms, expressive feedback controls, kinetic typography, reusable GLSL shaders with software fallbacks, and gesture-driven components.

## Core Tokens & Primitives

| Type | Contract & Usage |
| --- | --- |
| `Theme` | Singleton per QML engine (isolated across concurrent engines). Writable `dark` (`true`), `reducedMotion` (`false`), and `motionIntensity` (`1.0`, clamped `0.0..1.5`, non-finite defaults to `1.0`). Readonly colors: `canvas`, `surface`, `ink`, `accent`, `onAccent` (unchanged), plus `surfaceSubtle`, `surfaceElevated`, `surfaceHigh`, `inkMuted`, `accentSoft`, `accentSecondary`, `onAccentSecondary`, `outline`, `outlineStrong`, `scrim`, `success`, `warning`, `danger`. Layout `unit` (`8`), `corner` (`32`), spacing tokens (`spaceXs`..`spaceXl`), corner tokens (`cornerSmall`, `cornerMedium`, `cornerLarge`, `cornerPill`), typography sizes (`displaySize`..`captionSize`), `effectiveIntensity`, `motionEnabled`, and finite-guarded helpers `scaledSpring()`, `scaledDuration()`, `staggerDelay()`. |
| `Spring` | `SpringAnimation` with default `preset: "expressive"` (`spring: 4.2`, `damping: 0.34`, `epsilon: 0.01`). Presets: `"expressive"`, `"snappy"`, `"bouncy"`, `"gentle"`, `"crisp"`. Adapts to `Theme.motionIntensity` (guards non-finite `intensityScale`) and resolves immediately (`spring: 0`, `damping: 1`) when `!Theme.motionEnabled`. Use within a `Behavior` disabled when `!Theme.motionEnabled`. |
| `SpringDynamics` | Velocity-aware exact analytical damped harmonic oscillator driven by `FrameAnimation` (underdamped, critically damped, and overdamped closed-form solutions; frame-rate independent and unconditionally stable). Properties: `target`, `value`, `velocity`, `preset`, `stiffness`, `dampingRatio`, `mass`, `epsilon`, `enabled`, `running`. Methods: `impulse(deltaVelocity)`, `snap(newValue)`, `retarget(newTarget, newVelocity)` (all ignore non-finite inputs). Signal: `settled()` (emitted only when settling from active motion or value change). Snaps immediately under `!enabled`. |

## Surfaces, Feedback & Controls

| Type | Contract & Usage |
| --- | --- |
| `Surface` | Qt Quick Controls `Pane` with `padding: Theme.unit * 3`, `cornerRadius: Theme.corner`, `tone` (`"default"`, `"subtle"`, `"elevated"`, `"high"`, `"accent"`), `elevation` (`0..3`), `outlined` (`false`). Color updates synchronously on `Theme.dark` changes. |
| `Action` | Qt Quick Controls `Button` with `emphasized: true`, `outlined: false`, `glow: false`, `magnetic: false`, `springPreset: "expressive"`. Preserves `implicitHeight: 48`, `radius` (`down ? 16 : 24`), `scale` (`0.96` pressed, `1.02` hovered when enabled, `1` resting/disabled), `visualFocus` border (`3`), accessibility, and immediate resolution of all running animations under `Theme.reducedMotion`. Resets magnetic offset when disabled or unhovered. |
| `FocusRing` | Expressive dual-halo focus indicator for `target` (defaults to `parent`), driven by `active` (defaults to `visualFocus` when present, otherwise `activeFocus`), `radius`, `color`, `haloColor`, `strokeWidth`, `outset`. Preserves declarative bindings across `reducedMotion` toggles. |
| `InkHalo` | Clipped radial pointer-origin ripple overlay (`color`, `maxOpacity`, `cornerRadius`). Call `burst(x, y)` on press (guards non-finite coordinates) and `release()` on release. Cancels running animations when hidden or `!Theme.motionEnabled`. Pure QML (works identically on hardware and software backends). |
| `TogglePill` | Qt Quick Controls `Switch` with squash-and-stretch spring thumb, `FocusRing`, and `Accessible.CheckBox` semantics. Completes running thumb/track animations immediately under `Theme.reducedMotion`. |
| `MagneticArea` | Hover/pointer-tracking wrapper (`maxOffset`, `hoverScale`, `pressScale`, `pressable`, `springPreset`) that subtly pulls content toward the cursor and springs back on exit. Resets hover/press state cleanly when disabled or `!Theme.motionEnabled`. |
| `BrandMark` | Encapsulates the private `mark.svg` resource with `size` and optional `breathing` motion (wrapped phase modulo `4π`, paused when hidden or zero-opacity). |

## Transitions, Choreography & Typography

| Type | Contract & Usage |
| --- | --- |
| `Reveal` | Interruptible, reversible entrance/exit container (`shown`, `mode`: `"pop"`, `"fade"`, `"slideUp"`, `"slideDown"`, `"slideLeft"`, `"slideRight"`, `"expand"`, `distance`, `springPreset`, `progress`, `settled`). Preserves declarative bindings across repeated `Theme.reducedMotion` toggles. |
| `StaggerGroup` | Coordinator (`shown`, `stepDelay`, `reverseOnExit`, `mode`, `distance`, `springPreset`) and `restart()` method for `StaggerItem` delegates. Explicit changes to `shown` cancel pending `restart()` timers; `restart()` resolves immediately under `!Theme.motionEnabled`. |
| `StaggerItem` | `Reveal` wrapper that coordinates with `group` and `index` (`count`, `stepDelay`, `targetShown`, `animateOnMount`). `animateOnMount: false` snaps immediately without animating from `0`. Uses `count - 1` when `count > 0` for reverse exit ordering. Cancels pending timers immediately on interruption, destruction, or `reducedMotion`. |
| `ContainerTransform` | Fluid morphing container (`expanded`, `compactWidth`/`Height`/`Radius`/`Color`, `expandedWidth`/`Height`/`Radius`/`Color`, `expandAnchor`, `flowLayout`, `closeOnEscape`, `tapCompactToExpand`, `compactContent`, `expandedContent`, `open()`, `close()`, `toggle()`). Preserves declarative bindings across `reducedMotion` toggles. |
| `SharedElementScope` | Coordinate container managing flying hero proxies for matching `SharedElement` endpoints (`springPreset`, `finishAllFlights()`, and additive `clearSnapshots()`). Caps retained geometry snapshots via a 64-entry LRU, drops `contentDelegate` references on source destruction, cleans up immediately if a target element is destroyed mid-flight or the scope is hidden/destroyed, tracks live target geometry via `FrameAnimation`, and keeps proxy `Loader`s input-disabled. |
| `SharedElement` | Hero endpoint (`scope`, `heroId`, `active`, `radius`, `color`, `borderColor`, `borderWidth`, `label`, `labelColor`, `contentDelegate`). Interrupts and retargets mid-flight when `active` flips back before settle without corrupting snapshots on rapid same-turn flips. |
| `ExpressiveText` | Animated typography (`text`, `role`: `"display"`, `"headline"`, `"title"`, `"body"`, `"label"`, `"caption"`, `mode`: `"words"`, `"chars"`, `"morph"`, `"simple"`, `revealed`, `emphasized`, `numeric`, `value`, `decimals`, `prefix`, `suffix`). Uses a single frame-synchronized wave driver (zero per-token `Timer`/`Connections`) for `"words"`/`"chars"`, an interruptible `SpringDynamics` driver for `"morph"`, and clamps `decimals` (`0..20`) and non-finite `value`. Collapses to single `Text` under `!Theme.motionEnabled`; preserves `Accessible.StaticText`. |

## Shaders (with Software Fallbacks) & Gestures

| Type | Contract & Usage |
| --- | --- |
| `AuroraGlow` | Radial glow effect (`color`, `intensity` clamped `0..1`, `pulse`). Uses compiled `glow.frag.qsb` on RHI GPU backends (`shaderActive === true`) and falls back to concentric QML rings on `GraphicsInfo.Software` (`shaderActive === false`). Stops animating when hidden, zero-opacity, or zero-intensity; wraps phase modulo `2π`. |
| `LiquidBackdrop` | Pointer-reactive multi-lobe organic backdrop (`baseColor`, `primaryColor`, `secondaryColor`, `intensity` clamped `0..1`, `speed`, `interactive`, `cornerRadius`). Uses `aurora.frag.qsb` on GPU RHI and layered QML lobes on software fallback. Stops animating when hidden/zero-opacity/zero-intensity/zero-speed; resets pointer when disabled; wraps `_time` modulo `200π` (exact common period of shader frequencies). |
| `ShimmerEffect` | Diagonal highlight sweep (`running`, `color`, `intensity` clamped `0..1`, `bandWidth`, `cornerRadius`, `cycleDuration`). Uses `sheen.frag.qsb` on GPU RHI and gradient sweep fallback on software renderer; paused when hidden/zero-opacity/zero-intensity and static under `reducedMotion`. |
| `GestureCard` | Interactive draggable `Surface` (`allowHorizontal`, `allowVertical`, `dismissible`, `dismissThreshold`, `dismissDistance`, `maxElasticOffset`). Hands finite-clamped pointer velocity (`±4000 px/s`) to `SpringDynamics` on release; interruptible mid-flight; fades smoothly back in on `reset()`; uses `activeFocusOnTab: true` (does not force `focus: true`); supports Left/Right/Escape keys. Signals: `dismissed(direction)`, `snappedBack()`. |
| `ElasticSheet` | Three-detent draggable sheet (`detent`: `"collapsed"`, `"half"`, `"expanded"`, `collapsedHeight`, `halfRatio`, `expandedRatio`, `scrimEnabled`). Snaps to finite-clamped velocity-projected detent via `SpringDynamics` without breaking bindings or losing flick velocity; disables/hides body content when collapsed; uses `activeFocusOnTab: true` with `Accessible.Pane`/`Accessible.Button` metadata; supports `openHalf()`, `expand()`, `collapse()`, `cycleDetent()`, and Escape/Up/Down keys. |

## Usage & Recommended Motion Patterns

### Basic Expressive Surface

```qml
import QtQuick
import Hasu.Motion 1.0

Surface {
    tone: "elevated"
    outlined: true

    ExpressiveText {
        text: "Connected Motion"
        role: "headline"
        mode: "words"
    }

    Action {
        text: "Launch"
        glow: true
        magnetic: true
        onClicked: reveal.shown = !reveal.shown
    }

    Reveal {
        id: reveal
        shown: false
        mode: "pop"
        Surface { tone: "accent" }
    }
}
```

### Velocity-Aware Spring Handoff

Use `SpringDynamics` when handing off pointer velocity or interrupting trajectories rapidly:

```qml
import QtQuick
import Hasu.Motion 1.0

Item {
    SpringDynamics {
        id: cardX
        preset: "expressive" // "snappy" | "bouncy" | "gentle" | "crisp" | "custom"
        target: 0
    }
    // On drag release:
    // cardX.retarget(nextAnchor, releaseVelocityPxPerSec)
}
```

### Coordinated Staggered List

Pass `count` explicitly on `StaggerItem` so shrinking dynamic lists preserve tight reverse-exit timing:

```qml
StaggerGroup { id: listGroup; shown: true; stepDelay: 40; reverseOnExit: true }
Repeater {
    model: itemsModel.length
    delegate: StaggerItem {
        required property int index
        group: listGroup
        index: index
        count: itemsModel.length
        animateOnMount: true
        // ...
    }
}
```

### Shared-Element Navigation

Call `scope.clearSnapshots()` if you tear down a large scrollable list with many transient hero IDs (the scope also enforces a 64-entry LRU automatically).

### Binding Safety for Custom Consumers

When toggling `Theme.reducedMotion` dynamically, never overwrite a `Behavior`-driven property with a bare literal (`prop = target`) unless you reassign a `Qt.binding(...)` or stop the animation inside a disabled `Behavior`.

## Compatibility & Integration Notes

- **CMake**: Consume via `add_subdirectory(...)` and `target_link_libraries(<app> PRIVATE Hasu::Motion Qt6::Quick Qt6::QuickControls2)`. Register statically with `Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)`.
- **Qt version**: Pinned to `Qt6 6.8.2 EXACT` with `Quick`, `QuickControls2`, and `ShaderTools` (matching CI and Desktop).
- **Theme ownership**: Tokens update reactively (`Theme.dark` color updates are synchronous). Consumers own persistent user preferences and OS reduced-motion mapping.
- **Private resources**: Resource URLs for shaders (`/hasu/motion/*.qsb`) and SVG (`/hasu/motion/mark.svg`) are private.
- **Software-rendering caveat**: On `QT_QUICK_BACKEND=software`, `Rectangle { clip: true }` clips to an axis-aligned bounding box rather than rounded corners; software fallbacks for `LiquidBackdrop`, `ShimmerEffect`, and `InkHalo` inherit this Qt Quick behavior. GPU RHI shaders render smoothly inside clipped rects on hardware backends and should be visually checked on physical GPU hardware before final stable release.
- **No breaking changes required for Desktop**: Existing `Hasu.Motion 1.0` integrations continue to build and run unchanged. Note that `GestureCard` and `ElasticSheet` no longer force `focus: true` on mount; they remain reachable via Tab (`activeFocusOnTab: true`) and programmatic `forceActiveFocus()`.
