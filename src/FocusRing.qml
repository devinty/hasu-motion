import QtQuick

Item {
    id: root

    property Item target: parent
    property bool active: target
        ? (("visualFocus" in target) ? Boolean(target["visualFocus"]) : target.activeFocus) // qmllint disable missing-property
        : false
    property real radius: Theme.cornerMedium
    property color color: Theme.accent
    property color haloColor: Theme.accentSoft
    property real strokeWidth: 3
    property real outset: 4

    readonly property real _safeRadius: isFinite(radius) ? Math.max(0, radius) : 0
    readonly property real _safeStrokeWidth: isFinite(strokeWidth) ? Math.max(0, strokeWidth) : 0
    readonly property real _safeOutset: isFinite(outset) ? Math.max(0, outset) : 0

    x: target ? -_safeOutset : 0
    y: target ? -_safeOutset : 0
    width: target ? Math.max(0, target.width) + _safeOutset * 2 : 0
    height: target ? Math.max(0, target.height) + _safeOutset * 2 : 0
    z: 50

    property real _progress: active ? 1.0 : 0.0
    readonly property real _clamped: Math.max(0.0, Math.min(1.0, _progress))

    visible: active || _progress > 0.01

    property bool _snapping: false

    Behavior on _progress {
        enabled: Theme.motionEnabled && !root._snapping
        Spring { id: progressSpring; preset: "snappy" }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                root._snapping = true
                if (progressSpring.running)
                    progressSpring.complete()
                root._progress = Qt.binding(function() { return root.active ? 1.0 : 0.0 })
                root._snapping = false
            }
        }
    }

    // Soft outer halo
    Rectangle {
        anchors.fill: parent
        anchors.margins: -3
        radius: root._safeRadius + root._safeOutset + 3
        color: "transparent"
        border.width: 4
        border.color: root.haloColor
        opacity: root._clamped * 0.75
        scale: Theme.motionEnabled ? (0.94 + 0.06 * root._progress) : 1.0
    }

    // Crisp inner focus ring
    Rectangle {
        anchors.fill: parent
        radius: root._safeRadius + root._safeOutset
        color: "transparent"
        border.width: root._safeStrokeWidth
        border.color: root.color
        opacity: root._clamped
        scale: Theme.motionEnabled ? (0.96 + 0.04 * root._progress) : 1.0
    }
}
