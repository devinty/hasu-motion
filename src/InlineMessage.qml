import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "." as Motion

Rectangle {
    id: root

    property string tone: "info" // "info" | "success" | "warning" | "danger" | "neutral"
    property string title: ""
    property string message: ""
    property string actionText: ""
    property bool dismissible: false

    signal actionClicked()
    signal dismissed()

    readonly property color _fg: {
        switch (tone) {
        case "success":
            return Theme.success
        case "warning":
            return Theme.warning
        case "danger":
            return Theme.danger
        case "neutral":
            return Theme.inkMuted
        case "info":
        default:
            return Theme.info
        }
    }
    readonly property color _bg: {
        switch (tone) {
        case "success":
            return Theme.successSoft
        case "warning":
            return Theme.warningSoft
        case "danger":
            return Theme.dangerSoft
        case "neutral":
            return Theme.surfaceHigh
        case "info":
        default:
            return Theme.infoSoft
        }
    }

    implicitWidth: 320
    implicitHeight: row.implicitHeight + Theme.cardPadding * 2
    radius: Theme.cornerMd
    color: _bg
    border.width: Theme.isHighContrast ? 2 : 1
    border.color: _fg

    Accessible.role: Accessible.AlertMessage
    Accessible.name: title.length > 0 ? (title + ": " + message) : message

    RowLayout {
        id: row
        anchors.fill: parent
        anchors.margins: Theme.cardPadding
        spacing: Theme.itemSpacing

        Rectangle {
            Layout.preferredWidth: 8
            Layout.preferredHeight: 8
            Layout.alignment: Qt.AlignTop
            Layout.topMargin: 6
            radius: 4
            color: root._fg
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: 2

            Label {
                visible: root.title.length > 0
                Layout.fillWidth: true
                text: root.title
                color: Theme.ink
                font.pixelSize: Theme.bodyMediumSize
                font.bold: true
                wrapMode: Text.WordWrap
            }

            Label {
                visible: root.message.length > 0
                Layout.fillWidth: true
                text: root.message
                color: Theme.ink
                font.pixelSize: Theme.bodySmallSize
                wrapMode: Text.WordWrap
            }
        }

        Motion.Action {
            visible: root.actionText.length > 0
            text: root.actionText
            variant: "outlined"
            Layout.alignment: Qt.AlignVCenter
            onClicked: root.actionClicked()
        }

        AbstractButton {
            id: dismissBtn
            visible: root.dismissible
            implicitWidth: 28
            implicitHeight: 28
            Layout.alignment: Qt.AlignTop
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Dismiss")
            onClicked: root.dismissed()
            background: Rectangle {
                radius: 14
                color: dismissBtn.hovered ? Theme.pressLayer : "transparent"
            }
            contentItem: Label {
                text: "×"
                color: Theme.ink
                font.pixelSize: 16
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
