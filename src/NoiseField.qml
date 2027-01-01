pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property string mode: "fbm" // "fbm" | "contours" | "cells"
    property color primaryColor: Theme.accent
    property color secondaryColor: Theme.surfaceRecessed
    property real noiseScale: 3.2
    property int octaves: 4
    property real intensity: 0.85
    property real contrast: 1.25
    property real speed: 1.0
    property real cornerRadius: Theme.cornerMedium
    property bool interactive: true
    property bool paused: false
    property string accessibleLabel: ""

    readonly property real safeScale: isFinite(noiseScale) ? Math.max(0.5, Math.min(12.0, noiseScale)) : 3.2
    readonly property int safeOctaves: isFinite(octaves) ? Math.max(1, Math.min(5, Math.round(octaves))) : 4
    readonly property real safeIntensity: isFinite(intensity) ? Math.max(0.0, Math.min(1.0, intensity)) : 0.85
    readonly property real safeContrast: isFinite(contrast) ? Math.max(0.5, Math.min(3.0, contrast)) : 1.25
    readonly property real safeSpeed: isFinite(speed) ? Math.max(0.0, Math.min(10.0, speed)) : 1.0
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0.0, cornerRadius) : 0.0
    readonly property int _modeInt: mode === "contours" ? 1 : (mode === "cells" ? 2 : 0)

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
    property bool _pointerInside: false
    property real _pointerX: 0.5
    property real _pointerY: 0.5
    property real _pointerInfluence: 0.0

    readonly property bool pointerActive: enabled && interactive && Theme.motionEnabled && _pointerInside
    readonly property bool animating: !paused
        && safeSpeed > 0.0001
        && safeIntensity > 0.001
        && Theme.motionEnabled
        && visible
        && opacity > 0.001
        && width > 0
        && height > 0

    Behavior on _pointerInfluence {
        id: ptrBehavior
        enabled: Theme.motionEnabled
        Spring { id: ptrSpring; preset: "gentle" }
    }
    Behavior on _pointerX {
        enabled: Theme.motionEnabled
        Spring { preset: "gentle" }
    }
    Behavior on _pointerY {
        enabled: Theme.motionEnabled
        Spring { preset: "gentle" }
    }

    implicitWidth: 280
    implicitHeight: 160

    Accessible.role: Accessible.Graphic
    Accessible.name: accessibleLabel.length > 0
        ? accessibleLabel
        : qsTr("Procedural noise field (%1)").arg(mode)

    onPointerActiveChanged: {
        if (!pointerActive) {
            ptrBehavior.enabled = false
            if (ptrSpring.running)
                ptrSpring.complete()
            _pointerInfluence = 0.0
            _pointerX = 0.5
            _pointerY = 0.5
            ptrBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
        } else {
            _pointerInfluence = 1.0
        }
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

    HoverHandler {
        enabled: root.enabled && root.interactive && Theme.motionEnabled
        onPointChanged: {
            if (!hovered || root.width <= 0 || root.height <= 0)
                return
            root._pointerX = Math.max(0.0, Math.min(1.0, point.position.x / root.width))
            root._pointerY = Math.max(0.0, Math.min(1.0, point.position.y / root.height))
            root._pointerInside = true
        }
        onHoveredChanged: {
            if (hovered && root.width > 0 && root.height > 0) {
                root._pointerX = Math.max(0.0, Math.min(1.0, point.position.x / root.width))
                root._pointerY = Math.max(0.0, Math.min(1.0, point.position.y / root.height))
            }
            root._pointerInside = hovered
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
            property color uPrimary: root.primaryColor
            property color uSecondary: root.secondaryColor
            property vector4d uParams0: Qt.vector4d(root._time, root.safeScale, root.safeIntensity, root.safeContrast)
            property vector4d uParams1: Qt.vector4d(root._modeInt, root.safeOctaves, root._safeRadius, root._pointerInfluence)
            property vector4d uSize: Qt.vector4d(Math.max(1, root.width), Math.max(1, root.height), root._pointerX, root._pointerY)
            fragmentShader: "qrc:/hasu/motion/noise.frag.qsb"
            onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
            Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
        }
    }

    // Software fallback: distinct silhouettes for fbm / contours / cells
    Rectangle {
        id: softwareFallback
        anchors.fill: parent
        visible: !root.shaderActive
        radius: root._safeRadius
        color: root.secondaryColor
        clip: true

        // fBM drifting mist bands
        Item {
            anchors.fill: parent
            visible: root._modeInt === 0
            Repeater {
                model: 4
                delegate: Rectangle {
                    required property int index
                    width: softwareFallback.width * (0.55 + index * 0.14)
                    height: softwareFallback.height * (0.65 + (index % 2) * 0.18)
                    radius: Math.min(width, height) * 0.5
                    x: (0.2 + index * 0.22 + 0.06 * Math.sin(root._time * (0.3 + index * 0.1))) * softwareFallback.width - width * 0.5
                    y: (0.3 + (index % 2) * 0.35 + 0.06 * Math.cos(root._time * 0.35 + index)) * softwareFallback.height - height * 0.5
                    color: root.primaryColor
                    opacity: 0.18 * root.safeIntensity
                }
            }
        }

        // Contours concentric topographic rings
        Item {
            anchors.fill: parent
            visible: root._modeInt === 1
            Repeater {
                model: 6
                delegate: Rectangle {
                    required property int index
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: Math.sin(root._time * 0.4 + index * 0.5) * 14
                    anchors.verticalCenterOffset: Math.cos(root._time * 0.35 + index * 0.4) * 10
                    width: Math.min(softwareFallback.width, softwareFallback.height) * (0.24 + index * 0.22)
                    height: width * 0.72
                    radius: height * 0.5
                    color: "transparent"
                    border.width: 1.5
                    border.color: Qt.rgba(root.primaryColor.r, root.primaryColor.g, root.primaryColor.b, 0.38 * root.safeIntensity)
                }
            }
        }

        // Cells caustic dots
        Item {
            anchors.fill: parent
            visible: root._modeInt === 2
            Repeater {
                model: 9
                delegate: Rectangle {
                    required property int index
                    readonly property int row: Math.floor(index / 3)
                    readonly property int col: index % 3
                    width: Math.min(softwareFallback.width, softwareFallback.height) * 0.38
                    height: width
                    radius: width * 0.5
                    x: (0.18 + col * 0.32 + 0.05 * Math.sin(root._time * 0.7 + index)) * softwareFallback.width - width * 0.5
                    y: (0.20 + row * 0.30 + 0.05 * Math.cos(root._time * 0.6 + index)) * softwareFallback.height - height * 0.5
                    color: "transparent"
                    border.width: 2
                    border.color: Qt.rgba(root.primaryColor.r, root.primaryColor.g, root.primaryColor.b, 0.32 * root.safeIntensity)
                }
            }
        }
    }
}
