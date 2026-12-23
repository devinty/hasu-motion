import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}
    property bool revealVisible: true
    property string revealMode: "pop"
    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            ExpressiveText {
                Layout.fillWidth: true
                text: qsTr("Staggered Choreography & Reveal")
                role: "headline"
                mode: "words"
            }
            Label {
                text: qsTr("Interruptible entrances and reverse-ordered exits coordinated by StaggerGroup and Reveal.")
                color: Theme.inkMuted
                font.pixelSize: Theme.bodySize
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }

        Action {
            text: staggerGroup.shown ? qsTr("Hide Group") : qsTr("Show Group")
            onClicked: staggerGroup.shown = !staggerGroup.shown
        }
        Action {
            text: qsTr("Replay")
            emphasized: false
            outlined: true
            onClicked: staggerGroup.restart()
        }
    }

    StaggerGroup {
        id: staggerGroup
        shown: true
        stepDelay: 45
        reverseOnExit: true
        mode: "slideUp"
        distance: 28
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 4
        columnSpacing: Theme.spaceMd
        rowSpacing: Theme.spaceMd

        Repeater {
            id: staggerRepeater
            model: 8
            delegate: Item {
                id: tileSlot
                required property int index
                Layout.fillWidth: true
                Layout.preferredHeight: 96

                StaggerItem {
                    anchors.fill: parent
                    group: staggerGroup
                    index: tileSlot.index
                    count: 8

                    Surface {
                        anchors.fill: parent
                        tone: tileSlot.index % 2 === 0 ? "elevated" : "accent"
                        outlined: true
                        cornerRadius: Theme.cornerMedium

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 4
                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: qsTr("Tile #%1").arg(tileSlot.index + 1)
                                color: Theme.ink
                                font.bold: true
                            }
                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: qsTr("delay %1 ms").arg(Theme.staggerDelay(tileSlot.index, staggerGroup.stepDelay))
                                color: Theme.inkMuted
                                font.pixelSize: Theme.captionSize
                            }
                        }
                    }
                }
            }
        }
    }

    // Reveal modes showcase
    Surface {
        Layout.fillWidth: true
        tone: "subtle"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceMd

            Flow {
                Layout.fillWidth: true
                spacing: Theme.spaceSm
                Label {
                    height: 36
                    verticalAlignment: Text.AlignVCenter
                    text: qsTr("Reveal Mode:")
                    color: Theme.ink
                    font.bold: true
                }
                Repeater {
                    model: ["pop", "slideUp", "slideLeft", "expand", "fade"]
                    delegate: Action {
                        required property string modelData
                        text: modelData
                        emphasized: page.revealMode === modelData
                        outlined: page.revealMode !== modelData
                        implicitHeight: 36
                        onClicked: page.revealMode = modelData
                    }
                }
                Action {
                    text: page.revealVisible ? qsTr("Hide") : qsTr("Show")
                    implicitHeight: 36
                    onClicked: page.revealVisible = !page.revealVisible
                }
            }

            Reveal {
                Layout.fillWidth: true
                shown: page.revealVisible
                mode: page.revealMode
                distance: 32

                Surface {
                    width: parent ? parent.width : 400
                    tone: "elevated"
                    outlined: true
                    cornerRadius: Theme.cornerMedium

                    Label {
                        text: qsTr("Reveal container in '%1' mode — toggle mid-flight to interrupt & reverse cleanly.").arg(page.revealMode)
                        color: Theme.ink
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }
                }
            }
        }
    }
    }
}
