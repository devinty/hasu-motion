# Motion public contract

Module `Hasu.Motion 1.0`, release `0.2.0-alpha.1` (stabilization candidate; proposed next tag `0.2.0-rc.1`). Link `Hasu::Motion` and use `Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)` with Qt 6.8.2+ (`Quick`, `QuickControls2`, `ShaderTools` to build; verified on Qt 6.8.2) and the static Motion plugin.

All `0.1.0-alpha.1` and `0.2.0-alpha.1` APIs, property names, defaults, and theme color values remain 100% backward compatible. Phase 1 ("Radical Expressive") adds physics dynamics, interruptible transitions, shared-element transitions, fluid container transforms, expressive feedback controls, kinetic typography, reusable GLSL shaders with software fallbacks, and gesture-driven components.

## Core Tokens & Primitives

| Type | Contract & Usage |
| --- | --- |
| `Theme` | Singleton per QML engine (isolated across concurrent engines). Writable `dark` (`true`), `reducedMotion` (`false`), and `motionIntensity` (`1.0`, clamped `0.0..1.5`, non-finite defaults to `1.0`). Readonly colors: `canvas`, `surface`, `ink`, `accent`, `onAccent` (unchanged; aliased via `_accentFg` for Qt 6.8 safety), plus `surfaceSubtle`, `surfaceElevated`, `surfaceHigh`, `inkMuted`, `accentSoft`, `accentSecondary`, `onAccentSecondary` (aliased via `_accentSecondaryFg`), `outline`, `outlineStrong` (`#907bc2` dark / `#977dba` light, WCAG 1.4.11 `>= 3.0:1`), `scrim`, `success`, `successSoft`, `warning`, `warningSoft`, `danger`, `dangerSoft`, `info`, `infoSoft`. Layout `unit` (`8`), `corner` (`32`), spacing tokens (`spaceXs`..`spaceXl`), corner tokens (`cornerSmall`, `cornerMedium`, `cornerLarge`, `cornerPill`), typography sizes (`displaySize`..`captionSize`), semantic timing/focus tokens (`durationFast`, `durationMedium`, `durationSlow`, `themeTransitionMs`, `focusStrokeWidth`, `focusOutset`), `effectiveIntensity`, `motionEnabled`, and finite-guarded helpers `scaledSpring()`, `scaledDuration()`, `staggerDelay()`. |
| `Spring` | `SpringAnimation` with default `preset: "expressive"` (`spring: 4.2`, `damping: 0.34`, `epsilon: 0.01`). Presets: `"expressive"`, `"snappy"`, `"bouncy"`, `"gentle"`, `"crisp"`. Adapts to `Theme.motionIntensity` (guards non-finite `intensityScale`) and resolves immediately (`spring: 0`, `damping: 1`) when `!Theme.motionEnabled`. Use within a `Behavior` disabled when `!Theme.motionEnabled`. |
| `SpringDynamics` | Velocity-aware exact analytical damped harmonic oscillator driven by `FrameAnimation` (underdamped, critically damped, and overdamped closed-form solutions; frame-rate independent and unconditionally stable). Properties: `target`, `value`, `velocity`, `preset`, `stiffness`, `dampingRatio`, `mass`, `epsilon`, `enabled`, `running`. Methods: `impulse(deltaVelocity)`, `snap(newValue)`, `retarget(newTarget, newVelocity)` (all ignore non-finite inputs). Signal: `settled()` (emitted only when settling from active motion or value change). Snaps immediately under `!enabled`. |

## Surfaces, Feedback & Controls

