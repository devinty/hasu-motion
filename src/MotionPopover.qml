import QtQuick
import QtQuick.Controls

Popup {
    id: control

    property real cornerRadius: Theme.cornerMd
    property real maxWidth: 400
    property real minWidth: 160

    padding: Theme.cardPadding
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    implicitWidth: Math.min(isFinite(maxWidth) ? maxWidth : 400, Math.max(isFinite(minWidth) ? minWidth : 160, implicitContentWidth + leftPadding + rightPadding))

    enter: Transition {
        enabled: Theme.motionEnabled
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: Theme.scaledDuration(140); easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 0.96; to: 1.0; duration: Theme.scaledDuration(160); easing.type: Easing.OutCubic }
        }
    }

    exit: Transition {
        enabled: Theme.motionEnabled
        NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: Theme.scaledDuration(100); easing.type: Easing.InCubic }
    }

    background: Surface {
        tone: "floating"
        outlined: true
        elevation: 2
        cornerRadius: control.cornerRadius
        padding: 0
    }
}
