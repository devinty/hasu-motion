import QtQuick

Surface {
    id: root

    property bool allowHorizontal: true
    property bool allowVertical: true
    property bool dismissible: false
    property real dismissThreshold: 120
    property real dismissDistance: 360
    property real maxElasticOffset: 90
    property string springPreset: "expressive"

    readonly property bool dragging: dragHandler.active
    readonly property bool dismissedState: _isDismissed
    readonly property real offsetX: springX.value
    readonly property real offsetY: springY.value

    signal dismissed(int direction)
    signal snappedBack()

    property bool _isDismissed: false
    property real _dragOriginX: 0
    property real _dragOriginY: 0
    property real _lastVx: 0
    property real _lastVy: 0

    function reset() {
        _isDismissed = false
        springX.retarget(0, 0)
        springY.retarget(0, 0)
    }

    function _rubberBand(delta, limit) {
        if (limit <= 0)
            return delta
        var absDelta = Math.abs(delta)
        if (absDelta <= limit)
            return delta
        var extra = absDelta - limit
        var damped = limit + extra / (1.0 + extra / Math.max(24, limit * 0.8))
        return delta < 0 ? -damped : damped
    }

    tone: "elevated"
    outlined: true
    focus: true
    activeFocusOnTab: true
    Accessible.role: Accessible.Pane

    opacity: dismissible && _isDismissed
        ? Math.max(0.0, 1.0 - Math.abs(springX.value) / Math.max(1, dismissDistance))
        : 1.0

    rotation: Theme.motionEnabled
        ? Math.max(-14, Math.min(14, springX.value * 0.045 * Theme.effectiveIntensity))
        : 0

    scale: dragHandler.active && Theme.motionEnabled ? 1.02 : 1.0
    Behavior on scale {
        enabled: Theme.motionEnabled
        Spring { preset: "snappy" }
    }

    transform: Translate {
        x: springX.value
        y: springY.value
    }

    FocusRing {
        target: root
        active: root.visualFocus || root.activeFocus
        radius: root.cornerRadius
    }

    SpringDynamics {
        id: springX
        preset: root.springPreset
        target: 0
    }

    SpringDynamics {
        id: springY
        preset: root.springPreset
        target: 0
    }

    Keys.onLeftPressed: function(event) {
        if (dismissible) {
            _isDismissed = true
            springX.retarget(-dismissDistance, -420)
            dismissed(-1)
        } else {
            springX.impulse(-380)
        }
        event.accepted = true
    }

    Keys.onRightPressed: function(event) {
        if (dismissible) {
            _isDismissed = true
            springX.retarget(dismissDistance, 420)
            dismissed(1)
        } else {
            springX.impulse(380)
        }
        event.accepted = true
    }

    Keys.onEscapePressed: function(event) {
        reset()
        event.accepted = true
    }

    DragHandler {
        id: dragHandler
        target: null
        dragThreshold: 4
        xAxis.enabled: root.allowHorizontal
        yAxis.enabled: root.allowVertical

        onActiveChanged: {
            if (active) {
                root._dragOriginX = springX.value
                root._dragOriginY = springY.value
                root._lastVx = 0
                root._lastVy = 0
                springX.snap(springX.value)
                springY.snap(springY.value)
            } else {
                var vx = root.allowHorizontal ? root._lastVx : 0
                var vy = root.allowVertical ? root._lastVy : 0
                var projectedX = springX.value + vx * 0.14
                if (root.dismissible && Math.abs(projectedX) >= root.dismissThreshold) {
                    var dir = projectedX >= 0 ? 1 : -1
                    root._isDismissed = true
                    springX.retarget(dir * root.dismissDistance, vx)
                    springY.retarget(springY.value + vy * 0.08, vy)
                    root.dismissed(dir)
                } else {
                    root._isDismissed = false
                    springX.retarget(0, vx)
                    springY.retarget(0, vy)
                    root.snappedBack()
                }
            }
        }

        onActiveTranslationChanged: {
            if (!active)
                return
            if (root.allowHorizontal) {
                var rawX = root._dragOriginX + activeTranslation.x
                springX.snap(root.dismissible ? rawX : root._rubberBand(rawX, root.maxElasticOffset))
            }
            if (root.allowVertical) {
                var rawY = root._dragOriginY + activeTranslation.y
                springY.snap(root._rubberBand(rawY, root.maxElasticOffset * 0.65))
            }
            root._lastVx = centroid.velocity.x
            root._lastVy = centroid.velocity.y
        }
    }
}
