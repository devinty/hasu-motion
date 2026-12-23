import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property string label: ""
    property alias text: area.text
    property alias placeholderText: area.placeholderText
    property string supportingText: ""
    property string errorText: ""
    property alias readOnly: area.readOnly
    property bool mono: false
    property alias font: area.font
    property real minHeight: 96

    readonly property bool hasError: errorText.length > 0

    implicitWidth: 320
    implicitHeight: col.implicitHeight

    ColumnLayout {
        id: col
        anchors.fill: parent
        spacing: 4

        Label {
            visible: root.label.length > 0
            Layout.fillWidth: true
            text: root.label
            color: root.hasError ? Theme.danger : (area.activeFocus ? Theme.accent : Theme.inkMuted)
            font.pixelSize: Theme.labelMediumSize
            font.bold: true
            elide: Text.ElideRight
        }

        Rectangle {
            id: box
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: isFinite(root.minHeight) ? Math.max(48, root.minHeight) : 96
            radius: Theme.cornerSm
            color: !root.enabled
                ? Theme.surfaceDisabled
                : (root.readOnly ? Theme.surfaceSubtle : Theme.surfaceRecessed)
            border.width: area.activeFocus ? Math.max(2, Theme.focusStrokeWidth) : (root.hasError || Theme.isHighContrast ? 2 : 1)
            border.color: !root.enabled
                ? Theme.outline
                : (root.hasError
                    ? Theme.danger
                    : (area.activeFocus ? Theme.focusIndicator : Theme.outlineStrong))

            FocusRing {
                target: box
                active: area.activeFocus
                radius: Theme.cornerSm
                strokeWidth: Theme.focusStrokeWidth
                outset: 2
                color: root.hasError ? Theme.danger : Theme.accent
            }

            ScrollView {
                anchors.fill: parent
                anchors.margins: 2
                clip: true

                TextArea {
                    id: area
                    enabled: root.enabled
                    wrapMode: TextEdit.Wrap
                    selectByMouse: true
                    color: root.enabled ? Theme.ink : Theme.inkDisabled
                    placeholderTextColor: Theme.inkPlaceholder
                    selectionColor: Theme.accentSoft
                    selectedTextColor: Theme.ink
                    font.pixelSize: Theme.bodyMediumSize
                    font.family: root.mono ? Theme.monoFontFamily : ""
                    padding: 10
                    background: Item {}
                    Accessible.name: root.label.length > 0 ? root.label : placeholderText
                    Accessible.description: root.hasError ? root.errorText : root.supportingText
                }
            }
        }

        Label {
            visible: root.hasError || root.supportingText.length > 0
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: root.hasError ? root.errorText : root.supportingText
            color: root.hasError ? Theme.danger : Theme.inkSupporting
            font.pixelSize: Theme.captionSize
        }
    }
}