| Type | Contract & Usage |
| --- | --- |
| `Surface` | Qt Quick Controls `Pane` with `padding: Theme.unit * 3`, `cornerRadius: Theme.corner`, `tone` (`"default"`, `"subtle"`, `"elevated"`, `"high"`, `"accent"`), `elevation` (`0..3`), `outlined` (`false`), and opt-in `animateTone` (`false`). Color updates synchronously on `Theme.dark` changes by default; set `animateTone: true` for smooth theme/tone crossfades. Sizing, `implicitWidth`/`implicitHeight`, `availableWidth`/`availableHeight`, and `clip` (`false`) match raw `Pane` verbatim — see **Layout Sizing Contract** below. |
| `InteractiveCard` | Composable clickable card (`AbstractButton` wrapping `Surface`, `InkHalo`, and `FocusRing`). Properties: `tone` (`"elevated"`), `selected` (`false`), `outlined` (`true`), `ripple` (`true`), `cornerRadius` (`Theme.cornerMedium`), `pressScale` (`0.985`), `hoverScale` (`1.008`), `springPreset` (`"snappy"`), `animateTone` (`false`). Supports mouse/touch click, keyboard Space/Enter (`activeFocusOnTab: true`, never forces `focus`), disabled state, and zero continuous idle animations. |
| `StateBadge` | Semantic status pill (`text`, `tone`: `"neutral"`, `"accent"`, `"info"`, `"success"`, `"warning"`, `"danger"`, `outlined`, `compact`, `dot`). Uses high-contrast dark/light tonal pairings, `Accessible.StaticText`, `implicitHeight`-based `implicitWidth` (no layout-loop dependency on `height`), smooth short color transitions, and zero continuous idle animation. |
| `SkeletonPlaceholder` | Loading-state placeholder (`loading`: `true`, `variant`: `"block"`, `"text"`, `"circle"`, `tone`: `"subtle"`, `"high"`, `cornerRadius`, `shimmerColor`, `shimmerIntensity`, `cycleDuration`). Wraps `ShimmerEffect` and stops it completely when `!loading`, `!visible`, or `!Theme.motionEnabled`. Crossfades smoothly into default `contentData` when `loading` becomes `false`. |
| `NavigationHost` | Interruptible view-switch choreography container (`transitionKey`, `direction`: `1` forward / `-1` backward / `0` crossfade, `slideDistance`: `18`, `springPreset`: `"snappy"`, `animateOnMount`: `false`). Uses `SpringDynamics` with zero dual-Loader duplication; snaps immediately under `!Theme.motionEnabled`. |
| `ProgressTrack` | Determinate (`value`: `0..1`, critically damped with zero overshoot) and indeterminate (`indeterminate`: `false`) progress bar (`tone`: `"accent"`, `"secondary"`, `"success"`, `"warning"`, `"danger"`, `"info"`, `thickness`: `6`, `cornerRadius`, `trackColor`: `Theme.outline`, `accessibleLabel`). Exposes `Accessible.ProgressBar`, halts sweep when hidden/zero-opacity/`!Theme.motionEnabled`, and renders a calm centered bar when indeterminate under reduced motion. |
| `SegmentedControl` | Spring-sliding segmented tab/filter control (`model` of strings or `{label}`/`{text}`, `currentIndex`, `compact`, `enabled`, `springPreset`: `"snappy"`, signal `activated(index)`). Exposes `Accessible.PageTabList`/`PageTab`, supports Left/Right arrow wrapping, `FocusRing`, elision, and instant snap under reduced motion. |
| `Action` | Qt Quick Controls `Button` with `emphasized: true`, `outlined: false`, `glow: false`, `magnetic: false`, `springPreset: "expressive"`. Defaults to `font.bold: true` and forwards `font` to `contentItem`. Preserves `implicitHeight: Math.max(48, implicitContentHeight + topPadding + bottomPadding)`, `radius` (`down ? 16 : 24`), `scale` (`0.96` pressed, `1.02` hovered when enabled, `1` resting/disabled), `elide: Text.ElideRight` on `contentItem`, disabled `contentItem` opacity (`0.55`), `visualFocus` border (`3`), accessibility, and immediate resolution of all running animations under `Theme.reducedMotion`. Resets magnetic offset when disabled or unhovered. |
| `FocusRing` | Expressive dual-halo focus indicator for `target` (defaults to `parent`), driven by `active` (defaults to `visualFocus` when present, otherwise `activeFocus`), `radius`, `color`, `haloColor`, `strokeWidth`, `outset`. Preserves declarative bindings across `reducedMotion` toggles. |
| `InkHalo` | Clipped radial pointer-origin ripple overlay (`color`, `maxOpacity`, `cornerRadius`). Call `burst(x, y)` on press (guards non-finite coordinates) and `release()` on release. Cancels running animations when hidden or `!Theme.motionEnabled`. Pure QML (works identically on hardware and software backends). |
| `TogglePill` | Qt Quick Controls `Switch` with squash-and-stretch spring thumb, `FocusRing`, `font` forwarding (defaults to `Theme.bodySize`), exact `implicitWidth`/`implicitHeight` accounting for `leftPadding`/`rightPadding`/`topPadding`/`bottomPadding` without double-counting indicator or padding, `elide: Text.ElideRight` on label, and `Accessible.CheckBox` semantics. Disables `Behavior`s synchronously before completing running animations under `Theme.reducedMotion`. |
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
| `ExpressiveText` | Animated typography (`text`, `role`: `"display"`, `"headline"`, `"title"`, `"body"`, `"label"`, `"caption"`, `mode`: `"words"`, `"chars"`, `"morph"`, `"simple"`, `revealed`, `emphasized`, `numeric`, `value`, `decimals`, `prefix`, `suffix`). Computes `implicitWidth` from unwrapped text metrics (never circularly from wrapped `Flow`), keeping single-line headings unwrapped on wide layouts. Uses a single frame-synchronized wave driver (zero per-token `Timer`/`Connections`) for `"words"`/`"chars"` with grapheme-cluster grouping (combining marks, variation selectors, keycaps, skin-tone modifiers, emoji ZWJ sequences, and regional flag pairs). Automatically falls back to native whole-text HarfBuzz/FriBidi shaping for RTL/bidirectional text (`"chars"` and `"words"`) and complex Indic/SE-Asian scripts (`"chars"`). Recommended for short headings/labels rather than long prose; note `Flow` left-aligns tokens. Uses interruptible `SpringDynamics` for `"morph"` and critically damped clamped numeric transitions (zero overshoot) with `decimals` clamped `0..20`. Stops wave animation when hidden; collapses to single `Text` under `!Theme.motionEnabled`; preserves `Accessible.StaticText`. |

## Shaders (with Software Fallbacks) & Gestures

