pragma ComponentBehavior: Bound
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

        PanelHeader {
            Layout.fillWidth: true
            title: qsTr("Design Foundations")
            subtitle: qsTr("Appearance profiles, independent density and font scaling, semantic tokens, shape hierarchy, and typography roles.")
            titleRole: "headline"
            titleMode: "words"
            statusText: Theme.profile
            statusTone: "accent"
        }

        // Profiles & Density controls
        Surface {
            Layout.fillWidth: true
            tone: "subtle"
            outlined: true
            cornerRadius: Theme.cornerLg

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.itemSpacing

                SectionHeader {
                    Layout.fillWidth: true
                    title: qsTr("Appearance Profile")
                    subtitle: qsTr("Independent from dark/light scheme, density, and reduced motion.")
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: Theme.toolbarSpacing
                    Repeater {
                        model: ["aurora", "studio", "expressive", "calm", "highContrast", "legacy"]
                        delegate: FilterChip {
                            required property string modelData
                            text: modelData
                            selected: Theme.profile === modelData
                            onToggled: Theme.profile = modelData
                        }
                    }
                }

                SectionHeader {
                    Layout.fillWidth: true
                    title: qsTr("Density & Font Scale")
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: Theme.toolbarSpacing
                    Repeater {
                        model: ["compact", "comfortable", "spacious"]
                        delegate: FilterChip {
                            required property string modelData
                            text: modelData
                            tone: "info"
                            selected: Theme.density === modelData
                            onToggled: Theme.density = modelData
                        }
                    }
                    Repeater {
                        model: [1.0, 1.1, 1.25, 1.5, 2.0]
                        delegate: FilterChip {
                            required property real modelData
                            text: Math.round(modelData * 100) + "%"
                            tone: "neutral"
                            selected: Math.abs(Theme.fontScale - modelData) < 0.02
                            onToggled: Theme.fontScale = modelData
                        }
                    }
                }
            }
        }

        // Surface hierarchy
        SectionHeader {
            Layout.fillWidth: true
            title: qsTr("Semantic Surface Hierarchy")
            subtitle: qsTr("Opaque tonal elevation across all profiles.")
        }

        AdaptiveGrid {
            Layout.fillWidth: true
            minItemWidth: 160
            maxColumns: 6
            gap: Theme.itemSpacing

            Repeater {
                model: [
                    { name: "recessed", col: Theme.surfaceRecessed },
                    { name: "canvas", col: Theme.canvas },
                    { name: "subtle", col: Theme.surfaceSubtle },
                    { name: "surface", col: Theme.surface },
                    { name: "elevated", col: Theme.surfaceElevated },
                    { name: "high", col: Theme.surfaceHigh }
                ]
                delegate: Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 0
                    Layout.minimumWidth: 0
                    Layout.preferredHeight: 80
                    radius: Theme.cornerMd
                    color: modelData.col
                    border.width: Theme.isHighContrast ? 2 : 1
                    border.color: Theme.outlineStrong

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 2
                        Label {
                            text: modelData.name
                            color: Theme.ink
                            font.pixelSize: Theme.labelLargeSize
                            font.bold: true
                        }
                        Label {
                            text: String(modelData.col)
                            color: Theme.inkMuted
                            font.pixelSize: Theme.captionSize
                            font.family: Theme.monoFontFamily
                        }
                    }
                }
            }
        }

        // Typography scale
        Surface {
            Layout.fillWidth: true
            tone: "elevated"
            outlined: true
            cornerRadius: Theme.cornerLg

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceSm

                SectionHeader {
                    Layout.fillWidth: true
                    title: qsTr("Typography Scale")
                    badgeText: Math.round(Theme.safeFontScale * 100) + "%"
                    badgeTone: "info"
                }

                Repeater {
                    model: [
                        { role: "displayLarge", text: "Display Large (44)" },
                        { role: "headlineLarge", text: "Headline Large (32)" },
                        { role: "titleLarge", text: "Title Large (22)" },
                        { role: "bodyLarge", text: "Body Large (17) — Comfortable reading prose with clear contrast." },
                        { role: "bodyMedium", text: "Body Medium (15) — Primary interface copy and descriptions." },
                        { role: "caption", text: "Caption (12) — Metadata, timestamps, and helper text." },
                        { role: "mono", text: "Mono (13) — 0123456789  Hasu::Motion  #e9abfa" }
                    ]
                    delegate: ExpressiveText {
                        required property var modelData
                        Layout.fillWidth: true
                        text: modelData.text
                        role: modelData.role
                        mode: "simple"
                        tabularNums: modelData.role === "mono"
                        color: modelData.role === "caption" ? Theme.inkMuted : Theme.ink
                    }
                }
            }
        }

        // Semantic statuses
        Flow {
            Layout.fillWidth: true
            spacing: Theme.spaceSm
            StateBadge { text: qsTr("Success"); tone: "success"; dot: true }
            StateBadge { text: qsTr("Info"); tone: "info"; dot: true }
            StateBadge { text: qsTr("Warning"); tone: "warning"; dot: true }
            StateBadge { text: qsTr("Danger"); tone: "danger"; dot: true }
            StateBadge { text: qsTr("Accent"); tone: "accent"; dot: true }
            StateBadge { text: qsTr("Neutral"); tone: "neutral"; dot: true }
        }
    }
}
