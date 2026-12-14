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

    readonly property bool shaderActive: shaderLoader.active
        && shaderLoader.status === Loader.Ready
        && shaderLoader.item !== null
        && shaderLoader.item.status !== ShaderEffect.Error

    property real _time: 0.4
    property real _pointerX: 0.5
    property real _pointerY: 0.5

    Behavior on _pointerX {
        enabled: Theme.motionEnabled
        Spring { preset: "gentle" }
    }
    Behavior on _pointerY {
        enabled: Theme.motionEnabled
        Spring { preset: "gentle" }
    }

    FrameAnimation {
        running: Theme.motionEnabled && root.visible
        onTriggered: {
            var dt = Math.min(frameTime, 0.05)
            root._time += dt * root.speed * (0.4 + 0.6 * Theme.effectiveIntensity)
        }
    }

    HoverHandler {
        enabled: root.interactive && Theme.motionEnabled
        onPointChanged: {
            if (root.width > 0 && root.height > 0) {
                root._pointerX = Math.max(0, Math.min(1, point.position.x / root.width))
                root._pointerY = Math.max(0, Math.min(1, point.position.y / root.height))
            }
        }
        onHoveredChanged: {
            if (!hovered) {
                root._pointerX = 0.5
                root._pointerY = 0.5
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: root.baseColor
        clip: true

        Loader {
            id: shaderLoader
            anchors.fill: parent
            active: root.shaderSupported
            sourceComponent: ShaderEffect {
                property real uTime: root._time
                property point uPointer: Qt.point(root._pointerX, root._pointerY)
                property color uBase: root.baseColor
                property color uPrimary: root.primaryColor
                property color uSecondary: root.secondaryColor
                property real uIntensity: root.intensity
                fragmentShader: "qrc:/hasu/motion/aurora.frag.qsb"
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
                opacity: 0.22 * root.intensity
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
                opacity: 0.20 * root.intensity
            }
        }
    }
}
