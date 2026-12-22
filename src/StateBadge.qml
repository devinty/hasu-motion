import QtQuick
import QtQuick.Controls

Rectangle {
    id: root

    property string text: ""
    property string tone: "neutral" // "neutral" | "accent" | "info" | "success" | "warning" | "danger"
    property bool outlined: false
    property bool compact: false
    property bool dot: false

    readonly property color _bgColor: {
        switch (tone) {
        case "accent":
            return Theme.accentSoft
        case "info":
            return Theme.infoSoft
        case "success":
            return Theme.successSoft
        case "warning":
            return Theme.warningSoft
        case "danger":
            return Theme.dangerSoft
        case "neutral":
        default:
            return Theme.surfaceHigh
        }
    }

    readonly property color _fgColor: {
        switch (tone) {
        case "accent":
            return Theme.accent
        case "info":
            return Theme.info
        case "success":
            return Theme.success
        case "warning":
            return Theme.warning
        case "danger":
            return Theme.danger
        case "neutral":
        default:
            return Theme.inkMuted
        }
    }

    readonly property real _padX: compact ? 8 : 10
    readonly property real _padY: compact ? 3 : 5
    readonly property real _dotSize: compact ? 6 : 7
    readonly property real _dotGap: dot ? (_dotSize + 6) : 0

    implicitHeight: Math.max(compact ? 22 : 26, labelItem.implicitHeight + _padY * 2)
    implicitWidth: Math.max(implicitHeight, labelItem.implicitWidth + _padX * 2 + _dotGap)
    radius: height * 0.5
    color: outlined ? "transparent" : _bgColor
    border.width: outlined ? 1 : 0
    border.color: _fgColor

    Accessible.role: Accessible.StaticText
    Accessible.name: text

    Behavior on color {
        id: bgBehavior
        enabled: Theme.motionEnabled
        ColorAnimation { id: bgAnim; duration: Theme.scaledDuration(Theme.durationFast) }
    }
    Behavior on border.color {
        id: borderBehavior
        enabled: Theme.motionEnabled
        ColorAnimation { id: borderAnim; duration: Theme.scaledDuration(Theme.durationFast) }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                bgBehavior.enabled = false
                borderBehavior.enabled = false
                labelBehavior.enabled = false
                if (bgAnim.running)
                    bgAnim.complete()
                if (borderAnim.running)
                    borderAnim.complete()
                if (labelAnim.running)
                    labelAnim.complete()
                root.color = Qt.binding(function() { return root.outlined ? "transparent" : root._bgColor })
                root.border.color = Qt.binding(function() { return root._fgColor })
                labelItem.color = Qt.binding(function() { return root._fgColor })
            } else {
                bgBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
                borderBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
                labelBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
            }
        }
    }

    Rectangle {
        visible: root.dot
        width: root._dotSize
        height: root._dotSize
        radius: width * 0.5
        color: root._fgColor
        x: root._padX
        anchors.verticalCenter: parent.verticalCenter
    }

    Label {
        id: labelItem
        text: root.text
        color: root._fgColor
        font.pixelSize: root.compact ? Theme.captionSize - 1 : Theme.captionSize
        font.bold: true
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
        x: root._padX + root._dotGap
        width: Math.max(0, root.width - root._padX * 2 - root._dotGap)
        anchors.verticalCenter: parent.verticalCenter

        Behavior on color {
            id: labelBehavior
            enabled: Theme.motionEnabled
            ColorAnimation { id: labelAnim; duration: Theme.scaledDuration(Theme.durationFast) }
        }
    }
}
