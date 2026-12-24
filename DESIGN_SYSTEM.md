# Hasu Motion Design System Guide & Desktop Handoff

`Hasu.Motion 1.0` blends **Radical Expressive**, **Aurora**, and **Studio** qualities into a single, reusable presentation system for desktop Qt Quick applications. It owns tokens, generic controls, spring physics, rendering resources, and choreography — never business logic, databases, or educational content.

## 1. Visual Language & Tokens (`Theme`)

### Surface Hierarchy

| Token | Dark | Light | Intended Use |
| --- | --- | --- | --- |
| `canvas` | `#171329` | `#f7efff` | Window background behind panes |
| `surfaceSubtle` | `#201a35` | `#efe5fb` | Sidebar rails, recessed sections, KPI cards |
| `surface` | `#29213f` | `#ffffff` | Primary panels and containers |
| `surfaceElevated` | `#33294d` | `#ffffff` | Active inspectors, dialogs, cards (pair with `outlined: true` or `elevation: 1+` in light mode) |
| `surfaceHigh` | `#3e335c` | `#f3ebff` | Active pills, chips, nested tonal bands |

### Text & Contrast (WCAG 2.1 Verified in CTest)

All text pairs pass `>= 4.5:1` in both themes (`themeWcagContrastGuard`):

- Primary text: `ink` (`10.70–17.11:1` across all surface tiers).
- Secondary text: `inkMuted` (`5.63–9.44:1` across all surface tiers).
- Accent button text: `onAccent` on `accent` (`9.12:1` dark, `8.22:1` light) and `onAccentSecondary` on `accentSecondary` (`9.65:1` dark, `6.09:1` light).
- Non-text active control borders: `outlineStrong` (`#907bc2` dark / `#977dba` light) passes WCAG 1.4.11 `>= 3.0:1` on `surface` (`4.19:1` dark, `3.52:1` light) and `surfaceElevated`.
- Decorative separators only: `outline` (`1.60:1`).

> **Qt 6.8 QML Note**: `Theme.onAccent` and `Theme.onAccentSecondary` are exposed as `readonly property alias` referencing internal backing properties (`_accentFg`, `_accentSecondaryFg`) to avoid a Qt 6.8 signal-handler shadowing bug where `readonly property color onAccent: ...` evaluates to `#000000`.

### Semantic Status Colors

| Tone | Foreground | Soft Background | Use |
| --- | --- | --- | --- |
| `"neutral"` | `inkMuted` | `surfaceHigh` | Inactive, draft, empty, counts |
| `"accent"` | `accent` | `accentSoft` | Primary highlight, in-progress |
| `"info"` | `info` | `infoSoft` | Active, informational |
| `"success"` | `success` | `successSoft` | Verified, complete, saved |
| `"warning"` | `warning` | `warningSoft` | Review, syncing, caution |
| `"danger"` | `danger` | `dangerSoft` | Errors, offline, destructive |

Always pair color with readable text, dot/border structure, or icon so states remain clear without color perception.

### Shape, Spacing & Typography

- **Spacing**: `spaceXs` (`4`), `spaceSm` (`8`), `spaceMd` (`16`), `spaceLg` (`24`), `spaceXl` (`32`).
- **Corner radius**: `cornerSmall` (`12`), `cornerMedium` (`20`), `cornerLarge` (`32`), `cornerPill` (`999`).
- **Typography**: `displaySize` (`40`), `headlineSize` (`28`), `titleSize` (`20`), `bodySize` (`15`), `labelSize` (`13`), `captionSize` (`12`).
- **Timing & focus**: `durationFast` (`120`), `durationMedium` (`220`), `durationSlow` (`360`), `themeTransitionMs` (`200`), `focusStrokeWidth` (`2`), `focusOutset` (`3`).

## 2. Motion Policy & Restraint

- Use **event-driven motion** (hover, press, focus, selection, navigation, loading→loaded).
- Avoid always-on continuous `pulse`, `breathing`, or `speed > 0` `LiquidBackdrop` animations in persistent chrome.
- Prefer `"snappy"` for desktop navigation/tabs/cards, `"expressive"` for primary interactive buttons and reveals, `"gentle"` for subtle pointer tracking, `"crisp"` for high-frequency dense controls.
- Keep `Theme.reducedMotion` respected everywhere: animations must settle immediately without destroying declarative bindings.

## 3. Desktop Component Handoff Reference

