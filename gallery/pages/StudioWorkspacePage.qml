pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}

    property string searchQuery: ""
    property int filterIdx: 0
    property int selectedItem: 0
    property bool isLoading: false

    readonly property var records: [
        { id: "r1", code: "01", title: qsTr("Aurora Surface Tier"), category: "active", status: qsTr("Active"), tone: "info", body: qsTr("Balanced violet tonal elevation designed for crisp dark and light desktop reading."), notes: "surfaceSubtle -> surface -> surfaceElevated -> surfaceHigh" },
        { id: "r2", code: "02", title: qsTr("Analytical Spring Solver"), category: "verified", status: qsTr("Verified"), tone: "success", body: qsTr("Closed-form damped harmonic oscillator covering underdamped, critical, and overdamped regimes."), notes: "30/60/90/120/144/240 Hz exact" },
        { id: "r3", code: "03", title: qsTr("Adaptive Split Layout"), category: "active", status: qsTr("Active"), tone: "info", body: qsTr("Preserves both panes' live content when transitioning between side-by-side and stacked layouts."), notes: "stackBreakpoint: 720px, resizable divider" },
        { id: "r4", code: "04", title: qsTr("Bidi-Safe Typography"), category: "verified", status: qsTr("Verified"), tone: "success", body: qsTr("Native HarfBuzz/FriBidi shaping preserved automatically for Arabic, Hebrew, and complex Indic scripts."), notes: "ZWJ emoji + regional flags intact" },
        { id: "r5", code: "05", title: qsTr("GPU Shader Fallbacks"), category: "verified", status: qsTr("Verified"), tone: "success", body: qsTr("Offline-compiled QSB shaders with pure Qt Quick software rendering fallbacks."), notes: "SPIR-V, GLSL, HLSL, MSL" }
    ]

    readonly property var filtered: {
        var q = searchQuery.trim().toLowerCase()
        var out = []
        for (var i = 0; i < records.length; ++i) {
            var r = records[i]
            if (filterIdx === 1 && r.category !== "active")
                continue
            if (filterIdx === 2 && r.category !== "verified")
                continue
            if (q.length > 0 && r.title.toLowerCase().indexOf(q) < 0 && r.body.toLowerCase().indexOf(q) < 0)
                continue
            out.push(r)
        }
        return out
    }

    readonly property var activeRecord: filtered.length > 0
        ? filtered[Math.max(0, Math.min(filtered.length - 1, selectedItem))]
        : null

    contentItem: ColumnLayout {
        spacing: Theme.spaceMd

        PanelHeader {
            Layout.fillWidth: true
            title: qsTr("Studio Workspace")
            subtitle: qsTr("Generic desktop master-detail application built purely from Hasu.Motion 1.0 primitives.")
            statusText: page.isLoading ? qsTr("Syncing") : qsTr("Ready")
            statusTone: page.isLoading ? "warning" : "success"
            titleMode: "simple"

            Action {
                text: page.isLoading ? qsTr("Finish Load") : qsTr("Simulate Load")
                variant: "outlined"
                onClicked: page.isLoading = !page.isLoading
            }
            Action {
                text: qsTr("Notify")
                variant: "primary"
                onClicked: toasts.show({
                    tone: "success",
                    title: qsTr("Saved"),
                    message: qsTr("Updated record metadata.")
                })
            }
        }

        AdaptiveToolbar {
            Layout.fillWidth: true
            leading: [
                SearchField {
                    width: Math.min(260, Math.max(140, page.width - Theme.spaceLg * 2 - 16))
                    text: page.searchQuery
                    shortcutHint: "/"
                    placeholderText: qsTr("Filter records...")
                    onTextChanged: { page.searchQuery = text; page.selectedItem = 0 }
                }
            ]
            primaryActions: [
                FilterChip { text: qsTr("All"); compact: true; selected: page.filterIdx === 0; onToggled: { page.filterIdx = 0; page.selectedItem = 0 } },
                FilterChip { text: qsTr("Active"); compact: true; tone: "info"; selected: page.filterIdx === 1; onToggled: { page.filterIdx = 1; page.selectedItem = 0 } },
                FilterChip { text: qsTr("Verified"); compact: true; tone: "success"; selected: page.filterIdx === 2; onToggled: { page.filterIdx = 2; page.selectedItem = 0 } }
            ]
        }

        AdaptiveSplit {
            Layout.fillWidth: true
            Layout.preferredHeight: 420
            stackBreakpoint: 720
            preferredRatio: 0.44
            minFirstWidth: 220
            resizable: true

            firstContent: Surface {
                anchors.fill: parent
                tone: "subtle"
                outlined: true
                padding: 0
                cornerRadius: Theme.cornerLg
                clip: true

                ListView {
                    anchors.fill: parent
                    anchors.margins: 6
                    model: page.filtered
                    visible: !page.isLoading && page.filtered.length > 0
                    clip: true
                    delegate: SelectableRow {
                        required property var modelData
                        required property int index
                        width: ListView.view.width
                        leadingLabel: modelData.code
                        title: modelData.title
                        subtitle: modelData.body
                        badgeText: modelData.status
                        badgeTone: modelData.tone
                        selected: page.selectedItem === index
                        onClicked: page.selectedItem = index
                    }
                }

                ColumnLayout {
                    visible: page.isLoading
                    anchors.fill: parent
                    anchors.margins: Theme.cardPadding
                    spacing: Theme.spaceSm
                    Repeater {
                        model: 4
                        delegate: SkeletonPlaceholder {
                            Layout.fillWidth: true
                            implicitHeight: 56
                            loading: page.isLoading
                        }
                    }
                    Item { Layout.fillHeight: true }
                }

                ColumnLayout {
                    visible: !page.isLoading && page.filtered.length === 0
                    anchors.centerIn: parent
                    spacing: Theme.spaceSm
                    Label {
                        text: qsTr("No matching records")
                        color: Theme.inkMuted
                        font.bold: true
                        Layout.alignment: Qt.AlignHCenter
                    }
                    Action {
                        text: qsTr("Reset Filter")
                        variant: "outlined"
                        Layout.alignment: Qt.AlignHCenter
                        onClicked: { page.searchQuery = ""; page.filterIdx = 0 }
                    }
                }
            }

            secondContent: Surface {
                anchors.fill: parent
                tone: "elevated"
                outlined: true
                cornerRadius: Theme.cornerLg
                clip: true

                NavigationHost {
                    anchors.fill: parent
                    transitionKey: page.activeRecord ? page.activeRecord.id : "none"
                    slideDistance: 12

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: Theme.itemSpacing
                        visible: page.activeRecord !== null

                        SectionHeader {
                            Layout.fillWidth: true
                            title: page.activeRecord ? page.activeRecord.title : ""
                            badgeText: page.activeRecord ? page.activeRecord.status : ""
                            badgeTone: page.activeRecord ? page.activeRecord.tone : "neutral"
                        }

                        ExpressiveField {
                            Layout.fillWidth: true
                            label: qsTr("Summary")
                            text: page.activeRecord ? page.activeRecord.body : ""
                            readOnly: true
                        }

                        ExpressiveTextArea {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            label: qsTr("Technical Details")
                            mono: true
                            text: page.activeRecord ? page.activeRecord.notes : ""
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Item { Layout.fillWidth: true }
                            Action {
                                text: qsTr("Inspect...")
                                variant: "secondary"
                                onClicked: inspectDlg.open()
                            }
                        }
                    }
                }
            }
        }

        NotificationStack {
            id: toasts
            Layout.alignment: Qt.AlignRight
            Layout.preferredWidth: Math.min(360, page.width - Theme.spaceLg * 2)
        }

        MotionDialog {
            id: inspectDlg
            title: page.activeRecord ? page.activeRecord.title : ""
            description: qsTr("Detail inspector modal")
            primaryText: qsTr("Done")
            onPrimaryClicked: inspectDlg.close()
            Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: Theme.ink
                text: page.activeRecord ? page.activeRecord.body : ""
            }
        }
    }
}
