pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property Item sourceItem: null
    property string direction: "bottom" // "bottom" | "top" | "left" | "right"
    property real reflectivity: 0.48 // 0..1
    property real roughness: 0.18 // 0..1
    property real fadeExponent: 1.6 // 0.2..6.0
    property real fadeLength: 0.85 // 0.05..1.0
    property real seamOpacity: 0.18 // 0..1
    property color tintColor: Theme.surfaceRecessed
    property real tintStrength: 0.18 // 0..1
    property real rippleAmplitude: 0.0 // 0..1 (static by default = zero idle CPU)
    property real rippleFrequency: 8.0 // 1..24
    property real speed: 1.0 // 0..10
    property real cornerRadius: Theme.cornerMedium
    property bool paused: false
    property string accessibleLabel: ""

    // Safe clamped mirrors
    readonly property real safeReflectivity: isFinite(reflectivity) ? Math.max(0.0, Math.min(1.0, reflectivity)) : 0.48
    readonly property real safeRoughness: isFinite(roughness) ? Math.max(0.0, Math.min(1.0, roughness)) : 0.18
    readonly property real safeFadeExponent: isFinite(fadeExponent) ? Math.max(0.2, Math.min(6.0, fadeExponent)) : 1.6
    readonly property real safeFadeLength: isFinite(fadeLength) ? Math.max(0.05, Math.min(1.0, fadeLength)) : 0.85
    readonly property real safeSeamOpacity: isFinite(seamOpacity) ? Math.max(0.0, Math.min(1.0, seamOpacity)) : 0.18
    readonly property real safeTintStrength: isFinite(tintStrength) ? Math.max(0.0, Math.min(1.0, tintStrength)) : 0.18
    readonly property real safeRipple: isFinite(rippleAmplitude) ? Math.max(0.0, Math.min(1.0, rippleAmplitude)) : 0.0
    readonly property real safeRippleFrequency: isFinite(rippleFrequency) ? Math.max(1.0, Math.min(24.0, rippleFrequency)) : 8.0
    readonly property real safeSpeed: isFinite(speed) ? Math.max(0.0, Math.min(10.0, speed)) : 1.0
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0.0, cornerRadius) : 0.0

    readonly property int _dirInt: {
        switch (direction) {
        case "top":
            return 1
        case "left":
            return 2
        case "right":
            return 3
        case "bottom":
        default:
            return 0
        }
    }
    readonly property bool _horizontal: _dirInt >= 2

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

    property real _time: 0.0
    readonly property real time: _time
    readonly property bool animating: !paused
        && hasSource
        && safeRipple > 0.001
        && safeSpeed > 0.0001
        && Theme.motionEnabled
        && visible
        && opacity > 0.001
        && width > 0
        && height > 0

    implicitWidth: 240
    implicitHeight: 120

    Accessible.role: Accessible.Graphic
    Accessible.name: accessibleLabel.length > 0 ? accessibleLabel : qsTr("Planar reflection (%1)").arg(direction)

    // CPU twin of shader fade/Fresnel falloff for introspection & tests
    function evaluateReflectivity(distanceFraction) {
        if (safeReflectivity <= 0.0001)
            return 0.0
        var d = isFinite(distanceFraction) ? Math.max(0.0, Math.min(1.0, distanceFraction)) : 1.0
        if (d >= safeFadeLength)
            return 0.0
        var fadeT = Math.max(0.0, Math.min(1.0, d / safeFadeLength))
        var fade = Math.pow(Math.max(0.0, 1.0 - fadeT), safeFadeExponent)
        var fresnelBoost = 1.0 - 0.28 * safeRoughness
        return Math.max(0.0, Math.min(1.0, safeReflectivity * fade * fresnelBoost))
    }

    FrameAnimation {
        running: root.animating
        onTriggered: {
            var dt = Math.min(Math.max(0.0, frameTime), 0.05)
            var period = 200.0 * Math.PI
            var next = root._time + dt * root.safeSpeed * (0.4 + 0.6 * Theme.effectiveIntensity)
            root._time = ((next % period) + period) % period
        }
    }

    // Shared source capture (active only when GPU shader path is running)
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
            property vector4d uParams0: Qt.vector4d(root.safeReflectivity, root.safeRoughness, root.safeFadeExponent, root.safeFadeLength)
            property vector4d uParams1: Qt.vector4d(root._dirInt, root._safeRadius, root.safeSeamOpacity, root._time)
            property vector4d uParams2: Qt.vector4d(root.safeRipple, root.safeRippleFrequency, Math.max(1, root.width), Math.max(1, root.height))
            fragmentShader: "qrc:/hasu/motion/reflection.frag.qsb"
            onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
            Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
        }
    }

    // Software fallback: flipped mirrored reflection + smooth fade gradient & contact seam line
    Item {
        id: softwareFallback
        anchors.fill: parent
        visible: !root.shaderActive && root.hasSource
        clip: true

        Item {
            anchors.fill: parent
            opacity: root.safeReflectivity * (1.0 - 0.28 * root.safeRoughness)
            transform: [
                Scale {
                    origin.x: softwareFallback.width * 0.5
                    origin.y: softwareFallback.height * 0.5
                    xScale: root._horizontal ? -1.0 : 1.0
                    yScale: root._horizontal ? 1.0 : -1.0
                },
                Translate {
                    x: root._horizontal ? Math.sin(root._time * 1.8) * root.safeRipple * 3.0 : 0.0
                    y: root._horizontal ? 0.0 : Math.sin(root._time * 1.8) * root.safeRipple * 2.5
                }
            ]

            ShaderEffectSource {
                anchors.fill: parent
                sourceItem: root._validSource
                live: softwareFallback.visible && root.hasSource && root.visible && root.opacity > 0.001
                hideSource: false
            }
        }

        // Distance fade mask overlay blending into tintColor
        Rectangle {
            anchors.fill: parent
            radius: root._safeRadius
            gradient: Gradient {
                orientation: root._horizontal ? Gradient.Horizontal : Gradient.Vertical
                GradientStop {
                    position: 0.0
                    color: (root._dirInt === 0 || root._dirInt === 3)
                        ? Qt.rgba(root.tintColor.r, root.tintColor.g, root.tintColor.b, root.safeTintStrength * 0.6)
                        : root.tintColor
                }
                GradientStop {
                    position: (root._dirInt === 0 || root._dirInt === 3) ? root.safeFadeLength : Math.max(0.0, 1.0 - root.safeFadeLength)
                    color: (root._dirInt === 0 || root._dirInt === 3)
                        ? root.tintColor
                        : Qt.rgba(root.tintColor.r, root.tintColor.g, root.tintColor.b, root.safeTintStrength * 0.6)
                }
            }
        }

        // Contact seam highlight line
        Rectangle {
            visible: root.safeSeamOpacity > 0.01
            color: Qt.rgba(Theme.ink.r, Theme.ink.g, Theme.ink.b, root.safeSeamOpacity * 0.65)
            width: root._horizontal ? 1 : parent.width
            height: root._horizontal ? parent.height : 1
            x: root._dirInt === 2 ? parent.width - 1 : 0
            y: root._dirInt === 1 ? parent.height - 1 : 0
        }
    }
}
