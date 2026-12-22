import QtQuick

Item {
    id: root

    property real maxOffset: 10
    property real hoverScale: 1.03
    property real pressScale: 0.97
    property bool pressable: true
    property string springPreset: "snappy"

    property real _offsetX: 0
    property real _offsetY: 0
    property bool _hovered: false
    property bool _pressed: false

    readonly property bool _hoverActive: root.enabled && Theme.motionEnabled
    readonly property real _safeMaxOffset: isFinite(maxOffset) ? Math.max(0.0, maxOffset) : 0.0
    readonly property real _safeHoverScale: isFinite(hoverScale) ? hoverScale : 1.0
    readonly property real _safePressScale: isFinite(pressScale) ? pressScale : 1.0

    function _resetHoverState() {
        root._hovered = false
        root._offsetX = 0
        root._offsetY = 0
    }

    on_HoverActiveChanged: {
        scaleBehavior.enabled = _hoverActive
        offsetXBehavior.enabled = _hoverActive
        offsetYBehavior.enabled = _hoverActive
        if (!_hoverActive) {
            _resetHoverState()
            if (scaleSpring.running)
                scaleSpring.complete()
            if (offsetXSpring.running)
                offsetXSpring.complete()
            if (offsetYSpring.running)
                offsetYSpring.complete()
        }
    }

    onPressableChanged: {
        if (!pressable)
            root._pressed = false
    }

    onEnabledChanged: {
        if (!enabled) {
            _resetHoverState()
            root._pressed = false
        }
    }

    default property alias contentData: inner.data

    implicitWidth: inner.implicitWidth
    implicitHeight: inner.implicitHeight

    Item {
        id: inner
        anchors.fill: parent
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height

        scale: !root._hoverActive
            ? 1.0
            : (root._pressed ? root._safePressScale : (root._hovered ? root._safeHoverScale : 1.0))

        Behavior on scale {
            id: scaleBehavior
            enabled: root._hoverActive
            Spring { id: scaleSpring; preset: root.springPreset }
        }

        transform: Translate {
            x: root._hoverActive ? root._offsetX : 0
            y: root._hoverActive ? root._offsetY : 0

            Behavior on x {
                id: offsetXBehavior
                enabled: root._hoverActive
                Spring { id: offsetXSpring; preset: root.springPreset }
            }
            Behavior on y {
                id: offsetYBehavior
                enabled: root._hoverActive
                Spring { id: offsetYSpring; preset: root.springPreset }
            }
        }
    }

    HoverHandler {
        id: hoverHandler
        enabled: root._hoverActive
        onHoveredChanged: {
            root._hovered = hovered
            if (!hovered) {
                root._offsetX = 0
                root._offsetY = 0
            }
        }
        onPointChanged: {
            if (!hovered || root.width <= 0 || root.height <= 0)
                return
            var nx = (point.position.x / root.width - 0.5) * 2.0
            var ny = (point.position.y / root.height - 0.5) * 2.0
            var limit = root._safeMaxOffset * Theme.effectiveIntensity
            root._offsetX = Math.max(-limit, Math.min(limit, nx * limit))
            root._offsetY = Math.max(-limit, Math.min(limit, ny * limit))
        }
    }

    TapHandler {
        enabled: root.enabled && root.pressable
        onPressedChanged: root._pressed = pressed
    }
}
