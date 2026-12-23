import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Lightweight virtualized-list row primitive (no ShaderEffects, no persistent springs per idle delegate).
AbstractButton {
    id: control

    property string leadingLabel: ""
    property string title: ""
    property string subtitle: ""
    property string badgeText: ""
    property string badgeTone: "neutral"
    property bool selected: false
    property bool showDivider: true

    default property alias trailingData: trailingRow.data

    padding: Theme.density === "compact" ? 8 : (Theme.density === "spacious" ? 16 : 12)
    leftPadding: Theme.cardPadding
    rightPadding: Theme.cardPadding
    hoverEnabled: true
    activeFocusOnTab: true
    Accessible.role: Accessible.ListItem
    Accessible.name: title

    implicitWidth: 240
    implicitHeight: Math.max(Theme.rowHeight, row.implicitHeight + topPadding + bottomPadding)

    background: Rectangle {
        color: !control.enabled
            ? "transparent"
            : (control.selected
                ? Theme.surfaceSelected
                : (control.down ? Theme.pressLayer : (control.hovered ? Theme.hoverLayer : "transparent")))

        Rectangle {
            visible: control.selected
            width: 3
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.topMargin: 6
            anchors.bottomMargin: 6
            radius: 1.5
            color: Theme.accent
        }

        Rectangle {
            visible: control.visualFocus
            anchors.fill: parent
            anchors.margins: 1
            color: "transparent"
            border.width: Theme.focusStrokeWidth
            border.color: Theme.focusIndicator
        }

        Rectangle {
            visible: control.showDivider
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: Theme.divider
            opacity: 0.65
        }
    }

    contentItem: RowLayout {
        id: row
        spacing: Theme.itemSpacing

        Label {
            visible: control.leadingLabel.length > 0
            text: control.leadingLabel
            color: control.selected ? Theme.accent : Theme.inkMuted
            font.pixelSize: Theme.labelMediumSize
            font.bold: true
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: 2

            Label {
                Layout.fillWidth: true
                text: control.title
                color: control.enabled ? Theme.ink : Theme.inkDisabled
                font.pixelSize: Theme.bodyMediumSize
                font.bold: control.selected
                elide: Text.ElideRight
            }

            Label {
                visible: control.subtitle.length > 0
                Layout.fillWidth: true
                text: control.subtitle
                color: control.enabled ? Theme.inkMuted : Theme.inkDisabled
                font.pixelSize: Theme.captionSize
                elide: Text.ElideRight
            }
        }

        StateBadge {
            visible: control.badgeText.length > 0
            text: control.badgeText
            tone: control.badgeTone
            compact: true
        }

        Row {
            id: trailingRow
            visible: children.length > 0
            spacing: Theme.spaceXs
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
