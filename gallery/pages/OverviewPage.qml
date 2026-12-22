import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}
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
                text: qsTr("Tokens & Surfaces")
                role: "display"
                mode: "words"
            }
            Label {
                text: qsTr("Natural-contrast tonal hierarchy, adaptive spacing, and reactive theme tokens.")
                color: Theme.inkMuted
                font.pixelSize: Theme.bodySize
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }

        Action {
            text: Theme.dark ? qsTr("Switch to Light") : qsTr("Switch to Dark")
            glow: true
            magnetic: true
            onClicked: Theme.dark = !Theme.dark
        }
    }

    // Color swatches
    Surface {
        Layout.fillWidth: true
        tone: "subtle"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceMd

            Label {
                text: qsTr("Palette Tokens")
                color: Theme.ink
                font.pixelSize: Theme.titleSize
                font.bold: true
            }

            GridLayout {
                Layout.fillWidth: true
                columns: page.width < 640 ? 2 : 4
                columnSpacing: Theme.spaceSm
                rowSpacing: Theme.spaceSm

                Repeater {
                    model: [
                        { name: "canvas", col: Theme.canvas, fg: Theme.ink },
                        { name: "surface", col: Theme.surface, fg: Theme.ink },
                        { name: "surfaceElevated", col: Theme.surfaceElevated, fg: Theme.ink },
                        { name: "surfaceHigh", col: Theme.surfaceHigh, fg: Theme.ink },
                        { name: "accent", col: Theme.accent, fg: Theme.onAccent },
                        { name: "accentSoft", col: Theme.accentSoft, fg: Theme.ink },
                        { name: "accentSecondary", col: Theme.accentSecondary, fg: Theme.onAccentSecondary },
                        { name: "success / warning", col: Theme.success, fg: Theme.onAccentSecondary }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        height: 68
                        radius: Theme.cornerMedium
                        color: modelData.col
                        border.width: 1
                        border.color: Theme.outline

                        Label {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.margins: 10
                            text: modelData.name
                            color: modelData.fg
                            font.pixelSize: Theme.captionSize
                            font.bold: true
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }

    // Surface tones showcase
    Label {
        text: qsTr("Surface Tones & Elevations")
        color: Theme.ink
        font.pixelSize: Theme.titleSize
        font.bold: true
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        Repeater {
            model: [
                { tone: "subtle", elev: 0, label: "Subtle" },
                { tone: "default", elev: 1, label: "Default (e=1)" },
                { tone: "elevated", elev: 2, label: "Elevated (e=2)" },
                { tone: "high", elev: 3, label: "High (e=3)" },
                { tone: "accent", elev: 1, label: "Accent Soft" }
            ]
            delegate: Surface {
                required property var modelData
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                Layout.preferredHeight: 110
                tone: modelData.tone
                elevation: modelData.elev
                outlined: true
                cornerRadius: Theme.cornerMedium

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 4
                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: modelData.label
                        color: Theme.ink
                        font.bold: true
                    }
                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: qsTr("radius %1").arg(Theme.cornerMedium)
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                }
            }
        }
    }
    }
}
