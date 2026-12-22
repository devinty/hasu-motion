import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}

    property bool showDetails: true
    property bool compactBreakpoint: page.width < 680
    property int exportCount: 0
    property int importCount: 0

    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

        GridLayout {
            Layout.fillWidth: true
            columns: page.width < 520 ? 1 : 2
            columnSpacing: Theme.spaceMd
            rowSpacing: Theme.spaceSm

            ColumnLayout {
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                spacing: 4
                ExpressiveText {
                    Layout.fillWidth: true
                    text: qsTr("Adaptive Layouts & Unequal Surfaces")
                    role: "headline"
                    mode: "simple"
                }
                Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: qsTr("Demonstrates equal-width distribution with unequal content, narrow-width column stacking, nested layouts, and Action elision without clipping.")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.bodySize
                }
            }

            Action {
                Layout.alignment: page.width < 520 ? Qt.AlignLeft : Qt.AlignVCenter
                text: page.showDetails ? qsTr("Hide Details") : qsTr("Show Details")
                outlined: true
                emphasized: false
                onClicked: page.showDetails = !page.showDetails
            }
        }

        // Primary Export / Import pair matching Desktop's real-world layout pattern
        GridLayout {
            id: transferGrid
            Layout.fillWidth: true
            columns: page.compactBreakpoint ? 1 : 2
            columnSpacing: Theme.spaceMd
            rowSpacing: Theme.spaceMd

            Surface {
                id: exportSurface
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                tone: "elevated"
                outlined: true
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.spaceMd

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            Layout.fillWidth: true
                            text: qsTr("Export Workspace")
                            color: Theme.ink
                            font.pixelSize: Theme.titleSize
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Label {
                            text: qsTr("w=%1").arg(Math.round(exportSurface.width))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.captionSize
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        color: Theme.inkMuted
                        font.pixelSize: Theme.bodySize
                        text: qsTr("Export every study deck, review history entry, scheduling parameter, tag taxonomy, media reference, and checksummed archive manifest to a portable JSON bundle for long-term backup or cross-device transfer.")
                    }

                    Reveal {
                        Layout.fillWidth: true
                        shown: page.showDetails
                        mode: "expand"

                        Surface {
                            width: parent ? parent.width : 0
                            tone: "subtle"
                            outlined: true
                            cornerRadius: Theme.cornerMedium
                            padding: Theme.spaceMd

                            ColumnLayout {
                                width: parent.width
                                spacing: Theme.spaceSm

                                Label {
                                    Layout.fillWidth: true
                                    wrapMode: Text.WordWrap
                                    color: Theme.ink
                                    font.pixelSize: Theme.labelSize
                                    font.bold: true
                                    text: qsTr("Nested Layout Preview")
                                }
                                Label {
                                    Layout.fillWidth: true
                                    wrapMode: Text.WordWrap
                                    color: Theme.inkMuted
                                    font.pixelSize: Theme.captionSize
                                    text: qsTr("Output: /home/user/Documents/Hasu/Backups/2026-12-20-full-workspace-archive-with-review-history.json")
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Action {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 0
                            text: qsTr("Export Full Archive")
                            glow: true
                            onClicked: ++page.exportCount
                        }
                        Action {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 0
                            text: qsTr("Unavailable")
                            emphasized: false
                            outlined: true
                            enabled: false
                        }
                    }
                }
            }

            Surface {
                id: importSurface
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                tone: "subtle"
                outlined: true
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.spaceMd

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            Layout.fillWidth: true
                            text: qsTr("Import")
                            color: Theme.ink
                            font.pixelSize: Theme.titleSize
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Label {
                            text: qsTr("w=%1").arg(Math.round(importSurface.width))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.captionSize
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        color: Theme.inkMuted
                        font.pixelSize: Theme.bodySize
                        text: qsTr("Load a JSON or CSV file.")
                    }

                    Item { Layout.fillHeight: true }

                    Action {
                        Layout.fillWidth: true
                        text: qsTr("Choose File")
                        emphasized: false
                        outlined: true
                        onClicked: ++page.importCount
                    }
                }
            }
        }

        Surface {
            Layout.fillWidth: true
            tone: "default"
            outlined: true
            padding: Theme.spaceMd

            Label {
                width: parent.width
                wrapMode: Text.WordWrap
                color: Theme.inkMuted
                font.pixelSize: Theme.captionSize
                text: qsTr("Mode: %1  |  Export clicks: %2  |  Import clicks: %3  |  Rule: always set Layout.preferredWidth: 0 and Layout.minimumWidth: 0 on equal-share Surface siblings in RowLayout/GridLayout.")
                    .arg(page.compactBreakpoint ? qsTr("stacked (1 col)") : qsTr("side-by-side (2 cols)"))
                    .arg(page.exportCount)
                    .arg(page.importCount)
            }
        }
    }
}
