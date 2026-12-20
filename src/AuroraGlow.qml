pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property color color: Theme.accent
    property real intensity: 0.65
    property bool pulse: false

    readonly property bool shaderSupported: GraphicsInfo.api !== GraphicsInfo.Software
        && GraphicsInfo.api !== GraphicsInfo.Null
        && GraphicsInfo.api !== GraphicsInfo.NullRhi
        && GraphicsInfo.api !== GraphicsInfo.Unknown

    property bool _shaderError: false
    readonly property bool shaderActive: shaderLoader.active
        && shaderLoader.status === Loader.Ready
        && shaderLoader.item !== null
        && !_shaderError

    property real _phase: 0
    readonly property real _clampedIntensity: isFinite(intensity) ? Math.max(0.0, Math.min(1.0, intensity)) : 0.0
    readonly property bool _animating: root.pulse && Theme.motionEnabled && root.visible
        && root.opacity > 0.001 && root._clampedIntensity > 0.001

    readonly property real effectiveIntensity: {
        if (pulse && Theme.motionEnabled)
            return _clampedIntensity * (0.78 + 0.22 * Math.sin(_phase))
        return _clampedIntensity
    }

    implicitWidth: 160
    implicitHeight: 160

    on_AnimatingChanged: {
        if (!_animating)
            _phase = 0
    }

    FrameAnimation {
        running: root._animating
        onTriggered: {
            var dt = Math.min(Math.max(0, frameTime), 0.05)
            var next = root._phase + dt * (2.6 * Theme.effectiveIntensity)
            var period = Math.PI * 2.0
            root._phase = next >= period ? (next % period) : next
        }
    }

    Loader {
        id: shaderLoader
        anchors.fill: parent
        active: root.shaderSupported
        onActiveChanged: {
            if (!active)
                root._shaderError = false
        }
        sourceComponent: ShaderEffect {
            id: fx
            property color tint: Qt.rgba(root.color.r, root.color.g, root.color.b, root.effectiveIntensity)
            fragmentShader: "qrc:/hasu/motion/glow.frag.qsb"
            onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
            Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
        }
    }

    // Software-rendering fallback: soft concentric radial rings
    Item {
        id: softwareFallback
        anchors.fill: parent
        visible: !root.shaderActive

        Repeater {
            model: [
                { scale: 1.00, alpha: 0.10 },
                { scale: 0.76, alpha: 0.16 },
                { scale: 0.52, alpha: 0.22 },
                { scale: 0.28, alpha: 0.28 }
            ]
            delegate: Rectangle {
                required property var modelData
                width: Math.min(softwareFallback.width, softwareFallback.height) * modelData.scale
                height: width
                radius: width * 0.5
                anchors.centerIn: parent
                color: root.color
                opacity: modelData.alpha * root.effectiveIntensity
            }
        }
    }
}
