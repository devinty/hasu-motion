import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property string label: ""
    property alias text: input.text
    property alias placeholderText: input.placeholderText
    property string supportingText: ""
    property string errorText: ""
    property bool clearable: false
    property alias readOnly: input.readOnly
    property alias echoMode: input.echoMode
    property alias inputMethodHints: input.inputMethodHints
    property alias validator: input.validator
    property alias maximumLength: input.maximumLength
    property alias font: input.font
    property string leadingText: ""
    property string trailingText: ""
    property bool mono: false

    readonly property bool hasError: errorText.length > 0
    readonly property bool fieldFocused: input.activeFocus

    signal accepted()
    signal cleared()
    signal editingFinished()

    function focusInput() {
        input.forceActiveFocus()
    }

    function clear() {
        input.clear()
        root.cleared()
    }

    implicitWidth: 260
    implicitHeight: col.implicitHeight

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 4

        Label {
            visible: root.label.length > 0
            Layout.fillWidth: true
            text: root.label
            color: root.hasError ? Theme.danger : (root.fieldFocused ? Theme.accent : Theme.inkMuted)
            font.pixelSize: Theme.labelMediumSize
            font.bold: true
            elide: Text.ElideRight
        }

        Rectangle {
            id: fieldFrame
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(Theme.fieldHeight, input.implicitHeight + 12)
            radius: Theme.cornerSm
            color: !root.enabled
                ? Theme.surfaceDisabled
                : (root.readOnly ? Theme.surfaceSubtle : Theme.surfaceRecessed)
            border.width: root.fieldFocused ? Math.max(2, Theme.focusStrokeWidth) : (root.hasError || Theme.isHighContrast ? 2 : 1)
            border.color: !root.enabled
                ? Theme.outline
                : (root.hasError
                    ? Theme.danger
                    : (root.fieldFocused ? Theme.focusIndicator : Theme.outlineStrong))

            FocusRing {
                target: fieldFrame
                active: root.fieldFocused
                radius: Theme.cornerSm
                strokeWidth: Theme.focusStrokeWidth
                outset: 2
                color: root.hasError ? Theme.danger : Theme.accent
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 8
                spacing: 8

                Label {
                    visible: root.leadingText.length > 0
                    text: root.leadingText
                    color: Theme.inkMuted
                    font.pixelSize: Theme.bodySize
                    Layout.alignment: Qt.AlignVCenter
                }

                TextField {
                    id: input
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    enabled: root.enabled
                    color: root.enabled ? Theme.ink : Theme.inkDisabled
                    placeholderTextColor: Theme.inkPlaceholder
                    selectionColor: Theme.accentSoft
                    selectedTextColor: Theme.ink
                    font.pixelSize: Theme.bodyMediumSize
                    font.family: root.mono ? Theme.monoFontFamily : ""
                    background: Item {}
                    leftPadding: 0
                    rightPadding: 0
                    verticalAlignment: TextInput.AlignVCenter
                    Accessible.name: root.label.length > 0 ? root.label : placeholderText
                    Accessible.description: root.hasError ? root.errorText : root.supportingText
                    onAccepted: root.accepted()
                    onEditingFinished: root.editingFinished()
                    onTextChanged: {
                        if (readOnly)
                            cursorPosition = 0
                    }
                    Component.onCompleted: {
                        if (readOnly)
                            cursorPosition = 0
                    }
                }

                Label {
                    visible: root.trailingText.length > 0
                    text: root.trailingText
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize
                    Layout.alignment: Qt.AlignVCenter
                }

                AbstractButton {
                    id: clearBtn
                    visible: root.clearable && root.enabled && !root.readOnly && input.text.length > 0
                    implicitWidth: 26
                    implicitHeight: 26
                    Accessible.role: Accessible.Button
                    Accessible.name: qsTr("Clear")
                    onClicked: {
                        root.clear()
                        input.forceActiveFocus()
                    }
                    background: Rectangle {
                        radius: 13
                        color: clearBtn.hovered ? Theme.hoverLayer : "transparent"
                    }
                    contentItem: Label {
                        text: "×"
                        color: Theme.inkMuted
                        font.pixelSize: 16
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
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
