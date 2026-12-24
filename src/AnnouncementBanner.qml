import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "." as Motion

// Persistent inline banner for announcements, offline notices, warnings, recovery guidance,
// and actionable system messages. Uses non-color semantic glyphs and responsive action wrapping.
Item {
    id: root

    property string tone: "info" // "info" | "accent" | "success" | "warning" | "danger" | "neutral"
    property string title: ""
    property string message: ""
    property string badgeText: ""
    property string iconText: ""
    property string primaryActionText: ""
    property string secondaryActionText: ""
    property bool primaryLoading: false
    property bool dismissible: false
    property bool persistent: true
    property bool shown: true
    property string accessibleDescription: ""

    default property alias extraData: extraHost.data

    signal primaryActionClicked()
    signal secondaryActionClicked()
    signal dismissed()

    readonly property color _fg: {
        switch (tone) {
        case "accent": return Theme.accent
        case "success": return Theme.success
        case "warning": return Theme.warning
        case "danger": return Theme.danger
        case "neutral": return Theme.inkMuted
        case "info":
        default: return Theme.info
        }
    }
    readonly property color _bg: {
        switch (tone) {
        case "accent": return Theme.accentSoft
        case "success": return Theme.successSoft
        case "warning": return Theme.warningSoft
        case "danger": return Theme.dangerSoft
        case "neutral": return Theme.surfaceHigh
        case "info":
        default: return Theme.infoSoft
        }
    }
    readonly property string _glyph: {
        if (iconText.length > 0)
            return iconText
        switch (tone) {
        case "accent": return "◆"
        case "success": return "✓"
        case "warning": return "!"
        case "danger": return "×"
        case "neutral": return "•"
        case "info":
        default: return "i"
        }
    }

    readonly property real _revealProgress: revealSpring.value
    visible: _revealProgress > 0.005 || shown
    implicitWidth: 340
    implicitHeight: Math.max(0, bannerRect.implicitHeight * _revealProgress)
    clip: _revealProgress < 0.999

    Accessible.role: (tone === "danger" || tone === "warning") ? Accessible.AlertMessage : Accessible.StaticText
    Accessible.name: title.length > 0 ? (title + (message.length > 0 ? ": " + message : "")) : message
    Accessible.description: accessibleDescription

    SpringDynamics {
        id: revealSpring
        preset: "custom"
        target: root.shown ? 1.0 : 0.0
        stiffness: Theme.motionEnabled ? 360 * Theme.profileMotionScale : 0
        dampingRatio: 0.95
        enabled: Theme.motionEnabled
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled)
                revealSpring.snap(root.shown ? 1.0 : 0.0)
        }
    }

    Rectangle {
        id: bannerRect
        width: Math.max(0, root.width)
        implicitHeight: outerCol.implicitHeight + Theme.cardPadding * 2
        radius: Theme.cornerMd
        color: root._bg
        border.width: Theme.isHighContrast ? 2 : 1
        border.color: root._fg
        opacity: Math.max(0.0, Math.min(1.0, root._revealProgress))

        // Strong leading semantic accent bar
        Rectangle {
            width: 4
            radius: 2
            color: root._fg
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.topMargin: Theme.cornerSm
            anchors.bottomMargin: Theme.cornerSm
            anchors.leftMargin: 4
        }

        ColumnLayout {
            id: outerCol
            x: Theme.cardPadding + 6
            y: Theme.cardPadding
            width: Math.max(0, parent.width - Theme.cardPadding * 2 - 6)
            spacing: Theme.spaceSm

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.itemSpacing

                Rectangle {
                    Layout.preferredWidth: 24
                    Layout.preferredHeight: 24
                    Layout.alignment: Qt.AlignTop
                    radius: 12
                    color: root._fg

                    Label {
                        anchors.centerIn: parent
                        text: root._glyph
                        color: Theme.dark ? "#120c1c" : "#ffffff"
                        font.pixelSize: Theme.captionSize
                        font.bold: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 3

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm

                        Label {
                            visible: root.title.length > 0
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: root.title
                            color: Theme.ink
                            font.pixelSize: Theme.bodyMediumSize
                            font.bold: true
                            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        }

                        StateBadge {
                            visible: root.badgeText.length > 0
                            text: root.badgeText
                            tone: root.tone
                            compact: true
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }

                    Label {
                        visible: root.message.length > 0
                        Layout.fillWidth: true
                        text: root.message
                        color: Theme.ink
                        font.pixelSize: Theme.bodySmallSize
                        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        lineHeight: Theme.lineHeightNormal
                    }
                }

                AbstractButton {
                    id: closeBtn
                    visible: root.dismissible
                    implicitWidth: 30
                    implicitHeight: 30
                    Layout.alignment: Qt.AlignTop
                    hoverEnabled: true
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Dismiss notification")
                    onClicked: {
                        root.shown = false
                        root.dismissed()
                    }
                    background: Rectangle {
                        radius: 15
                        color: closeBtn.down ? Theme.pressLayer : (closeBtn.hovered ? Theme.hoverLayer : "transparent")
                        FocusRing {
                            target: closeBtn
                            active: closeBtn.visualFocus
                            radius: 15
                            strokeWidth: Theme.focusStrokeWidth
                            outset: 1
                        }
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

            ColumnLayout {
                id: extraHost
                visible: children.length > 0
                Layout.fillWidth: true
                Layout.leftMargin: 36
                spacing: Theme.spaceXs
            }

            Flow {
                visible: root.primaryActionText.length > 0 || root.secondaryActionText.length > 0
                Layout.fillWidth: true
                Layout.leftMargin: root.width < 420 ? 0 : 36
                spacing: Theme.toolbarSpacing

                Motion.Action {
                    visible: root.primaryActionText.length > 0
                    text: root.primaryActionText
                    variant: root.tone === "danger" ? "destructive" : "primary"
                    loading: root.primaryLoading
                    onClicked: root.primaryActionClicked()
                }

                Motion.Action {
                    visible: root.secondaryActionText.length > 0
                    text: root.secondaryActionText
                    variant: "outlined"
                    enabled: !root.primaryLoading
                    onClicked: root.secondaryActionClicked()
                }
            }
        }
    }
}
