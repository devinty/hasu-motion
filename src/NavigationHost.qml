import QtQuick

Item {
    id: root

    property var transitionKey: 0
    property int direction: 1 // 1 = forward, -1 = backward, 0 = crossfade only
    property real slideDistance: 18
    property string springPreset: "snappy"
    property bool animateOnMount: false

    readonly property real progress: transitionSpring.value
    readonly property bool transitioning: transitionSpring.running

    default property alias contentData: contentLayer.data

    implicitWidth: contentLayer.implicitWidth
    implicitHeight: contentLayer.implicitHeight
    clip: transitioning

    property bool _completed: false
    property int _activeDir: 0
    property var _lastKey: undefined

    function trigger(dir) {
        if (dir !== undefined)
            _activeDir = dir
        else
            _activeDir = direction
        if (!Theme.motionEnabled || !visible) {
            transitionSpring.target = 1.0
            transitionSpring.snap(1.0)
            return
        }
        transitionSpring.snap(0.0)
        transitionSpring.retarget(1.0, 0.0)
    }

    onVisibleChanged: {
        if (!visible && transitionSpring.running) {
            transitionSpring.target = 1.0
            transitionSpring.snap(1.0)
        }
    }

    SpringDynamics {
        id: transitionSpring
        preset: root.springPreset
        target: 1.0
        value: 1.0
    }

    Component.onCompleted: {
        _lastKey = transitionKey
        _completed = true
        if (animateOnMount && Theme.motionEnabled) {
            trigger(direction)
        } else {
            transitionSpring.target = 1.0
            transitionSpring.snap(1.0)
        }
    }

    onTransitionKeyChanged: {
        if (!_completed)
            return
        if (transitionKey === _lastKey)
            return
        var nextDir = direction
        if (typeof transitionKey === "number" && typeof _lastKey === "number" && direction !== 0)
            nextDir = transitionKey >= _lastKey ? 1 : -1
        _lastKey = transitionKey
        trigger(nextDir)
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                transitionSpring.target = 1.0
                transitionSpring.snap(1.0)
            }
        }
    }

    Item {
        id: contentLayer
        anchors.fill: parent
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height

        opacity: Theme.motionEnabled
            ? Math.max(0.0, Math.min(1.0, 0.25 + 0.75 * transitionSpring.value))
            : 1.0

        transform: Translate {
            x: Theme.motionEnabled
                ? (1.0 - transitionSpring.value) * (isFinite(root.slideDistance) ? root.slideDistance : 0) * root._activeDir
                : 0
        }
    }
}
