import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Accessible disclosure section for release notes, technical logs, checksums, and diagnostics.
// Uses analytical SpringDynamics for smooth, interruptible, reversible panel expansion (220-340 ms feel).
Surface {
    id: root

    property string title: ""
    property string subtitle: ""
    property string badgeText: ""
    property string badgeTone: "neutral"
    property bool expanded: false
    property string springPreset: "snappy"
    property bool animateOnMount: false
    property real maxContentHeight: 0 // > 0 makes body scrollable when expanded
    property string accessibleDescription: ""

    default property alias bodyData: bodyLayout.data

    readonly property real expandProgress: expandSpring.value
    readonly property bool animating: expandSpring.running

    function toggle() {
        expanded = !expanded
    }

    function expand() {
        expanded = true
    }

    function collapse() {
        expanded = false
    }

    readonly property real _naturalBodyHeight: {
        var raw = bodyLayout.implicitHeight + Theme.cardPadding
        var maxH = isFinite(maxContentHeight) && maxContentHeight > 0 ? maxContentHeight : 0
        return maxH > 0 ? Math.min(maxH, raw) : raw
    }

    tone: "subtle"
    outlined: true
    cornerRadius: Theme.cornerMd
    padding: 0
    clip: true

    SpringDynamics {
        id: expandSpring
        preset: "custom"
        target: root.expanded ? 1.0 : 0.0
        stiffness: Theme.motionEnabled ? 340 * Theme.profileMotionScale : 0
        dampingRatio: 0.94 // smooth expansion with minimal overshoot
        enabled: Theme.motionEnabled && root.visible
        animateOnMount: root.animateOnMount
    }

    onVisibleChanged: {
        if (!visible && expandSpring.running)
            expandSpring.snap(root.expanded ? 1.0 : 0.0)
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled)
                expandSpring.snap(root.expanded ? 1.0 : 0.0)
        }
    }

    contentItem: ColumnLayout {
        spacing: 0

        AbstractButton {
            id: headerBtn
            Layout.fillWidth: true
            implicitHeight: Math.max(Theme.rowHeight, headerRow.implicitHeight + topPadding + bottomPadding)
            leftPadding: Theme.cardPadding
            rightPadding: Theme.cardPadding
            topPadding: Math.round(Theme.cardPadding * 0.7)
            bottomPadding: Math.round(Theme.cardPadding * 0.7)
            hoverEnabled: true
            activeFocusOnTab: true
            onClicked: root.toggle()

            Accessible.role: Accessible.Button
            Accessible.name: root.title.length > 0 ? root.title : qsTr("Section")
            Accessible.description: {
                var stateTxt = root.expanded ? qsTr("Expanded") : qsTr("Collapsed")
                return root.accessibleDescription.length > 0
                    ? (stateTxt + ". " + root.accessibleDescription)
                    : (root.subtitle.length > 0 ? (stateTxt + ". " + root.subtitle) : stateTxt)
            }

            background: Rectangle {
                color: headerBtn.down
                    ? Theme.pressLayer
                    : (headerBtn.hovered ? Theme.hoverLayer : "transparent")
                radius: root.cornerRadius

                FocusRing {
                    target: headerBtn
                    active: headerBtn.visualFocus
                    radius: Math.max(0, root.cornerRadius - 1)
                    strokeWidth: Theme.focusStrokeWidth
                    outset: -1
                }
            }

            contentItem: RowLayout {
                id: headerRow
                spacing: Theme.itemSpacing

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 2

                    Label {
                        Layout.fillWidth: true
                        text: root.title
                        color: Theme.ink
                        font.pixelSize: Theme.titleSmallSize
                        font.bold: true
                        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    }

                    Label {
                        visible: root.subtitle.length > 0
                        Layout.fillWidth: true
                        text: root.subtitle
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    }
                }

                StateBadge {
                    visible: root.badgeText.length > 0
                    text: root.badgeText
                    tone: root.badgeTone
                    compact: true
                    Layout.alignment: Qt.AlignVCenter
                }

                Label {
                    id: chevron
                    text: "›"
                    color: Theme.inkMuted
                    font.pixelSize: Theme.titleSize
                    font.bold: true
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredWidth: 20
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    rotation: root.expandProgress * 90
                }
            }
        }

        // Animated clipped disclosure body
        Item {
            id: bodyContainer
            Layout.fillWidth: true
            readonly property real targetHeight: root._naturalBodyHeight
            implicitHeight: Math.max(0, targetHeight * root.expandProgress)
            visible: root.expandProgress > 0.005 || root.expanded
            clip: root.expandProgress < 0.999 || root.maxContentHeight > 0

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: Theme.cardPadding
                anchors.rightMargin: Theme.cardPadding
                height: 1
                color: Theme.divider
                opacity: Math.min(1.0, root.expandProgress * 1.4)
            }

            ScrollView {
                id: bodyScroll
                anchors.fill: parent
                anchors.topMargin: 1
                clip: root.maxContentHeight > 0
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                ScrollBar.vertical.policy: root.maxContentHeight > 0 && bodyLayout.implicitHeight + Theme.cardPadding > root.maxContentHeight
                    ? ScrollBar.AsNeeded
                    : ScrollBar.AlwaysOff

                opacity: Math.max(0.0, Math.min(1.0, root.expandProgress * 1.25 - 0.1))

                ColumnLayout {
                    id: bodyLayout
                    width: Math.max(0, bodyScroll.availableWidth - Theme.cardPadding * 2)
                    x: Theme.cardPadding
                    y: Theme.spaceSmMd
                    spacing: Theme.spaceSm
                }
            }
        }
    }
}
