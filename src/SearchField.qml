import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property alias text: input.text
    property alias query: input.text
    property string placeholderText: qsTr("Search...")
    property string shortcutHint: ""
    property bool busy: false
    property alias font: input.font

    signal accepted(string query)
    signal cleared()

    function focusInput() {
        input.forceActiveFocus()
    }

    function clear() {
        input.clear()
        root.cleared()
    }

    implicitWidth: 280
    implicitHeight: Math.max(Theme.fieldHeight, frame.implicitHeight)

    Rectangle {
        id: frame
        anchors.fill: parent
        implicitHeight: Theme.fieldHeight
        radius: Theme.cornerPill
        color: root.enabled ? Theme.surfaceRecessed : Theme.surfaceDisabled
        border.width: input.activeFocus ? Math.max(2, Theme.focusStrokeWidth) : (Theme.isHighContrast ? 2 : 1)
        border.color: !root.enabled
            ? Theme.outline
            : (input.activeFocus ? Theme.focusIndicator : Theme.outlineStrong)

        FocusRing {
            target: frame
            active: input.activeFocus
            radius: Math.min(frame.width, frame.height) * 0.5
            strokeWidth: Theme.focusStrokeWidth
            outset: 2
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 10
            spacing: 8

            Label {
                text: "⌕"
                color: input.activeFocus ? Theme.accent : Theme.inkMuted
                font.pixelSize: Theme.titleSize
                Layout.alignment: Qt.AlignVCenter
            }

            TextField {
                id: input
                Layout.fillWidth: true
                Layout.fillHeight: true
                enabled: root.enabled
                placeholderText: root.placeholderText
                color: root.enabled ? Theme.ink : Theme.inkDisabled
                placeholderTextColor: Theme.inkPlaceholder
                selectionColor: Theme.accentSoft
                selectedTextColor: Theme.ink
                font.pixelSize: Theme.bodyMediumSize
                background: Item {}
                leftPadding: 0
                rightPadding: 0
                verticalAlignment: TextInput.AlignVCenter
                Accessible.name: root.placeholderText
                onAccepted: root.accepted(input.text)
                Keys.onEscapePressed: function(event) {
                    if (input.text.length > 0) {
                        root.clear()
                        event.accepted = true
                    }
                }
            }

            // Busy indicator (stops when hidden or reducedMotion)
            Item {
                visible: root.busy
                Layout.preferredWidth: 16
                Layout.preferredHeight: 16
                Layout.alignment: Qt.AlignVCenter
                Rectangle {
                    anchors.fill: parent
                    radius: 8
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.outline
                    Rectangle {
                        width: 6
                        height: 6
                        radius: 3
                        x: 5
                        y: -1
                        color: Theme.accent
                    }
                    RotationAnimator on rotation {
                        running: root.busy && root.visible && Theme.motionEnabled
                        from: 0; to: 360; duration: 750; loops: Animation.Infinite
                    }
                }
            }

            Rectangle {
                visible: root.shortcutHint.length > 0 && input.text.length === 0 && !input.activeFocus && !root.busy
                Layout.preferredHeight: 22
                Layout.preferredWidth: hintLabel.implicitWidth + 10
                radius: 6
                color: Theme.surfaceHigh
                border.width: 1
                border.color: Theme.outline
                Layout.alignment: Qt.AlignVCenter
                Label {
                    id: hintLabel
                    anchors.centerIn: parent
                    text: root.shortcutHint
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize - 1
                    font.family: Theme.monoFontFamily
                }
            }

            AbstractButton {
                id: searchClearBtn
                visible: input.text.length > 0 && root.enabled
                implicitWidth: 26
                implicitHeight: 26
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Clear search")
                onClicked: {
                    root.clear()
                    input.forceActiveFocus()
                }
                background: Rectangle {
                    radius: 13
                    color: searchClearBtn.hovered ? Theme.hoverLayer : "transparent"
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
}
