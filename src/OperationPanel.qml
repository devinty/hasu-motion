import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Composable generic operation panel container wrapping Surface with responsive header,
// status/version badges, smooth interruptible state transitions (without recreating child trees
// or restarting animations for identical stateKey values), and keyboard-focus preservation.
Surface {
    id: root

    property string stateKey: "idle"
    property string title: ""
    property string subtitle: ""
    property string status: "idle"
    property string statusLabel: ""
    property string statusDetail: ""
    property string version: ""
    property string targetVersion: ""
    property string channel: ""
    property string revision: ""
    property string accessibleLabel: ""
    property string accessibleDescription: ""

    property alias headerExtraData: headerExtraHost.data
    property alias progressData: progressHost.data
    property alias noticeData: noticeHost.data
    property alias actionsData: actionsFlow.data
    default property alias bodyData: bodyHost.data

    readonly property bool stateTransitioning: transitionSpring.running
    readonly property real transitionProgress: transitionSpring.value

    property bool _completed: false
    property string _lastStateKey: ""

    function _triggerStateTransition() {
        if (!Theme.motionEnabled || !visible) {
            transitionSpring.target = 1.0
            transitionSpring.snap(1.0)
            return
        }
        transitionSpring.snap(0.0)
        transitionSpring.retarget(1.0, 0.0)
    }

    tone: "elevated"
    outlined: true
    elevation: 1
    cornerRadius: Theme.cornerLg
    padding: Theme.cardPadding * 1.25

    Accessible.role: Accessible.Pane
    Accessible.name: accessibleLabel.length > 0
        ? accessibleLabel
        : (title.length > 0 ? title : qsTr("Operation panel"))
    Accessible.description: accessibleDescription.length > 0
        ? accessibleDescription
        : statusIndicator.Accessible.name

    SpringDynamics {
        id: transitionSpring
        preset: "custom"
        target: 1.0
        value: 1.0
        stiffness: Theme.motionEnabled ? 380 * Theme.profileMotionScale : 0
        dampingRatio: 0.96 // critically damped feel, no jump/bounce
        enabled: Theme.motionEnabled && root.visible
    }

    Component.onCompleted: {
        _lastStateKey = stateKey
        _completed = true
        transitionSpring.target = 1.0
        transitionSpring.snap(1.0)
    }

    onStateKeyChanged: {
        if (!_completed)
            return
        if (stateKey === _lastStateKey)
            return
        _lastStateKey = stateKey
        _triggerStateTransition()
    }

    onVisibleChanged: {
        if (!visible && transitionSpring.running) {
            transitionSpring.target = 1.0
            transitionSpring.snap(1.0)
        }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                transitionSpring.target = 1.0
                transitionSpring.snap(1.0)
            }
        }
    }

    contentItem: ColumnLayout {
        id: outerLayout
        spacing: Theme.itemSpacing

        // Header: title/subtitle + StatusIndicator + VersionBadges + extra controls
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.itemSpacing

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 2

                    Label {
                        visible: root.title.length > 0
                        Layout.fillWidth: true
                        text: root.title
                        color: Theme.ink
                        font.pixelSize: Theme.titleLargeSize
                        font.bold: true
                        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    }

                    Label {
                        visible: root.subtitle.length > 0
                        Layout.fillWidth: true
                        text: root.subtitle
                        color: Theme.inkMuted
                        font.pixelSize: Theme.bodySmallSize
                        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    }
                }

                Item {
                    id: headerExtraHost
                    visible: children.length > 0
                    implicitWidth: childrenRect.width
                    implicitHeight: childrenRect.height
                    Layout.alignment: Qt.AlignTop | Qt.AlignRight
                }
            }

            ColumnLayout {
                id: metaRow
                Layout.fillWidth: true
                spacing: Theme.spaceSm

                StatusIndicator {
                    id: statusIndicator
                    Layout.fillWidth: true
                    status: root.status
                    label: root.statusLabel
                    detail: root.statusDetail
                    compact: true
                }

                Flow {
                    id: versionFlow
                    visible: root.version.length > 0 || root.targetVersion.length > 0
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm

                    VersionBadge {
                        visible: root.version.length > 0
                        width: Math.min(implicitWidth > 0 ? implicitWidth : 0, Math.max(120, versionFlow.width))
                        prefix: root.targetVersion.length > 0 ? qsTr("Current") : ""
                        version: root.version
                        channel: root.targetVersion.length === 0 ? root.channel : ""
                        revision: root.targetVersion.length === 0 ? root.revision : ""
                        tone: "neutral"
                        compact: true
                    }

                    Label {
                        visible: root.version.length > 0 && root.targetVersion.length > 0
                        text: "→"
                        color: Theme.inkMuted
                        font.pixelSize: Theme.labelLargeSize
                        height: 24
                        verticalAlignment: Text.AlignVCenter
                    }

                    VersionBadge {
                        visible: root.targetVersion.length > 0
                        width: Math.min(implicitWidth > 0 ? implicitWidth : 0, Math.max(120, versionFlow.width))
                        prefix: qsTr("Target")
                        version: root.targetVersion
                        channel: root.channel
                        revision: root.revision
                        tone: "accent"
                        compact: true
                    }
                }
            }
        }

        // Animated state-content region (preserves child instances and active keyboard focus)
        Item {
            Layout.fillWidth: true
            implicitHeight: stateRegion.implicitHeight

            ColumnLayout {
                id: stateRegion
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                spacing: Theme.itemSpacing
                opacity: Theme.motionEnabled
                    ? Math.max(0.0, Math.min(1.0, 0.38 + 0.62 * transitionSpring.value))
                    : 1.0
                transform: [
                    Translate {
                        y: Theme.motionEnabled
                            ? (1.0 - transitionSpring.value) * 6
                            : 0
                    }
                ]

                ColumnLayout {
                    id: noticeHost
                    visible: children.length > 0
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                }

                ColumnLayout {
                    id: progressHost
                    visible: children.length > 0
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                }

                ColumnLayout {
                    id: bodyHost
                    visible: children.length > 0
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                }
            }
        }

        // Footer actions (always reachable, wraps cleanly on narrow viewports)
        Flow {
            id: actionsFlow
            visible: children.length > 0
            Layout.fillWidth: true
            spacing: Theme.toolbarSpacing
        }
    }
}
