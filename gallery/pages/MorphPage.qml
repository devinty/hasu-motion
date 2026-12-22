import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}
    property int selectedHero: -1
    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

    ExpressiveText {
        Layout.fillWidth: true
        text: qsTr("Fluid Container Transforms & Shared Elements")
        role: "headline"
        mode: "words"
    }

    // Section 1: ContainerTransform
    Surface {
        Layout.fillWidth: true
        tone: "subtle"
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
                        text: qsTr("ContainerTransform")
                        color: Theme.ink
                        font.pixelSize: Theme.titleSize
                        font.bold: true
                        elide: Text.ElideRight
                    }
                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        text: qsTr("Compact pill morphs physically into an expanded surface and reverses mid-flight on toggle.")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                }
                Action {
                    text: morphCard.expanded ? qsTr("Collapse") : qsTr("Expand")
                    emphasized: false
                    onClicked: morphCard.toggle()
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 240

                ContainerTransform {
                    id: morphCard
                    anchors.centerIn: parent
                    compactWidth: 184
                    compactHeight: 52
                    compactRadius: 26
                    compactColor: Theme.accent
                    expandedWidth: 440
                    expandedHeight: 224
                    expandedRadius: Theme.cornerLarge
                    expandedColor: Theme.surfaceElevated
                    expandAnchor: "center"
                    tapCompactToExpand: true

                    compactContent: Component {
                        Item {
                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 8
                                Label {
                                    text: qsTr("Open Composer")
                                    color: Theme.onAccent
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }

                    expandedContent: Component {
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: Theme.spaceLg
                            spacing: Theme.spaceSm

                            RowLayout {
                                Layout.fillWidth: true
                                Label {
                                    text: qsTr("Expressive Note")
                                    color: Theme.ink
                                    font.pixelSize: Theme.titleSize
                                    font.bold: true
                                    Layout.fillWidth: true
                                }
                                Action {
                                    text: qsTr("Done")
                                    implicitHeight: 36
                                    onClicked: morphCard.close()
                                }
                            }
                            Label {
                                text: qsTr("Content choreographs cleanly: compact label fades out early while expanded controls settle into place. Press Escape or Done to reverse.")
                                color: Theme.inkMuted
                                font.pixelSize: Theme.bodySize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }
                    }
                }
            }
        }
    }

    // Section 2: SharedElementScope + SharedElement
    Surface {
        Layout.fillWidth: true
        tone: "subtle"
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
                        text: qsTr("SharedElementScope & SharedElement")
                        color: Theme.ink
                        font.pixelSize: Theme.titleSize
                        font.bold: true
                    }
                    Label {
                        text: qsTr("Select any card to fly its shared hero across views. Click Back mid-flight to reverse seamlessly.")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                }
                Action {
                    visible: page.selectedHero >= 0
                    text: qsTr("Back to Grid")
                    onClicked: page.selectedHero = -1
                }
            }

            SharedElementScope {
                id: heroScope
                Layout.fillWidth: true
                Layout.preferredHeight: 260

                readonly property var items: [
                    { id: "orb", title: qsTr("Orchid Spring"), color: Theme.accent, fg: Theme.onAccent },
                    { id: "sage", title: qsTr("Sage Momentum"), color: Theme.accentSecondary, fg: Theme.onAccentSecondary },
                    { id: "plum", title: qsTr("Velvet Surface"), color: Theme.accentSoft, fg: Theme.ink }
                ]

                // Grid view
                RowLayout {
                    anchors.fill: parent
                    spacing: Theme.spaceMd
                    opacity: page.selectedHero < 0 ? 1.0 : 0.0
                    enabled: page.selectedHero < 0

                    Behavior on opacity {
                        enabled: Theme.motionEnabled
                        NumberAnimation { duration: Theme.scaledDuration(160) }
                    }

                    Repeater {
                        model: heroScope.items
                        delegate: Item {
                            required property var modelData
                            required property int index
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            SharedElement {
                                anchors.fill: parent
                                scope: heroScope
                                heroId: modelData.id
                                active: page.selectedHero !== index
                                radius: Theme.cornerMedium
                                color: modelData.color
                                label: modelData.title
                                labelColor: modelData.fg
                            }

                            TapHandler {
                                onTapped: page.selectedHero = index
                            }
                        }
                    }
                }

                // Detail view
                Surface {
                    anchors.fill: parent
                    tone: "elevated"
                    outlined: true
                    opacity: page.selectedHero >= 0 ? 1.0 : 0.0
                    enabled: page.selectedHero >= 0

                    Behavior on opacity {
                        enabled: Theme.motionEnabled
                        NumberAnimation { duration: Theme.scaledDuration(180) }
                    }

                    RowLayout {
                        anchors.fill: parent
                        spacing: Theme.spaceLg

                        SharedElement {
                            Layout.preferredWidth: 210
                            Layout.fillHeight: true
                            scope: heroScope
                            heroId: page.selectedHero >= 0 ? heroScope.items[page.selectedHero].id : "orb"
                            active: page.selectedHero >= 0
                            radius: Theme.cornerLarge
                            color: page.selectedHero >= 0 ? heroScope.items[page.selectedHero].color : Theme.accent
                            label: page.selectedHero >= 0 ? heroScope.items[page.selectedHero].title : ""
                            labelColor: page.selectedHero >= 0 ? heroScope.items[page.selectedHero].fg : Theme.onAccent
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spaceSm
                            Label {
                                text: page.selectedHero >= 0 ? heroScope.items[page.selectedHero].title : ""
                                color: Theme.ink
                                font.pixelSize: Theme.headlineSize
                                font.bold: true
                            }
                            Label {
                                text: qsTr("The hero surface flew from its grid slot via SharedElementScope overlay and will retarget back smoothly even if interrupted.")
                                color: Theme.inkMuted
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                            Action {
                                text: qsTr("Close Detail")
                                emphasized: false
                                outlined: true
                                onClicked: page.selectedHero = -1
                            }
                        }
                    }
                }
            }
        }
    }
    }
}
