# Motion public contract

Module `Hasu.Motion 1.0`, release `0.2.0-alpha.1`. Link `Hasu::Motion` and use `Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)` with Qt 6.8.2 (`Quick`, `QuickControls2`, `ShaderTools`) and the static Motion plugin.

All `0.1.0-alpha.1` APIs, property names, defaults, and theme color values remain 100% backward compatible. Phase 1 ("Radical Expressive") adds physics dynamics, interruptible transitions, shared-element transitions, fluid container transforms, expressive feedback controls, kinetic typography, reusable GLSL shaders with software fallbacks, and gesture-driven components.

## Core Tokens & Primitives

| Type | Contract & Usage |
| --- | --- |
| `Theme` | Singleton per QML engine. Writable `dark` (`true`), `reducedMotion` (`false`), and `motionIntensity` (`1.0`, clamped `0.0..1.5`). Readonly colors: `canvas`, `surface`, `ink`, `accent`, `onAccent` (unchanged), plus `surfaceSubtle`, `surfaceElevated`, `surfaceHigh`, `inkMuted`, `accentSoft`, `accentSecondary`, `onAccentSecondary`, `outline`, `outlineStrong`, `scrim`, `success`, `warning`, `danger`. Layout `unit` (`8`), `corner` (`32`), spacing tokens (`spaceXs`..`spaceXl`), corner tokens (`cornerSmall`, `cornerMedium`, `cornerLarge`, `cornerPill`), typography sizes (`displaySize`..`captionSize`), `effectiveIntensity`, `motionEnabled`, and helpers `scaledSpring()`, `scaledDuration()`, `staggerDelay()`. |
| `Spring` | `SpringAnimation` with default `preset: "expressive"` (`spring: 4.2`, `damping: 0.34`, `epsilon: 0.01`). Presets: `"expressive"`, `"snappy"`, `"bouncy"`, `"gentle"`, `"crisp"`. Adapts to `Theme.motionIntensity` and resolves immediately (`spring: 0`, `damping: 1`) when `!Theme.motionEnabled`. Use within a `Behavior` disabled when `!Theme.motionEnabled`. |
| `SpringDynamics` | Velocity-aware damped harmonic oscillator driven by `FrameAnimation` (sub-stepped for stability). Properties: `target`, `value`, `velocity`, `preset`, `stiffness`, `dampingRatio`, `mass`, `epsilon`, `enabled`, `running`. Methods: `impulse(deltaVelocity)`, `snap(newValue)`, `retarget(newTarget, newVelocity)`. Signal: `settled()`. Snaps immediately under `!Theme.motionEnabled`. |

## Surfaces, Feedback & Controls

| Type | Contract & Usage |
| --- | --- |
| `Surface` | Qt Quick Controls `Pane` with `padding: Theme.unit * 3`, `cornerRadius: Theme.corner`, `tone` (`"default"`, `"subtle"`, `"elevated"`, `"high"`, `"accent"`), `elevation` (`0..3`), `outlined` (`false`). Color updates synchronously on `Theme.dark` changes. |
| `Action` | Qt Quick Controls `Button` with `emphasized: true`, `outlined: false`, `glow: false`, `magnetic: false`, `springPreset: "expressive"`. Preserves `implicitHeight: 48`, `radius` (`down ? 16 : 24`), `scale` (`0.96` pressed, `1.02` hovered, `1` resting), `visualFocus` border (`3`), accessibility, and immediate resolution under `Theme.reducedMotion`. |
| `FocusRing` | Expressive dual-halo focus indicator for `target` (defaults to `parent`), driven by `active` (defaults to `visualFocus`/`activeFocus`), `radius`, `color`, `haloColor`, `strokeWidth`, `outset`. |
| `InkHalo` | Clipped radial pointer-origin ripple overlay (`color`, `maxOpacity`, `cornerRadius`). Call `burst(x, y)` on press and `release()` on release. Pure QML (works identically on hardware and software backends). |
| `TogglePill` | Qt Quick Controls `Switch` with squash-and-stretch spring thumb, `FocusRing`, and `Accessible.CheckBox` semantics. |
| `MagneticArea` | Hover/pointer-tracking wrapper (`maxOffset`, `hoverScale`, `pressScale`, `pressable`, `springPreset`) that subtly pulls content toward the cursor and springs back on exit. Inert when `!Theme.motionEnabled`. |
| `BrandMark` | Encapsulates the private `mark.svg` resource with `size` and optional `breathing` motion. |

