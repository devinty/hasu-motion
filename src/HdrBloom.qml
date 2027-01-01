pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property Item sourceItem: null
    property real threshold: 0.55 // 0..2 linear luminance threshold
    property real softKnee: 0.35 // 0..1 smooth transition knee
    property real intensity: 0.95 // 0..3 bloom strength
    property real radius: 18.0 // 1..64 px bloom spread
    property real exposure: 1.0 // 0.25..3.0 post-exposure multiplier
    property color tintColor: "#ffffff"
    property real tintStrength: 0.0 // 0..1
    property bool toneMap: true // ACES filmic tone mapping
    property bool showSource: true // false = emit bloom halo only
    property bool enabledBloom: true
    property real cornerRadius: Theme.cornerMedium
    property string accessibleLabel: ""

    // Safe clamped mirrors
    readonly property real safeThreshold: isFinite(threshold) ? Math.max(0.0, Math.min(2.0, threshold)) : 0.55
    readonly property real safeSoftKnee: isFinite(softKnee) ? Math.max(0.0, Math.min(1.0, softKnee)) : 0.35
    readonly property real safeIntensity: isFinite(intensity) ? Math.max(0.0, Math.min(3.0, intensity)) : 0.95
    readonly property real safeRadius: isFinite(radius) ? Math.max(1.0, Math.min(64.0, radius)) : 18.0
    readonly property real safeExposure: isFinite(exposure) ? Math.max(0.25, Math.min(3.0, exposure)) : 1.0
    readonly property real safeTintStrength: isFinite(tintStrength) ? Math.max(0.0, Math.min(1.0, tintStrength)) : 0.0
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0.0, cornerRadius) : 0.0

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

    implicitWidth: 240
    implicitHeight: 140

    Accessible.role: Accessible.Graphic
    Accessible.name: accessibleLabel.length > 0 ? accessibleLabel : qsTr("HDR bloom surface")

    // Analytical soft-knee bright-pass twin of assets/bloom.frag
    function extractBrightPass(luminance) {
        if (!enabledBloom || safeIntensity <= 0.0001)
            return 0.0
        var luma = isFinite(luminance) ? Math.max(0.0, luminance) : 0.0
        if (luma <= 0.0001)
            return 0.0
        var knee = safeSoftKnee * Math.max(0.05, safeThreshold)
        var soft = Math.max(0.0, Math.min(2.0 * knee, luma - safeThreshold + knee))
        soft = (soft * soft) / Math.max(4.0 * knee, 0.0001)
        var contrib = Math.max(soft, luma - safeThreshold) / Math.max(luma, 0.0001)
        return Math.max(0.0, luma * contrib)
    }

    // Analytical ACES filmic tone-mapping twin (Narkowicz curve)
    function toneMapAces(value) {
        if (!isFinite(value) || value <= 0.0)
            return 0.0
        var x = value * safeExposure
        if (!toneMap)
            return Math.min(1.0, x)
        var a = 2.51
        var b = 0.03
        var c = 2.43
        var d = 0.59
        var e = 0.14
        return Math.max(0.0, Math.min(1.0, (x * (a * x + b)) / (x * (c * x + d) + e)))
    }

    // Source texture capture (active only on GPU shader path)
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
            property color uTint: Qt.rgba(root.tintColor.r, root.tintColor.g, root.tintColor.b, root.safeTintStrength)
            property vector4d uParams0: Qt.vector4d(root.safeThreshold, root.safeSoftKnee, root.safeIntensity, root.safeRadius)
            property vector4d uParams1: Qt.vector4d(root.safeExposure, root.toneMap ? 1.0 : 0.0, root.showSource ? 1.0 : 0.0, root._safeRadius)
            property vector4d uSize: Qt.vector4d(Math.max(1, root.width), Math.max(1, root.height), root.enabledBloom ? 1.0 : 0.0, 0.0)
            fragmentShader: "qrc:/hasu/motion/bloom.frag.qsb"
            onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
            Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
        }
    }

    // Software fallback: soft concentric radial halo behind live captured source
    Item {
        id: softwareFallback
        anchors.fill: parent
        visible: !root.shaderActive && root.hasSource

        readonly property color haloColor: root.safeTintStrength > 0.01 ? root.tintColor : Theme.accent
        readonly property real haloAlpha: root.enabledBloom
            ? Math.min(0.65, root.safeIntensity * Math.max(0.0, 1.0 - root.safeThreshold * 0.45) * 0.28)
            : 0.0

        Rectangle {
            visible: softwareFallback.haloAlpha > 0.005
            anchors.centerIn: parent
            width: parent.width + root.safeRadius * 1.4
            height: parent.height + root.safeRadius * 1.4
            radius: root._safeRadius + root.safeRadius * 0.7
            color: softwareFallback.haloColor
            opacity: softwareFallback.haloAlpha * 0.55
        }
        Rectangle {
            visible: softwareFallback.haloAlpha > 0.005
            anchors.centerIn: parent
            width: parent.width + root.safeRadius * 0.65
            height: parent.height + root.safeRadius * 0.65
            radius: root._safeRadius + root.safeRadius * 0.35
            color: softwareFallback.haloColor
            opacity: softwareFallback.haloAlpha * 0.85
        }

        ShaderEffectSource {
            anchors.fill: parent
            visible: root.showSource
            sourceItem: root._validSource
            live: softwareFallback.visible && root.showSource && root.hasSource && root.visible && root.opacity > 0.001
            hideSource: false
        }
    }
}
