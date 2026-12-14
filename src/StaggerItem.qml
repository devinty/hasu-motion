import QtQuick

Reveal {
    id: root

    property StaggerGroup group: null
    property int index: 0
    property int count: 0
    property int stepDelay: group ? group.stepDelay : 45
    property bool targetShown: group ? group.shown : true
    property bool animateOnMount: true

    mode: group ? group.mode : "slideUp"
    distance: group ? group.distance : 20
    springPreset: group ? group.springPreset : "expressive"

    property bool _initialized: false

    shown: false

    function _applyTarget(immediate) {
        staggerTimer.stop()
        if (immediate || !Theme.motionEnabled) {
            root.shown = root.targetShown
            return
        }
        var delay = 0
        if (root.targetShown) {
            delay = Theme.staggerDelay(root.index, root.stepDelay)
        } else {
            var exitStep = Math.round(root.stepDelay * 0.65)
            if (root.group && root.group.reverseOnExit) {
                var maxIdx = Math.max(root.count - 1, root.group._highestIndex, root.index)
                delay = Theme.staggerDelay(Math.max(0, maxIdx - root.index), exitStep)
            } else {
                delay = Theme.staggerDelay(root.index, exitStep)
            }
        }
        if (delay <= 0) {
            root.shown = root.targetShown
        } else {
            staggerTimer.interval = delay
            staggerTimer.restart()
        }
    }

    Component.onCompleted: {
        if (group)
            group.registerIndex(index)
        _initialized = true
        if (targetShown) {
            _applyTarget(!animateOnMount)
        } else {
            shown = false
        }
    }

    onIndexChanged: {
        if (group)
            group.registerIndex(index)
    }

    onTargetShownChanged: {
        if (_initialized)
            _applyTarget(false)
    }

    Timer {
        id: staggerTimer
        repeat: false
        onTriggered: root.shown = root.targetShown
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                staggerTimer.stop()
                root.shown = root.targetShown
            }
        }
    }
}
