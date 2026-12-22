import QtQuick
import QtQuick.Controls

Slider {
    id: control

    property string tone: "accent" // "accent" | "secondary" | "success" | "warning" | "danger" | "info"

    readonly property color fillColor: {
        switch (tone) {
        case "secondary":
            return Theme.accentSecondary
        case "success":
            return Theme.success
        case "warning":
            return Theme.warning
        case "danger":
            return Theme.danger
        case "info":
            return Theme.info
        case "accent":
        default:
            return Theme.accent
        }
    }

    implicitWidth: 220
    implicitHeight: Math.max(Theme.compactControlHeight, 32)
    hoverEnabled: true
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider

    background: Rectangle {
        x: control.leftPadding
        y: control.topPadding + control.availableHeight * 0.5 - height * 0.5
        implicitWidth: 200
        implicitHeight: 6
        width: control.availableWidth
        height: implicitHeight
        radius: 3
        color: Theme.outline
        opacity: control.enabled ? 1.0 : 0.45

        Rectangle {
            width: control.visualPosition * parent.width
            height: parent.height
            color: control.fillColor
            radius: 3
        }
    }

    handle: Rectangle {
        id: thumb
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + control.availableHeight * 0.5 - height * 0.5
        implicitWidth: 20
        implicitHeight: 20
        radius: 10
        color: control.pressed ? Theme.accentSoft : Theme.surfaceElevated
        border.width: control.visualFocus ? Theme.focusStrokeWidth + 1 : 2
        border.color: control.enabled ? control.fillColor : Theme.outlineStrong
        scale: control.pressed && Theme.motionEnabled ? 1.15 : (control.hovered && control.enabled && Theme.motionEnabled ? 1.08 : 1.0)
        opacity: control.enabled ? 1.0 : 0.5

        Behavior on scale {
            enabled: Theme.motionEnabled
            Spring { preset: "snappy" }
        }

        FocusRing {
            target: thumb
            active: control.visualFocus
            radius: 10
            strokeWidth: Theme.focusStrokeWidth
            outset: 3
        }
    }
}
