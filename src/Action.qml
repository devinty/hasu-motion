import QtQuick
import QtQuick.Controls

Button {
    id: control
    property bool emphasized: true
    implicitHeight: 48
    leftPadding: 20
    rightPadding: 20
    contentItem: Label {
        text: control.text
        color: control.emphasized ? Theme.onAccent : Theme.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.bold: true
    }
    background: Rectangle {
        color: control.emphasized ? Theme.accent : Theme.surface
        opacity: control.enabled ? 1 : 0.5
        radius: control.down ? 16 : 24
        border.width: control.visualFocus ? 3 : 0
        border.color: control.emphasized ? Theme.onAccent : Theme.accent
        Behavior on radius {
            enabled: !Theme.reducedMotion
            Spring {}
        }
    }
    scale: control.down && !Theme.reducedMotion ? 0.96 : 1
    Behavior on scale {
        enabled: !Theme.reducedMotion
        Spring {}
    }
}
