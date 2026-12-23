import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}
    property bool textRevealed: true
    property bool emphasizedTracking: false
    property int phraseIndex: 0
    property real counterValue: 1280
    readonly property var phrases: [
        qsTr("Motion is physical continuity."),
        qsTr("Springs preserve momentum."),
        qsTr("Every transition stays reversible.")
    ]
    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        ExpressiveText {
            Layout.fillWidth: true
            text: qsTr("Animated Typography")
            role: "headline"
            mode: "chars"
            staggerMs: 22
            revealed: page.textRevealed
        }

        Action {
            text: page.textRevealed ? qsTr("Retract") : qsTr("Reveal")
            onClicked: page.textRevealed = !page.textRevealed
        }
    }

    Surface {
        Layout.fillWidth: true
        tone: "subtle"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceMd

            RowLayout {
                Layout.fillWidth: true
                Label {
                    text: qsTr("Kinetic Word Entrance & Tracking Emphasis")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.labelSize
                    Layout.fillWidth: true
                }
                TogglePill {
                    text: qsTr("Wide tracking")
                    checked: page.emphasizedTracking
                    onToggled: page.emphasizedTracking = checked
                }
            }

            ExpressiveText {
                Layout.fillWidth: true
                text: qsTr("Fluid, playful and connected typography with zero layout snap.")
                role: "title"
                mode: "words"
                revealed: page.textRevealed
                emphasized: page.emphasizedTracking
                color: Theme.ink
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        // Morphing text card
        Surface {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            Layout.preferredHeight: 212
            tone: "elevated"
            outlined: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceMd

                RowLayout {
                    Layout.fillWidth: true
                    Label {
                        text: qsTr("Morph Mode")
                        color: Theme.inkMuted
                        font.bold: true
                        Layout.fillWidth: true
                    }
                    Action {
                        text: qsTr("Next Phrase")
                        implicitHeight: 36
                        onClicked: page.phraseIndex = (page.phraseIndex + 1) % page.phrases.length
                    }
                }

                ExpressiveText {
                    Layout.fillWidth: true
                    text: page.phrases[page.phraseIndex]
                    role: "headline"
                    mode: "morph"
                    color: Theme.accent
                }
            }
        }

        // Rolling numeric counter card
        Surface {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            Layout.preferredHeight: 212
            tone: "elevated"
            outlined: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceMd

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                    Label {
                        text: qsTr("Numeric Counter")
                        color: Theme.inkMuted
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    Action {
                        text: qsTr("+250")
                        implicitHeight: 36
                        onClicked: page.counterValue += 250
                    }
                    Action {
                        text: qsTr("Reset")
                        emphasized: false
                        outlined: true
                        implicitHeight: 36
                        onClicked: page.counterValue = 420
                    }
                }

                ExpressiveText {
                    numeric: true
                    value: page.counterValue
                    decimals: 0
                    suffix: qsTr(" pts")
                    role: "display"
                    color: Theme.accentSecondary
                }
            }
        }
    }

    // Unicode / non-Latin safety showcase
    Surface {
        Layout.fillWidth: true
        tone: "subtle"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceSm
            Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                text: qsTr("Unicode, Non-Latin & Bidi-Safe Shaping (RTL/complex scripts animate whole-text to preserve shaping)")
                color: Theme.inkMuted
                font.bold: true
            }
            ExpressiveText {
                Layout.fillWidth: true
                text: qsTr("日本語 • Français • Español • العربية • 🚀 Spring")
                role: "title"
                mode: "chars"
                staggerMs: 18
                revealed: page.textRevealed
            }
        }
    }
    }
}