| Type | Contract & Usage |
| --- | --- |
| `AuroraGlow` | Radial glow effect (`color`, `intensity` clamped `0..1`, `pulse`). Uses compiled `glow.frag.qsb` on RHI GPU backends (`shaderActive === true`) and falls back to concentric QML rings on `GraphicsInfo.Software` (`shaderActive === false`). Stops animating when hidden, zero-opacity, or zero-intensity; wraps phase modulo `2π`. |
| `LiquidBackdrop` | Pointer-reactive multi-lobe organic backdrop (`baseColor`, `primaryColor`, `secondaryColor`, `intensity` clamped `0..1`, `speed`, `interactive`, `cornerRadius`). Uses `aurora.frag.qsb` on GPU RHI and layered QML lobes on software fallback. Stops animating when hidden/zero-opacity/zero-intensity/zero-speed; resets pointer when disabled; wraps `_time` modulo `200π` (exact common period of shader frequencies). |
| `ShimmerEffect` | Diagonal highlight sweep (`running`, `color`, `intensity` clamped `0..1`, `bandWidth`, `cornerRadius`, `cycleDuration`). Uses `sheen.frag.qsb` on GPU RHI and gradient sweep fallback on software renderer; paused when hidden/zero-opacity/zero-intensity and static under `reducedMotion`. |
| `GestureCard` | Interactive draggable `Surface` (`allowHorizontal`, `allowVertical`, `dismissible`, `dismissThreshold`, `dismissDistance`, `maxElasticOffset`). Hands finite-clamped pointer velocity (`±4000 px/s`) to `SpringDynamics` on release; interruptible mid-flight; fades smoothly back in on `reset()`; uses `activeFocusOnTab: !_isDismissed || activeFocus` (preserves Escape undo while focused, excludes dismissed cards from Tab once unfocused; never forces `focus: true`); supports Left/Right/Escape keys. Inside vertical `Flickable`/`ListView`, set `allowVertical: false` to avoid competing with scrolling. Signals: `dismissed(direction)`, `snappedBack()`. |
| `ElasticSheet` | Three-detent draggable sheet (`detent`: `"collapsed"`, `"half"`, `"expanded"`, `collapsedHeight`, `halfRatio`, `expandedRatio`, `scrimEnabled`). Snaps to finite-clamped velocity-projected detent via `SpringDynamics` without breaking bindings or losing flick velocity; disables/hides body content when collapsed; uses `activeFocusOnTab: true` with `Accessible.Pane`/`Accessible.Button` metadata; supports `openHalf()`, `expand()`, `collapse()`, `cycleDetent()`, and Escape/Up/Down keys. |

## Adaptive Layouts & Headers (5 new — Theme 2.0)

| Type | Contract & Usage |
| --- | --- |
| `PanelHeader` | Responsive page/panel heading (`title`, `subtitle`, `iconText`, `statusText`, `statusTone`, `titleRole`, `titleMode`, `stackBreakpoint`: `640`, `showDivider`). Default alias `actions` places trailing controls. Allocates actual remaining width to `ExpressiveText` so wide headings stay on 1 line and narrow widths stack cleanly. |
| `SectionHeader` | Lightweight section title (`title`, `subtitle`, `badgeText`, `badgeTone`, default `trailing` alias). |
| `AdaptiveSplit` | Responsive two-pane container (`stackBreakpoint`: `720`, `minFirstWidth`, `maxFirstWidth`, `preferredRatio`: `0.42`, `spacing`, `resizable`, `singlePane`, `selectedPane`, `firstContent`, `secondContent`). Keeps both panes alive across side-by-side/stacked/single transitions (zero `Loader` destruction). Optional draggable splitter divider centered in the gap. |
| `AdaptiveGrid` | `Item` wrapping `GridLayout` (`minItemWidth`: `220`, `maxColumns`: `4`, `gap`, readonly `computedColumns`/`columns`, default `contentData`). Computes columns strictly from parent-assigned width to avoid recursive `GridLayout` rearrange warnings. |
| `AdaptiveToolbar` | Responsive toolbar (`title`, `subtitle`, `stackBreakpoint`: `560`, `leading`, `primaryActions`, `secondaryActions`). Wraps actions via `Flow` on narrow viewports so essential actions never clip. |

## Core Controls, Forms, Chips, Navigation & Overlays (19 new — Theme 2.0)

