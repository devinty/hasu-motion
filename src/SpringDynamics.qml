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
    property bool _retargeting: false

    signal settled()

    function _velocityEpsilon() {
        var eps = (isFinite(epsilon) && epsilon > 0) ? epsilon : 0.01
        return eps * 12.0
    }

    function _shouldAnimate() {
        var eps = (isFinite(epsilon) && epsilon > 0) ? epsilon : 0.01
        return Math.abs(target - value) > eps || Math.abs(velocity) > _velocityEpsilon()
    }

    function _snapAndMaybeSettle(newValue, emitSettled) {
        var wasActive = _active
        var changed = false
        _active = false
        velocity = 0
        if (newValue !== undefined && isFinite(newValue)) {
            changed = (value !== newValue)
            value = newValue
        }
        if (emitSettled && (wasActive || changed))
            settled()
    }

    function impulse(deltaVelocity) {
        if (!isFinite(deltaVelocity))
            return
        if (!enabled) {
            _snapAndMaybeSettle(target, true)
            return
        }
        var nextVel = velocity + deltaVelocity
        if (!isFinite(nextVel))
            return
        velocity = nextVel
        if (_shouldAnimate())
            _active = true
    }

    function snap(newValue) {
        _active = false
        velocity = 0
        if (newValue !== undefined && isFinite(newValue))
            value = newValue
    }

    function retarget(newTarget, newVelocity) {
        if (!isFinite(newTarget))
            return
        if (!enabled) {
            _retargeting = true
            target = newTarget
            _retargeting = false
            _snapAndMaybeSettle(newTarget, true)
            return
        }
        if (newVelocity !== undefined && isFinite(newVelocity))
            velocity = newVelocity
        _retargeting = true
        target = newTarget
        _retargeting = false
        if (_shouldAnimate()) {
            _active = true
        } else {
            _snapAndMaybeSettle(newTarget, true)
        }
    }

    // Exact analytical damped harmonic oscillator step (frame-rate independent, unconditionally stable).
    function _advance(dt) {
        if (!isFinite(dt) || dt <= 0)
            dt = 0.016
        if (dt > 0.05)
            dt = 0.05

        var k = (isFinite(root.stiffness) && root.stiffness > 0) ? Math.max(1.0, root.stiffness) : 260.0
        var m = (isFinite(root.mass) && root.mass > 0) ? Math.max(0.01, root.mass) : 1.0
        var zeta = (isFinite(root.dampingRatio) && root.dampingRatio > 0) ? Math.max(0.05, root.dampingRatio) : 0.62
        var eps = (isFinite(root.epsilon) && root.epsilon > 0) ? root.epsilon : 0.01

        var tgt = isFinite(root.target) ? root.target : 0.0
        var x0 = (isFinite(root.value) ? root.value : tgt) - tgt
        var v0 = isFinite(root.velocity) ? root.velocity : 0.0
        var omega0 = Math.sqrt(k / m)

        var x1 = 0.0
        var v1 = 0.0

        if (zeta < 0.9999) {
            // Underdamped
            var omegaD = omega0 * Math.sqrt(1.0 - zeta * zeta)
            var decay = Math.exp(-zeta * omega0 * dt)
            var cosT = Math.cos(omegaD * dt)
            var sinT = Math.sin(omegaD * dt)
            var coeff = (v0 + zeta * omega0 * x0) / omegaD
            x1 = decay * (x0 * cosT + coeff * sinT)
            v1 = decay * ((coeff * omegaD - zeta * omega0 * x0) * cosT
                          - (x0 * omegaD + zeta * omega0 * coeff) * sinT)
        } else if (zeta <= 1.0001) {
            // Critically damped
            var cDecay = Math.exp(-omega0 * dt)
            var b = v0 + omega0 * x0
            x1 = cDecay * (x0 + b * dt)
            v1 = cDecay * (b - omega0 * (x0 + b * dt))
        } else {
            // Overdamped (Vieta's formula avoids catastrophic cancellation for large zeta; r1*r2 = omega0^2)
            var rootTerm = Math.sqrt(zeta * zeta - 1.0)
            var r2 = -omega0 * (zeta + rootTerm)
            var r1 = (omega0 * omega0) / r2
            var denom = r1 - r2
            var c2 = (r1 * x0 - v0) / denom
            var c1 = x0 - c2
            var e1 = Math.exp(r1 * dt)
            var e2 = Math.exp(r2 * dt)
            x1 = c1 * e1 + c2 * e2
            v1 = c1 * r1 * e1 + c2 * r2 * e2
        }

        if (!isFinite(x1) || !isFinite(v1)) {
            root.value = tgt
            root.velocity = 0
            root._active = false
            root.settled()
            return
        }

        var nextVal = tgt + x1
        if (Math.abs(x1) <= eps && Math.abs(v1) <= eps * 12.0) {
            root.value = tgt
            root.velocity = 0
            root._active = false
            root.settled()
        } else {
            root.velocity = v1
            root.value = nextVal
        }
    }

    Component.onCompleted: {
        _completed = true
        if (!isFinite(target))
            target = 0
        if (!animateOnMount || !enabled) {
            value = target
            velocity = 0
            _active = false
        } else if (_shouldAnimate()) {
            _active = true
        }
    }

    Component.onDestruction: {
        _active = false
    }

    onTargetChanged: {
        if (!_completed || _retargeting)
            return
        if (!isFinite(target))
            return
        if (!enabled) {
            _snapAndMaybeSettle(target, true)
            return
        }
        if (_shouldAnimate())
            _active = true
    }

    onEnabledChanged: {
        if (!enabled && _completed)
            _snapAndMaybeSettle(target, true)
    }

    property FrameAnimation _driver: FrameAnimation {
        running: root._active && root.enabled
        onTriggered: root._advance(frameTime)
    }
}
