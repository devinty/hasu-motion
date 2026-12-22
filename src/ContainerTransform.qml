import QtQuick

Item {
    id: root

    property bool expanded: false
    property real compactWidth: 160
    property real compactHeight: 48
    property real compactRadius: 24
    property color compactColor: Theme.accentSoft

    property real expandedWidth: 360
    property real expandedHeight: 280
    property real expandedRadius: Theme.cornerLarge
    property color expandedColor: Theme.surfaceElevated

    property color borderColor: Theme.outline
    property real borderWidth: 1
    property string expandAnchor: "center" // "center" | "topLeft" | "topRight" | "bottomLeft" | "bottomRight"
    property bool flowLayout: false
    property bool closeOnEscape: true
    property bool keepExpandedAlive: false
    property bool tapCompactToExpand: false
    property string springPreset: "snappy"

    property Component compactContent: null
    property Component expandedContent: null

    property real progress: expanded ? 1.0 : 0.0
    readonly property real clampedProgress: Math.max(0.0, Math.min(1.0, progress))
    readonly property bool settled: Math.abs(progress - (expanded ? 1.0 : 0.0)) < 0.002

    readonly property real _safeCompactW: isFinite(compactWidth) ? Math.max(1, compactWidth) : 160
    readonly property real _safeCompactH: isFinite(compactHeight) ? Math.max(1, compactHeight) : 48
    readonly property real _safeCompactR: isFinite(compactRadius) ? Math.max(0, compactRadius) : 0
    readonly property real _safeExpandedW: isFinite(expandedWidth) ? Math.max(1, expandedWidth) : 360
    readonly property real _safeExpandedH: isFinite(expandedHeight) ? Math.max(1, expandedHeight) : 280
    readonly property real _safeExpandedR: isFinite(expandedRadius) ? Math.max(0, expandedRadius) : 0
    readonly property real _safeBorderW: isFinite(borderWidth) ? Math.max(0, borderWidth) : 0

    function open() {
        expanded = true
    }

    function close() {
        expanded = false
    }

    function toggle() {
        expanded = !expanded
    }

    implicitWidth: flowLayout ? morphBox.width : _safeCompactW
    implicitHeight: flowLayout ? morphBox.height : _safeCompactH
    z: (expanded || !settled) ? 10 : 0

    Keys.onEscapePressed: function(event) {
        if (closeOnEscape && expanded) {
            expanded = false
            event.accepted = true
        }
    }

    property bool _snapping: false

    Behavior on progress {
        enabled: Theme.motionEnabled && !root._snapping
        Spring { id: progressSpring; preset: root.springPreset }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                root._snapping = true
                if (progressSpring.running)
                    progressSpring.complete()
                root.progress = Qt.binding(function() { return root.expanded ? 1.0 : 0.0 })
                root._snapping = false
            }
        }
    }

    Rectangle {
        id: morphBox

        readonly property real t: root.clampedProgress
        width: Math.max(1, root._safeCompactW + (root._safeExpandedW - root._safeCompactW) * root.progress)
        height: Math.max(1, root._safeCompactH + (root._safeExpandedH - root._safeCompactH) * root.progress)
        radius: Math.max(0, root._safeCompactR + (root._safeExpandedR - root._safeCompactR) * t)

        color: Qt.rgba(
            root.compactColor.r + (root.expandedColor.r - root.compactColor.r) * t,
            root.compactColor.g + (root.expandedColor.g - root.compactColor.g) * t,
            root.compactColor.b + (root.expandedColor.b - root.compactColor.b) * t,
            root.compactColor.a + (root.expandedColor.a - root.compactColor.a) * t
        )
        border.width: root._safeBorderW
        border.color: root.borderColor
        clip: true

        x: {
            if (root.flowLayout)
                return 0
            switch (root.expandAnchor) {
            case "topRight":
            case "bottomRight":
                return root._safeCompactW - width
            case "center":
                return (root._safeCompactW - width) * 0.5
            case "topLeft":
            case "bottomLeft":
            default:
                return 0
            }
        }
        y: {
            if (root.flowLayout)
                return 0
            switch (root.expandAnchor) {
            case "bottomLeft":
            case "bottomRight":
                return root._safeCompactH - height
            case "center":
                return (root._safeCompactH - height) * 0.5
            case "topLeft":
            case "topRight":
            default:
                return 0
            }
        }

        TapHandler {
            enabled: root.tapCompactToExpand && !root.expanded
            onTapped: root.open()
        }

        Loader {
            id: compactLoader
            anchors.fill: parent
            sourceComponent: root.compactContent
            opacity: Math.max(0.0, Math.min(1.0, 1.0 - root.clampedProgress * 2.8))
            visible: opacity > 0.01
            enabled: !root.expanded && opacity > 0.25
        }

        Loader {
            id: expandedLoader
            anchors.fill: parent
            active: root.keepExpandedAlive || root.expanded || root.clampedProgress > 0.05
            sourceComponent: root.expandedContent
            opacity: Math.max(0.0, Math.min(1.0, (root.clampedProgress - 0.22) / 0.78))
            visible: opacity > 0.01
            enabled: root.expanded && opacity > 0.25
        }
    }
}
