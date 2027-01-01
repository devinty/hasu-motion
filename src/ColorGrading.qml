pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    readonly property var _presets: ({
        neutral: {
            exposure: 0.0, temperature: 0.0, tint: 0.0, contrast: 1.0,
            saturation: 1.0, vibrance: 0.0,
            liftColor: "#808080", gammaColor: "#808080", gainColor: "#808080",
            toneCurve: "none", vignette: 0.0, grain: 0.0
        },
        cinematic: {
            exposure: 0.05, temperature: -0.08, tint: 0.02, contrast: 1.18,
            saturation: 0.96, vibrance: 0.22,
            liftColor: "#628594", gammaColor: "#807f7d", gainColor: "#9c876c",
            toneCurve: "aces", vignette: 0.38, grain: 0.03
        },
        vintage: {
            exposure: 0.12, temperature: 0.28, tint: 0.06, contrast: 0.92,
            saturation: 0.78, vibrance: -0.10,
            liftColor: "#928070", gammaColor: "#8a8274", gainColor: "#9e8e74",
            toneCurve: "filmic", vignette: 0.45, grain: 0.06
        },
        cyberpunk: {
            exposure: 0.10, temperature: -0.22, tint: 0.28, contrast: 1.28,
            saturation: 1.22, vibrance: 0.35,
            liftColor: "#5880a0", gammaColor: "#8d7598", gainColor: "#aa6ea2",
            toneCurve: "aces", vignette: 0.35, grain: 0.025
        },
        noir: {
            exposure: -0.08, temperature: 0.0, tint: 0.0, contrast: 1.42,
            saturation: 0.0, vibrance: 0.0,
            liftColor: "#787878", gammaColor: "#7c7c7c", gainColor: "#8c8c8c",
            toneCurve: "filmic", vignette: 0.55, grain: 0.055
        },
        goldenHour: {
            exposure: 0.15, temperature: 0.42, tint: -0.04, contrast: 1.08,
            saturation: 1.08, vibrance: 0.25,
            liftColor: "#887c72", gammaColor: "#8e8270", gainColor: "#a68e68",
            toneCurve: "aces", vignette: 0.22, grain: 0.015
        },
        nordic: {
            exposure: 0.04, temperature: -0.30, tint: -0.06, contrast: 1.10,
            saturation: 0.74, vibrance: 0.05,
            liftColor: "#6e7e90", gammaColor: "#7a828c", gainColor: "#8c96a0",
            toneCurve: "aces", vignette: 0.26, grain: 0.02
        }
    })

    readonly property var presetNames: [
        "neutral",
        "cinematic",
        "vintage",
        "cyberpunk",
        "noir",
        "goldenHour",
        "nordic"
    ]

    property Item sourceItem: null
    property string preset: ""
    readonly property var _presetDef: preset.length > 0 && _presets.hasOwnProperty(preset) ? _presets[preset] : null

    // Color grading parameters
    property real exposure: _presetDef ? _presetDef.exposure : 0.0 // -3..3 EV
    property real temperature: _presetDef ? _presetDef.temperature : 0.0 // -1..1
    property real tint: _presetDef ? _presetDef.tint : 0.0 // -1..1
    property real contrast: _presetDef ? _presetDef.contrast : 1.0 // 0.25..2.5
    property real saturation: _presetDef ? _presetDef.saturation : 1.0 // 0..2.0
    property real vibrance: _presetDef ? _presetDef.vibrance : 0.0 // -1..1
    property color liftColor: _presetDef ? _presetDef.liftColor : "#808080"
    property color gammaColor: _presetDef ? _presetDef.gammaColor : "#808080"
    property color gainColor: _presetDef ? _presetDef.gainColor : "#808080"
    property real gradeStrength: 1.0 // 0..1
    property string toneCurve: _presetDef ? _presetDef.toneCurve : "none" // "none" | "aces" | "filmic"
    property real vignette: _presetDef ? _presetDef.vignette : 0.0 // 0..1
    property real grain: _presetDef ? _presetDef.grain : 0.0 // 0..0.25
    property real splitPosition: 1.0 // 0..1 A/B wipe compare
    property bool enabledGrade: true
    property real cornerRadius: Theme.cornerMedium
    property string accessibleLabel: ""

    // Safe clamped mirrors
    readonly property real safeExposure: isFinite(exposure) ? Math.max(-3.0, Math.min(3.0, exposure)) : 0.0
    readonly property real safeTemperature: isFinite(temperature) ? Math.max(-1.0, Math.min(1.0, temperature)) : 0.0
    readonly property real safeTint: isFinite(tint) ? Math.max(-1.0, Math.min(1.0, tint)) : 0.0
    readonly property real safeContrast: isFinite(contrast) ? Math.max(0.25, Math.min(2.5, contrast)) : 1.0
    readonly property real safeSaturation: isFinite(saturation) ? Math.max(0.0, Math.min(2.0, saturation)) : 1.0
    readonly property real safeVibrance: isFinite(vibrance) ? Math.max(-1.0, Math.min(1.0, vibrance)) : 0.0
    readonly property real safeGradeStrength: isFinite(gradeStrength) ? Math.max(0.0, Math.min(1.0, gradeStrength)) : 1.0
    readonly property real safeVignette: isFinite(vignette) ? Math.max(0.0, Math.min(1.0, vignette)) : 0.0
    readonly property real safeGrain: isFinite(grain) ? Math.max(0.0, Math.min(0.25, grain)) : 0.0
    readonly property real safeSplitPosition: isFinite(splitPosition) ? Math.max(0.0, Math.min(1.0, splitPosition)) : 1.0
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0.0, cornerRadius) : 0.0
    readonly property int _curveInt: toneCurve === "filmic" ? 2 : (toneCurve === "aces" ? 1 : 0)

    // Self-reference guard prevents recursive ShaderEffectSource capture loops
    readonly property Item _validSource: (sourceItem !== null && sourceItem !== root) ? sourceItem : null
    readonly property bool hasSource: _validSource !== null

    readonly property bool shaderSupported: GraphicsInfo.api !== GraphicsInfo.Software
        && GraphicsInfo.api !== GraphicsInfo.Null
        && GraphicsInfo.api !== GraphicsInfo.NullRhi
        && GraphicsInfo.api !== GraphicsInfo.Unknown

    property bool _shaderError: false
    readonly property bool shaderActive: shaderLoader.active
        && shaderLoader.status === Loader.Ready
        && shaderLoader.item !== null
        && !_shaderError

    implicitWidth: 280
    implicitHeight: 160

    Accessible.role: Accessible.Graphic
    Accessible.name: accessibleLabel.length > 0
        ? accessibleLabel
        : (preset.length > 0 ? qsTr("Color grading: %1").arg(preset) : qsTr("Color grading surface"))

    function presetData(name) {
        if (typeof name !== "string" || !_presets.hasOwnProperty(name))
            return null
        var p = _presets[name]
        return {
            name: name,
            exposure: p.exposure,
            temperature: p.temperature,
            tint: p.tint,
            contrast: p.contrast,
            saturation: p.saturation,
            vibrance: p.vibrance,
            liftColor: p.liftColor,
            gammaColor: p.gammaColor,
            gainColor: p.gainColor,
            toneCurve: p.toneCurve,
            vignette: p.vignette,
            grain: p.grain
        }
    }

    function applyPreset(name) {
        if (typeof name !== "string" || !_presets.hasOwnProperty(name))
            return false
        preset = name
        exposure = Qt.binding(function() { return root._presetDef ? root._presetDef.exposure : 0.0 })
        temperature = Qt.binding(function() { return root._presetDef ? root._presetDef.temperature : 0.0 })
        tint = Qt.binding(function() { return root._presetDef ? root._presetDef.tint : 0.0 })
        contrast = Qt.binding(function() { return root._presetDef ? root._presetDef.contrast : 1.0 })
        saturation = Qt.binding(function() { return root._presetDef ? root._presetDef.saturation : 1.0 })
        vibrance = Qt.binding(function() { return root._presetDef ? root._presetDef.vibrance : 0.0 })
        liftColor = Qt.binding(function() { return root._presetDef ? root._presetDef.liftColor : "#808080" })
        gammaColor = Qt.binding(function() { return root._presetDef ? root._presetDef.gammaColor : "#808080" })
        gainColor = Qt.binding(function() { return root._presetDef ? root._presetDef.gainColor : "#808080" })
        toneCurve = Qt.binding(function() { return root._presetDef ? root._presetDef.toneCurve : "none" })
        vignette = Qt.binding(function() { return root._presetDef ? root._presetDef.vignette : 0.0 })
        grain = Qt.binding(function() { return root._presetDef ? root._presetDef.grain : 0.0 })
        return true
    }

    // Analytical CPU twin matching assets/colorgrade.frag core pipeline (sRGB in/out)
    function evaluateGrade(inR, inG, inB) {
        var or = isFinite(inR) ? Math.max(0.0, Math.min(1.0, inR)) : 0.0
        var og = isFinite(inG) ? Math.max(0.0, Math.min(1.0, inG)) : 0.0
        var ob = isFinite(inB) ? Math.max(0.0, Math.min(1.0, inB)) : 0.0

        if (!enabledGrade || safeGradeStrength <= 0.001)
            return { r: or, g: og, b: ob }

        var r = Math.pow(or, 2.2)
        var g = Math.pow(og, 2.2)
        var b = Math.pow(ob, 2.2)

        // 1. Exposure
        var ev = Math.pow(2.0, safeExposure)
        r *= ev; g *= ev; b *= ev

        // 2. White balance
        r = Math.max(0.0, r * (1.0 + safeTemperature * 0.28 + safeTint * 0.10))
        g = Math.max(0.0, g * (1.0 - safeTint * 0.16))
        b = Math.max(0.0, b * (1.0 - safeTemperature * 0.28 + safeTint * 0.10))

        // 3. Contrast around mid-gray 0.18
        r = Math.max(0.0, (r - 0.18) * safeContrast + 0.18)
        g = Math.max(0.0, (g - 0.18) * safeContrast + 0.18)
        b = Math.max(0.0, (b - 0.18) * safeContrast + 0.18)

        // 4. Saturation & vibrance
        var lum = r * 0.2126 + g * 0.7152 + b * 0.0722
        var maxC = Math.max(r, Math.max(g, b))
        var minC = Math.min(r, Math.min(g, b))
        var vibScale = Math.max(0.0, 1.0 + safeVibrance * (1.0 - Math.min(1.0, maxC - minC)))
        var satScale = safeSaturation * vibScale
        r = Math.max(0.0, lum + (r - lum) * satScale)
        g = Math.max(0.0, lum + (g - lum) * satScale)
        b = Math.max(0.0, lum + (b - lum) * satScale)

        // 5. Tone curve
        if (_curveInt === 1) {
            var applyAces = function(x) { return Math.max(0.0, Math.min(1.0, (x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14))) }
            r = applyAces(r); g = applyAces(g); b = applyAces(b)
        } else if (_curveInt === 2) {
            var applyFilmic = function(x) {
                var v = Math.max(0.0, x - 0.004)
                return Math.max(0.0, Math.min(1.0, (v * (6.2 * v + 0.5)) / (v * (6.2 * v + 1.7) + 0.06)))
            }
            r = applyFilmic(r); g = applyFilmic(g); b = applyFilmic(b)
        }

        var gr = Math.pow(Math.max(0.0, Math.min(1.0, r)), 1.0 / 2.2)
        var gg = Math.pow(Math.max(0.0, Math.min(1.0, g)), 1.0 / 2.2)
        var gb = Math.pow(Math.max(0.0, Math.min(1.0, b)), 1.0 / 2.2)

        return {
            r: or + (gr - or) * safeGradeStrength,
            g: og + (gg - og) * safeGradeStrength,
            b: ob + (gb - ob) * safeGradeStrength
        }
    }

    // Source capture (active only on GPU shader path)
    ShaderEffectSource {
        id: sourceCapture
        anchors.fill: parent
        visible: false
        sourceItem: root.shaderActive ? root._validSource : null
        live: root.shaderActive && root.hasSource && root.visible && root.opacity > 0.001 && root.width > 0 && root.height > 0
        hideSource: false
        mipmap: false
        smooth: true
    }

    // GPU shader path
    Loader {
        id: shaderLoader
        anchors.fill: parent
        active: root.shaderSupported && root.hasSource
        onActiveChanged: {
            if (!active)
                root._shaderError = false
        }
        sourceComponent: ShaderEffect {
            id: fx
            property var uSource: sourceCapture
            property color uLift: root.liftColor
            property color uGamma: root.gammaColor
            property color uGain: root.gainColor
            property vector4d uParams0: Qt.vector4d(root.safeExposure, root.safeTemperature, root.safeTint, root.safeContrast)
            property vector4d uParams1: Qt.vector4d(root.safeSaturation, root.safeVibrance, root.safeGradeStrength, root._curveInt)
            property vector4d uParams2: Qt.vector4d(root.safeVignette, root.safeGrain, root.safeSplitPosition, root.enabledGrade ? 1.0 : 0.0)
            property vector4d uSize: Qt.vector4d(Math.max(1, root.width), Math.max(1, root.height), root._safeRadius, 0.0)
            fragmentShader: "qrc:/hasu/motion/colorgrade.frag.qsb"
            onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
            Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
        }
    }

    // Software fallback: live source capture + clipped color-wash & vignette approximation respecting splitPosition
    Item {
        id: softwareFallback
        anchors.fill: parent
        visible: !root.shaderActive && root.hasSource
        clip: true

        ShaderEffectSource {
            anchors.fill: parent
            sourceItem: root._validSource
            live: softwareFallback.visible && root.hasSource && root.visible && root.opacity > 0.001
            hideSource: false
        }

        // Clipped graded tint region (left side of splitPosition)
        Item {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            width: parent.width * root.safeSplitPosition
            visible: root.enabledGrade && root.safeGradeStrength > 0.005
            clip: true

            Rectangle {
                width: softwareFallback.width
                height: softwareFallback.height
                radius: root._safeRadius
                color: root.safeTemperature >= 0
                    ? Qt.rgba(1.0, 0.65, 0.25, Math.min(0.42, root.safeTemperature * 0.40 * root.safeGradeStrength))
                    : Qt.rgba(0.25, 0.62, 1.0, Math.min(0.42, -root.safeTemperature * 0.40 * root.safeGradeStrength))
            }
            Rectangle {
                width: softwareFallback.width
                height: softwareFallback.height
                radius: root._safeRadius
                visible: root.safeSaturation < 0.25
                color: "#7f7f7f"
                opacity: (1.0 - root.safeSaturation * 4.0) * 0.35 * root.safeGradeStrength
            }
            Rectangle {
                width: softwareFallback.width
                height: softwareFallback.height
                radius: root._safeRadius
                visible: root.safeVignette > 0.01
                color: "transparent"
                border.width: Math.max(4, Math.min(width, height) * 0.14 * root.safeVignette)
                border.color: Qt.rgba(0, 0, 0, root.safeVignette * 0.48 * root.safeGradeStrength)
            }
        }

        // A/B split divider line
        Rectangle {
            visible: root.enabledGrade && root.safeSplitPosition > 0.01 && root.safeSplitPosition < 0.99
            x: parent.width * root.safeSplitPosition - 0.5
            width: 1
            height: parent.height
            color: "#ffffff"
            opacity: 0.85
        }
    }
}
