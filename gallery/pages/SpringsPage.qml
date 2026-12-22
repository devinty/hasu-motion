import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}
    property bool flipped: false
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
                text: qsTr("Physics Springs & Interruptibility")
                role: "headline"
                mode: "words"
            }
            Label {
                text: qsTr("Tap 'Flip Target' rapidly mid-flight. Springs retarget smoothly from live velocity without snapping.")
                color: Theme.inkMuted
                font.pixelSize: Theme.bodySize
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }

        Action {
            text: page.flipped ? qsTr("Return Left") : qsTr("Flip Target")
            glow: true
            onClicked: page.flipped = !page.flipped
        }
    }

    // Spring preset comparison lanes
    Surface {
        Layout.fillWidth: true
        tone: "subtle"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceSm

            Repeater {
                model: [
                    { preset: "expressive", desc: "Default (4.2 / 0.34)" },
                    { preset: "snappy", desc: "Snappy (6.5 / 0.48)" },
                    { preset: "bouncy", desc: "Bouncy (4.8 / 0.24)" },
                    { preset: "gentle", desc: "Gentle (2.8 / 0.62)" },
                    { preset: "crisp", desc: "Crisp (8.0 / 0.72)" }
                ]
                delegate: RowLayout {
                    id: lane
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: Theme.spaceMd

                    ColumnLayout {
                        Layout.preferredWidth: 160
                        spacing: 1
                        Label {
                            text: lane.modelData.preset
                            color: Theme.ink
                            font.bold: true
                        }
                        Label {
                            text: lane.modelData.desc
                            color: Theme.inkMuted
                            font.pixelSize: Theme.captionSize
                        }
                    }

                    Rectangle {
                        id: track
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        radius: 22
                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.outline

                        Rectangle {
                            width: 36
                            height: 36
                            radius: 18
                            y: 4
                            x: page.flipped ? Math.max(4, track.width - width - 4) : 4
                            color: page.flipped ? Theme.accent : Theme.accentSecondary

                            Behavior on x {
                                enabled: Theme.motionEnabled
                                Spring { preset: lane.modelData.preset }
                            }
                            Behavior on color {
                                enabled: Theme.motionEnabled
                                ColorAnimation { duration: Theme.scaledDuration(200) }
                            }
                        }
                    }
                }
            }
        }
    }

    // SpringDynamics velocity impulse playground
    Surface {
        Layout.fillWidth: true
        tone: "elevated"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceMd

            RowLayout {
                Layout.fillWidth: true
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Label {
                        Layout.fillWidth: true
                        text: qsTr("SpringDynamics — Velocity Impulse Oscillator")
                        color: Theme.ink
                        font.pixelSize: Theme.titleSize
                        font.bold: true
                        elide: Text.ElideRight
                    }
                    Label {
                        Layout.fillWidth: true
                        text: qsTr("pos: %1 px  |  vel: %2 px/s")
                            .arg(impulseSpring.value.toFixed(1))
                            .arg(impulseSpring.velocity.toFixed(0))
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                }
                Action {
                    text: qsTr("Impulse Left")
                    emphasized: false
                    onClicked: impulseSpring.impulse(-1200)
                }
                Action {
                    text: qsTr("Impulse Right")
                    onClicked: impulseSpring.impulse(1200)
                }
            }

            Rectangle {
                id: arena
                Layout.fillWidth: true
                Layout.preferredHeight: 76
                radius: Theme.cornerMedium
                color: Theme.surfaceSubtle
                border.width: 1
                border.color: Theme.outline
                clip: true

                SpringDynamics {
                    id: impulseSpring
                    preset: "bouncy"
                    target: 0
                }

                Rectangle {
                    width: 56
                    height: 56
                    radius: 28
                    anchors.verticalCenter: parent.verticalCenter
                    x: (arena.width - width) * 0.5 + Math.max(-arena.width * 0.42, Math.min(arena.width * 0.42, impulseSpring.value))
                    color: Theme.accent
                    BrandMark {
                        anchors.centerIn: parent
                        size: 26
                    }
                }
            }
        }
    }
    }
}
