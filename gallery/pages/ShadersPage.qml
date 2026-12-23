import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}
    property bool shimmerRunning: true
    property bool glowPulsing: true
    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

    ExpressiveText {
        Layout.fillWidth: true
        text: qsTr("Shaders & Software Fallbacks")
        role: "headline"
        mode: "words"
    }

    Label {
        text: qsTr("All GLSL shaders compile offline via Qt Shader Tools (.qsb) and gracefully fall back to pure Qt Quick layers when running under software rendering.")
        color: Theme.inkMuted
        font.pixelSize: Theme.bodySize
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }

    // LiquidBackdrop interactive showcase
    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 220

        LiquidBackdrop {
            id: backdrop
            anchors.fill: parent
            cornerRadius: Theme.cornerLarge
            intensity: 0.65
            interactive: true
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.cornerLarge
            color: "transparent"
            border.width: 1
            border.color: Theme.outline
        }

        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: Theme.spaceMd
            width: Math.min(parent.width - Theme.spaceMd * 2, backdropCaption.implicitWidth + Theme.spaceLg * 2)
            height: backdropCaption.implicitHeight + Theme.spaceMd * 2
            radius: Theme.cornerMedium
            color: Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.86)
            border.width: 1
            border.color: Theme.outline

            ColumnLayout {
                id: backdropCaption
                anchors.fill: parent
                anchors.margins: Theme.spaceMd
                spacing: 4

                Label {
                    text: qsTr("LiquidBackdrop")
                    color: Theme.ink
                    font.pixelSize: Theme.titleSize
                    font.bold: true
                }
                Label {
                    text: backdrop.shaderActive
                        ? qsTr("Path: GLSL aurora.frag.qsb shader active — move pointer across surface")
                        : qsTr("Path: Software fallback active — smoothly animated layered lobes")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.bodySize
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        // AuroraGlow card
        Surface {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            Layout.preferredHeight: 190
            tone: "subtle"
            outlined: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                    Label {
                        text: qsTr("AuroraGlow")
                        color: Theme.ink
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    TogglePill {
                        text: qsTr("Pulse")
                        checked: page.glowPulsing
                        onToggled: page.glowPulsing = checked
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    AuroraGlow {
                        id: glowItem
                        anchors.centerIn: parent
                        width: 130
                        height: 130
                        pulse: page.glowPulsing
                        color: Theme.accent
                    }
                    BrandMark {
                        anchors.centerIn: parent
                        size: 36
                        breathing: page.glowPulsing
                    }
                }

                Label {
                    text: glowItem.shaderActive ? qsTr("Shader: glow.frag.qsb") : qsTr("Fallback: concentric rings")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize
                }
            }
        }

        // ShimmerEffect card
        Surface {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            Layout.preferredHeight: 190
            tone: "subtle"
            outlined: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                    Label {
                        text: qsTr("ShimmerEffect")
                        color: Theme.ink
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    TogglePill {
                        text: qsTr("Sweep")
                        checked: page.shimmerRunning
                        onToggled: page.shimmerRunning = checked
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.cornerMedium
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.outline

                    ShimmerEffect {
                        id: shimmerItem
                        anchors.fill: parent
                        cornerRadius: Theme.cornerMedium
                        running: page.shimmerRunning
                        color: Theme.accent
                        intensity: 0.28
                    }

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Rectangle { Layout.preferredWidth: 160; Layout.preferredHeight: 14; radius: 7; color: Theme.surfaceHigh }
                        Rectangle { Layout.preferredWidth: 110; Layout.preferredHeight: 12; radius: 6; color: Theme.surfaceHigh }
                    }
                }

                Label {
                    text: shimmerItem.shaderActive ? qsTr("Shader: sheen.frag.qsb") : qsTr("Fallback: gradient sweep")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize
                }
            }
        }
    }
    }
}
