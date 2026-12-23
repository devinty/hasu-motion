import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

AbstractButton {
    id: control

    property string leadingLabel: ""
    property string title: ""
    property string subtitle: ""
    property bool selected: false
    property bool multiple: false
    property bool error: false
    property string tone: "default" // "default" | "accent" | "success" | "warning" | "danger" | "info"
    property bool mono: false
    property bool indicatorVisible: true
    property real cornerRadius: Theme.cornerMd

    default property alias trailingData: trailingHost.data

    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0, cornerRadius) : 16
    readonly property color _accentColor: {
        if (error)
            return Theme.danger
        switch (tone) {
        case "success":
            return Theme.success
        case "warning":
            return Theme.warning
        case "danger":
            return Theme.danger
        case "info":
            return Theme.info
        case "accent":
        case "default":
        default:
            return Theme.accent
        }
    }
    readonly property color _selectedBg: {
        if (error)
            return Theme.dangerSoft
        switch (tone) {
        case "success":
            return Theme.successSoft
        case "warning":
            return Theme.warningSoft
        case "danger":
            return Theme.dangerSoft
        case "info":
            return Theme.infoSoft
        case "accent":
        case "default":
        default:
            return Theme.accentSoft
        }
    }

    padding: Theme.cardPadding
    hoverEnabled: true
    activeFocusOnTab: true
    Accessible.role: multiple ? Accessible.CheckBox : Accessible.RadioButton
    Accessible.checked: selected
    Accessible.name: leadingLabel.length > 0 ? (leadingLabel + ": " + title) : title

    // Dynamic natural height derived strictly from assigned width and wrapped content.
    implicitWidth: Math.max(180, innerRow.implicitWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(Theme.rowHeight, innerRow.implicitHeight + topPadding + bottomPadding)

    background: Rectangle {
        id: bg
        radius: control._safeRadius
        color: !control.enabled
            ? Theme.surfaceDisabled
            : (control.selected ? control._selectedBg : Theme.surfaceElevated)
        border.width: (control.selected || control.error)
            ? 2
            : (control.hovered && control.enabled ? 1 : (Theme.isHighContrast ? 2 : 1))
        border.color: !control.enabled
            ? Theme.outline
            : ((control.selected || control.error)
                ? control._accentColor
                : (control.hovered ? Theme.outlineStrong : Theme.outline))
        opacity: control.enabled ? 1.0 : 0.6

        Behavior on color {
            enabled: Theme.motionEnabled
            ColorAnimation { duration: Theme.scaledDuration(Theme.durationFast) }
        }
        Behavior on border.color {
            enabled: Theme.motionEnabled
            ColorAnimation { duration: Theme.scaledDuration(Theme.durationFast) }
        }

        // Restrained hover/press state layer
        Rectangle {
            anchors.fill: parent
            radius: bg.radius
            color: control._accentColor
            opacity: !control.enabled ? 0 : (control.down ? 0.10 : (control.hovered ? 0.05 : 0))
        }

        FocusRing {
            target: bg
            active: control.visualFocus
            radius: control._safeRadius
            strokeWidth: Theme.focusStrokeWidth
            outset: Theme.focusOutset
        }
    }

    contentItem: RowLayout {
        id: innerRow
        spacing: Theme.itemSpacing

        // Visual-only selection indicator (parent AbstractButton owns all click/toggle semantics).
        Rectangle {
            visible: control.indicatorVisible
            Layout.preferredWidth: 22
            Layout.preferredHeight: 22
            Layout.alignment: Qt.AlignTop
            radius: control.multiple ? 6 : 11
            color: control.selected ? control._accentColor : "transparent"
            border.width: 2
            border.color: !control.enabled
                ? Theme.outline
                : (control.selected || control.error ? control._accentColor : Theme.outlineStrong)

            Rectangle {
                visible: control.selected && !control.multiple
                width: 8
                height: 8
                radius: 4
                anchors.centerIn: parent
                color: control.error ? "#ffffff" : Theme.onAccent
            }

            Label {
                visible: control.selected && control.multiple
                anchors.centerIn: parent
                text: "✓"
                color: control.error ? "#ffffff" : Theme.onAccent
                font.pixelSize: 13
                font.bold: true
            }
        }

        Rectangle {
            visible: control.leadingLabel.length > 0
            Layout.preferredWidth: Math.max(28, badgeText.implicitWidth + 12)
            Layout.preferredHeight: 28
            Layout.alignment: Qt.AlignTop
            radius: Theme.cornerXs
            color: control.selected ? control._accentColor : Theme.surfaceHigh
            border.width: 1
            border.color: control.selected ? control._accentColor : Theme.outline

            Label {
                id: badgeText
                anchors.centerIn: parent
                text: control.leadingLabel
                font.pixelSize: Theme.labelMediumSize
                font.bold: true
                color: control.selected ? Theme.onAccent : Theme.ink
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            Layout.alignment: Qt.AlignVCenter
            spacing: 4

            Label {
                visible: control.title.length > 0
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: control.title
                font.pixelSize: Theme.bodyMediumSize
                font.family: control.mono ? Theme.monoFontFamily : ""
                font.bold: control.selected
                color: control.enabled ? Theme.ink : Theme.inkDisabled
                lineHeight: Theme.lineHeightNormal
            }

            Label {
                visible: control.subtitle.length > 0
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: control.subtitle
                font.pixelSize: Theme.bodySmallSize
                font.family: control.mono ? Theme.monoFontFamily : ""
                color: control.enabled ? Theme.inkMuted : Theme.inkDisabled
                lineHeight: Theme.lineHeightNormal
            }
        }

        Row {
            id: trailingHost
            visible: children.length > 0
            spacing: Theme.spaceXs
            Layout.alignment: Qt.AlignTop
        }
    }
}
