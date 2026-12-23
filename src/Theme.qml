pragma Singleton
import QtQuick

QtObject {
    id: theme

    // Core reactive configuration (isolated per QML engine)
    property bool dark: true
    property bool reducedMotion: false
    property real motionIntensity: 1.0

    // Theme 2.0 additive configuration (preserves exact Aurora defaults)
    property string profile: "aurora"      // "legacy" | "aurora" | "studio" | "expressive" | "calm" | "highContrast"
    property string density: "comfortable" // "compact" | "comfortable" | "spacious"
    property real fontScale: 1.0           // clamped 0.8..2.0, non-finite defaults to 1.0

    readonly property real safeFontScale: isFinite(fontScale)
        ? Math.max(0.8, Math.min(2.0, fontScale))
        : 1.0

    readonly property string _activeProfile: {
        switch (profile) {
        case "legacy":
        case "aurora":
        case "studio":
        case "expressive":
        case "calm":
        case "highContrast":
            return profile
        default:
            return "aurora"
        }
    }

    readonly property real profileMotionScale: {
        switch (_activeProfile) {
        case "expressive":
            return 1.15
        case "calm":
            return 0.78
        case "studio":
            return 0.92
        case "highContrast":
            return 0.85
        case "legacy":
        case "aurora":
        default:
            return 1.0
        }
    }

    readonly property bool isHighContrast: _activeProfile === "highContrast"

    readonly property real effectiveIntensity: reducedMotion
        ? 0.0
        : Math.max(0.0, Math.min(1.5, isFinite(motionIntensity) ? motionIntensity : 1.0))
    readonly property bool motionEnabled: !reducedMotion && effectiveIntensity > 0.001
    readonly property bool ambientEffectsEnabled: motionEnabled
        && _activeProfile !== "calm"
        && _activeProfile !== "studio"
        && _activeProfile !== "highContrast"

    // Density multiplier and semantic control metrics
    readonly property real densityScale: {
        switch (density) {
        case "compact":
            return 0.82
        case "spacious":
            return 1.22
        case "comfortable":
        default:
            return 1.0
        }
    }
    readonly property int controlHeight: Math.round(density === "compact" ? 36 : (density === "spacious" ? 54 : 44))
    readonly property int compactControlHeight: Math.round(density === "compact" ? 28 : (density === "spacious" ? 40 : 34))
    readonly property int fieldHeight: Math.round(density === "compact" ? 38 : (density === "spacious" ? 52 : 44))
    readonly property int chipHeight: Math.round(density === "compact" ? 26 : (density === "spacious" ? 36 : 30))
    readonly property int rowHeight: Math.round(density === "compact" ? 42 : (density === "spacious" ? 64 : 52))
    readonly property int cardPadding: Math.round(density === "compact" ? 12 : (density === "spacious" ? 24 : 16))
    readonly property int dialogPadding: Math.round(density === "compact" ? 18 : (density === "spacious" ? 32 : 24))
    readonly property int toolbarSpacing: Math.round(density === "compact" ? 6 : (density === "spacious" ? 14 : 10))
    readonly property int itemSpacing: Math.round(density === "compact" ? 8 : (density === "spacious" ? 18 : 12))

    // Palette lookup table per profile and color scheme (all surface tokens are 100% opaque).
    readonly property var _palette: {
        var p = _activeProfile
        if (dark) {
            if (p === "studio") {
                return {
                    canvas: "#12111c", surfaceSubtle: "#171522", surface: "#1c1a29",
                    surfaceElevated: "#252236", surfaceHigh: "#2f2b44", surfaceRecessed: "#0e0d16",
                    ink: "#f6f4fc", inkMuted: "#bbb4cf", inkSupporting: "#a59dbd",
                    accent: "#c99af2", accentFg: "#1f0e2d", accentSoft: "#312446",
                    accentSecondary: "#8cd0c3", accentSecondaryFg: "#0c2521",
                    accentTertiary: "#9ec2f2", accentTertiaryFg: "#0e223d",
                    outline: "#3f3959", outlineStrong: "#8f84b5",
                    scrim: "#b809080f",
                    success: "#86d1a4", successSoft: "#1a3526",
                    warning: "#e8bb72", warningSoft: "#3a2d18",
                    danger: "#ec929f", dangerSoft: "#412028",
                    info: "#86bce8", infoSoft: "#1a2f44"
                }
            }
            if (p === "highContrast") {
                return {
                    canvas: "#09070f", surfaceSubtle: "#0d0b14", surface: "#120f1c",
                    surfaceElevated: "#1b1729", surfaceHigh: "#252038", surfaceRecessed: "#050409",
                    ink: "#ffffff", inkMuted: "#e5def2", inkSupporting: "#d3c9e8",
                    accent: "#f4c4ff", accentFg: "#120519", accentSoft: "#3b204d",
                    accentSecondary: "#a9f0e0", accentSecondaryFg: "#041d1a",
                    accentTertiary: "#b8dcff", accentTertiaryFg: "#071f38",
                    outline: "#8c7eb0", outlineStrong: "#c9bceb",
                    scrim: "#cc000000",
                    success: "#9bf0ba", successSoft: "#10301e",
                    warning: "#ffd98c", warningSoft: "#36260b",
                    danger: "#ffb0bc", dangerSoft: "#3d141c",
                    info: "#a8dcff", infoSoft: "#102840"
                }
            }
            if (p === "calm") {
                return {
                    canvas: "#191724", surfaceSubtle: "#1f1d2e", surface: "#26233a",
                    surfaceElevated: "#2e2a45", surfaceHigh: "#393452", surfaceRecessed: "#14121d",
                    ink: "#ece9f5", inkMuted: "#beb8d1", inkSupporting: "#aba4c2",
                    accent: "#d1b3e8", accentFg: "#251733", accentSoft: "#362a48",
                    accentSecondary: "#9ecbc2", accentSecondaryFg: "#102824",
                    accentTertiary: "#a5c0e0", accentTertiaryFg: "#12243a",
                    outline: "#484263", outlineStrong: "#8b81b0",
                    scrim: "#a80d0b14",
                    success: "#8ecba7", successSoft: "#1f3729",
                    warning: "#e0bc80", warningSoft: "#3a301e",
                    danger: "#e39ca6", dangerSoft: "#3f242a",
                    info: "#95bfe3", infoSoft: "#1f3042"
                }
            }
            // "legacy" | "aurora" | "expressive" (exact original public contract colors)
            return {
                canvas: "#171329", surfaceSubtle: "#201a35", surface: "#29213f",
                surfaceElevated: "#33294d", surfaceHigh: "#3e335c", surfaceRecessed: "#141024",
                ink: "#fff4fd", inkMuted: "#c4b5da", inkSupporting: "#b2a1cc",
                accent: "#e9abfa", accentFg: "#30123d", accentSoft: "#3e2954",
                accentSecondary: "#9fd8cb", accentSecondaryFg: "#0f2925",
                accentTertiary: "#a6cbf7", accentTertiaryFg: "#112845",
                outline: "#4c3e6c", outlineStrong: "#907bc2",
                scrim: "#b00c0916",
                success: "#8dd6aa", successSoft: "#1f3b2c",
                warning: "#ecc079", warningSoft: "#40321b",
                danger: "#f099a6", dangerSoft: "#45232b",
                info: "#8ec5f0", infoSoft: "#1f334a"
            }
        }
        // Light mode palettes
        if (p === "studio") {
            return {
                canvas: "#f4f2f8", surfaceSubtle: "#ebe7f2", surface: "#ffffff",
                surfaceElevated: "#ffffff", surfaceHigh: "#f0ecf7", surfaceRecessed: "#e3dfec",
                ink: "#1a1626", inkMuted: "#514964", inkSupporting: "#5e5673",
                accent: "#5e2f78", accentFg: "#ffffff", accentSoft: "#e7dcf0",
                accentSecondary: "#205f56", accentSecondaryFg: "#ffffff",
                accentTertiary: "#225387", accentTertiaryFg: "#ffffff",
                outline: "#ccc4db", outlineStrong: "#7c7099",
                scrim: "#80151021",
                success: "#1f613e", successSoft: "#daf2e4",
                warning: "#7e5111", warningSoft: "#f8e8c4",
                danger: "#942435", dangerSoft: "#fae0e4",
                info: "#1c5485", infoSoft: "#dbeaf8"
            }
        }
        if (p === "highContrast") {
            return {
                canvas: "#ffffff", surfaceSubtle: "#f5f2fa", surface: "#ffffff",
                surfaceElevated: "#ffffff", surfaceHigh: "#ebe4f5", surfaceRecessed: "#e8e2f0",
                ink: "#0e0918", inkMuted: "#342847", inkSupporting: "#3d3054",
                accent: "#4d1d66", accentFg: "#ffffff", accentSoft: "#e2d0f0",
                accentSecondary: "#124c44", accentSecondaryFg: "#ffffff",
                accentTertiary: "#103f70", accentTertiaryFg: "#ffffff",
                outline: "#6e5d8c", outlineStrong: "#3f2d5e",
                scrim: "#99000000",
                success: "#0f4d2c", successSoft: "#cdeed9",
                warning: "#663c00", warningSoft: "#fae0b0",
                danger: "#7a1022", dangerSoft: "#f8cfd6",
                info: "#0d3e6e", infoSoft: "#cce3f8"
            }
        }
        if (p === "calm") {
            return {
                canvas: "#f5f2fa", surfaceSubtle: "#ede8f5", surface: "#faf8fd",
                surfaceElevated: "#ffffff", surfaceHigh: "#f0ebf7", surfaceRecessed: "#e4deef",
                ink: "#231c33", inkMuted: "#584f6b", inkSupporting: "#635a78",
                accent: "#6c3f82", accentFg: "#ffffff", accentSoft: "#eae0f2",
                accentSecondary: "#2e6b62", accentSecondaryFg: "#ffffff",
                accentTertiary: "#345d87", accentTertiaryFg: "#ffffff",
                outline: "#d3c8e3", outlineStrong: "#8b7da6",
                scrim: "#701b1429",
                success: "#286947", successSoft: "#e0f2e7",
                warning: "#855a1c", warningSoft: "#f7ead0",
                danger: "#943240", dangerSoft: "#f7e2e6",
                info: "#285d8c", infoSoft: "#e0ecf7"
            }
        }
        // "legacy" | "aurora" | "expressive" (exact original public contract colors)
        return {
            canvas: "#f7efff", surfaceSubtle: "#efe5fb", surface: "#ffffff",
            surfaceElevated: "#ffffff", surfaceHigh: "#f3ebff", surfaceRecessed: "#e9ddf7",
            ink: "#211633", inkMuted: "#5c4e72", inkSupporting: "#64567b",
            accent: "#713586", accentFg: "#ffffff", accentSoft: "#ebd8f7",
            accentSecondary: "#256d63", accentSecondaryFg: "#ffffff",
            accentTertiary: "#255d96", accentTertiaryFg: "#ffffff",
            outline: "#d6c4ea", outlineStrong: "#977dba",
            scrim: "#781b122c",
            success: "#246b45", successSoft: "#dff5e7",
            warning: "#8b5a14", warningSoft: "#faeccc",
            danger: "#9e2b3c", dangerSoft: "#fce2e6",
            info: "#1f5e94", infoSoft: "#dfeefb"
        }
    }

    // Core surface and ink tokens (public contract)
    readonly property color canvas: _palette.canvas
    readonly property color background: canvas
    readonly property color surface: _palette.surface
    readonly property color ink: _palette.ink
    readonly property color accent: _palette.accent
    // Workaround for Qt 6.8 QML bug: `readonly property color onAccent: ...` evaluates
    // to `#000000` (signal-handler name collision with `accent`). Aliasing avoids it while
    // keeping the exact `readonly` public contract.
    readonly property color _accentFg: _palette.accentFg
    readonly property color _accentSecondaryFg: _palette.accentSecondaryFg
    readonly property color _accentTertiaryFg: _palette.accentTertiaryFg
    readonly property alias onAccent: theme._accentFg
    readonly property alias onAccentSecondary: theme._accentSecondaryFg
    readonly property alias onAccentTertiary: theme._accentTertiaryFg

    // Extended expressive tonal & semantic surface tokens
    readonly property color surfaceSubtle: _palette.surfaceSubtle
    readonly property color surfaceElevated: _palette.surfaceElevated
    readonly property color surfaceHigh: _palette.surfaceHigh
    readonly property color surfaceRecessed: _palette.surfaceRecessed
    readonly property color surfaceSelected: accentSoft
    readonly property color surfaceInteractive: surfaceElevated
    readonly property color surfaceFloating: surfaceElevated
    readonly property color surfaceModal: surfaceElevated
    readonly property color surfaceNavigation: surfaceSubtle
    readonly property color surfaceDisabled: surfaceSubtle

    // Foreground roles
    readonly property color inkMuted: _palette.inkMuted
    readonly property color inkSecondary: _palette.inkMuted
    readonly property color inkSupporting: _palette.inkSupporting
    readonly property color inkPlaceholder: _palette.inkMuted
    readonly property color inkDisabled: Qt.rgba(inkMuted.r, inkMuted.g, inkMuted.b, 0.58)
    readonly property color inkInverse: dark ? "#211633" : "#fff4fd"
    readonly property color inkAccent: accent

    // Accent & semantic tokens
    readonly property color accentSoft: _palette.accentSoft
    readonly property color accentSecondary: _palette.accentSecondary
    readonly property color accentTertiary: _palette.accentTertiary
    readonly property color outline: _palette.outline
    readonly property color outlineStrong: _palette.outlineStrong
    readonly property color scrim: _palette.scrim
    readonly property color success: _palette.success
    readonly property color successSoft: _palette.successSoft
    readonly property color warning: _palette.warning
    readonly property color warningSoft: _palette.warningSoft
    readonly property color danger: _palette.danger
    readonly property color dangerSoft: _palette.dangerSoft
    readonly property color info: _palette.info
    readonly property color infoSoft: _palette.infoSoft
    readonly property color neutral: inkMuted
    readonly property color neutralSoft: surfaceHigh

    // Interaction layer roles
    readonly property color hoverLayer: Qt.rgba(accent.r, accent.g, accent.b, dark ? 0.10 : 0.07)
    readonly property color pressLayer: Qt.rgba(accent.r, accent.g, accent.b, dark ? 0.18 : 0.13)
    readonly property color selectionLayer: accentSoft
    readonly property color focusIndicator: accent
    readonly property color activeOutline: accent
    readonly property color inactiveOutline: outlineStrong
    readonly property color divider: outline
    readonly property color dragIndicator: outlineStrong
    readonly property color dropIndicator: accent

    // Layout & spacing scale (preserves all legacy tokens)
    readonly property int unit: 8
    readonly property int corner: 32
    readonly property int space2xs: 2
    readonly property int spaceXs: 4
    readonly property int spaceSm: 8
    readonly property int spaceSmMd: 12
    readonly property int spaceMd: 16
    readonly property int spaceMdLg: 20
    readonly property int spaceLg: 24
    readonly property int spaceXl: 32
    readonly property int space2xl: 40
    readonly property int space3xl: 48
    readonly property int space4xl: 64

    // Shape hierarchy (preserves all legacy corner tokens)
    readonly property int cornerXs: 6
    readonly property int cornerSm: 10
    readonly property int cornerSmall: 12
    readonly property int cornerMd: 16
    readonly property int cornerMedium: 20
    readonly property int cornerLg: 24
    readonly property int cornerLarge: 32
    readonly property int cornerXl: 36
    readonly property int cornerPill: 999
    readonly property int cornerFull: 999

    // Legacy typography scale (exact existing sizes at fontScale === 1.0)
    readonly property int displaySize: scaledFontSize(40)
    readonly property int headlineSize: scaledFontSize(28)
    readonly property int titleSize: scaledFontSize(20)
    readonly property int bodySize: scaledFontSize(15)
    readonly property int labelSize: scaledFontSize(13)
    readonly property int captionSize: scaledFontSize(12)

    // Extended Theme 2.0 typography role scale
    readonly property int displayLargeSize: scaledFontSize(44)
    readonly property int displayMediumSize: scaledFontSize(38)
    readonly property int displaySmallSize: scaledFontSize(34)
    readonly property int headlineLargeSize: scaledFontSize(32)
    readonly property int headlineMediumSize: scaledFontSize(28)
    readonly property int headlineSmallSize: scaledFontSize(24)
    readonly property int titleLargeSize: scaledFontSize(22)
    readonly property int titleMediumSize: scaledFontSize(18)
    readonly property int titleSmallSize: scaledFontSize(16)
    readonly property int bodyLargeSize: scaledFontSize(17)
    readonly property int bodyMediumSize: scaledFontSize(15)
    readonly property int bodySmallSize: scaledFontSize(14)
    readonly property int labelLargeSize: scaledFontSize(14)
    readonly property int labelMediumSize: scaledFontSize(13)
    readonly property int monoSize: scaledFontSize(13)
    readonly property string monoFontFamily: "monospace"
    readonly property real lineHeightTight: 1.15
    readonly property real lineHeightNormal: 1.35
    readonly property real lineHeightRelaxed: 1.55

    // Semantic motion timing & focus tokens
    readonly property int durationFast: 120
    readonly property int durationMedium: 220
    readonly property int durationSlow: 360
    readonly property int themeTransitionMs: 200
    readonly property int focusStrokeWidth: isHighContrast ? 3 : 2
    readonly property int focusOutset: 3

    function scaledFontSize(basePx) {
        if (!isFinite(basePx) || basePx <= 0)
            return 12
        return Math.max(9, Math.round(basePx * safeFontScale))
    }

    function scaledSpace(basePx) {
        if (!isFinite(basePx) || basePx <= 0)
            return 0
        return Math.max(0, Math.round(basePx * densityScale))
    }

    function scaledRadius(basePx) {
        if (!isFinite(basePx) || basePx <= 0)
            return 0
        return Math.max(0, Math.round(basePx))
    }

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

    function motionPolicyParams(policyName) {
        if (!motionEnabled)
            return { stiffness: 0, dampingRatio: 1.0, springPreset: "crisp", durationMs: 0 }
        switch (policyName) {
        case "micro":
            return { stiffness: 560 * profileMotionScale, dampingRatio: 0.88, springPreset: "crisp", durationMs: scaledDuration(110) }
        case "selection":
            return { stiffness: 460 * profileMotionScale, dampingRatio: 0.86, springPreset: "snappy", durationMs: scaledDuration(150) }
        case "navigation":
            return { stiffness: 390 * profileMotionScale, dampingRatio: 0.82, springPreset: "snappy", durationMs: scaledDuration(220) }
        case "morph":
            return { stiffness: 320 * profileMotionScale, dampingRatio: 0.74, springPreset: "expressive", durationMs: scaledDuration(260) }
        case "gesture":
            return { stiffness: 280 * profileMotionScale, dampingRatio: 0.68, springPreset: "expressive", durationMs: scaledDuration(280) }
        case "dialog":
            return { stiffness: 420 * profileMotionScale, dampingRatio: 0.85, springPreset: "snappy", durationMs: scaledDuration(200) }
        case "progress":
            return { stiffness: 300 * profileMotionScale, dampingRatio: 1.0, springPreset: "crisp", durationMs: scaledDuration(240) }
        case "decorative":
        default:
            return { stiffness: 180 * profileMotionScale, dampingRatio: 0.72, springPreset: "gentle", durationMs: scaledDuration(360) }
        }
    }

    function scaledSpring(baseSpring, baseDamping) {
        if (!motionEnabled || !isFinite(baseSpring) || !isFinite(baseDamping) || baseSpring <= 0)
            return { spring: 0, damping: 1 }
        var clampedDamping = Math.max(0.05, Math.min(1.0, baseDamping))
        var intensity = Math.max(0.0, Math.min(1.5, effectiveIntensity * profileMotionScale))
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
        var intensity = Math.max(0.0, Math.min(1.5, effectiveIntensity * profileMotionScale))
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
