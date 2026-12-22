import QtQuick
import QtQuick.Controls

RadioButton {
    id: control

    spacing: Theme.spaceSm
    font.pixelSize: Theme.bodyMediumSize
    hoverEnabled: true
    activeFocusOnTab: true
    Accessible.role: Accessible.RadioButton
    Accessible.name: text

    implicitHeight: Math.max(Theme.compactControlHeight, Math.max(22, labelItem.implicitHeight) + topPadding + bottomPadding)
    implicitWidth: indicatorBox.width + (text.length > 0 ? spacing + labelItem.implicitWidth : 0) + leftPadding + rightPadding

    indicator: Rectangle {
        id: indicatorBox
        x: control.leftPadding
        y: (control.height - height) * 0.5
        width: 22
        height: 22
        radius: 11
        color: control.hovered && control.enabled ? Theme.surfaceHigh : Theme.surfaceRecessed
        border.width: 2
        border.color: !control.enabled
            ? Theme.outline
            : (control.checked || control.hovered ? Theme.accent : Theme.outlineStrong)
        opacity: control.enabled ? 1.0 : 0.45

        Rectangle {
            visible: control.checked
            width: 10
            height: 10
            radius: 5
            anchors.centerIn: parent
            color: Theme.accent
            scale: control.checked ? 1.0 : 0.2
            Behavior on scale {
                enabled: Theme.motionEnabled
                Spring { preset: "snappy" }
            }
        }

        FocusRing {
            target: indicatorBox
            active: control.visualFocus
            radius: 11
            strokeWidth: Theme.focusStrokeWidth
            outset: 2
        }
    }

    contentItem: Label {
        id: labelItem
        text: control.text
        font: control.font
        color: control.enabled ? Theme.ink : Theme.inkDisabled
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        leftPadding: control.indicator.width + (text.length > 0 ? control.spacing : 0)
    }
}