| Component | Recommended Usage | Key Properties | Sizing & Layout Notes | Accessibility & Reduced Motion |
| --- | --- | --- | --- | --- |
| `Surface` | Panels, dialogs, cards, sections | `tone`, `outlined`, `elevation`, `cornerRadius`, `animateTone` (`false`) | Inherits `Pane` verbatim. Add `Layout.preferredWidth: 0; Layout.minimumWidth: 0` for equal-share siblings in `RowLayout`/`GridLayout`. Inside `Surface`, use `anchors.fill: parent` or `surfaceId.availableWidth` (**never** `parent.availableWidth`!). | Default `animateTone: false` keeps `Theme.dark` synchronous. |
| `Action` | Primary, secondary, and outlined buttons | `emphasized`, `outlined`, `glow`, `magnetic`, `springPreset`, `font` | `implicitHeight: Math.max(48, implicitContentHeight + topPadding + bottomPadding)`. Elides when narrower than `implicitWidth`. Avoid `magnetic` on tightly packed edge controls. | `Accessible.Button`, Space/Enter, `visualFocus` border (`3px`), disabled dims both background & label, snaps immediately. |
| `InteractiveCard` | Selectable/clickable list & grid cards | `tone`, `selected`, `outlined`, `ripple`, `pressScale`, `hoverScale` | Use `anchors.fill: parent` on inner `ColumnLayout` inside fixed/Layout cards. Safe inside `ListView`/`Flickable`. | `Accessible.Button`, `activeFocusOnTab: true` (never forces `focus`), Space/Enter, `InkHalo` + `FocusRing`, instant snap. |
| `SegmentedControl` | View switchers, filters, mode tabs | `model`, `currentIndex`, `compact`, `enabled`, `activated(index)` | `implicitHeight: 40/32 + padding`. Set `Layout.fillWidth: true` when spanning a row. | `Accessible.PageTabList` + `PageTab`, Left/Right arrow wrapping, `FocusRing`, instant indicator snap. |
| `NavigationHost` | Tab/sidebar/master-detail view changes | `transitionKey`, `direction`, `slideDistance`, `springPreset` | Single-child wrapper (no dual-`Loader` retention). Set `width`/`implicitHeight` cleanly. | Interruptible via `SpringDynamics`, never blocks input, snaps to `progress: 1.0`. |
| `StateBadge` | Status pills, tags, counts | `text`, `tone`, `outlined`, `compact`, `dot` | Fits `labelItem.implicitWidth` + padding; elides when constrained. | `Accessible.StaticText`, conveys state with text + optional dot/outline. |
| `SkeletonPlaceholder` | Async list/card/detail loading | `loading`, `variant` (`"block"`, `"text"`, `"circle"`), `tone` | Wrap real content as default child; halts shimmer completely when `!loading`. | Static calm placeholder under `reducedMotion`. |
| `ProgressTrack` | Determinate & indeterminate progress | `value` (`0..1`), `indeterminate`, `tone`, `thickness`, `accessibleLabel` | `implicitHeight: Math.max(2, thickness)`. Uses `Theme.outline` track for visibility across all tiers. | `Accessible.ProgressBar`, critically damped (zero overshoot past `0%`/`100%`), static centered bar when indeterminate + `reducedMotion`. |
| `TogglePill` | Boolean preferences | `checked`, `text`, `font`, `springPreset` | Forwards `font` (default `Theme.bodySize`), elides long labels. | `Accessible.CheckBox`, `FocusRing`, instant thumb snap. |
| `ExpressiveText` | Selective display titles, counters, morph | `role`, `mode` (`"simple"`, `"words"`, `"chars"`, `"morph"`), `numeric`, `value`, `decimals` | Use `"simple"` for dense rows, forms, and long prose. `"chars"` is UTF-16 surrogate-pair safe. | `Accessible.StaticText`, critically damped + clamped numeric range (zero overshoot), collapses to single `Text` under `reducedMotion`. |
| `FocusRing` | Custom interactive items | `target`, `active`, `radius`, `strokeWidth`, `outset` | Must be a child of `target`. Leave padding/margins >= `outset + strokeWidth + 3` inside clipped containers. | Input-transparent; never blocks neighboring controls. |
| `GestureCard` / `ElasticSheet` | Swipe cards & three-detent bottom sheets | `dismissible`, `dismissThreshold`, `detent`, `scrimEnabled` | `activeFocusOnTab: true` (does not force `focus`). Provide button alternatives for mouse/keyboard. | Left/Right/Up/Down/Escape keys; clamped velocity; disabled body when collapsed. |
| `LiquidBackdrop` / `AuroraGlow` / `ShimmerEffect` | Restrained surface accents | `intensity`, `speed`, `pulse`, `running`, `cornerRadius` | SDF rounded-corner masked on RHI GPU (`uSize`, `uRadius`). Set `speed: 0.0` for stationary pointer-reactive backdrops. | Pauses automatically when hidden/zero-opacity/zero-intensity; software fallback activates on `GraphicsInfo.Software`. |
| `OperationPanel` / `OperationStepper` / `StatusIndicator` / `VersionBadge` | Reusable multi-stage operation & release UI | `stateKey`, `status`, `steps`, `version`, `channel`, `revision` | Purely presentational (zero network/filesystem/business logic). Combine with `SegmentedControl` for channel selection and `Action` for retry controls. | Non-color-only glyphs + vector pause bars; responsive horizontal↔vertical stepper; preserves focus across state transitions. |
| `ExpandableSection` / `AnnouncementBanner` / `ActivityIndicator` / `OperationHistoryRow` / `ConfirmationSheet` | Release notes, persistent alerts, lightweight spinners, history, confirmation | `expanded`, `shown`, `active`, `severity`, `calloutMessage` | Use `bodyData` default alias on `ExpandableSection`/`OperationPanel` (preserves `Pane.contentData`). Use `OperationHistoryRow` in virtualized `ListView`s. | Enter/Space disclosure, Escape cancel + focus restoration after `ConfirmationSheet`, reduced-motion instant settle. |

