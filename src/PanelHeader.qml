import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property string title: ""
    property string subtitle: ""
    property string iconText: ""
    property string statusText: ""
    property string statusTone: "neutral"
    property string titleRole: "headline"
    property string titleMode: "simple" // "simple" | "words" | "chars" | "morph"
    property real stackBreakpoint: 640
    property bool showDivider: false

    default property alias actions: actionsContainer.data

    readonly property bool stacked: root.width > 0 && root.width < (isFinite(stackBreakpoint) ? stackBreakpoint : 640)
    readonly property int _hasActions: actionsContainer.children.length > 0 ? 1 : 0

    implicitWidth: Math.max(200, headerGrid.implicitWidth)
    implicitHeight: headerGrid.implicitHeight + (showDivider ? Theme.spaceMd + 1 : 0)

    GridLayout {
        id: headerGrid
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        columns: root.stacked ? 1 : 2
        columnSpacing: Theme.spaceMd
        rowSpacing: Theme.spaceSm

        ColumnLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            spacing: Theme.spaceXs

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceSm

                Label {
                    visible: root.iconText.length > 0
                    text: root.iconText
                    color: Theme.accent
                    font.pixelSize: Theme.titleSize
                    Layout.alignment: Qt.AlignVCenter
                }

                ExpressiveText {
                    id: headingText
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: root.title
                    role: root.titleRole
                    mode: root.titleMode
                    color: Theme.ink
                }

                StateBadge {
                    visible: root.statusText.length > 0
                    text: root.statusText
                    tone: root.statusTone
                    dot: true
                    compact: true
                    Layout.alignment: Qt.AlignVCenter
                }
            }

            Label {
                visible: root.subtitle.length > 0
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: root.subtitle
                color: Theme.inkMuted
                font.pixelSize: Theme.bodySize
            }
        }

        Flow {
            id: actionsContainer
            visible: root._hasActions > 0
            Layout.alignment: root.stacked ? Qt.AlignLeft : (Qt.AlignRight | Qt.AlignVCenter)
            Layout.maximumWidth: root.stacked ? Math.max(0, root.width) : Math.max(0, root.width * 0.55)
            spacing: Theme.toolbarSpacing
        }
    }

    Rectangle {
        visible: root.showDivider
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: Theme.divider
    }
}
