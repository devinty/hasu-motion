pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property color tintColor: Qt.rgba(Theme.surfaceElevated.r, Theme.surfaceElevated.g, Theme.surfaceElevated.b, 0.58)
    property color edgeColor: Qt.rgba(Theme.ink.r, Theme.ink.g, Theme.ink.b, 0.42)
    property real frostIntensity: 0.72
    property real refraction: 0.55
    property real chromaticAberration: 0.35
    property real grainStrength: 0.04
    property real cornerRadius: Theme.cornerMedium
    property bool interactive: true
    property string accessibleLabel: ""

    readonly property real safeFrost: isFinite(frostIntensity) ? Math.max(0.0, Math.min(1.0, frostIntensity)) : 0.72
    readonly property real safeRefraction: isFinite(refraction) ? Math.max(0.0, Math.min(1.0, refraction)) : 0.55
    readonly property real safeChroma: isFinite(chromaticAberration) ? Math.max(0.0, Math.min(1.0, chromaticAberration)) : 0.35
    readonly property real safeGrain: isFinite(grainStrength) ? Math.max(0.0, Math.min(0.25, grainStrength)) : 0.04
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

    property bool _pointerInside: false
    property real _pointerX: 0.22
    property real _pointerY: 0.18
    property real _pointerInfluence: 0.0
    readonly property bool pointerActive: enabled && interactive && Theme.motionEnabled && _pointerInside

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

    implicitWidth: 240
    implicitHeight: 140

    Accessible.role: Accessible.Graphic
    Accessible.name: accessibleLabel.length > 0 ? accessibleLabel : qsTr("Frosted glass surface")

    onPointerActiveChanged: {
        if (!pointerActive) {
            ptrBehavior.enabled = false
            if (ptrSpring.running)
                ptrSpring.complete()
            _pointerInfluence = 0.0
            _pointerX = 0.22
            _pointerY = 0.18
            ptrBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
        } else {
            _pointerInfluence = 1.0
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
            property color uTint: root.tintColor
            property color uEdge: root.edgeColor
            property vector4d uParams0: Qt.vector4d(root.safeFrost, root.safeRefraction, root.safeChroma, root.safeGrain)
            property vector4d uParams1: Qt.vector4d(root._safeRadius, root._pointerX, root._pointerY, root._pointerInfluence)
            property vector4d uSize: Qt.vector4d(Math.max(1, root.width), Math.max(1, root.height), 0, 0)
            fragmentShader: "qrc:/hasu/motion/glass.frag.qsb"
            onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
            Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
        }
    }

    // Software fallback: translucent glass slab with directional Fresnel sheen & border rim
    Rectangle {
        anchors.fill: parent
        visible: !root.shaderActive
        radius: root._safeRadius
        color: Qt.rgba(root.tintColor.r, root.tintColor.g, root.tintColor.b,
            Math.max(0.0, Math.min(1.0, root.tintColor.a * (0.55 + 0.45 * root.safeFrost))))
        border.width: 1
        border.color: Qt.rgba(root.edgeColor.r, root.edgeColor.g, root.edgeColor.b,
            Math.max(0.15, Math.min(0.85, root.edgeColor.a * (0.65 + 0.35 * root.safeRefraction))))
        clip: true

        Rectangle {
            anchors.fill: parent
            radius: root._safeRadius
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: Qt.rgba(root.edgeColor.r, root.edgeColor.g, root.edgeColor.b, 0.20 * root.safeRefraction) }
                GradientStop { position: 0.45; color: "transparent" }
                GradientStop { position: 1.0; color: Qt.rgba(root.edgeColor.r, root.edgeColor.g, root.edgeColor.b, 0.08 * root.safeChroma) }
            }
        }

        Rectangle {
            readonly property real sz: Math.max(parent.width, parent.height) * 0.72
            width: sz
            height: sz
            radius: sz * 0.5
            x: root._pointerX * parent.width - width * 0.5
            y: root._pointerY * parent.height - height * 0.5
            color: root.edgeColor
            opacity: 0.14 * root.safeFrost * (0.55 + 0.45 * root._pointerInfluence)
        }
    }
}
