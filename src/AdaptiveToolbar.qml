import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property string title: ""
    property string subtitle: ""
    property real stackBreakpoint: 560

    property alias leading: leadingRow.data
    property alias primaryActions: primaryFlow.data
    property alias secondaryActions: secondaryFlow.data

    readonly property bool stacked: root.width > 0 && root.width < (isFinite(stackBreakpoint) ? stackBreakpoint : 560)

    implicitWidth: Math.max(200, grid.implicitWidth)
    implicitHeight: grid.implicitHeight

    GridLayout {
        id: grid
        anchors.fill: parent
        columns: root.stacked ? 1 : 2
        columnSpacing: Theme.toolbarSpacing
        rowSpacing: Theme.spaceSm

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            spacing: Theme.toolbarSpacing

            Row {
                id: leadingRow
                visible: children.length > 0
                spacing: Theme.toolbarSpacing
                Layout.alignment: Qt.AlignVCenter
            }

            ColumnLayout {
                visible: root.title.length > 0 || root.subtitle.length > 0
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 1
                Label {
                    visible: root.title.length > 0
                    Layout.fillWidth: true
                    text: root.title
                    color: Theme.ink
                    font.pixelSize: Theme.titleMediumSize
                    font.bold: true
                    elide: Text.ElideRight
                }
                Label {
                    visible: root.subtitle.length > 0
                    Layout.fillWidth: true
                    text: root.subtitle
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize
                    elide: Text.ElideRight
                }
            }
        }

        Flow {
            Layout.alignment: root.stacked ? Qt.AlignLeft : (Qt.AlignRight | Qt.AlignVCenter)
            Layout.maximumWidth: Math.max(0, root.width)
            spacing: Theme.toolbarSpacing

            Flow {
                id: secondaryFlow
                visible: children.length > 0
                spacing: Theme.toolbarSpacing
            }
            Flow {
                id: primaryFlow
                visible: children.length > 0
                spacing: Theme.toolbarSpacing
            }
        }
    }
}
