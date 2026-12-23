import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}
    property int actionCount: 0
    property bool pillChecked: true
    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

    ExpressiveText {
        Layout.fillWidth: true
        text: qsTr("Expressive Hover, Press & Focus")
        role: "headline"
        mode: "words"
    }

    Label {
        text: qsTr("Press Tab to inspect FocusRing keyboard accessibility, hover over MagneticArea cards, and click the InkHalo pad.")
        color: Theme.inkMuted
        font.pixelSize: Theme.bodySize
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }

    // Actions row
    Surface {
        Layout.fillWidth: true
        tone: "subtle"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceMd

            Label {
                text: qsTr("Action Variants & TogglePill (activations: %1)").arg(page.actionCount)
                color: Theme.ink
                font.bold: true
            }

            Flow {
                Layout.fillWidth: true
                spacing: Theme.spaceMd

                Action {
                    text: qsTr("Emphasized")
                    glow: true
                    onClicked: ++page.actionCount
                }
                Action {
                    text: qsTr("Magnetic Glow")
                    glow: true
                    magnetic: true
                    onClicked: ++page.actionCount
                }
                Action {
                    text: qsTr("Secondary")
                    emphasized: false
                    outlined: true
                    onClicked: ++page.actionCount
                }
                Action {
                    text: qsTr("Disabled")
                    enabled: false
                }
                TogglePill {
                    text: page.pillChecked ? qsTr("Squash Active") : qsTr("Squash Off")
                    checked: page.pillChecked
                    onToggled: page.pillChecked = checked
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        // InkHalo interactive pad
        Surface {
            id: rippleCard
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            Layout.preferredHeight: 180
            tone: "elevated"
            outlined: true
            padding: 0
            clip: true

            InkHalo {
                id: halo
                anchors.fill: parent
                cornerRadius: rippleCard.cornerRadius
                color: Theme.accent
            }

            TapHandler {
                onPressedChanged: {
                    if (pressed)
                        halo.burst(point.position.x, point.position.y)
                    else
                        halo.release()
                }
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 6
                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: qsTr("InkHalo Touch Pad")
                    color: Theme.ink
                    font.pixelSize: Theme.titleSize
                    font.bold: true
                }
                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: qsTr("Click or tap anywhere for origin-aware radial bloom")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize
                }
            }
        }

        // MagneticArea cards
        MagneticArea {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            Layout.preferredHeight: 180
            maxOffset: 12

            Surface {
                id: magneticSurface
                anchors.fill: parent
                tone: "accent"
                outlined: true
                activeFocusOnTab: true

                FocusRing {
                    target: magneticSurface
                    active: magneticSurface.visualFocus || magneticSurface.activeFocus
                    radius: magneticSurface.cornerRadius
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 6
                    BrandMark {
                        Layout.alignment: Qt.AlignHCenter
                        size: 32
                        breathing: true
                    }
                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: qsTr("MagneticArea + FocusRing")
                        color: Theme.ink
                        font.pixelSize: Theme.titleSize
                        font.bold: true
                    }
                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: qsTr("Hover to attract, Tab to focus")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                }
            }
        }
    }
    }
}
