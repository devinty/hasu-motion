pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property color colorA: Theme.accent
    property color colorB: Theme.accentSecondary
    property color colorC: Theme.accentTertiary
    property color colorD: Theme.surfaceElevated
    property real warp: 0.6
    property real contrast: 1.0
    property real grainStrength: 0.025
    property real speed: 1.0
    property real cornerRadius: Theme.cornerLarge
    property bool interactive: true
    property bool paused: false
    property string accessibleLabel: ""

    readonly property real safeWarp: isFinite(warp) ? Math.max(0.0, Math.min(1.0, warp)) : 0.6
    readonly property real safeContrast: isFinite(contrast) ? Math.max(0.5, Math.min(2.0, contrast)) : 1.0
    readonly property real safeGrain: isFinite(grainStrength) ? Math.max(0.0, Math.min(0.15, grainStrength)) : 0.025
    readonly property real safeSpeed: isFinite(speed) ? Math.max(0.0, Math.min(10.0, speed)) : 1.0
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0.0, cornerRadius) : 0.0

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

    implicitWidth: 320
    implicitHeight: 180

    Accessible.role: Accessible.Graphic
    Accessible.name: accessibleLabel.length > 0 ? accessibleLabel : qsTr("Animated mesh gradient")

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
            property color uColorA: root.colorA
            property color uColorB: root.colorB
            property color uColorC: root.colorC
            property color uColorD: root.colorD
            property vector4d uParams0: Qt.vector4d(root._time, root.safeWarp, root.safeContrast, root.safeGrain)
            property vector4d uParams1: Qt.vector4d(root._safeRadius, root._pointerX, root._pointerY, root._pointerInfluence)
            property vector4d uSize: Qt.vector4d(Math.max(1, root.width), Math.max(1, root.height), 0, 0)
            fragmentShader: "qrc:/hasu/motion/mesh.frag.qsb"
            onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
            Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
        }
    }

    // Software fallback: 4 orbiting corner color lobes blended over colorD
    Rectangle {
        id: softwareFallback
        anchors.fill: parent
        visible: !root.shaderActive
        radius: root._safeRadius
        color: root.colorD
        clip: true

        Rectangle {
            width: Math.max(softwareFallback.width, softwareFallback.height) * 0.9
            height: width
            radius: width * 0.5
            x: (0.22 + 0.08 * Math.sin(root._time * 0.45)) * softwareFallback.width - width * 0.5
            y: (0.24 + 0.08 * Math.cos(root._time * 0.52)) * softwareFallback.height - height * 0.5
            color: root.colorA
            opacity: 0.55
        }
        Rectangle {
            width: Math.max(softwareFallback.width, softwareFallback.height) * 0.85
            height: width
            radius: width * 0.5
            x: (0.80 + 0.08 * Math.cos(root._time * 0.40)) * softwareFallback.width - width * 0.5
            y: (0.22 + 0.08 * Math.sin(root._time * 0.56)) * softwareFallback.height - height * 0.5
            color: root.colorB
            opacity: 0.50
        }
        Rectangle {
            width: Math.max(softwareFallback.width, softwareFallback.height) * 0.82
            height: width
            radius: width * 0.5
            x: (0.24 + 0.08 * Math.cos(root._time * 0.50)) * softwareFallback.width - width * 0.5
            y: (0.78 + 0.08 * Math.sin(root._time * 0.44)) * softwareFallback.height - height * 0.5
            color: root.colorC
            opacity: 0.48
        }
    }
}