| Type | Contract & Usage |
| --- | --- |
| `ChoiceCard` | Generic single/multi-selection card (`leadingLabel`, `title`, `subtitle`, `selected`, `multiple`, `error`, `tone`, `mono`, `indicatorVisible`, `cornerRadius`, default `trailingData`). Dynamic natural height from assigned width & content (1-line, multiline, 5,000-char, newlines, unbroken identifiers, Unicode). Visual-only indicator prevents duplicate toggles; works inside `ListView`. |
| `SelectableRow` | Lightweight virtualized-list row (`leadingLabel`, `title`, `subtitle`, `badgeText`, `badgeTone`, `selected`, `showDivider`, default `trailingData`). Zero shaders/persistent springs per idle row (10,000-row `ListView` initializes in `6 ms` with `9` live delegates). |
| `CheckControl` | Styled `CheckBox` with tri-state (`PartiallyChecked`), `FocusRing`, font forwarding, elision, and `Accessible.CheckBox`. |
| `RadioControl` | Styled `RadioButton` with spring dot indicator, `FocusRing`, font forwarding, elision, and mutual exclusion. |
| `ValueSlider` | Styled `Slider` (`tone`), active fill track, spring thumb, `FocusRing`, and `Accessible.Slider`. |
| `ExpressiveField` | Native `TextField` wrapper (`label`, `text`, `placeholderText`, `supportingText`, `errorText`, `clearable`, `readOnly`, `echoMode`, `inputMethodHints`, `validator`, `maximumLength`, `font`, `leadingText`, `trailingText`, `mono`). Resets `cursorPosition: 0` when `readOnly`; preserves native selection, clipboard, undo/redo, IME, and shortcuts. Signals: `accepted()`, `cleared()`, `editingFinished()`. |
| `SearchField` | Native `TextField` search input (`text`/`query`, `placeholderText`, `shortcutHint`, `busy`, `font`). Escape clears non-empty text; busy spinner halts when hidden/`!Theme.motionEnabled`. Signals: `accepted(query)`, `cleared()`. |
| `ExpressiveTextArea` | Native `ScrollView` + `TextArea` (`label`, `text`, `placeholderText`, `supportingText`, `errorText`, `readOnly`, `mono`, `font`, `minHeight`). Dynamic wrapping, selectable read-only mode, full native editing. |
| `FilterChip` | Interactive selectable/removable chip (`text`, `selected`, `removable`, `hasCount`, `count`, `compact`, `tone`). Inherits `AbstractButton.toggled()`; `removed()` stops event propagation so removing never toggles selection. Exact `contentRow.implicitWidth` sizing prevents premature truncation. |
| `NavigationRail` | Grouped, collapsible desktop rail (`model` of `{label|title, subtitle, icon, badge, badgeTone, group}`, `currentIndex`, `collapsed`, `expandedWidth`, `collapsedWidth`, `headerData`, `footerData`, signal `activated(index)`). Keyboard Up/Down wrapping, collapsed tooltips, scroll overflow, zero idle animation. |
| `TabStrip` | Scrollable horizontal dynamic tabs (`model` of strings or `{label, disabled}`, `currentIndex`, `closable`, `springPreset`, signals `activated(index)`, `closeRequested(index)`). Left/Right/Home/End skip disabled tabs cleanly; animated underline indicator. |
| `BreadcrumbBar` | Generic activatable path (`model` of strings or `{label}`, `separator`: `"/"`, signal `activated(index)`). Last item is non-clickable current location. |
| `MotionDialog` | Modal Qt Quick Controls `Dialog` (`title`, `description`, `primaryText`, `secondaryText`, `primaryDestructive`, `primaryEnabled`, `busy`, `minWidth`, `maxWidth`, `scrollable`, default `bodyData`, signals `primaryClicked()`, `secondaryClicked()`). Sticky header & footer, scrollable body, Escape policy, `busy` blocks auto-close, modal scrim. |
| `MotionPopover` | Floating `Popup` (`cornerRadius`, `maxWidth`, `minWidth`) using `Surface` tone `"floating"` with Escape dismissal and smooth enter/exit transitions. |
| `InlineMessage` | Non-blocking feedback banner (`tone`: `"info"`, `"success"`, `"warning"`, `"danger"`, `"neutral"`, `title`, `message`, `actionText`, `dismissible`, signals `actionClicked()`, `dismissed()`). |
| `NotificationStack` | Bounded toast/snackbar queue (`maxVisible`: `3`, `defaultDurationMs`: `4200`, `spacing`, methods `show(opts)`, `dismiss(id)`, `clear()`, signals `actionTriggered(id)`, `notificationDismissed(id)`). Persistent errors (`tone: "danger"`) stay until dismissed unless overridden. |
| `StateView` | Reusable `loading`/`empty`/`error`/`unavailable` state surface (`state`, `title`, `message`, `actionText`, `iconText`, signal `actionClicked()`). Halts indeterminate `ProgressRing` when hidden. |
| `DragHandle` | Generic reorder grip affordance (`active`, `accessibleLabel`). Consumer owns all model mutation. |
| `DropIndicator` | Generic insertion line (`active`, `orientation`: `"horizontal"`/`"vertical"`, `color`). |

## Data Visualization Primitives (6 new — Zero Qt Charts Dependency)

| Type | Contract & Usage |
| --- | --- |
| `MetricDisplay` | Generic KPI display (`label`, `value`, `hasValue` to distinguish missing vs `0`, `missingText`: `"—"`, `decimals`, `prefix`, `suffix`, `deltaText`, `deltaTone`, `role`, `animate`, `valueColor`). Uses `tabularNums` and `Flow`-wrapped delta badge so tight cards never overflow. |
| `ProgressRing` | Determinate/indeterminate circular ring (`value`, `minimum`, `maximum`, `indeterminate`, `size`, `thickness`, `tone`, `trackColor`, `accessibleLabel`, default `centerData`). Pure `Canvas`, critically damped (zero overshoot), repaints only on changes/active spin. |
| `SegmentedRing` | Multi-segment donut (`segments`: `[{label, value, color}]`, `size`, `thickness`, `gapDegrees`, `emptyColor`, default `centerData`). Pure `Canvas`, accessible text summary. |
| `DistributionBar` | Stacked horizontal segment bar (`segments`, `barHeight`, `showLegend`, `emptyText`). Shows zero-state cleanly with accurate percentage legend. |
| `BarSeries` | Horizontal/vertical bar chart (`model`: `[{label, value, color}]`, `orientation`, `selectedIndex`, `showValues`, `emptyText`, `decimals`, signal `activated(index)`). Positive & negative values share a common zero baseline. |
| `Sparkline` | Lightweight trend polyline (`values`, `autoDomain`, `minValue`, `maxValue`, `tone`, `highlightIndex`, `showArea`, `strokeWidth`, `emptyText`, `maxPoints`: `256`). Breaks strokes strictly on `null`/`undefined`/`NaN` (never fabricates interpolated lines). |

## Theme 2.0 Tokens & Profiles

- **Profiles (`Theme.profile`)**: `"legacy"`, `"aurora"` (default, exact original palette), `"studio"`, `"expressive"`, `"calm"`, `"highContrast"` (WCAG AAA `>= 7:1` primary text). Independent of `Theme.dark`, `Theme.density`, `Theme.fontScale`, and `Theme.reducedMotion`.
- **Density (`Theme.density`)**: `"compact"`, `"comfortable"` (default), `"spacious"` — drives `controlHeight`, `compactControlHeight`, `fieldHeight`, `chipHeight`, `rowHeight`, `cardPadding`, `dialogPadding`, `toolbarSpacing`, `itemSpacing`.
- **Typography scaling (`Theme.fontScale`)**: clamped `0.8..2.0`, non-finite defaults to `1.0`. Extended roles `displayLargeSize`..`monoSize`, `monoFontFamily`, `lineHeightTight`/`Normal`/`Relaxed`.
- **Semantic motion policies**: `Theme.motionPolicyParams(policy)` (`"micro"`, `"selection"`, `"navigation"`, `"morph"`, `"gesture"`, `"dialog"`, `"progress"`, `"decorative"`).
- **CMake optional install**: `-DHASU_MOTION_INSTALL=ON` exports `HasuMotionConfig.cmake` (`Hasu::Motion` alias), verified with a standalone installed consumer build.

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

