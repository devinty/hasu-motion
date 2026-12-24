import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "." as Motion

Dialog {
    id: control

    property string description: ""
    property string primaryText: qsTr("Confirm")
    property string secondaryText: ""
    property bool primaryDestructive: false
    property bool primaryEnabled: true
    property bool busy: false
    property real minWidth: 300
    property real maxWidth: 560
    property bool scrollable: true
    property bool restoreFocusOnClose: true
    property string accessibleDescription: description
    property Item _previousFocusItem: null

    default property alias bodyData: bodyHost.data

    signal primaryClicked()
    signal secondaryClicked()

    modal: true
    focus: true
    padding: Theme.dialogPadding
    closePolicy: busy ? Popup.NoAutoClose : (Popup.CloseOnEscape | Popup.CloseOnPressOutside)
    anchors.centerIn: Overlay.overlay

    onAboutToShow: {
        var win = Overlay.overlay ? Overlay.overlay.Window.window : null
        var active = win ? win.activeFocusItem : null
        if (active && active !== control && active !== control.contentItem)
            _previousFocusItem = active
    }

    onClosed: {
        if (restoreFocusOnClose && _previousFocusItem) {
            var target = _previousFocusItem
            _previousFocusItem = null
            if (target.visible && target.enabled)
                target.forceActiveFocus(Qt.OtherFocusReason)
        } else {
            _previousFocusItem = null
        }
    }

    width: {
        var avail = Overlay.overlay ? Math.max(240, Overlay.overlay.width - 32) : 480
        var minW = isFinite(minWidth) ? Math.max(220, minWidth) : 300
        var maxW = isFinite(maxWidth) ? Math.max(minW, maxWidth) : 560
        return Math.min(maxW, Math.max(Math.min(minW, avail), avail * 0.72))
    }

    Overlay.modal: Rectangle {
        color: Theme.scrim
        Behavior on opacity {
            enabled: Theme.motionEnabled
            NumberAnimation { duration: Theme.scaledDuration(Theme.durationFast) }
        }
    }

    enter: Transition {
        enabled: Theme.motionEnabled
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: Theme.scaledDuration(220); easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 0.95; to: 1.0; duration: Theme.scaledDuration(250); easing.type: Easing.OutCubic }
        }
    }

    exit: Transition {
        enabled: Theme.motionEnabled
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: Theme.scaledDuration(160); easing.type: Easing.InCubic }
            NumberAnimation { property: "scale"; from: 1.0; to: 0.97; duration: Theme.scaledDuration(160); easing.type: Easing.InCubic }
        }
    }

    background: Surface {
        tone: "modal"
        outlined: true
        elevation: 3
        cornerRadius: Theme.cornerLg
        padding: 0
        Accessible.role: Accessible.Dialog
        Accessible.name: control.title
        Accessible.description: control.accessibleDescription
    }

    header: Item {
        implicitHeight: headerCol.implicitHeight + Theme.dialogPadding
        ColumnLayout {
            id: headerCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: Theme.dialogPadding
            anchors.rightMargin: Theme.dialogPadding
            anchors.topMargin: Theme.dialogPadding
            spacing: 4

            Label {
                Layout.fillWidth: true
                text: control.title
                color: Theme.ink
                font.pixelSize: Theme.titleLargeSize
                font.bold: true
                wrapMode: Text.WordWrap
            }

            Label {
                visible: control.description.length > 0
                Layout.fillWidth: true
                text: control.description
                color: Theme.inkMuted
                font.pixelSize: Theme.bodySmallSize
                wrapMode: Text.WordWrap
            }
        }
    }

    contentItem: ScrollView {
        id: bodyScroll
        clip: true
        implicitHeight: {
            var maxH = Overlay.overlay ? Math.max(120, Overlay.overlay.height * 0.55) : 320
            return Math.min(maxH, Math.max(24, bodyHost.implicitHeight))
        }
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        ColumnLayout {
            id: bodyHost
            width: bodyScroll.availableWidth
            spacing: Theme.itemSpacing
        }
    }

    footer: Item {
        implicitHeight: footerRow.implicitHeight + Theme.dialogPadding
        Flow {
            id: footerRow
            anchors.right: parent.right
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: Theme.dialogPadding
            anchors.rightMargin: Theme.dialogPadding
            anchors.bottomMargin: Theme.dialogPadding
            layoutDirection: Qt.RightToLeft
            spacing: Theme.toolbarSpacing

            Motion.Action {
                visible: control.primaryText.length > 0
                text: control.primaryText
                variant: control.primaryDestructive ? "destructive" : "primary"
                enabled: control.primaryEnabled
                loading: control.busy
                onClicked: control.primaryClicked()
            }

            Motion.Action {
                visible: control.secondaryText.length > 0
                text: control.secondaryText
                variant: "outlined"
                enabled: !control.busy
                onClicked: control.secondaryClicked()
            }
        }
    }
}
