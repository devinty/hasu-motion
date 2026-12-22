import QtQuick
import QtQuick.Controls

CheckBox {
    id: control

    spacing: Theme.spaceSm
    font.pixelSize: Theme.bodyMediumSize
    hoverEnabled: true
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: text

    implicitHeight: Math.max(Theme.compactControlHeight, Math.max(22, labelItem.implicitHeight) + topPadding + bottomPadding)
    implicitWidth: indicatorBox.width + (text.length > 0 ? spacing + labelItem.implicitWidth : 0) + leftPadding + rightPadding

    indicator: Rectangle {
        id: indicatorBox
        x: control.leftPadding
        y: (control.height - height) * 0.5
        width: 22
        height: 22
        radius: Theme.cornerXs
        color: control.checked ? Theme.accent : (control.hovered && control.enabled ? Theme.surfaceHigh : Theme.surfaceRecessed)
        border.width: control.checked ? 0 : (Theme.isHighContrast ? 2 : 2)
        border.color: !control.enabled
            ? Theme.outline
            : (control.hovered ? Theme.accent : Theme.outlineStrong)
        opacity: control.enabled ? 1.0 : 0.45

        Behavior on color {
            enabled: Theme.motionEnabled
            ColorAnimation { duration: Theme.scaledDuration(Theme.durationFast) }
        }

        Label {
            visible: control.checkState === Qt.Checked
            anchors.centerIn: parent
            text: "✓"
            color: Theme.onAccent
            font.pixelSize: 13
            font.bold: true
        }

        Rectangle {
            visible: control.checkState === Qt.PartiallyChecked
            width: 10
            height: 2.5
            radius: 1.25
            anchors.centerIn: parent
            color: Theme.onAccent
        }

        FocusRing {
            target: indicatorBox
            active: control.visualFocus
            radius: Theme.cornerXs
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