Pass `count` explicitly on `StaggerItem` so shrinking dynamic lists preserve tight reverse-exit timing. Because `StaggerItem` defines its own `property int index`, wrap `StaggerItem` in an `Item` delegate inside `Repeater` and bind `index: slot.index` (avoid declaring `required property int index` directly on `StaggerItem`, which shadows `StaggerItem.index` in Qt 6 QML and leaves every item stuck at index `0`):

```qml
StaggerGroup { id: listGroup; shown: true; stepDelay: 40; reverseOnExit: true }
Repeater {
    model: itemsModel.length
    delegate: Item {
        id: slot
        required property int index
        width: 160; height: 96

        StaggerItem {
            anchors.fill: parent
            group: listGroup
            index: slot.index
            count: itemsModel.length
            animateOnMount: true
        }
    }
}
```

### Shared-Element Navigation

Call `scope.clearSnapshots()` if you tear down a large scrollable list with many transient hero IDs (the scope also enforces a 64-entry LRU automatically).

### Layout Sizing Contract (`Surface` & `QtQuick.Layouts`)

`Surface` intentionally inherits `QtQuick.Controls.Pane` sizing verbatim (no custom `implicitWidth`/`implicitHeight` override). In a `RowLayout` or `GridLayout`, Qt distributes extra or deficit width proportionally to each item's `Layout.preferredWidth`, which defaults to `implicitWidth`. A child `Label` (even with `wrapMode: Text.WordWrap`) still reports its full unwrapped single-line width as `implicitWidth`, causing a long sibling ("Export") to expand and collapse a shorter sibling ("Import") identically to raw `Pane`.

For equal-width or adaptive side-by-side `Surface` siblings:

```qml
GridLayout {
    Layout.fillWidth: true
    columns: width < 680 ? 1 : 2
    columnSpacing: Theme.spaceMd
    rowSpacing: Theme.spaceMd

    Surface {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 0
        Layout.minimumWidth: 0
        clip: true
        ColumnLayout {
            anchors.fill: parent
            Label { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: "..." }
            Action { Layout.fillWidth: true; text: "Export" }
        }
    }
    Surface {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 0
        Layout.minimumWidth: 0
        clip: true
        ColumnLayout {
            anchors.fill: parent
            Label { Layout.fillWidth: true; wrapMode: Text.WordWrap; text: "Import" }
            Action { Layout.fillWidth: true; text: "Choose File" }
        }
    }
}
```

### Recommended Design-System Usage Patterns for Desktop

- **Restraint by default**: Use event-driven motion (hover, press, focus, selection, navigation, loading→loaded). Avoid always-on continuous `pulse`, `breathing`, or `speed > 0` `LiquidBackdrop` animations in persistent chrome such as sidebars or toolbars.
- **Loading states**: Wrap asynchronous panels/lists in `SkeletonPlaceholder { loading: isBusy }`. It automatically halts `ShimmerEffect` once loaded or under reduced motion.
- **Navigation choreography**: Pair a spring-sliding segmented tab indicator or sidebar with `NavigationHost { transitionKey: activePage }` for crisp, interruptible directional transitions without keeping inactive screens loaded or blocking input.
- **Interactive items & status**: Prefer `InteractiveCard` for selectable/clickable list cards (built-in `InkHalo`, `FocusRing`, keyboard activation, and disabled dimming) and `StateBadge` for semantic status tags.
- **Theme transitions**: Keep `Surface.animateTone: false` (default) where instant switching is expected; opt into `animateTone: true` on primary container surfaces for gentle `Theme.themeTransitionMs` (`200 ms`) crossfades.

### Binding Safety for Custom Consumers

When toggling `Theme.reducedMotion` dynamically, never overwrite a `Behavior`-driven property with a bare literal (`prop = target`) unless you reassign a `Qt.binding(...)` or stop the animation inside a disabled `Behavior`.

| **Operation & Release Primitives** | 9 new domain-agnostic components (zero network/filesystem/GitHub/Desktop/Kernel dependencies) |

### Operation & Release Workflow Primitives (`feature/update-experience`, 67 total components)

