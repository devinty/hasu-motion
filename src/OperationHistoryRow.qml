import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "." as Motion

// Lightweight virtualized-list-ready row for operation / release history entries.
// Zero shaders, zero timers, zero persistent springs per delegate — safe for 10,000-row ListViews.
Item {
    id: root

    property string title: ""
    property string version: ""
    property string channel: ""
    property string revision: ""
    property string timestamp: ""
    property string subtitle: ""
    property string status: "success" // maps to StatusIndicator statuses
    property string statusLabel: ""
    property string actionText: ""
    property bool selected: false
    property bool showDivider: true
    property bool expandOnClick: false
    property bool expanded: false
    property real stackBreakpoint: 480

    default property alias detailsData: detailsCol.data

    signal clicked()
    signal actionClicked()

    readonly property bool _stacked: width > 0 && width < (isFinite(stackBreakpoint) ? stackBreakpoint : 480)
    readonly property bool _hasDetails: detailsCol.children.length > 0
    readonly property string _displayStatus: {
        if (statusLabel.length > 0) return statusLabel
        switch (status) {
        case "success": return qsTr("Installed")
        case "failed":
        case "error": return qsTr("Failed")
        case "warning": return qsTr("Warning")
        case "recovery": return qsTr("Rolled back")
        case "cancelled": return qsTr("Cancelled")
        case "paused": return qsTr("Paused")
        default: return qsTr("Recorded")
        }
    }
    readonly property string _statusGlyph: {
        switch (status) {
        case "success": return "✓"
        case "failed":
        case "error": return "×"
        case "warning": return "!"
        case "recovery": return "↺"
        case "cancelled": return "–"
        case "paused": return "‖"
        default: return "•"
        }
    }
    readonly property string _statusTone: {
        switch (status) {
        case "success": return "success"
        case "failed":
        case "error": return "danger"
        case "warning":
        case "recovery":
        case "paused": return "warning"
        case "cancelled":
        default: return "neutral"
        }
    }

    implicitWidth: 320
    implicitHeight: Math.max(Theme.rowHeight, containerCol.implicitHeight)

    ColumnLayout {
        id: containerCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 0

        AbstractButton {
            id: rowBtn
            Layout.fillWidth: true
            implicitHeight: Math.max(Theme.rowHeight, rowGrid.implicitHeight + topPadding + bottomPadding)
            leftPadding: Theme.cardPadding
            rightPadding: Theme.cardPadding
            topPadding: Math.round(Theme.cardPadding * 0.65)
            bottomPadding: Math.round(Theme.cardPadding * 0.65)
            hoverEnabled: true
            activeFocusOnTab: true
            Accessible.role: Accessible.ListItem
            Accessible.name: {
                var parts = []
                if (root.title.length > 0) parts.push(root.title)
                if (root.version.length > 0) parts.push(root.version)
                parts.push(root._displayStatus)
                if (root.timestamp.length > 0) parts.push(root.timestamp)
                return parts.join(", ")
            }
            Accessible.description: root.subtitle
            onClicked: {
                if (root.expandOnClick && root._hasDetails)
                    root.expanded = !root.expanded
                root.clicked()
            }

            background: Rectangle {
                color: root.selected
                    ? Theme.surfaceSelected
                    : (rowBtn.down ? Theme.pressLayer : (rowBtn.hovered ? Theme.hoverLayer : "transparent"))

                Rectangle {
                    visible: root.selected
                    width: 3
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.topMargin: 6
                    anchors.bottomMargin: 6
                    radius: 1.5
                    color: Theme.accent
                }

                FocusRing {
                    target: rowBtn
                    active: rowBtn.visualFocus
                    radius: Theme.cornerXs
                    strokeWidth: Theme.focusStrokeWidth
                    outset: -1
                }
            }

            contentItem: ColumnLayout {
                id: rowGrid
                spacing: Theme.spaceXs

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.itemSpacing

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 4

                        Label {
                            visible: root.title.length > 0
                            Layout.fillWidth: true
                            text: root.title
                            color: Theme.ink
                            font.pixelSize: Theme.bodyMediumSize
                            font.bold: true
                            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        }

                        VersionBadge {
                            visible: root.version.length > 0 || root.channel.length > 0 || root.revision.length > 0
                            Layout.maximumWidth: Math.max(0, rowGrid.width * (root._stacked ? 1.0 : 0.72))
                            version: root.version
                            channel: root.channel
                            revision: root.revision
                            compact: true
                            tone: root._statusTone === "danger" ? "danger" : (root._statusTone === "success" ? "accent" : "neutral")
                        }

                        Label {
                            visible: root.subtitle.length > 0
                            Layout.fillWidth: true
                            text: root.subtitle
                            color: Theme.inkMuted
                            font.pixelSize: Theme.captionSize
                            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        }

                        Flow {
                            visible: root._stacked
                            Layout.fillWidth: true
                            spacing: Theme.spaceSm

                            StateBadge {
                                text: root._statusGlyph + " " + root._displayStatus
                                tone: root._statusTone
                                compact: true
                            }

                            Label {
                                visible: root.timestamp.length > 0
                                text: root.timestamp
                                color: Theme.inkSupporting
                                font.pixelSize: Math.max(9, Theme.captionSize - 1)
                            }
                        }
                    }

                    ColumnLayout {
                        visible: !root._stacked
                        Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
                        spacing: 3

                        StateBadge {
                            Layout.alignment: Qt.AlignRight
                            text: root._statusGlyph + " " + root._displayStatus
                            tone: root._statusTone
                            compact: true
                        }

                        Label {
                            visible: root.timestamp.length > 0
                            Layout.alignment: Qt.AlignRight
                            text: root.timestamp
                            color: Theme.inkSupporting
                            font.pixelSize: Math.max(9, Theme.captionSize - 1)
                        }
                    }

                    Motion.Action {
                        visible: root.actionText.length > 0 && !root._stacked
                        text: root.actionText
                        variant: "compact"
                        Layout.alignment: Qt.AlignVCenter
                        onClicked: root.actionClicked()
                    }
                }

                Motion.Action {
                    visible: root.actionText.length > 0 && root._stacked
                    text: root.actionText
                    variant: "compact"
                    Layout.alignment: Qt.AlignLeft
                    onClicked: root.actionClicked()
                }
            }
        }

        // Optional inline details panel (collapsed by default)
        Rectangle {
            visible: root.expanded && root._hasDetails
            Layout.fillWidth: true
            implicitHeight: detailsCol.implicitHeight + Theme.spaceSmMd * 2
            color: Theme.surfaceSubtle

            ColumnLayout {
                id: detailsCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: Theme.cardPadding
                anchors.topMargin: Theme.spaceSmMd
                anchors.bottomMargin: Theme.spaceSmMd
                spacing: Theme.spaceXs
            }
        }

        Rectangle {
            visible: root.showDivider
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Theme.divider
            opacity: 0.65
        }
    }
}
