pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property bool running: true
    property color color: Theme.ink
    property real intensity: 0.20
    property real bandWidth: 0.22
    property real cornerRadius: Theme.cornerMedium
    property int cycleDuration: 1800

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
    readonly property real _safeBandWidth: isFinite(bandWidth) ? Math.max(0.02, bandWidth) : 0.22
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0.0, cornerRadius) : 0.0
    property real _progress: -0.35

    SequentialAnimation {
        running: root.running && Theme.motionEnabled && root.visible
            && root.opacity > 0.001 && root._clampedIntensity > 0.001
            && root.width > 0 && root.height > 0
        loops: Animation.Infinite

        NumberAnimation {
            target: root
            property: "_progress"
            from: -0.35
            to: 1.35
            duration: Math.max(300, Theme.scaledDuration(root.cycleDuration))
            easing.type: Easing.InOutSine
        }
        PauseAnimation {
            duration: Math.max(120, Theme.scaledDuration(400))
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: root._safeRadius
        color: "transparent"
        clip: true

        Loader {
            id: shaderLoader
            anchors.fill: parent
            active: root.shaderSupported && root.running
            onActiveChanged: {
                if (!active)
                    root._shaderError = false
            }
            sourceComponent: ShaderEffect {
                id: fx
                property real uProgress: Theme.motionEnabled ? root._progress : 0.5
                property real uWidth: root._safeBandWidth
                property real uIntensity: Theme.motionEnabled ? root._clampedIntensity : root._clampedIntensity * 0.35
                property color uColor: root.color
                property size uSize: Qt.size(Math.max(1, root.width), Math.max(1, root.height))
                property real uRadius: root._safeRadius
                fragmentShader: "qrc:/hasu/motion/sheen.frag.qsb"
                onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
                Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
            }
        }

        // Software-rendering fallback: translated soft gradient highlight band
        Item {
            id: softwareFallback
            anchors.fill: parent
            visible: !root.shaderActive && root.running

            Rectangle {
                width: Math.max(40, softwareFallback.width * root._safeBandWidth * 1.6)
                height: softwareFallback.height * 1.4
                anchors.verticalCenter: parent.verticalCenter
                x: (Theme.motionEnabled ? root._progress : 0.5) * softwareFallback.width - width * 0.5
                rotation: 16
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 0.5; color: Qt.rgba(root.color.r, root.color.g, root.color.b, Theme.motionEnabled ? root._clampedIntensity : root._clampedIntensity * 0.35) }
                    GradientStop { position: 1.0; color: "transparent" }
                }
            }
        }
    }
}