| Type | Contract & Usage |
| --- | --- |
| `ActivityIndicator` | Lightweight non-Canvas indeterminate indicator (`variant`: `"ring"` \| `"dots"` \| `"pulse"`, `active`, `tone`, `size`, `strokeWidth`, `accessibleLabel`, `accessibleDescription`). Pure `Item`/`Rectangle` primitives; immediately stops when `!active`, `!visible`, `opacity <= 0.001`, or `!Theme.motionEnabled`. |
| `VersionBadge` | Structured version/channel/revision identifier badge (`version`, `prefix`, `channel`, `revision`, `truncateRevision`, `revisionLength`, `tone`, `outlined`, `compact`, `monospace`, `wrap`, `accessibleDescription`). Exposes full untruncated SHA in `Accessible.description` when truncated. |
| `StatusIndicator` | Non-color-only semantic status indicator combining distinct glyph/vector pause bars (or `ActivityIndicator` when busy), semantic tone color, label, and optional detail (`status`: `"idle"` \| `"active"` \| `"loading"` \| `"available"` \| `"paused"` \| `"verifying"` \| `"ready"` \| `"success"` \| `"warning"` \| `"error"` \| `"offline"` \| `"cancelled"` \| `"recovery"` \| `"neutral"`, `tone`, `label`, `detail`, `busy`, `compact`, `pulse`, `showGlyph`, `accessibleLabel`, `accessibleDescription`). |
| `ExpandableSection` | Accessible disclosure panel for release notes, logs, and diagnostics (`title`, `subtitle`, `badgeText`, `badgeTone`, `expanded`, `springPreset`, `animateOnMount`, `maxContentHeight`, `accessibleDescription`; `default property alias bodyData`). Driven by analytical `SpringDynamics`, supports Enter/Space toggle, scrolls when `maxContentHeight > 0`, and snaps immediately under reduced motion. |
| `AnnouncementBanner` | Persistent inline banner for announcements, offline notices, warnings, and recovery guidance (`tone`, `title`, `message`, `badgeText`, `iconText`, `primaryActionText`, `secondaryActionText`, `primaryLoading`, `dismissible`, `persistent`, `shown`, `accessibleDescription`; `default property alias extraData`). Signals: `primaryActionClicked()`, `secondaryActionClicked()`, `dismissed()`. |
| `OperationStepper` | Responsive multi-stage progress stepper (`steps` array of strings or `{ label, subtitle, state, detail }`, `currentIndex`, `orientation`: `"auto"` \| `"horizontal"` \| `"vertical"`, `verticalBreakpoint` (`560`), `compact`, `interactive`, `accessibleLabel`). Signal: `stepActivated(int index)`. Auto-switches horizontal ↔ vertical cleanly with non-color state glyphs. |
| `OperationHistoryRow` | Lightweight virtualized-list-ready row (`title`, `version`, `channel`, `revision`, `timestamp`, `subtitle`, `status`, `statusLabel`, `actionText`, `selected`, `showDivider`, `expandOnClick`, `expanded`, `stackBreakpoint` (`480`); `default property alias detailsData`). Signals: `clicked()`, `actionClicked()`. Zero shaders, zero timers, zero persistent idle springs per delegate. |
| `ConfirmationSheet` | Semantic confirmation/warning/recovery dialog extending `MotionDialog` (`severity`, `iconText`, `badgeText`, `calloutTitle`, `calloutMessage`, `detailsText`, `confirmText`, `cancelText`). Signals: `confirmed()`, `cancelled()`. Includes `AnnouncementBanner` callout, selectable monospace details block, Escape cancel, busy guard, and automatic focus restoration. |
| `OperationPanel` | Composable generic operation card wrapping `Surface` (`stateKey`, `title`, `subtitle`, `status`, `statusLabel`, `statusDetail`, `version`, `targetVersion`, `channel`, `revision`, `accessibleLabel`, `accessibleDescription`; slots: `headerExtraData`, `progressData`, `noticeData`, `actionsData`, `default bodyData`). Animates transitions only when `stateKey` changes; preserves child instances and keyboard focus. |

### Backward-Compatible Extensions (`feature/update-experience`)

- `ProgressTrack`: Added `snapOnDecrease` (`false`) and `accessibleDescription`; gated `SpringDynamics` when `!visible`; added subtle dual-segment indeterminate sweep so indeterminate unmistakably differs from determinate progress.
- `ProgressRing`: Added `snapOnDecrease` (`false`) and `accessibleDescription`; gated spring/paints when `!visible`; added `Theme.onMotionEnabledChanged` instant snap and subtle secondary tail arc for indeterminate rings.
- `NavigationRail`: Added compact collapsed indicator dot (top-right corner when `collapsed` and item has `badge`, `dot: true`, or `indicatorTone`) plus enriched `Accessible.name`/`Accessible.description` and `ToolTip.text`.
- `MotionDialog`: Added automatic focus restoration (`restoreFocusOnClose: true`, `_previousFocusItem`), `accessibleDescription`, dialog `Accessible` metadata on `background`, and tuned transitions (`enter` 220–250 ms `OutCubic`, `exit` 160 ms `InCubic`).

### Procedural Instancing, PBR Materials & Additional Shaders (77 total components)