## Transitions, Choreography & Typography

| Type | Contract & Usage |
| --- | --- |
| `Reveal` | Interruptible, reversible entrance/exit container (`shown`, `mode`: `"pop"`, `"fade"`, `"slideUp"`, `"slideDown"`, `"slideLeft"`, `"slideRight"`, `"expand"`, `distance`, `springPreset`, `progress`, `settled`). |
| `StaggerGroup` | Coordinator (`shown`, `stepDelay`, `reverseOnExit`, `mode`, `distance`, `springPreset`) and `restart()` method for `StaggerItem` delegates. |
| `StaggerItem` | `Reveal` wrapper that coordinates with `group` and `index` (`count`, `stepDelay`, `targetShown`, `animateOnMount`). Cancels pending timers immediately on interruption or `reducedMotion`. |
| `ContainerTransform` | Fluid morphing container (`expanded`, `compactWidth`/`Height`/`Radius`/`Color`, `expandedWidth`/`Height`/`Radius`/`Color`, `expandAnchor`, `flowLayout`, `closeOnEscape`, `tapCompactToExpand`, `compactContent`, `expandedContent`, `open()`, `close()`, `toggle()`). |
| `SharedElementScope` | Coordinate container managing flying hero proxies for matching `SharedElement` endpoints (`springPreset`, `finishAllFlights()`). |
| `SharedElement` | Hero endpoint (`scope`, `heroId`, `active`, `radius`, `color`, `borderColor`, `borderWidth`, `label`, `labelColor`, `contentDelegate`). Interrupts and retargets mid-flight when `active` flips back before settle. |
| `ExpressiveText` | Animated typography (`text`, `role`: `"display"`, `"headline"`, `"title"`, `"body"`, `"label"`, `"caption"`, `mode`: `"words"`, `"chars"`, `"morph"`, `"simple"`, `revealed`, `emphasized`, `numeric`, `value`, `decimals`, `prefix`, `suffix`). Collapses to single `Text` under `!Theme.motionEnabled`; preserves `Accessible.StaticText`. |

## Shaders (with Software Fallbacks) & Gestures

| Type | Contract & Usage |
| --- | --- |
| `AuroraGlow` | Radial glow effect (`color`, `intensity`, `pulse`). Uses compiled `glow.frag.qsb` on RHI GPU backends (`shaderActive === true`) and falls back to concentric QML rings on `GraphicsInfo.Software` (`shaderActive === false`). |
| `LiquidBackdrop` | Pointer-reactive multi-lobe organic backdrop (`baseColor`, `primaryColor`, `secondaryColor`, `intensity`, `speed`, `interactive`, `cornerRadius`). Uses `aurora.frag.qsb` on GPU RHI and layered QML lobes on software fallback. |
| `ShimmerEffect` | Diagonal highlight sweep (`running`, `color`, `intensity`, `bandWidth`, `cornerRadius`, `cycleDuration`). Uses `sheen.frag.qsb` on GPU RHI and gradient sweep fallback on software renderer; static under `reducedMotion`. |
| `GestureCard` | Interactive draggable `Surface` (`allowHorizontal`, `allowVertical`, `dismissible`, `dismissThreshold`, `dismissDistance`, `maxElasticOffset`). Hands pointer velocity to `SpringDynamics` on release; interruptible mid-flight; supports Left/Right/Escape keys and `reset()`. Signals: `dismissed(direction)`, `snappedBack()`. |
| `ElasticSheet` | Three-detent draggable sheet (`detent`: `"collapsed"`, `"half"`, `"expanded"`, `collapsedHeight`, `halfRatio`, `expandedRatio`, `scrimEnabled`). Snaps to velocity-projected detent via `SpringDynamics`; supports `openHalf()`, `expand()`, `collapse()`, `cycleDetent()`, and Escape/Up/Down keys. |

## Usage Examples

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

## Compatibility Rules

Tokens update reactively (`Theme.dark` color updates are synchronous). Consumers own user preference storage and system preference mapping. Animations must remain interruptible and resolve immediately under `Theme.reducedMotion`. Keep keyboard focus and Qt Quick Controls accessibility semantics. Resource URLs for shaders (`/hasu/motion/*.qsb`) and SVG (`/hasu/motion/mark.svg`) are private.

Coordinate changes to public names, defaults, and inherited behavior with Desktop before merging. Additive APIs extend the minor version; incompatible changes require a new module major and consumer migration.
