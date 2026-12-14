import QtQuick

QtObject {
    id: root

    property real target: 0
    property real value: 0
    property real velocity: 0
    property string preset: "expressive" // "expressive" | "snappy" | "bouncy" | "gentle" | "crisp" | "custom"
    property real stiffness: _presetParams.stiffness
    property real dampingRatio: _presetParams.dampingRatio
    property real mass: 1.0
    property real epsilon: 0.01
    property bool enabled: Theme.motionEnabled
    property bool animateOnMount: false

    readonly property bool running: _active
    readonly property var _presetParams: Theme.dynamicsPresetParams(preset)

    property bool _completed: false
    property bool _active: false

    signal settled()

    function impulse(deltaVelocity) {
        if (!enabled) {
            snap(target)
            return
        }
        velocity += deltaVelocity
        _active = true
    }

    function snap(newValue) {
        _active = false
        velocity = 0
        if (newValue !== undefined)
            value = newValue
    }

    function retarget(newTarget, newVelocity) {
        if (newVelocity !== undefined)
            velocity = newVelocity
        target = newTarget
        if (!enabled) {
            snap(newTarget)
            return
        }
        if (Math.abs(target - value) > epsilon || Math.abs(velocity) > epsilon * 10)
            _active = true
    }

    Component.onCompleted: {
        _completed = true
        if (!animateOnMount || !enabled) {
            value = target
            velocity = 0
            _active = false
        } else if (Math.abs(target - value) > epsilon) {
            _active = true
        }
    }

    onTargetChanged: {
        if (!_completed)
            return
        if (!enabled) {
            value = target
            velocity = 0
            _active = false
            settled()
            return
        }
        if (Math.abs(target - value) > epsilon || Math.abs(velocity) > epsilon * 10)
            _active = true
    }

    onEnabledChanged: {
        if (!enabled && _completed) {
            value = target
            velocity = 0
            _active = false
            settled()
        }
    }

    property FrameAnimation _driver: FrameAnimation {
        running: root._active && root.enabled
        onTriggered: {
            var dt = frameTime
            if (dt <= 0)
                dt = 0.016
            if (dt > 0.05)
                dt = 0.05

            var k = Math.max(1.0, root.stiffness)
            var m = Math.max(0.1, root.mass)
            var zeta = Math.max(0.05, root.dampingRatio)
            var c = 2.0 * zeta * Math.sqrt(k * m)

            var steps = Math.max(1, Math.ceil(dt / 0.004))
            var h = dt / steps
            var v = root.value
            var vel = root.velocity
            var tgt = root.target

            for (var i = 0; i < steps; ++i) {
                var displacement = v - tgt
                var accel = (-k * displacement - c * vel) / m
                vel += accel * h
                v += vel * h
            }

            if (Math.abs(v - tgt) <= root.epsilon && Math.abs(vel) <= root.epsilon * 12) {
                root.value = tgt
                root.velocity = 0
                root._active = false
                root.settled()
            } else {
                root.velocity = vel
                root.value = v
            }
        }
    }
}