| Type | Contract & Usage |
| --- | --- |
| `ProceduralInstancing` | Deterministic seeded procedural instancing primitive (`count`, `maxInstances`, `seed`, `pattern`: `"grid"` \| `"radial"` \| `"spiral"` \| `"wave"` \| `"scatter"`, `columns`, `innerRadius`, `outerRadius`, `staggerRows`, `jitter`, `padding`, `baseSize`, `sizeVariance`, `rotationVariance`, `minOpacity`, `maxOpacity`, `palette`, `shape`: `"dot"` \| `"square"` \| `"ring"` \| `"diamond"` \| `"pill"` \| `"line"` \| `"cross"`, `strokeWidth`, `connectDistance`, `connectOpacity`, `animation`: `"none"` \| `"float"` \| `"pulse"` \| `"orbit"` \| `"wave"`, `speed`, `amplitude`, `paused`, `interactive`, `pointerMode`: `"repel"` \| `"attract"`, `pointerRadius`, `pointerStrength`, `delegate`, `accessibleLabel`, `accessibleDescription`). Readonly: `safeCount`, `instances`, `animating`, `usingDelegate`, `pointerActive`, `activePalette`, `time`. Methods: `reseed([nextSeed])`, `reset()`, `sampleInstance(index)`. Uses a single shared `FrameAnimation` driver (idle-off gated, respects `Theme.reducedMotion` / `Theme.effectiveIntensity`), zero-QObject `Canvas` rendering by default (with bounded constellation links), or zero-churn custom QML `delegate` mode via `Repeater`. |
| `PbrMaterial` | Physically based Cook-Torrance GGX material surface backed by offline-compiled `pbr.frag.qsb` with pure Qt Quick software fallback. Supports core PBR channels (`preset`: 13 presets including `"matteCeramic"`, `"satinPlastic"`, `"brushedAluminum"`, `"polishedGold"`, `"copper"`, `"obsidian"`, `"frostedGlass"`, `"velvet"`, `"emerald"`, `"titanium"`, `"neonPlasma"`, `"moltenCore"`, `"bioluminescent"`, `baseColor`, `metalness`, `roughness`, `clearcoat`, `clearcoatRoughness`, `ambientOcclusion`), **emissive materials** (`emissiveColor`, `emissiveIntensity`, `emissiveMap` URL, `emissivePattern`: `"solid"` \| `"rim"` \| `"grid"` \| `"pulseBands"` \| `"core"`, `emissiveBloom`, `emissivePulseSpeed`, `emissivePulseDepth`), **image-based lighting** (`iblEnabled`, `environmentPreset`: `"studio"` \| `"sunset"` \| `"arctic"` \| `"neon"` \| `"overcast"` \| `"none"`, `environmentMap` equirectangular URL, `iblIntensity`, `iblRotation`), **normal mapping** (`normalMap` URL, `normalPattern`: `"none"` \| `"brushed"` \| `"grain"` \| `"ripple"`, `normalStrength`, `mapUvScale`), **alpha mapping** (`alphaMap` URL, `alphaMode`: `"opaque"` \| `"blend"` \| `"mask"`, `alphaPattern`: `"none"` \| `"perforated"` \| `"stripes"` \| `"vignette"` \| `"noise"`, `alphaCutoff`, `opacityFactor`), **shadow mapping** (`shadowMap` URL, `shadowEnabled`, `shadowStrength`, `shadowSoftness`, `shadowDistance`), geometry/lighting (`surfaceShape`: `"panel"` \| `"sphere"` \| `"flat"`, `cornerRadius`, `lightColor`, `lightIntensity`, `lightAzimuth`, `lightElevation`, `interactive`), and accessibility (`accessibleLabel`, `accessibleDescription`). Readonly: `presetNames`, `environmentPresetNames`, `safe*` clamped mirrors, `effectiveEmissiveIntensity`, `emissiveAnimating`, `emissiveTime`, `hasEmissiveMap`, `hasNormalMap`, `hasAlphaMap`, `hasShadowMap`, `hasEnvironmentMap`, `lightDirection`, `shadowOffset`, `shaderSupported`, `shaderActive`, `pointerActive`. Methods: `presetData(name)`, `applyPreset(name)`, `evaluateBrdf(nDotV, nDotL, nDotH, hDotV)`, `evaluateAlpha(rawAlpha)`, `evaluateShadow(nDotL, heightDiff, mapSample)`, `evaluateIbl(nDotV)`, `evaluateEmissive(edgeDistancePx, phaseRad)`. |
| `FrostedGlass` | Optical frosted glass surface backed by `glass.frag.qsb` (`tintColor`, `edgeColor`, `frostIntensity`, `refraction`, `chromaticAberration`, `grainStrength`, `cornerRadius`, `interactive`, `accessibleLabel`). Readonly: `safe*`, `shaderSupported`, `shaderActive`, `pointerActive`. Includes translucent Fresnel border software fallback and zero sibling capture overhead. |
| `MeshGradient` | Flowing 4-point warped mesh gradient backed by `mesh.frag.qsb` (`colorA`, `colorB`, `colorC`, `colorD`, `warp`, `contrast`, `grainStrength`, `speed`, `cornerRadius`, `interactive`, `paused`, `accessibleLabel`). Readonly: `safe*`, `time`, `animating`, `shaderSupported`, `shaderActive`, `pointerActive`. Idle-off gated `FrameAnimation` and orbiting lobe software fallback. |
| `NoiseField` | Animated procedural noise field backed by `noise.frag.qsb` (`mode`: `"fbm"` \| `"contours"` \| `"cells"`, `primaryColor`, `secondaryColor`, `noiseScale`, `octaves`, `intensity`, `contrast`, `speed`, `cornerRadius`, `interactive`, `paused`, `accessibleLabel`). Readonly: `safe*`, `time`, `animating`, `shaderSupported`, `shaderActive`, `pointerActive`. Idle-off gated `FrameAnimation` and mode-distinct software fallback. |
| `PlanarReflection` | Mirror-plane reflection primitive backed by `reflection.frag.qsb` (`sourceItem`, `direction`: `"bottom"` \| `"top"` \| `"left"` \| `"right"`, `reflectivity`, `roughness`, `fadeExponent`, `fadeLength`, `seamOpacity`, `tintColor`, `tintStrength`, `rippleAmplitude`, `rippleFrequency`, `speed`, `cornerRadius`, `paused`, `accessibleLabel`). Readonly: `hasSource`, `safe*`, `time`, `animating`, `shaderSupported`, `shaderActive`. Method: `evaluateReflectivity(distanceFraction)`. Features self-reference capture guard, distance-scaled roughness blur, static-by-default idle gating, optional animated ripples, and mirrored software fallback. |
| `GpuParticles` | Single-draw-call stateless GPU particle system backed by `particles.frag.qsb` (`count` `0..96`, `seed`, `emitter`: `"ambient"` \| `"fountain"` \| `"burst"` \| `"vortex"`, `shape`: `"glow"` \| `"dot"` \| `"spark"` \| `"diamond"`, `startColor`, `endColor`, `particleSize`, `lifetime`, `speed`, `intensity`, `gravity`, `spread`, `turbulence`, `additive`, `cornerRadius`, `interactive`, `running`, `paused`, `accessibleLabel`). Readonly: `safe*`, `time`, `animating`, `shaderSupported`, `shaderActive`, `pointerActive`. Methods: `restart()`, `reseed([nextSeed])`, `sampleParticle(index)`. Includes bounded analytical Qt Quick software fallback. |
| `HdrBloom` | Post-processing HDR bloom and ACES filmic tone-mapping primitive backed by `bloom.frag.qsb` (`sourceItem`, `threshold`, `softKnee`, `intensity`, `radius`, `exposure`, `tintColor`, `tintStrength`, `toneMap`, `showSource`, `enabledBloom`, `cornerRadius`, `accessibleLabel`). Readonly: `hasSource`, `safe*`, `shaderSupported`, `shaderActive`. Methods: `extractBrightPass(luminance)`, `toneMapAces(value)`. Features quadratic soft-knee bright-pass extraction, 17-tap 2-ring gather blur, self-reference capture guard, and concentric software fallback halo. |
| `MotionBlur` | Velocity-driven motion blur primitive backed by `motionblur.frag.qsb` (`sourceItem`, `mode`: `"directional"` \| `"radial"` \| `"spin"`, `velocityX`, `velocityY`, `strength`, `maxBlurPx`, `centerX`, `centerY`, `samples` `3..25`, `centered`, `autoTrackSource`, `velocityScale`, `enabledBlur`, `cornerRadius`, `accessibleLabel`). Readonly: `hasSource`, `safe*`, `effectiveVelocity`, `effectiveBlurPx`, `trackingActive`, `shaderSupported`, `shaderActive`. Method: `evaluateBlurVector(normX, normY)`. Features idle-off automatic source velocity tracking with exponential decay, self-reference capture guard, `Theme.reducedMotion` bypass, and software fallback echoes. |
| `ColorGrading` | Film-grade color-grading primitive backed by `colorgrade.frag.qsb` (`sourceItem`, `preset`: `"neutral"` \| `"cinematic"` \| `"vintage"` \| `"cyberpunk"` \| `"noir"` \| `"goldenHour"` \| `"nordic"`, `exposure`, `temperature`, `tint`, `contrast`, `saturation`, `vibrance`, `liftColor`, `gammaColor`, `gainColor`, `gradeStrength`, `toneCurve`: `"none"` \| `"aces"` \| `"filmic"`, `vignette`, `grain`, `splitPosition`, `enabledGrade`, `cornerRadius`, `accessibleLabel`). Readonly: `presetNames`, `hasSource`, `safe*`, `shaderSupported`, `shaderActive`. Methods: `presetData(name)`, `applyPreset(name)`, `evaluateGrade(r, g, b)`. Includes A/B split wipe divider, self-reference capture guard, and software fallback wash/vignette. |

