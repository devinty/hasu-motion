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

    default property alias contentData: inner.data

    implicitWidth: inner.implicitWidth
    implicitHeight: inner.implicitHeight

    Item {
        id: inner
        anchors.fill: parent
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height

        scale: !Theme.motionEnabled
            ? 1.0
            : (root._pressed ? root.pressScale : (root._hovered ? root.hoverScale : 1.0))

        Behavior on scale {
            enabled: Theme.motionEnabled
            Spring { preset: root.springPreset }
        }

        transform: Translate {
            x: Theme.motionEnabled ? root._offsetX : 0
            y: Theme.motionEnabled ? root._offsetY : 0

            Behavior on x {
                enabled: Theme.motionEnabled
                Spring { preset: root.springPreset }
            }
            Behavior on y {
                enabled: Theme.motionEnabled
                Spring { preset: root.springPreset }
            }
        }
    }

    HoverHandler {
        id: hoverHandler
        enabled: Theme.motionEnabled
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
            var limit = root.maxOffset * Theme.effectiveIntensity
            root._offsetX = Math.max(-limit, Math.min(limit, nx * limit))
            root._offsetY = Math.max(-limit, Math.min(limit, ny * limit))
        }
    }

    TapHandler {
        enabled: root.pressable
        onPressedChanged: root._pressed = pressed
    }
}
