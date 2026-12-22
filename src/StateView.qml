import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "." as Motion

// Generic state presentation for loading, empty, error, and unavailable views.
Surface {
    id: root

    property string state: "empty" // "loading" | "empty" | "error" | "unavailable"
    property string title: ""
    property string message: ""
    property string actionText: ""
    property string iconText: ""

    signal actionClicked()

    readonly property string _badgeText: {
        switch (state) {
        case "loading":
            return qsTr("Loading")
        case "error":
            return qsTr("Error")
        case "unavailable":
            return qsTr("Unavailable")
        case "empty":
        default:
            return qsTr("Empty")
        }
    }
    readonly property string _badgeTone: {
        switch (state) {
        case "loading":
            return "info"
        case "error":
            return "danger"
        case "unavailable":
            return "warning"
        case "empty":
        default:
            return "neutral"
        }
    }

    tone: "subtle"
    outlined: true
    cornerRadius: Theme.cornerLg
    padding: Theme.cardPadding * 1.5
    Accessible.role: state === "error" ? Accessible.AlertMessage : Accessible.StaticText
    Accessible.name: title.length > 0 ? (title + ": " + message) : _badgeText

    contentItem: ColumnLayout {
        spacing: Theme.spaceSm

        ProgressRing {
            visible: root.state === "loading"
            Layout.alignment: Qt.AlignHCenter
            size: 48
            thickness: 5
            indeterminate: root.state === "loading" && root.visible
            tone: "accent"
        }

        StateBadge {
            visible: root.state !== "loading"
            Layout.alignment: Qt.AlignHCenter
            text: root.iconText.length > 0 ? (root.iconText + " " + root._badgeText) : root._badgeText
            tone: root._badgeTone
            dot: true
        }

        Label {
            visible: root.title.length > 0
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: root.title
            color: Theme.ink
            font.pixelSize: Theme.titleMediumSize
            font.bold: true
        }

        Label {
            visible: root.message.length > 0
            Layout.fillWidth: true
            Layout.maximumWidth: 460
            Layout.alignment: Qt.AlignHCenter
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: root.message
            color: Theme.inkMuted
            font.pixelSize: Theme.bodySmallSize
        }

        Motion.Action {
            visible: root.actionText.length > 0 && root.state !== "loading"
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: Theme.spaceXs
            text: root.actionText
            variant: root.state === "error" ? "primary" : "outlined"
            onClicked: root.actionClicked()
        }
    }
}
