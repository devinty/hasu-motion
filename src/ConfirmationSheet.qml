import QtQuick
import QtQuick.Layouts

// Semantic confirmation, warning, and recovery dialog extending MotionDialog.
// Provides non-color severity glyph, optional warning callout, technical details block,
// Escape cancellation, and automatic focus restoration on close.
MotionDialog {
    id: sheet

    property string severity: "info" // "info" | "warning" | "danger" | "success" | "neutral"
    property string iconText: ""
    property string badgeText: ""
    property string calloutTitle: ""
    property string calloutMessage: ""
    property string detailsText: ""
    property string confirmText: ""
    property string cancelText: ""

    signal confirmed()
    signal cancelled()

    property bool _confirmedAction: false

    readonly property string _resolvedGlyph: {
        if (iconText.length > 0) return iconText
        switch (severity) {
        case "danger": return "×"
        case "warning": return "!"
        case "success": return "✓"
        case "neutral": return "•"
        case "info":
        default: return "i"
        }
    }
    readonly property string _badgeTone: severity === "danger" ? "danger" : severity

    primaryText: confirmText.length > 0 ? confirmText : qsTr("Confirm")
    secondaryText: cancelText.length > 0 ? cancelText : qsTr("Cancel")
    primaryDestructive: severity === "danger"

    onAboutToShow: {
        _confirmedAction = false
    }

    onPrimaryClicked: {
        _confirmedAction = true
        sheet.confirmed()
        if (!sheet.busy)
            sheet.accept()
    }

    onSecondaryClicked: {
        sheet.reject()
    }

    onRejected: {
        if (!_confirmedAction)
            sheet.cancelled()
    }

    AnnouncementBanner {
        visible: sheet.calloutTitle.length > 0 || sheet.calloutMessage.length > 0 || sheet.badgeText.length > 0
        Layout.fillWidth: true
        tone: sheet.severity
        iconText: sheet._resolvedGlyph
        title: sheet.calloutTitle
        message: sheet.calloutMessage
        badgeText: sheet.badgeText
        dismissible: false
        shown: true
    }

    Rectangle {
        visible: sheet.detailsText.length > 0
        Layout.fillWidth: true
        implicitHeight: detailsEdit.implicitHeight + Theme.spaceSmMd * 2
        radius: Theme.cornerSm
        color: Theme.surfaceRecessed
        border.width: 1
        border.color: Theme.outline

        TextEdit {
            id: detailsEdit
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.spaceSmMd
            readOnly: true
            selectByMouse: true
            wrapMode: TextEdit.WrapAnywhere
            text: sheet.detailsText
            color: Theme.inkMuted
            font.pixelSize: Theme.captionSize
            font.family: Theme.monoFontFamily
        }
    }
}