### Operation & Update Motion Timing Targets

| Interaction | Range | Implemented Mechanism |
| --- | --- | --- |
| Hover feedback | 80–140 ms | `Theme.durationFast` (`120 ms`) / `Action` state layer |
| Press feedback | 70–120 ms | `Action` spring scale + radius |
| Selection transition | 150–240 ms | `SegmentedControl` / `TabStrip` snappy spring |
| Panel expansion | 220–340 ms | `ExpandableSection` analytical `SpringDynamics` (`k=340`, `ζ=0.94`) |
| Status transition | 160–260 ms | `StatusIndicator` color (`200 ms`), `OperationPanel` (`k=380`, `ζ=0.96`) |
| Dialog entrance | 220–320 ms | `MotionDialog` / `ConfirmationSheet` (`opacity` 220 ms, `scale` 250 ms `OutCubic`) |
| Dialog exit | 140–220 ms | `MotionDialog` / `ConfirmationSheet` (`160 ms` `InCubic`) |

## 4. Layout Anti-Patterns to Avoid

1. **Missing `Layout.preferredWidth: 0`**: Adjacent `Surface` items in a `RowLayout`/`GridLayout` with unequal text expand/collapse identically to raw `QtQuick.Controls.Pane`. Always set `Layout.fillWidth: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0` for equal-share siblings.
2. **Using `parent.availableWidth` inside `Surface`**: Children of `Surface` (`Pane`) are reparented into `contentItem`, which has no `availableWidth` property (`undefined`). Use `parent.width`, `anchors.fill: parent`, or `surfaceId.availableWidth`.
3. **Animating every paragraph character-by-character**: Reserve `ExpressiveText` `"words"`/`"chars"` for short headlines; keep dense lists, forms, and reading prose in `"simple"` mode.

## 5. Manual Physical GPU Validation Checklist

Offscreen software testing verifies builds, layout geometry, accessibility wiring, shader compilation, external consumer integration, ASan/UBSan/LSan, and software fallbacks. On physical GPU hardware (**Hyprland / Wayland**, **AMD Radeon Renoir**, **OpenGL RHI**), manually verify:

1. `LiquidBackdrop` and `ShimmerEffect` corners appear smoothly anti-aliased with no sharp square corner bleed, and wide banners show balanced aurora lobes.
2. `AuroraGlow` fades smoothly to zero opacity at all four quad edges with no visible square clipping seam.
3. `gallery/Main.qml` sidebar badge reports `Renderer: GPU RHI Shaders` and `ShadersPage` reports `aurora.frag.qsb`, `glow.frag.qsb`, `sheen.frag.qsb`.
4. Dark ↔ Light transitions on `WorkspacePage` and `NavigationDemoPage` show crisp `#30123d` / `#ffffff` text on accent buttons and zero banding in `LiquidBackdrop`.
5. `ProgressTrack` renders clearly on both dark and light KPI cards with smooth zero-overshoot fills.
6. VSync frame pacing and mouse/trackpad/touch flick feel on `SpringsPage`, `MorphPage`, and `GesturesPage` across high-refresh displays and fractional scaling (`1.25x`, `1.5x`, `2.0x`).
7. Toggling `Reduce motion` mid-animation immediately halts springs, shimmers, and fades without leaving stuck controls or broken bindings.
8. Keyboard hover/focus ring visibility, resizing, and nested scrolling (`GestureCard` with `allowVertical: false` inside vertical `Flickable`).

**Backend verification status**:
- Software (`QT_QUICK_BACKEND=software`, `offscreen`): **Verified** (35/35 tests, gallery smoke + live-motion screenshots, external consumer).
- OpenGL RHI (Hyprland / Wayland / AMD Renoir): **GPU shader path confirmed active on `672f65e`**; re-verify visual polish (single-line headings, Tile #1–#8 delays, connected Arabic shaping, centered `Open Composer`, `Shaders` readability pill) on the updated SHA.
- Vulkan, Metal, Direct3D 11 RHI: **Unverified** (offline `.qsb` shader targets SPIR-V 100, MSL 12, HLSL 50 compile cleanly).

> **Compositor vs Application Opacity**: All `Theme.qml` surface tokens (`canvas`, `surface`, `surfaceSubtle`, `surfaceElevated`, `surfaceHigh`) are 100% opaque (`alpha = 1.0`). Whole-window translucency on Hyprland comes from compositor window rules (`active_opacity` / `inactive_opacity`), not from Motion theme defaults. When placing text directly over high-intensity `LiquidBackdrop` (`intensity >= 0.45`), pair the text with a subtle opaque/semi-opaque tonal surface (or keep `intensity <= 0.28`) to maintain WCAG `>= 4.5:1` contrast over peak aurora lobes.
