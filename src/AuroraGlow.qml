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

    readonly property bool shaderActive: shaderLoader.active
        && shaderLoader.status === Loader.Ready
        && shaderLoader.item !== null
        && shaderLoader.item.status !== ShaderEffect.Error

    property real _phase: 0
    readonly property real effectiveIntensity: {
        var base = Math.max(0.0, Math.min(1.0, intensity))
        if (pulse && Theme.motionEnabled)
            return base * (0.78 + 0.22 * Math.sin(_phase))
        return base
    }

    implicitWidth: 160
    implicitHeight: 160

    FrameAnimation {
        running: root.pulse && Theme.motionEnabled
        onTriggered: root._phase += frameTime * (2.6 * Theme.effectiveIntensity)
    }

    Loader {
        id: shaderLoader
        anchors.fill: parent
        active: root.shaderSupported
        sourceComponent: ShaderEffect {
            property color tint: Qt.rgba(root.color.r, root.color.g, root.color.b, root.effectiveIntensity)
            fragmentShader: "qrc:/hasu/motion/glow.frag.qsb"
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
