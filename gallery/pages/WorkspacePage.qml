import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}

    property string viewState: "ready" // "ready" | "loading" | "error"
    property int filterIndex: 0 // 0=All, 1=Active, 2=Verified
    property string searchQuery: ""
    property int selectedIndex: 0
    property bool compactBreakpoint: page.width < 760
    property bool pinned: false
    property real completionValue: 0.78
    property int actionCount: 0

    readonly property var projects: [
        {
            id: "aurora-kit",
            title: qsTr("Aurora Design System"),
            summary: qsTr("Core tonal tokens, WCAG-verified typography scale, and accessible control states."),
            status: qsTr("Verified"),
            tone: "success",
            category: "verified",
            color: Theme.accent,
            updated: qsTr("Updated 2h ago"),
            metrics: qsTr("28 components • 0 breaking changes")
        },
        {
            id: "fluid-nav",
            title: qsTr("Navigation Choreography"),
            summary: qsTr("Directional spring transitions and interruptible shared-element routing."),
            status: qsTr("Active"),
            tone: "info",
            category: "active",
            color: Theme.accentSecondary,
            updated: qsTr("Updated 5h ago"),
            metrics: qsTr("Zero dual-Loader memory retention")
        },
        {
            id: "shader-rhi",
            title: qsTr("RHI Shader Pipeline"),
            summary: qsTr("SDF rounded-rect GLSL effects with automatic software-renderer fallbacks."),
            status: qsTr("Active"),
            tone: "info",
            category: "active",
            color: Theme.accentSoft,
            updated: qsTr("Updated yesterday"),
            metrics: qsTr("6 shader targets • 0 idle frames")
        },
        {
            id: "sync-export",
            title: qsTr("Workspace Transfer"),
            summary: qsTr("Adaptive equal-share panels engineered for narrow and ultrawide windows."),
            status: qsTr("Verified"),
            tone: "success",
            category: "verified",
            color: Theme.surfaceHigh,
            updated: qsTr("Updated 2d ago"),
            metrics: qsTr("420 / 760 / 1280 px bounds verified")
        }
    ]

    readonly property var filteredProjects: {
        var q = searchQuery.trim().toLowerCase()
        var out = []
        for (var i = 0; i < projects.length; ++i) {
            var p = projects[i]
            if (filterIndex === 1 && p.category !== "active")
                continue
            if (filterIndex === 2 && p.category !== "verified")
                continue
            if (q.length > 0 && p.title.toLowerCase().indexOf(q) < 0 && p.summary.toLowerCase().indexOf(q) < 0)
                continue
            out.push(p)
        }
        return out
    }

    readonly property var activeProject: filteredProjects.length > 0
        ? filteredProjects[Math.max(0, Math.min(filteredProjects.length - 1, selectedIndex))]
        : null

    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

        // Header banner with restrained non-distracting accent backdrop
        Item {
            Layout.fillWidth: true
            implicitHeight: headerContent.implicitHeight + Theme.spaceLg * 2

            LiquidBackdrop {
                anchors.fill: parent
                cornerRadius: Theme.cornerLarge
                intensity: 0.28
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
                            text: page.viewState === "loading" ? qsTr("Syncing") : (page.viewState === "error" ? qsTr("Offline") : qsTr("Ready"))
                            tone: page.viewState === "loading" ? "warning" : (page.viewState === "error" ? "danger" : "success")
                            dot: true
                            compact: true
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        color: Theme.inkMuted
                        font.pixelSize: Theme.bodySize
                        text: qsTr("Dashboard KPIs, searchable master-detail list, loading/error states, and focused task dialog composed from Hasu.Motion 1.0 primitives.")
                    }
                }

                SegmentedControl {
                    compact: true
                    model: [qsTr("Ready"), qsTr("Loading"), qsTr("Error")]
                    currentIndex: page.viewState === "loading" ? 1 : (page.viewState === "error" ? 2 : 0)
                    onActivated: function(idx) {
                        page.viewState = idx === 1 ? "loading" : (idx === 2 ? "error" : "ready")
                    }
                }
            }
        }

        // Dashboard KPI summary strip (equal-share adaptive cards)
        GridLayout {
            Layout.fillWidth: true
            columns: page.width < 680 ? 1 : 3
            columnSpacing: Theme.spaceMd
            rowSpacing: Theme.spaceMd

            Surface {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                tone: "subtle"
                outlined: true
                padding: Theme.spaceMd
                cornerRadius: Theme.cornerMedium

                ColumnLayout {
                    width: parent.width
                    spacing: 6
                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Release Readiness")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ExpressiveText {
                        numeric: true
                        value: Math.round(page.completionValue * 100)
                        suffix: "%"
                        role: "headline"
                        color: Theme.ink
                    }
                    ProgressTrack {
                        Layout.fillWidth: true
                        value: page.completionValue
                        indeterminate: page.viewState === "loading"
                        tone: page.viewState === "error" ? "danger" : "accent"
                        accessibleLabel: qsTr("Release readiness progress")
                    }
                }
            }

            Surface {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                tone: "subtle"
                outlined: true
                padding: Theme.spaceMd
                cornerRadius: Theme.cornerMedium

                ColumnLayout {
                    width: parent.width
                    spacing: 6
                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Visible Modules")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ExpressiveText {
                        numeric: true
                        value: page.filteredProjects.length
                        role: "headline"
                        color: Theme.ink
                    }
                    StateBadge {
                        text: qsTr("Search filtered")
                        tone: "info"
                        compact: true
                    }
                }
            }

            Surface {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                tone: "subtle"
                outlined: true
                padding: Theme.spaceMd
                cornerRadius: Theme.cornerMedium

                ColumnLayout {
                    width: parent.width
                    spacing: 6
                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Completed Actions")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ExpressiveText {
                        numeric: true
                        value: page.actionCount
                        role: "headline"
                        color: Theme.ink
                    }
                    StateBadge {
                        text: page.completionValue >= 0.99 ? qsTr("Complete") : qsTr("In progress")
                        tone: page.completionValue >= 0.99 ? "success" : "accent"
                        compact: true
                    }
                }
            }
        }

        // Error state banner when simulated error is active
        Reveal {
            Layout.fillWidth: true
            shown: page.viewState === "error"
            mode: "expand"

            Surface {
                width: parent ? parent.width : 0
                tone: "subtle"
                outlined: true
                padding: Theme.spaceMd
                cornerRadius: Theme.cornerMedium

                RowLayout {
                    width: parent.width
                    spacing: Theme.spaceMd
                    StateBadge {
                        text: qsTr("Sync Error")
                        tone: "danger"
                        dot: true
                    }
                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                        color: Theme.ink
                        font.pixelSize: Theme.bodySize
                        text: qsTr("Unable to reach the workspace endpoint. Cached items remain readable and interactive.")
                    }
                    Action {
                        text: qsTr("Retry")
                        outlined: true
                        emphasized: false
                        onClicked: page.viewState = "ready"
                    }
                }
            }
        }

        // Search & filter bar
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spaceMd

            TextField {
                id: searchField
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                placeholderText: qsTr("Filter modules by name or summary...")
                color: Theme.ink
                placeholderTextColor: Theme.inkMuted
                onTextChanged: {
                    page.searchQuery = text
                    page.selectedIndex = 0
                }
                background: Rectangle {
                    radius: Theme.cornerSmall
                    color: Theme.surfaceSubtle
                    border.width: searchField.activeFocus ? 2 : 1
                    border.color: searchField.activeFocus ? Theme.accent : Theme.outlineStrong
                }
            }

            SegmentedControl {
                compact: true
                model: [qsTr("All"), qsTr("Active"), qsTr("Verified")]
                currentIndex: page.filterIndex
                onActivated: function(idx) {
                    page.filterIndex = idx
                    page.selectedIndex = 0
                }
            }
        }

        // Main adaptive master-detail workspace
        GridLayout {
            Layout.fillWidth: true
            columns: page.compactBreakpoint ? 1 : 2
            columnSpacing: Theme.spaceMd
            rowSpacing: Theme.spaceMd

            // Left column: interactive card list or empty state
            ColumnLayout {
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignTop
                spacing: Theme.spaceSm

                Surface {
                    Layout.fillWidth: true
                    visible: page.filteredProjects.length === 0
                    tone: "subtle"
                    outlined: true
                    cornerRadius: Theme.cornerMedium
                    padding: Theme.spaceLg

                    ColumnLayout {
                        width: parent.width
                        spacing: Theme.spaceSm
                        StateBadge {
                            text: qsTr("Empty")
                            tone: "neutral"
                            compact: true
                        }
                        Label {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            color: Theme.ink
                            font.bold: true
                            text: qsTr("No modules match the current filter.")
                        }
                        Action {
                            text: qsTr("Clear Filters")
                            outlined: true
                            emphasized: false
                            onClicked: {
                                searchField.text = ""
                                page.filterIndex = 0
                            }
                        }
                    }
                }

                Repeater {
                    model: page.filteredProjects
                    delegate: SkeletonPlaceholder {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        implicitHeight: Math.max(76, cardInner.implicitHeight + Theme.spaceMd * 2)
                        loading: page.viewState === "loading"
                        cornerRadius: Theme.cornerMedium

                        InteractiveCard {
                            anchors.fill: parent
                            selected: page.selectedIndex === index
                            onClicked: page.selectedIndex = index

                            ColumnLayout {
                                id: cardInner
                                anchors.fill: parent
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
                    transitionKey: page.activeProject ? page.activeProject.id : "empty"
                    direction: 1
                    slideDistance: 14

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: Theme.spaceMd
                        visible: page.activeProject !== null

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spaceSm

                            Rectangle {
                                width: 14
                                height: 14
                                radius: 7
                                color: page.activeProject ? page.activeProject.color : Theme.surfaceHigh
                                border.width: 1
                                border.color: Theme.outlineStrong
                            }

                            Label {
                                Layout.fillWidth: true
                                text: page.activeProject ? page.activeProject.title : ""
                                color: Theme.ink
                                font.pixelSize: Theme.titleSize
                                font.bold: true
                                elide: Text.ElideRight
                            }

                            StateBadge {
                                text: page.activeProject ? page.activeProject.status : ""
                                tone: page.activeProject ? page.activeProject.tone : "neutral"
                                outlined: true
                                dot: true
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            wrapMode: Text.WordWrap
                            color: Theme.inkMuted
                            font.pixelSize: Theme.bodySize
                            text: page.activeProject ? page.activeProject.summary : ""
                        }

                        Surface {
                            Layout.fillWidth: true
                            tone: "subtle"
                            outlined: true
                            cornerRadius: Theme.cornerMedium
                            padding: Theme.spaceMd
                            animateTone: true

                            ColumnLayout {
                                width: parent.width
                                spacing: 4
                                Label {
                                    Layout.fillWidth: true
                                    wrapMode: Text.WordWrap
                                    color: Theme.ink
                                    font.pixelSize: Theme.labelSize
                                    font.bold: true
                                    text: page.activeProject ? page.activeProject.metrics : ""
                                }
                                Label {
                                    Layout.fillWidth: true
                                    color: Theme.inkMuted
                                    font.pixelSize: Theme.captionSize
                                    text: page.activeProject ? page.activeProject.updated : ""
                                }
                            }
                        }

                        TogglePill {
                            Layout.fillWidth: true
                            text: qsTr("Pin to quick switcher")
                            checked: page.pinned
                            onToggled: page.pinned = checked
                        }

                        Item { Layout.fillHeight: true }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spaceSm
                            Action {
                                Layout.fillWidth: true
                                Layout.preferredWidth: 0
                                text: qsTr("Run Task")
                                enabled: page.viewState !== "loading"
                                onClicked: {
                                    ++page.actionCount
                                    page.completionValue = Math.min(1.0, page.completionValue + 0.08)
                                    taskDialog.open()
                                }
                            }
                            Action {
                                Layout.fillWidth: true
                                Layout.preferredWidth: 0
                                text: qsTr("Reset Progress")
                                emphasized: false
                                outlined: true
                                enabled: page.viewState !== "loading"
                                onClicked: page.completionValue = 0.78
                            }
                        }
                    }
                }
            }
        }
    }

    // Focused task modal dialog styled purely with Hasu.Motion Surface
    Dialog {
        id: taskDialog
        anchors.centerIn: Overlay.overlay
        width: Math.min(440, page.width - 48)
        modal: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Surface {
            tone: "elevated"
            outlined: true
            elevation: 2
            cornerRadius: Theme.cornerLarge
            padding: 0
        }

        contentItem: ColumnLayout {
            spacing: Theme.spaceMd
            RowLayout {
                Layout.fillWidth: true
                Label {
                    Layout.fillWidth: true
                    text: page.activeProject ? page.activeProject.title : qsTr("Focused Task")
                    color: Theme.ink
                    font.pixelSize: Theme.titleSize
                    font.bold: true
                    elide: Text.ElideRight
                }
                StateBadge {
                    text: qsTr("Completed")
                    tone: "success"
                    dot: true
                    compact: true
                }
            }
            Label {
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: Theme.inkMuted
                font.pixelSize: Theme.bodySize
                text: qsTr("Task finished cleanly with updated dashboard metrics. Press Escape or Done to return focus to the workspace.")
            }
            ProgressTrack {
                Layout.fillWidth: true
                value: page.completionValue
                tone: page.completionValue >= 0.99 ? "success" : "accent"
            }
            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                Action {
                    text: qsTr("Done")
                    onClicked: taskDialog.close()
                }
            }
        }
    }
}
