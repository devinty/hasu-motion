import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Structured badge for version identifiers, release channels, and short/full commit revisions.
// Zero timers, zero shaders, handles long unbroken strings, RTL, CJK, and emoji cleanly.
Rectangle {
    id: root

    property string version: ""
    property string prefix: ""
    property string channel: ""
    property string revision: ""
    property bool truncateRevision: true
    property int revisionLength: 7
    property string tone: "neutral" // "neutral" | "accent" | "info" | "success" | "warning" | "danger"
    property bool outlined: true
    property bool compact: false
    property bool monospace: true
    property bool wrap: false
    property string accessibleDescription: ""

    readonly property color _bgColor: {
        switch (tone) {
        case "accent": return Theme.accentSoft
        case "info": return Theme.infoSoft
        case "success": return Theme.successSoft
        case "warning": return Theme.warningSoft
        case "danger": return Theme.dangerSoft
        case "neutral":
        default: return Theme.surfaceHigh
        }
    }
    readonly property color _fgColor: {
        switch (tone) {
        case "accent": return Theme.accent
        case "info": return Theme.info
        case "success": return Theme.success
        case "warning": return Theme.warning
        case "danger": return Theme.danger
        case "neutral":
        default: return Theme.inkMuted
        }
    }
    readonly property string displayRevision: {
        if (revision.length === 0)
            return ""
        if (!truncateRevision)
            return revision
        var len = isFinite(revisionLength) ? Math.max(4, Math.floor(revisionLength)) : 7
        return revision.length > len ? revision.slice(0, len) : revision
    }
    readonly property real _padX: compact ? 8 : 10
    readonly property real _padY: compact ? 3 : 5
    readonly property string _accessibleSummary: {
        var parts = []
        if (prefix.length > 0) parts.push(prefix)
        if (version.length > 0) parts.push(version)
        if (channel.length > 0) parts.push(qsTr("channel %1").arg(channel))
        if (revision.length > 0) parts.push(qsTr("revision %1").arg(revision))
        return parts.join(", ")
    }

    implicitWidth: Math.max(implicitHeight, row.implicitWidth + _padX * 2)
    implicitHeight: Math.max(compact ? 22 : 26, row.implicitHeight + _padY * 2)
    radius: wrap ? Theme.cornerSm : Math.min(Theme.cornerPill, height * 0.5)
    color: outlined ? Theme.surfaceSubtle : _bgColor
    border.width: outlined ? (Theme.isHighContrast ? 2 : 1) : 0
    border.color: outlined ? (tone === "neutral" ? Theme.outlineStrong : _fgColor) : "transparent"

    Accessible.role: Accessible.StaticText
    Accessible.name: _accessibleSummary
    Accessible.description: accessibleDescription.length > 0
        ? accessibleDescription
        : (revision.length > displayRevision.length ? qsTr("Full revision: %1").arg(revision) : "")

    RowLayout {
        id: row
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: root._padX
        anchors.rightMargin: root._padX
        spacing: root.compact ? 4 : 6

        Rectangle {
            visible: root.channel.length > 0
            Layout.preferredWidth: root.compact ? 6 : 7
            Layout.preferredHeight: root.compact ? 6 : 7
            Layout.alignment: Qt.AlignVCenter
            radius: width * 0.5
            color: root._fgColor
        }

        Label {
            visible: root.prefix.length > 0
            Layout.alignment: Qt.AlignVCenter
            Layout.maximumWidth: Math.max(0, row.width * 0.45)
            text: root.prefix
            color: Theme.inkSupporting
            font.pixelSize: root.compact ? Theme.captionSize - 1 : Theme.captionSize
            elide: Text.ElideRight
        }

        Label {
            visible: root.version.length > 0
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Layout.alignment: Qt.AlignVCenter
            text: root.version
            color: Theme.isHighContrast || root.tone === "neutral" ? Theme.ink : root._fgColor
            font.pixelSize: root.compact ? Theme.captionSize - 1 : Theme.captionSize
            font.family: root.monospace ? Theme.monoFontFamily : font.family
            font.bold: true
            wrapMode: root.wrap ? Text.WrapAnywhere : Text.NoWrap
            elide: root.wrap ? Text.ElideNone : Text.ElideRight
        }

        Rectangle {
            visible: root.channel.length > 0
            Layout.alignment: Qt.AlignVCenter
            Layout.maximumWidth: Math.max(40, row.width * 0.42)
            implicitWidth: Math.min(Layout.maximumWidth, channelLabel.implicitWidth + 10)
            implicitHeight: channelLabel.implicitHeight + 2
            radius: Theme.cornerXs
            color: root._bgColor

            Label {
                id: channelLabel
                anchors.centerIn: parent
                width: Math.max(0, parent.width - 8)
                text: root.channel
                color: root._fgColor
                font.pixelSize: Math.max(9, (root.compact ? Theme.captionSize - 2 : Theme.captionSize - 1))
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
            }
        }

        Label {
            visible: root.displayRevision.length > 0
            Layout.alignment: Qt.AlignVCenter
            Layout.maximumWidth: root.wrap ? Math.max(0, row.width) : Math.max(42, row.width * 0.4)
            text: root.displayRevision
            color: Theme.inkSupporting
            font.pixelSize: Math.max(9, (root.compact ? Theme.captionSize - 2 : Theme.captionSize - 1))
            font.family: Theme.monoFontFamily
            wrapMode: root.wrap ? Text.WrapAnywhere : Text.NoWrap
            elide: root.wrap ? Text.ElideNone : Text.ElideMiddle
        }
    }
}
