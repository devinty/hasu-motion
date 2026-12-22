pragma Singleton
import QtQuick

QtObject {
    id: theme

    property bool dark: true
    property bool reducedMotion: false
    property real motionIntensity: 1.0

    readonly property real effectiveIntensity: reducedMotion
        ? 0.0
        : Math.max(0.0, Math.min(1.5, isFinite(motionIntensity) ? motionIntensity : 1.0))
    readonly property bool motionEnabled: !reducedMotion && effectiveIntensity > 0.001

    // Core surface and ink tokens (public contract)
    readonly property color canvas: dark ? "#171329" : "#f7efff"
    readonly property color surface: dark ? "#29213f" : "#ffffff"
    readonly property color ink: dark ? "#fff4fd" : "#211633"
    readonly property color accent: dark ? "#e9abfa" : "#713586"
    // Workaround for Qt 6.8 QML bug: `readonly property color onAccent: ...` evaluates
    // to `#000000` (signal-handler name collision with `accent`). Aliasing avoids it while
    // keeping the exact `readonly` public contract.
    readonly property color _accentFg: dark ? "#30123d" : "#ffffff"
    readonly property color _accentSecondaryFg: dark ? "#0f2925" : "#ffffff"
    readonly property alias onAccent: theme._accentFg
    readonly property alias onAccentSecondary: theme._accentSecondaryFg

    // Extended expressive tonal & semantic tokens
    readonly property color surfaceSubtle: dark ? "#201a35" : "#efe5fb"
    readonly property color surfaceElevated: dark ? "#33294d" : "#ffffff"
    readonly property color surfaceHigh: dark ? "#3e335c" : "#f3ebff"
    readonly property color inkMuted: dark ? "#c4b5da" : "#5c4e72"
    readonly property color accentSoft: dark ? "#3e2954" : "#ebd8f7"
    readonly property color accentSecondary: dark ? "#9fd8cb" : "#256d63"
    readonly property color outline: dark ? "#4c3e6c" : "#d6c4ea"
    readonly property color outlineStrong: dark ? "#907bc2" : "#977dba"
    readonly property color scrim: dark ? "#b00c0916" : "#781b122c"
    readonly property color success: dark ? "#8dd6aa" : "#246b45"
    readonly property color warning: dark ? "#ecc079" : "#8b5a14"
    readonly property color danger: dark ? "#f099a6" : "#9e2b3c"

    // Layout & geometry tokens
    readonly property int unit: 8
    readonly property int corner: 32
    readonly property int spaceXs: 4
    readonly property int spaceSm: 8
    readonly property int spaceMd: 16
    readonly property int spaceLg: 24
    readonly property int spaceXl: 32
    readonly property int cornerSmall: 12
    readonly property int cornerMedium: 20
    readonly property int cornerLarge: 32
    readonly property int cornerPill: 999

    // Typography scale
    readonly property int displaySize: 40
    readonly property int headlineSize: 28
    readonly property int titleSize: 20
    readonly property int bodySize: 15
    readonly property int labelSize: 13
    readonly property int captionSize: 12

    // Semantic motion timing & focus tokens (additive)
    readonly property int durationFast: 120
    readonly property int durationMedium: 220
    readonly property int durationSlow: 360
    readonly property int themeTransitionMs: 200
    readonly property int focusStrokeWidth: 2
    readonly property int focusOutset: 3

    // Semantic badge/status palette helpers (high-contrast dark/light pairings)
    readonly property color successSoft: dark ? "#1f3b2c" : "#dff5e7"
    readonly property color warningSoft: dark ? "#40321b" : "#faeccc"
    readonly property color dangerSoft: dark ? "#45232b" : "#fce2e6"
    readonly property color info: dark ? "#8ec5f0" : "#1f5e94"
    readonly property color infoSoft: dark ? "#1f334a" : "#dfeefb"

    function springPresetParams(presetName) {
        switch (presetName) {
        case "snappy":
            return { spring: 6.5, damping: 0.48 }
        case "bouncy":
            return { spring: 4.8, damping: 0.24 }
        case "gentle":
            return { spring: 2.8, damping: 0.62 }
        case "crisp":
            return { spring: 8.0, damping: 0.72 }
        case "expressive":
        default:
            return { spring: 4.2, damping: 0.34 }
        }
    }

    function scaledSpring(baseSpring, baseDamping) {
        if (!motionEnabled || !isFinite(baseSpring) || !isFinite(baseDamping) || baseSpring <= 0)
            return { spring: 0, damping: 1 }
        var clampedDamping = Math.max(0.05, Math.min(1.0, baseDamping))
        var intensity = effectiveIntensity
        if (Math.abs(intensity - 1.0) < 0.001)
            return { spring: baseSpring, damping: clampedDamping }
        if (intensity < 1.0) {
            return {
                spring: Math.max(1.5, baseSpring * (0.72 + 0.28 * intensity)),
                damping: Math.min(0.95, clampedDamping + (0.85 - clampedDamping) * (1.0 - intensity))
            }
        }
        var boost = intensity - 1.0
        return {
            spring: baseSpring * (1.0 + 0.35 * boost),
            damping: Math.max(0.18, clampedDamping * (1.0 - 0.28 * boost))
        }
    }

    function dynamicsPresetParams(presetName) {
        var baseStiffness = 260
        var baseDamping = 0.62
        switch (presetName) {
        case "snappy":
            baseStiffness = 420
            baseDamping = 0.78
            break
        case "bouncy":
            baseStiffness = 300
            baseDamping = 0.45
            break
        case "gentle":
            baseStiffness = 160
            baseDamping = 0.86
            break
        case "crisp":
            baseStiffness = 520
            baseDamping = 0.92
            break
        case "expressive":
        default:
            baseStiffness = 260
            baseDamping = 0.62
            break
        }
        if (!motionEnabled)
            return { stiffness: 0, dampingRatio: 1.0 }
        var intensity = effectiveIntensity
        if (Math.abs(intensity - 1.0) < 0.001)
            return { stiffness: baseStiffness, dampingRatio: baseDamping }
        if (intensity < 1.0) {
            return {
                stiffness: baseStiffness * (0.7 + 0.3 * intensity),
                dampingRatio: Math.min(0.98, baseDamping + (0.95 - baseDamping) * (1.0 - intensity))
            }
        }
        var boost = intensity - 1.0
        return {
            stiffness: baseStiffness * (1.0 + 0.3 * boost),
            dampingRatio: Math.max(0.32, baseDamping * (1.0 - 0.25 * boost))
        }
    }

    function scaledDuration(ms) {
        if (!motionEnabled || !isFinite(ms) || ms <= 0)
            return 0
        return Math.max(16, Math.round(ms / (0.65 + 0.35 * effectiveIntensity)))
    }

    function staggerDelay(index, stepMs) {
        if (!motionEnabled || !isFinite(index))
            return 0
        var step = (stepMs !== undefined && isFinite(stepMs)) ? stepMs : 45
        if (step <= 0)
            return 0
        var clampedIndex = Math.min(Math.max(0, index), 14)
        return clampedIndex * Math.round(step * (0.55 + 0.45 * effectiveIntensity))
    }
}
