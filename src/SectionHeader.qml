import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property string title: ""
    property string subtitle: ""
    property string badgeText: ""
    property string badgeTone: "neutral"

    default property alias trailing: trailingFlow.data

    implicitWidth: Math.max(160, row.implicitWidth)
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: Theme.spaceSm

        ColumnLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            spacing: 2

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceSm

                Label {
                    text: root.title
                    color: Theme.ink
                    font.pixelSize: Theme.titleMediumSize
                    font.bold: true
                    elide: Text.ElideRight
                    Layout.fillWidth: false
                    Layout.maximumWidth: Math.max(0, row.width - (root.badgeText.length > 0 ? 96 : 0))
                }

                StateBadge {
                    visible: root.badgeText.length > 0
                    text: root.badgeText
                    tone: root.badgeTone
                    compact: true
                }

                Item { Layout.fillWidth: true }
            }

            Label {
                visible: root.subtitle.length > 0
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: root.subtitle
                color: Theme.inkMuted
                font.pixelSize: Theme.captionSize
            }
        }

        Row {
            id: trailingFlow
            visible: children.length > 0
            spacing: Theme.toolbarSpacing
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
