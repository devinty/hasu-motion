pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Surface {
    id: root

    property var model: [] // Array of { label, subtitle, icon, badge, badgeTone, group }
    property int currentIndex: 0
    property bool collapsed: false
    property real expandedWidth: 256
    property real collapsedWidth: 68
    property alias headerData: headerSlot.data
    property alias footerData: footerSlot.data

    signal activated(int index)

    readonly property int count: Array.isArray(model) ? model.length : 0
    readonly property int safeIndex: count > 0 ? Math.max(0, Math.min(count - 1, currentIndex)) : 0

    function _select(idx) {
        if (!enabled || count <= 0)
            return
        var next = Math.max(0, Math.min(count - 1, idx))
        if (next !== root.currentIndex)
            root.currentIndex = next
        root.activated(next)
    }

    tone: "navigation"
    outlined: true
    padding: collapsed ? Theme.spaceSm : Theme.spaceMd
    cornerRadius: Theme.cornerLg
    implicitWidth: collapsed ? collapsedWidth : expandedWidth
    Layout.preferredWidth: collapsed ? collapsedWidth : expandedWidth
    Accessible.role: Accessible.PageTabList

    Behavior on implicitWidth {
        enabled: Theme.motionEnabled
        Spring { preset: "snappy" }
    }

    Keys.onUpPressed: function(event) {
        if (count > 0) {
            _select((safeIndex - 1 + count) % count)
            event.accepted = true
        }
    }
    Keys.onDownPressed: function(event) {
        if (count > 0) {
            _select((safeIndex + 1) % count)
            event.accepted = true
        }
    }

    contentItem: ColumnLayout {
        spacing: Theme.spaceMd

        Item {
            id: headerSlot
            visible: children.length > 0
            Layout.fillWidth: true
            implicitHeight: childrenRect.height
        }

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            clip: true
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

            ColumnLayout {
                width: parent.width
                spacing: 4

                Repeater {
                    model: root.model
                    delegate: ColumnLayout {
                        id: navEntry
                        required property var modelData
                        required property int index
                        readonly property bool isCurrent: index === root.safeIndex
                        readonly property string prevGroup: index > 0 && root.model[index - 1] && root.model[index - 1].group
                            ? String(root.model[index - 1].group) : ""
                        readonly property string curGroup: modelData && modelData.group ? String(modelData.group) : ""
                        readonly property bool showGroupHeader: !root.collapsed && curGroup.length > 0 && curGroup !== prevGroup

                        Layout.fillWidth: true
                        spacing: 2

                        Label {
                            visible: navEntry.showGroupHeader
                            Layout.fillWidth: true
                            Layout.topMargin: navEntry.index > 0 ? Theme.spaceSm : 0
                            Layout.leftMargin: 10
                            Layout.bottomMargin: 2
                            text: navEntry.curGroup.toUpperCase()
                            color: Theme.inkSupporting
                            font.pixelSize: Theme.captionSize - 1
                            font.bold: true
                            font.letterSpacing: 0.8
                            elide: Text.ElideRight
                        }

                        AbstractButton {
                            id: btn
                            readonly property string itemLabel: navEntry.modelData
                                ? String(navEntry.modelData.label !== undefined ? navEntry.modelData.label : (navEntry.modelData.title !== undefined ? navEntry.modelData.title : ""))
                                : ""
                            readonly property string itemBadge: navEntry.modelData && navEntry.modelData.badge
                                ? String(navEntry.modelData.badge) : ""
                            readonly property string itemSubtitle: navEntry.modelData && navEntry.modelData.subtitle
                                ? String(navEntry.modelData.subtitle) : ""
                            readonly property bool hasIndicator: itemBadge.length > 0
                                || Boolean(navEntry.modelData && (navEntry.modelData.dot || navEntry.modelData.indicatorTone))
                            readonly property string indicatorToneName: navEntry.modelData && navEntry.modelData.indicatorTone
                                ? String(navEntry.modelData.indicatorTone)
                                : (navEntry.modelData && navEntry.modelData.badgeTone ? String(navEntry.modelData.badgeTone) : "accent")
                            readonly property color indicatorColor: {
                                switch (indicatorToneName) {
                                case "success": return Theme.success
                                case "warning": return Theme.warning
                                case "danger": return Theme.danger
                                case "info": return Theme.info
                                case "neutral": return Theme.inkMuted
                                case "accent":
                                default: return Theme.accent
                                }
                            }
                            Layout.fillWidth: true
                            implicitHeight: Math.max(Theme.rowHeight - 4, 42)
                            leftPadding: root.collapsed ? 4 : 14
                            rightPadding: root.collapsed ? 4 : 10
                            topPadding: 4
                            bottomPadding: 4
                            hoverEnabled: true
                            activeFocusOnTab: true
                            Accessible.role: Accessible.PageTab
                            Accessible.name: itemBadge.length > 0 ? qsTr("%1 (%2)").arg(itemLabel).arg(itemBadge) : itemLabel
                            Accessible.description: itemSubtitle
                            ToolTip.visible: root.collapsed && hovered
                            ToolTip.text: Accessible.name
                            onClicked: root._select(navEntry.index)

                            background: Rectangle {
                                radius: navEntry.isCurrent ? Theme.cornerMd : Theme.cornerSm
                                color: navEntry.isCurrent
                                    ? Theme.accentSoft
                                    : (btn.down ? Theme.pressLayer : (btn.hovered ? Theme.hoverLayer : "transparent"))
                                border.width: btn.visualFocus ? Theme.focusStrokeWidth : (navEntry.isCurrent ? 1 : 0)
                                border.color: btn.visualFocus ? Theme.focusIndicator : Theme.outline

                                Rectangle {
                                    visible: navEntry.isCurrent
                                    width: 4
                                    height: 20
                                    radius: 2
                                    anchors.left: parent.left
                                    anchors.leftMargin: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: Theme.accent
                                }

                                // Compact indicator dot remains visible when rail is collapsed.
                                Rectangle {
                                    visible: root.collapsed && btn.hasIndicator
                                    width: 9
                                    height: 9
                                    radius: 4.5
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.topMargin: 6
                                    anchors.rightMargin: 6
                                    color: btn.indicatorColor
                                    border.width: 1.5
                                    border.color: navEntry.isCurrent ? Theme.accentSoft : Theme.surfaceNavigation
                                }
                            }

                            contentItem: RowLayout {
                                spacing: 10

                                Label {
                                    visible: Boolean(navEntry.modelData && navEntry.modelData.icon && String(navEntry.modelData.icon).length > 0)
                                    text: navEntry.modelData && navEntry.modelData.icon ? String(navEntry.modelData.icon) : ""
                                    color: navEntry.isCurrent ? Theme.accent : Theme.inkMuted
                                    font.pixelSize: Theme.titleSmallSize
                                    horizontalAlignment: Text.AlignHCenter
                                    Layout.preferredWidth: root.collapsed ? Math.max(0, btn.availableWidth) : 20
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                ColumnLayout {
                                    visible: !root.collapsed
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 1

                                    Label {
                                        Layout.fillWidth: true
                                        text: btn.itemLabel
                                        color: navEntry.isCurrent ? Theme.ink : Theme.inkMuted
                                        font.pixelSize: Theme.bodySmallSize
                                        font.bold: navEntry.isCurrent
                                        elide: Text.ElideRight
                                    }

                                    Label {
                                        visible: Boolean(navEntry.modelData && navEntry.modelData.subtitle && String(navEntry.modelData.subtitle).length > 0)
                                        Layout.fillWidth: true
                                        text: navEntry.modelData && navEntry.modelData.subtitle ? String(navEntry.modelData.subtitle) : ""
                                        color: Theme.inkSupporting
                                        font.pixelSize: Theme.captionSize - 1
                                        elide: Text.ElideRight
                                    }
                                }

                                StateBadge {
                                    visible: Boolean(!root.collapsed && navEntry.modelData && navEntry.modelData.badge && String(navEntry.modelData.badge).length > 0)
                                    text: navEntry.modelData && navEntry.modelData.badge ? String(navEntry.modelData.badge) : ""
                                    tone: navEntry.modelData && navEntry.modelData.badgeTone ? String(navEntry.modelData.badgeTone) : "neutral"
                                    compact: true
                                }
                            }
                        }
                    }
                }
            }
        }

        Item {
            id: footerSlot
            visible: children.length > 0
            Layout.fillWidth: true
            implicitHeight: childrenRect.height
        }
    }
}
