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

    function open() {
        expanded = true
    }

    function close() {
        expanded = false
    }

    function toggle() {
        expanded = !expanded
    }

    implicitWidth: flowLayout ? morphBox.width : compactWidth
    implicitHeight: flowLayout ? morphBox.height : compactHeight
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
        width: Math.max(1, root.compactWidth + (root.expandedWidth - root.compactWidth) * root.progress)
        height: Math.max(1, root.compactHeight + (root.expandedHeight - root.compactHeight) * root.progress)
        radius: Math.max(0, root.compactRadius + (root.expandedRadius - root.compactRadius) * t)

        color: Qt.rgba(
            root.compactColor.r + (root.expandedColor.r - root.compactColor.r) * t,
            root.compactColor.g + (root.expandedColor.g - root.compactColor.g) * t,
            root.compactColor.b + (root.expandedColor.b - root.compactColor.b) * t,
            root.compactColor.a + (root.expandedColor.a - root.compactColor.a) * t
        )
        border.width: root.borderWidth
        border.color: root.borderColor
        clip: true

        x: {
            if (root.flowLayout)
                return 0
            switch (root.expandAnchor) {
            case "topRight":
            case "bottomRight":
                return root.compactWidth - width
            case "center":
                return (root.compactWidth - width) * 0.5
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
                return root.compactHeight - height
            case "center":
                return (root.compactHeight - height) * 0.5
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
