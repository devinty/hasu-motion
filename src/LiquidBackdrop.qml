pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property color baseColor: Theme.surface
    property color primaryColor: Theme.accent
    property color secondaryColor: Theme.accentSecondary
    property real intensity: 0.55
    property real speed: 1.0
    property bool interactive: true
    property real cornerRadius: Theme.corner

    readonly property bool shaderSupported: GraphicsInfo.api !== GraphicsInfo.Software
        && GraphicsInfo.api !== GraphicsInfo.Null
        && GraphicsInfo.api !== GraphicsInfo.NullRhi
        && GraphicsInfo.api !== GraphicsInfo.Unknown

    property bool _shaderError: false
    readonly property bool shaderActive: shaderLoader.active
        && shaderLoader.status === Loader.Ready
        && shaderLoader.item !== null
        && !_shaderError

    readonly property real _clampedIntensity: isFinite(intensity) ? Math.max(0.0, Math.min(1.0, intensity)) : 0.0
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0.0, cornerRadius) : 0.0
    readonly property bool _pointerActive: root.enabled && root.interactive && Theme.motionEnabled
    readonly property bool _animating: Theme.motionEnabled && root.visible && root.opacity > 0.001
        && root._clampedIntensity > 0.001 && isFinite(root.speed) && root.speed !== 0
        && root.width > 0 && root.height > 0

    property real _time: 0.4
    property real _pointerX: 0.5
    property real _pointerY: 0.5

    function _resetPointer() {
        root._pointerX = 0.5
        root._pointerY = 0.5
    }

    on_PointerActiveChanged: {
        if (!_pointerActive) {
            if (pointerXSpring.running)
                pointerXSpring.complete()
            if (pointerYSpring.running)
                pointerYSpring.complete()
            _resetPointer()
        }
    }

    Behavior on _pointerX {
        enabled: Theme.motionEnabled
        Spring { id: pointerXSpring; preset: "gentle" }
    }
    Behavior on _pointerY {
        enabled: Theme.motionEnabled
        Spring { id: pointerYSpring; preset: "gentle" }
    }

    FrameAnimation {
        running: root._animating
        onTriggered: {
            var dt = Math.min(Math.max(0, frameTime), 0.05)
            // 200 * PI is an exact common period for all shader frequencies (0.65, 0.52, 0.48, 0.61, 0.37, 0.43).
            var period = 200.0 * Math.PI
            var next = root._time + dt * root.speed * (0.4 + 0.6 * Theme.effectiveIntensity)
            root._time = ((next % period) + period) % period
        }
    }

    HoverHandler {
        enabled: root._pointerActive
        onPointChanged: {
            if (root.width > 0 && root.height > 0) {
                root._pointerX = Math.max(0, Math.min(1, point.position.x / root.width))
                root._pointerY = Math.max(0, Math.min(1, point.position.y / root.height))
            }
        }
        onHoveredChanged: {
            if (!hovered)
                root._resetPointer()
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: root._safeRadius
        color: root.shaderActive ? "transparent" : root.baseColor
        clip: true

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
                property real uTime: root._time
                property point uPointer: Qt.point(root._pointerX, root._pointerY)
                property color uBase: root.baseColor
                property color uPrimary: root.primaryColor
                property color uSecondary: root.secondaryColor
                property real uIntensity: root._clampedIntensity
                property real uRadius: root._safeRadius
                property size uSize: Qt.size(Math.max(1, root.width), Math.max(1, root.height))
                fragmentShader: "qrc:/hasu/motion/aurora.frag.qsb"
                onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
                Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
            }
        }

        // Software-rendering fallback: layered softly orbiting gradient lobes
        Item {
            id: softwareFallback
            anchors.fill: parent
            visible: !root.shaderActive

            Rectangle {
                readonly property real cx: (0.32 + 0.10 * Math.sin(root._time * 0.65) + (root._pointerX - 0.5) * 0.14) * softwareFallback.width
                readonly property real cy: (0.36 + 0.09 * Math.cos(root._time * 0.52) + (root._pointerY - 0.5) * 0.14) * softwareFallback.height
                width: Math.max(softwareFallback.width, softwareFallback.height) * 0.85
                height: width
                radius: width * 0.5
                x: cx - width * 0.5
                y: cy - height * 0.5
                color: root.primaryColor
                opacity: 0.22 * root._clampedIntensity
            }

            Rectangle {
                readonly property real cx: (0.70 + 0.10 * Math.cos(root._time * 0.48) - (root._pointerX - 0.5) * 0.12) * softwareFallback.width
                readonly property real cy: (0.64 + 0.09 * Math.sin(root._time * 0.61) - (root._pointerY - 0.5) * 0.12) * softwareFallback.height
                width: Math.max(softwareFallback.width, softwareFallback.height) * 0.80
                height: width
                radius: width * 0.5
                x: cx - width * 0.5
                y: cy - height * 0.5
                color: root.secondaryColor
                opacity: 0.20 * root._clampedIntensity
            }
        }
    }
}
