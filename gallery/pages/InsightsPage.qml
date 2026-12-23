pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}

    property int datasetMode: 0 // 0 = Steady, 1 = Peak, 2 = Sparse

    readonly property var trendSamples: datasetMode === 0
        ? [28, 34, 31, 45, 52, 48, 63, 71, 68, 79, 82, 88]
        : (datasetMode === 1
            ? [18, 42, 76, 94, 88, 72, 91, 97, 84, 92, 99, 95]
            : [32, 40, null, null, 58, 61, null, 74, 70, 77])

    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

        PanelHeader {
            Layout.fillWidth: true
            title: qsTr("Insights Overview")
            subtitle: qsTr("Generic data visualization primitives with zero Qt Charts dependency — accurate bounds, missing-data gaps, and full reduced-motion parity.")
            titleMode: "simple"

            SegmentedControl {
                compact: true
                model: [qsTr("Steady"), qsTr("Peak"), qsTr("Sparse")]
                currentIndex: page.datasetMode
                onActivated: function(idx) { page.datasetMode = idx }
            }
        }

        // KPI metrics row
        AdaptiveGrid {
            Layout.fillWidth: true
            minItemWidth: 200
            maxColumns: 4
            gap: Theme.itemSpacing

            Surface {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0
                tone: "subtle"; outlined: true; cornerRadius: Theme.cornerMd
                clip: true
                MetricDisplay {
                    width: parent.width
                    label: qsTr("Throughput")
                    value: page.datasetMode === 1 ? 1842 : (page.datasetMode === 2 ? 912 : 1240)
                    suffix: " req/s"
                    deltaText: page.datasetMode === 2 ? "-14%" : "+12%"
                    deltaTone: page.datasetMode === 2 ? "warning" : "success"
                }
            }
            Surface {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0
                tone: "subtle"; outlined: true; cornerRadius: Theme.cornerMd
                clip: true
                MetricDisplay {
                    width: parent.width
                    label: qsTr("Success Ratio")
                    value: page.datasetMode === 1 ? 99.4 : 98.2
                    decimals: 1
                    suffix: "%"
                    deltaText: qsTr("Nominal")
                    deltaTone: "info"
                }
            }
            Surface {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0
                tone: "subtle"; outlined: true; cornerRadius: Theme.cornerMd
                clip: true
                MetricDisplay {
                    width: parent.width
                    label: qsTr("Missing Metric")
                    hasValue: page.datasetMode !== 2
                    value: 0
                    missingText: "—"
                    suffix: " ms"
                }
            }
            Surface {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0
                tone: "subtle"; outlined: true; cornerRadius: Theme.cornerMd
                clip: true
                MetricDisplay {
                    width: parent.width
                    label: qsTr("Net Delta")
                    value: page.datasetMode === 2 ? -18.5 : 42.3
                    decimals: 1
                    deltaText: page.datasetMode === 2 ? qsTr("Review") : qsTr("Gain")
                    deltaTone: page.datasetMode === 2 ? "danger" : "success"
                }
            }
        }

        // Rings & Distribution
        AdaptiveGrid {
            Layout.fillWidth: true
            minItemWidth: 260
            maxColumns: 3
            gap: Theme.itemSpacing

            Surface {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0
                tone: "elevated"; outlined: true; cornerRadius: Theme.cornerLg
                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.itemSpacing
                    SectionHeader { Layout.fillWidth: true; title: qsTr("ProgressRing") }
                    ProgressRing {
                        Layout.alignment: Qt.AlignHCenter
                        size: 112
                        thickness: 10
                        value: page.datasetMode === 1 ? 0.94 : (page.datasetMode === 2 ? 0.56 : 0.78)
                        tone: page.datasetMode === 2 ? "warning" : "accent"
                        Label {
                            text: (page.datasetMode === 1 ? 94 : (page.datasetMode === 2 ? 56 : 78)) + "%"
                            color: Theme.ink
                            font.pixelSize: Theme.titleSize
                            font.bold: true
                        }
                    }
                }
            }

            Surface {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0
                tone: "elevated"; outlined: true; cornerRadius: Theme.cornerLg
                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.itemSpacing
                    SectionHeader { Layout.fillWidth: true; title: qsTr("SegmentedRing") }
                    SegmentedRing {
                        Layout.alignment: Qt.AlignHCenter
                        size: 112
                        thickness: 14
                        segments: [
                            { label: "Alpha", value: 45, color: Theme.accent },
                            { label: "Beta", value: 30, color: Theme.accentSecondary },
                            { label: "Gamma", value: 25, color: Theme.info }
                        ]
                        Label {
                            text: "100"
                            color: Theme.ink
                            font.pixelSize: Theme.titleSmallSize
                            font.bold: true
                        }
                    }
                }
            }

            Surface {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0
                tone: "elevated"; outlined: true; cornerRadius: Theme.cornerLg
                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.itemSpacing
                    SectionHeader { Layout.fillWidth: true; title: qsTr("Sparkline (Gap-Safe)") }
                    Sparkline {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 88
                        values: page.trendSamples
                        highlightIndex: page.datasetMode === 2 ? 5 : 10
                        tone: page.datasetMode === 2 ? "warning" : "secondary"
                    }
                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        text: page.datasetMode === 2
                            ? qsTr("Null samples render as genuine gaps (never interpolated).")
                            : qsTr("Auto-domain polyline with subtle area fill.")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                }
            }
        }

        // BarSeries & DistributionBar
        AdaptiveGrid {
            Layout.fillWidth: true
            minItemWidth: 280
            maxColumns: 2
            gap: Theme.itemSpacing

            Surface {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0
                tone: "elevated"; outlined: true; cornerRadius: Theme.cornerLg
                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.itemSpacing
                    SectionHeader { Layout.fillWidth: true; title: qsTr("BarSeries (Positive & Negative)") }
                    BarSeries {
                        Layout.fillWidth: true
                        model: [
                            { label: "Core", value: 84, color: Theme.accent },
                            { label: "Controls", value: 62, color: Theme.accentSecondary },
                            { label: "Shaders", value: -14, color: Theme.danger },
                            { label: "Layouts", value: 78, color: Theme.info }
                        ]
                    }
                }
            }

            Surface {
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.preferredWidth: 0; Layout.minimumWidth: 0
                tone: "elevated"; outlined: true; cornerRadius: Theme.cornerLg
                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.itemSpacing
                    SectionHeader { Layout.fillWidth: true; title: qsTr("DistributionBar") }
                    DistributionBar {
                        Layout.fillWidth: true
                        segments: [
                            { label: "Verified", value: 58, color: Theme.success },
                            { label: "Active", value: 27, color: Theme.info },
                            { label: "Review", value: 15, color: Theme.warning }
                        ]
                    }
                    Item { Layout.fillHeight: true }
                    ProgressTrack {
                        Layout.fillWidth: true
                        value: page.datasetMode === 1 ? 0.94 : (page.datasetMode === 2 ? 0.56 : 0.78)
                        tone: "accent"
                    }
                }
            }
        }
    }
}
