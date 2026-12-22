import QtQuick

Item {
    id: root

    property bool shown: true
    property string mode: "pop" // "pop" | "fade" | "slideUp" | "slideDown" | "slideLeft" | "slideRight" | "expand"
    property real distance: 24
    property string springPreset: "expressive"
    property string expandAxis: "vertical" // "vertical" | "horizontal"
    property bool clipDuringTransition: mode === "expand"

    property real progress: shown ? 1.0 : 0.0
    readonly property real clampedProgress: Math.max(0.0, Math.min(1.0, progress))
    readonly property real _safeDistance: isFinite(distance) ? distance : 24
    readonly property bool settled: Math.abs(progress - (shown ? 1.0 : 0.0)) < 0.002

    default property alias contentData: container.data

    implicitWidth: mode === "expand" && expandAxis === "horizontal"
        ? Math.max(0, container.implicitWidth * clampedProgress)
        : container.implicitWidth
    implicitHeight: mode === "expand" && expandAxis === "vertical"
        ? Math.max(0, container.implicitHeight * clampedProgress)
        : container.implicitHeight

    visible: shown || progress > 0.002
    clip: clipDuringTransition && (!settled || !shown)

    property bool _snapping: false

    function _snapShown(value) {
        root._snapping = true
        if (progressSpring.running)
            progressSpring.complete()
        root.shown = value
        root.progress = Qt.binding(function() { return root.shown ? 1.0 : 0.0 })
        root._snapping = false
    }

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
                root.progress = Qt.binding(function() { return root.shown ? 1.0 : 0.0 })
                root._snapping = false
            }
        }
    }

    Item {
        id: container
        anchors.fill: parent
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
        enabled: root.shown

        opacity: Theme.motionEnabled ? root.clampedProgress : (root.shown ? 1.0 : 0.0)
        scale: {
            if (!Theme.motionEnabled)
                return 1.0
            if (root.mode === "pop")
                return 0.86 + 0.14 * root.progress
            return 1.0
        }

        transform: Translate {
            x: {
                if (!Theme.motionEnabled)
                    return 0
                if (root.mode === "slideLeft")
                    return (1.0 - root.progress) * root._safeDistance
                if (root.mode === "slideRight")
                    return -(1.0 - root.progress) * root._safeDistance
                return 0
            }
            y: {
                if (!Theme.motionEnabled)
                    return 0
                if (root.mode === "slideUp")
                    return (1.0 - root.progress) * root._safeDistance
                if (root.mode === "slideDown")
                    return -(1.0 - root.progress) * root._safeDistance
                return 0
            }
        }
    }
}