## Compatibility & Integration Notes

- **CMake**: Consume via `add_subdirectory(...)` and `target_link_libraries(<app> PRIVATE Hasu::Motion Qt6::Quick Qt6::QuickControls2)`. Register statically with `Q_IMPORT_QML_PLUGIN(Hasu_MotionPlugin)`. Verified with a standalone external `add_subdirectory` consumer build.
- **Qt version**: Minimum `Qt6 6.8.2` (no `EXACT` pin) with `Quick`, `QuickControls2`, and `ShaderTools` when building (`Quick` and `QuickControls2` for installed-package consumers), paired with `qt_standard_project_setup(REQUIRES 6.8)`. **Verified on Qt 6.8.2 only**; newer Qt 6 releases (e.g. Qt 6.9–6.12.1) have not yet been tested and are not claimed compatible until validated.
- **Theme ownership**: Tokens update reactively (`Theme.dark` color updates are synchronous). Consumers own persistent user preferences and OS reduced-motion mapping.
- **Private resources**: Resource URLs for shaders (`/hasu/motion/*.qsb`) and SVG (`/hasu/motion/mark.svg`) are private.
- **Rounded clipping (SDF shaders & fallback caveat)**: `LiquidBackdrop` (`aurora.frag.qsb`), `ShimmerEffect` (`sheen.frag.qsb`), `PbrMaterial` (`pbr.frag.qsb`), `FrostedGlass` (`glass.frag.qsb`), `MeshGradient` (`mesh.frag.qsb`), `NoiseField` (`noise.frag.qsb`), `PlanarReflection` (`reflection.frag.qsb`), `GpuParticles` (`particles.frag.qsb`), `HdrBloom` (`bloom.frag.qsb`), `MotionBlur` (`motionblur.frag.qsb`), and `ColorGrading` (`colorgrade.frag.qsb`) apply exact anti-aliased SDF rounded-rectangle (or sphere) masking inside the fragment shader for crisp edges on OpenGL 4.6 (GLSL 150), Vulkan (SPIR-V 100), D3D11 (HLSL 50), and Metal (MSL 12) with zero extra render passes. `glow.frag.qsb` fades smoothly to `0.0` at the quad boundary (`distance = 0.5`). On `QT_QUICK_BACKEND=software`, `Rectangle { clip: true }` still clips to an axis-aligned bounding box for software fallback layers and `InkHalo`. Visual confirmation on physical GPU hardware remains required before final stable release.
- **No breaking changes required for Desktop**: Existing `Hasu.Motion 1.0` integrations continue to build and run unchanged. Note that `GestureCard` and `ElasticSheet` no longer force `focus: true` on mount; they remain reachable via Tab (`activeFocusOnTab`) and programmatic `forceActiveFocus()`. Desktop's side-by-side Export/Import layout collapse should be fixed in Desktop by adding `Layout.preferredWidth: 0` / `Layout.minimumWidth: 0` (and adaptive column stacking at narrow widths) on adjacent `Surface` items.
