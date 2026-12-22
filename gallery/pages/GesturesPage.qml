import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}
    property int dismissCount: 0
    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

    ExpressiveText {
        text: qsTr("Gesture-Driven Interactions")
        role: "headline"
        mode: "words"
    }

    Label {
        text: qsTr("Drag or flick cards with momentum-preserving spring handoff, or drag the ElasticSheet between Collapsed, Half, and Expanded detents.")
        color: Theme.inkMuted
        font.pixelSize: Theme.bodySize
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceLg

        // Elastic spring card
        Surface {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            Layout.preferredHeight: 260
            tone: "subtle"
            outlined: true
            clip: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceSm
                Label {
                    text: qsTr("Elastic GestureCard (snap-back)")
                    color: Theme.ink
                    font.bold: true
                }
                Label {
                    text: qsTr("Drag & release anywhere — rubber-bands back with spring momentum. Also supports Left/Right keys.")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    GestureCard {
                        id: elasticCard
                        width: Math.min(260, parent.width - 20)
                        height: 120
                        anchors.centerIn: parent
                        dismissible: false

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 4
                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: elasticCard.dragging ? qsTr("Dragging...") : qsTr("Drag Me")
                                color: Theme.ink
                                font.pixelSize: Theme.titleSize
                                font.bold: true
                            }
                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: qsTr("dx: %1  dy: %2")
                                    .arg(Math.round(elasticCard.offsetX))
                                    .arg(Math.round(elasticCard.offsetY))
                                color: Theme.inkMuted
                                font.pixelSize: Theme.captionSize
                            }
                        }
                    }
                }
            }
        }

        // Swipe-to-dismiss card
        Surface {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            Layout.preferredHeight: 260
            tone: "subtle"
            outlined: true
            clip: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    Label {
                        text: qsTr("Dismissible Card (dismissed: %1)").arg(page.dismissCount)
                        color: Theme.ink
                        font.bold: true
                        Layout.fillWidth: true
                    }
                    Action {
                        text: qsTr("Reset")
                        implicitHeight: 34
                        emphasized: false
                        outlined: true
                        onClicked: swipeCard.reset()
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    GestureCard {
                        id: swipeCard
                        width: Math.min(260, parent.width - 20)
                        height: 120
                        anchors.centerIn: parent
                        dismissible: true
                        allowVertical: false
                        dismissThreshold: 95
                        onDismissed: ++page.dismissCount

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 4
                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: qsTr("Flick Left or Right")
                                color: Theme.ink
                                font.pixelSize: Theme.titleSize
                                font.bold: true
                            }
                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: qsTr("Velocity projects past threshold")
                                color: Theme.inkMuted
                                font.pixelSize: Theme.captionSize
                            }
                        }
                    }
                }
            }
        }
    }

    // ElasticSheet showcase
    Surface {
        Layout.fillWidth: true
        Layout.preferredHeight: 320
        tone: "subtle"
        outlined: true
        padding: 0
        clip: true

        ColumnLayout {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: Theme.spaceMd
            spacing: Theme.spaceSm

            RowLayout {
                Layout.fillWidth: true
                Label {
                    text: qsTr("ElasticSheet (detent: %1)").arg(sheet.detent)
                    color: Theme.ink
                    font.bold: true
                    Layout.fillWidth: true
                }
                Action {
                    text: qsTr("Collapsed")
                    implicitHeight: 34
                    emphasized: sheet.detent === "collapsed"
                    outlined: sheet.detent !== "collapsed"
                    onClicked: sheet.collapse()
                }
                Action {
                    text: qsTr("Half")
                    implicitHeight: 34
                    emphasized: sheet.detent === "half"
                    outlined: sheet.detent !== "half"
                    onClicked: sheet.openHalf()
                }
                Action {
                    text: qsTr("Expanded")
                    implicitHeight: 34
                    emphasized: sheet.detent === "expanded"
                    outlined: sheet.detent !== "expanded"
                    onClicked: sheet.expand()
                }
            }
        }

        ElasticSheet {
            id: sheet
            anchors.fill: parent
            collapsedHeight: 68
            halfRatio: 0.52
            expandedRatio: 0.86

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceSm

                Label {
                    text: qsTr("Pull handle or tap buttons")
                    color: Theme.ink
                    font.pixelSize: Theme.titleSize
                    font.bold: true
                }
                Label {
                    text: qsTr("Supports velocity-projected detent snapping, rubber-band over-drag, scrim dimming, and Escape/Up/Down keys.")
                    color: Theme.inkMuted
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }
        }
    }
    }
}
