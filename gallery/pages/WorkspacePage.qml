import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}

    property bool loading: false
    property int selectedIndex: 0
    property bool compactBreakpoint: page.width < 760
    property bool compactFilterOnlyActive: false
    property int actionCount: 0

    readonly property var projects: [
        {
            id: "aurora-kit",
            title: qsTr("Aurora Design System"),
            summary: qsTr("Core tonal tokens, typography scale, and accessible control states."),
            status: qsTr("Stable"),
            tone: "success",
            color: Theme.accent,
            fg: Theme.onAccent,
            updated: qsTr("Updated 2h ago"),
            metrics: qsTr("26 components • 0 breaking changes")
        },
        {
            id: "fluid-nav",
            title: qsTr("Navigation Choreography"),
            summary: qsTr("Directional spring transitions and interruptible shared-element routing."),
            status: qsTr("Review"),
            tone: "warning",
            color: Theme.accentSecondary,
            fg: Theme.onAccentSecondary,
            updated: qsTr("Updated 5h ago"),
            metrics: qsTr("17 automated tests • 120 Hz verified")
        },
        {
            id: "shader-rhi",
            title: qsTr("RHI Shader Pipeline"),
            summary: qsTr("SDF rounded-rect GLSL effects with automatic software-renderer fallbacks."),
            status: qsTr("Active"),
            tone: "info",
            color: Theme.accentSoft,
            fg: Theme.ink,
            updated: qsTr("Updated yesterday"),
            metrics: qsTr("6 shader targets • 0 idle frames")
        },
        {
            id: "sync-export",
            title: qsTr("Workspace Transfer"),
            summary: qsTr("Adaptive equal-share panels engineered for narrow and ultrawide windows."),
            status: qsTr("Verified"),
            tone: "success",
            color: Theme.surfaceHigh,
            fg: Theme.ink,
            updated: qsTr("Updated 2d ago"),
            metrics: qsTr("420 / 760 / 1280 px bounds locked")
        }
    ]

    readonly property var activeProject: projects[Math.max(0, Math.min(projects.length - 1, selectedIndex))]

    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

        // Header banner with restrained non-distracting accent backdrop
        Item {
            Layout.fillWidth: true
            implicitHeight: headerContent.implicitHeight + Theme.spaceLg * 2

            LiquidBackdrop {
                anchors.fill: parent
                cornerRadius: Theme.cornerLarge
                intensity: 0.30
                speed: 0.0 // Restrained: pointer-reactive only, zero continuous idle animation
                interactive: true
            }

            Rectangle {
                anchors.fill: parent
                radius: Theme.cornerLarge
                color: "transparent"
                border.width: 1
                border.color: Theme.outline
            }

            RowLayout {
                id: headerContent
                anchors.fill: parent
                anchors.margins: Theme.spaceLg
                spacing: Theme.spaceMd

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: 0
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        ExpressiveText {
                            text: qsTr("Desktop Workspace")
                            role: "headline"
                            mode: "simple"
                        }
                        StateBadge {
                            text: page.loading ? qsTr("Syncing") : qsTr("Ready")
                            tone: page.loading ? "warning" : "success"
                            dot: true
                            compact: true
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        color: Theme.inkMuted
                        font.pixelSize: Theme.bodySize
                        text: qsTr("Complete interface combining InteractiveCard, SkeletonPlaceholder, StateBadge, ContainerTransform, and adaptive equal-share Surface panels.")
                    }
                }

                Action {
                    text: page.loading ? qsTr("Finish Loading") : qsTr("Simulate Load")
                    outlined: true
                    emphasized: false
                    onClicked: page.loading = !page.loading
                }
            }
        }

        // Main adaptive master-detail workspace
        GridLayout {
            Layout.fillWidth: true
            columns: page.compactBreakpoint ? 1 : 2
            columnSpacing: Theme.spaceMd
            rowSpacing: Theme.spaceMd

            // Left column: interactive card list (switches smoothly between skeleton & real cards)
            ColumnLayout {
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignTop
                spacing: Theme.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Projects")
                        color: Theme.ink
                        font.pixelSize: Theme.titleSize
                        font.bold: true
                    }
                    StateBadge {
                        text: qsTr("%1 items").arg(page.projects.length)
                        tone: "neutral"
                        compact: true
                    }
                }

                Repeater {
                    model: page.projects
                    delegate: SkeletonPlaceholder {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        implicitHeight: cardInner.implicitHeight + Theme.spaceMd * 2
                        loading: page.loading
                        cornerRadius: Theme.cornerMedium

                        InteractiveCard {
                            anchors.fill: parent
                            selected: page.selectedIndex === index
                            onClicked: page.selectedIndex = index

                            ColumnLayout {
                                id: cardInner
                                width: parent.width
                                spacing: 6

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: Theme.spaceSm
                                    Label {
                                        Layout.fillWidth: true
                                        text: modelData.title
                                        color: Theme.ink
                                        font.pixelSize: Theme.bodySize
                                        font.bold: true
                                        elide: Text.ElideRight
                                    }
                                    StateBadge {
                                        text: modelData.status
                                        tone: modelData.tone
                                        compact: true
                                    }
                                }

                                Label {
                                    Layout.fillWidth: true
                                    wrapMode: Text.WordWrap
                                    color: Theme.inkMuted
                                    font.pixelSize: Theme.captionSize
                                    text: modelData.summary
                                }
                            }
                        }
                    }
                }
            }

            // Right column: detail inspector panel with NavigationHost choreography
            Surface {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                tone: "elevated"
                outlined: true
                animateTone: true
                clip: true

                NavigationHost {
                    anchors.fill: parent
                    transitionKey: page.selectedIndex
                    direction: 1
                    slideDistance: 14

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: Theme.spaceMd

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spaceSm

                            Rectangle {
                                width: 14
                                height: 14
                                radius: 7
                                color: page.activeProject.color
                                border.width: 1
                                border.color: Theme.outline
                            }

                            Label {
                                Layout.fillWidth: true
                                text: page.activeProject.title
                                color: Theme.ink
                                font.pixelSize: Theme.titleSize
                                font.bold: true
                                elide: Text.ElideRight
                            }

                            StateBadge {
                                text: page.activeProject.status
                                tone: page.activeProject.tone
                                outlined: true
                                dot: true
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            color: Theme.inkMuted
                            font.pixelSize: Theme.bodySize
                            text: page.activeProject.summary
                        }

                        Surface {
                            Layout.fillWidth: true
                            tone: "subtle"
                            outlined: true
                            cornerRadius: Theme.cornerMedium
                            padding: Theme.spaceMd
                            animateTone: true

                            ColumnLayout {
                                width: parent.availableWidth
                                spacing: 4
                                Label {
                                    Layout.fillWidth: true
                                    wrapMode: Text.WordWrap
                                    color: Theme.ink
                                    font.pixelSize: Theme.labelSize
                                    font.bold: true
                                    text: page.activeProject.metrics
                                }
                                Label {
                                    Layout.fillWidth: true
                                    color: Theme.inkMuted
                                    font.pixelSize: Theme.captionSize
                                    text: page.activeProject.updated
                                }
                            }
                        }

                        TogglePill {
                            Layout.fillWidth: true
                            text: qsTr("Pin to quick switcher")
                            checked: page.compactFilterOnlyActive
                            onToggled: page.compactFilterOnlyActive = checked
                        }

                        Item { Layout.fillHeight: true }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spaceSm
                            Action {
                                Layout.fillWidth: true
                                Layout.preferredWidth: 0
                                text: qsTr("Open Module")
                                onClicked: ++page.actionCount
                            }
                            Action {
                                Layout.fillWidth: true
                                Layout.preferredWidth: 0
                                text: qsTr("Archive")
                                emphasized: false
                                outlined: true
                                enabled: !page.loading
                                onClicked: ++page.actionCount
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            color: Theme.inkMuted
                            font.pixelSize: Theme.captionSize
                            text: qsTr("Actions performed: %1").arg(page.actionCount)
                        }
                    }
                }
            }
        }
    }
}
