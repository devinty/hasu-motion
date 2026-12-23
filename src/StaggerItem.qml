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
            root._snapShown(root.targetShown)
            return
        }
        var delay = 0
        if (root.targetShown) {
            delay = Theme.staggerDelay(root.index, root.stepDelay)
        } else {
            var exitStep = Math.round((isFinite(root.stepDelay) ? root.stepDelay : 45) * 0.65)
            if (root.group && root.group.reverseOnExit) {
                var maxIdx = root.count > 0
                    ? Math.max(0, root.count - 1)
                    : Math.max(root.group._highestIndex, root.index)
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
            root._snapShown(false)
        }
    }

    Component.onDestruction: {
        staggerTimer.stop()
    }

    onGroupChanged: {
        if (group)
            group.registerIndex(index)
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
                root._snapShown(root.targetShown)
            }
        }
    }
}
