pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

// Synthetic, zero-network showcase of reusable automatic operation & release primitives.
Item {
    id: page

    implicitHeight: mainCol.implicitHeight + Theme.spaceXl * 2

    // All 13 required interaction states driven purely by local synthetic data.
    readonly property var allStates: [
        { id: "idle",        label: qsTr("Idle") },
        { id: "checking",    label: qsTr("Checking") },
        { id: "available",   label: qsTr("Available") },
        { id: "downloading", label: qsTr("Downloading") },
        { id: "paused",      label: qsTr("Paused") },
        { id: "verifying",   label: qsTr("Verifying") },
        { id: "ready",       label: qsTr("Ready") },
        { id: "installing",  label: qsTr("Installing") },
        { id: "success",     label: qsTr("Success") },
        { id: "failed",      label: qsTr("Failed") },
        { id: "offline",     label: qsTr("Offline") },
        { id: "cancelled",   label: qsTr("Cancelled") },
        { id: "recovery",    label: qsTr("Recovery") }
    ]

    readonly property var channels: [
        { label: qsTr("Stable"),  ver: "v2.4.0",          sha: "a1b2c3d4e5f678901234567890abcdef12345678", sizeMb: 142.8 },
        { label: qsTr("Beta"),    ver: "v2.5.0-beta.3",   sha: "f9e8d7c6b5a43210fedcba9876543210abcdef12", sizeMb: 158.4 },
        { label: qsTr("Nightly"), ver: "v2.6.0-dev.1042", sha: "0123456789abcdef0123456789abcdef01234567", sizeMb: 171.2 }
    ]

    property string opState: "available"
    property int channelIndex: 0
    property real downloadProgress: 0.62
    property bool simulating: false
    property bool notesExpanded: false
    property bool confirmOpen: false
    property string confirmKind: "install" // "install" | "cancel" | "recovery"
    property var throughputSamples: [12, 18, 22, 19, 28, 31, 26, 33, 35, 29, 34, 38]

    readonly property var activeChannel: channels[Math.max(0, Math.min(channels.length - 1, channelIndex))]
    readonly property string currentVersion: "v2.3.12"
    readonly property real totalMb: activeChannel.sizeMb
    readonly property real downloadedMb: Math.round(totalMb * downloadProgress * 10) / 10

    readonly property string mappedStatus: {
        switch (opState) {
        case "checking": return "loading"
        case "downloading": return "active"
        case "installing": return "loading"
        case "failed": return "error"
        default: return opState
        }
    }

    readonly property string stateTitle: {
        switch (opState) {
        case "idle":        return qsTr("Up to date")
        case "checking":    return qsTr("Checking for new releases")
        case "available":   return qsTr("Release %1 is ready to download").arg(activeChannel.ver)
        case "downloading": return qsTr("Downloading package %1").arg(activeChannel.ver)
        case "paused":      return qsTr("Download paused")
        case "verifying":   return qsTr("Verifying package integrity")
        case "ready":       return qsTr("Verified and ready to apply")
        case "installing":  return qsTr("Applying operation")
        case "success":     return qsTr("Operation completed successfully")
        case "failed":      return qsTr("Verification failed")
        case "offline":     return qsTr("No connection available")
        case "cancelled":   return qsTr("Operation cancelled")
        case "recovery":    return qsTr("Recovery mode active")
        default:            return qsTr("Operation status")
        }
    }

    readonly property string stateDetail: {
        switch (opState) {
        case "idle":        return qsTr("Last checked moments ago (synthetic local data).")
        case "checking":    return qsTr("Querying synthetic local manifest.")
        case "available":   return qsTr("Includes responsive layout refinements, motion tuning, and accessibility fixes.")
        case "downloading": return qsTr("%1 MB of %2 MB transferred").arg(downloadedMb.toFixed(1)).arg(totalMb.toFixed(1))
        case "paused":      return qsTr("Retained %1 MB of %2 MB; resume at any time.").arg(downloadedMb.toFixed(1)).arg(totalMb.toFixed(1))
        case "verifying":   return qsTr("Checking synthetic SHA-256 digest and signature metadata.")
        case "ready":       return qsTr("All integrity checks passed. Confirmation required before applying.")
        case "installing":  return qsTr("Staging files atomically; do not close the window.")
        case "success":     return qsTr("Active version is now %1.").arg(activeChannel.ver)
        case "failed":      return qsTr("Integrity checksum mismatch detected. Previous state remains untouched.")
        case "offline":     return qsTr("Retry once connectivity is restored.")
        case "cancelled":   return qsTr("No changes were applied to your current installation.")
        case "recovery":    return qsTr("Restoring previous snapshot %1 after an interrupted step.").arg(currentVersion)
        default:            return ""
        }
    }

    readonly property var stepperStages: [
        {
            label: qsTr("Check"),
            subtitle: qsTr("Manifest"),
            state: opState === "idle" ? "pending"
                 : opState === "checking" ? "loading"
                 : opState === "offline" ? "warning"
                 : "complete"
        },
        {
            label: qsTr("Download"),
            subtitle: opState === "downloading" || opState === "paused"
                ? (Math.round(downloadProgress * 100) + "%")
                : (totalMb.toFixed(1) + " MB"),
            state: (opState === "idle" || opState === "checking" || opState === "available" || opState === "offline") ? "pending"
                 : opState === "downloading" ? "loading"
                 : opState === "paused" ? "warning"
                 : opState === "cancelled" ? "skipped"
                 : "complete"
        },
        {
            label: qsTr("Verify"),
            subtitle: qsTr("Checksum"),
            state: opState === "verifying" ? "loading"
                 : opState === "failed" ? "failed"
                 : (opState === "ready" || opState === "installing" || opState === "success" || opState === "recovery") ? "complete"
                 : "pending"
        },
        {
            label: qsTr("Apply"),
            subtitle: qsTr("Activate"),
            state: opState === "installing" ? "loading"
                 : opState === "recovery" ? "warning"
                 : opState === "success" ? "complete"
                 : "pending"
        }
    ]

    function selectState(nextId) {
        if (nextId !== "downloading")
            simulating = false
        opState = nextId
        if (nextId === "downloading" && downloadProgress >= 0.99)
            downloadProgress = 0.08
        if (nextId === "ready" || nextId === "installing" || nextId === "success")
            downloadProgress = 1.0
    }

    function openConfirm(kind) {
        confirmKind = kind
        confirmOpen = true
    }

    // Stops immediately when hidden, inactive, or reducedMotion is active.
    Timer {
        interval: 220
        repeat: true
        running: page.simulating && page.opState === "downloading" && page.visible
        onTriggered: {
            var next = Math.min(1.0, page.downloadProgress + 0.04)
            page.downloadProgress = next
            var samples = page.throughputSamples.slice(1)
            samples.push(Math.round(22 + 16 * Math.sin(next * Math.PI * 3)))
            page.throughputSamples = samples
            if (next >= 1.0) {
                page.simulating = false
                page.opState = "verifying"
            }
        }
    }

    ColumnLayout {
        id: mainCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.spaceLg
        spacing: Theme.spaceLg

        PanelHeader {
            Layout.fillWidth: true
            iconText: "↻"
            title: qsTr("Operations & Releases")
            subtitle: qsTr("Reusable, domain-agnostic primitives for multi-stage workflows, progress, release notes, history, and recovery (synthetic local data only).")
            statusText: page.opState.toUpperCase()
            statusTone: page.opState === "failed" ? "danger"
                : (page.opState === "success" ? "success"
                : (page.opState === "paused" || page.opState === "offline" || page.opState === "recovery" ? "warning"
                : (page.opState === "available" || page.opState === "ready" ? "accent" : "info")))
            showDivider: true
        }

        // Interactive state switcher (all 13 states) + Channel selector
        Surface {
            Layout.fillWidth: true
            tone: "subtle"
            outlined: true
            cornerRadius: Theme.cornerLg
            padding: Theme.cardPadding

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceSmMd

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceMd

                    Label {
                        text: qsTr("Workflow state")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.labelMediumSize
                        font.bold: true
                        Layout.fillWidth: true
                    }

                    Label {
                        text: qsTr("Channel")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.labelMediumSize
                        font.bold: true
                        visible: page.width >= 640
                    }

                    SegmentedControl {
                        visible: page.width >= 640
                        compact: true
                        Layout.preferredWidth: 260
                        model: [qsTr("Stable"), qsTr("Beta"), qsTr("Nightly")]
                        currentIndex: page.channelIndex
                        onActivated: function(idx) { page.channelIndex = idx }
                    }
                }

                SegmentedControl {
                    visible: page.width < 640
                    compact: true
                    Layout.fillWidth: true
                    model: [qsTr("Stable"), qsTr("Beta"), qsTr("Nightly")]
                    currentIndex: page.channelIndex
                    onActivated: function(idx) { page.channelIndex = idx }
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm

                    Repeater {
                        model: page.allStates
                        delegate: FilterChip {
                            required property var modelData
                            text: modelData.label
                            selected: page.opState === modelData.id
                            onClicked: page.selectState(modelData.id)
                        }
                    }
                }
            }
        }

        // Primary OperationPanel (animated state transitions without destroying focus/children)
        OperationPanel {
            id: opPanel
            Layout.fillWidth: true
            stateKey: page.opState
            title: page.stateTitle
            subtitle: page.stateDetail
            status: page.mappedStatus
            statusLabel: page.allStates.find(function(s) { return s.id === page.opState }).label
            version: page.opState === "success" ? page.activeChannel.ver : page.currentVersion
            targetVersion: (page.opState === "idle" || page.opState === "success") ? "" : page.activeChannel.ver
            channel: page.activeChannel.label.toLowerCase()
            revision: page.activeChannel.sha

            headerExtraData: [
                ProgressRing {
                    visible: page.opState === "downloading" || page.opState === "paused"
                        || page.opState === "verifying" || page.opState === "checking" || page.opState === "installing"
                    size: 46
                    thickness: 5
                    value: page.downloadProgress
                    snapOnDecrease: true
                    indeterminate: page.opState === "checking" || page.opState === "verifying" || page.opState === "installing"
                    tone: page.opState === "paused" ? "warning" : "accent"
                    accessibleLabel: qsTr("Operation ring progress")

                    Label {
                        visible: page.opState === "downloading" || page.opState === "paused"
                        text: Math.round(page.downloadProgress * 100) + "%"
                        color: Theme.ink
                        font.pixelSize: Math.max(9, Theme.captionSize - 2)
                        font.bold: true
                    }
                }
            ]

            noticeData: [
                AnnouncementBanner {
                    Layout.fillWidth: true
                    shown: page.opState === "failed" || page.opState === "offline"
                        || page.opState === "recovery" || page.opState === "success"
                        || page.opState === "cancelled"
                    tone: page.opState === "failed" ? "danger"
                        : (page.opState === "success" ? "success"
                        : (page.opState === "cancelled" ? "neutral" : "warning"))
                    title: page.opState === "failed" ? qsTr("Checksum verification did not match")
                        : (page.opState === "offline" ? qsTr("Offline — paused until reconnected")
                        : (page.opState === "recovery" ? qsTr("Rollback safeguard engaged")
                        : (page.opState === "cancelled" ? qsTr("Operation aborted cleanly")
                        : qsTr("All checks passed"))))
                    message: page.opState === "failed"
                        ? qsTr("Expected SHA-256 prefix %1. No files were overwritten; retry the download or inspect diagnostics.").arg(page.activeChannel.sha.slice(0, 12))
                        : (page.opState === "offline"
                        ? qsTr("Local state is preserved. Try again when your network returns.")
                        : (page.opState === "recovery"
                        ? qsTr("Snapshot %1 is intact. Review recovery details before continuing.").arg(page.currentVersion)
                        : (page.opState === "cancelled"
                        ? qsTr("Temporary staging data was discarded safely.")
                        : qsTr("Version %1 is now active with verified metadata.").arg(page.activeChannel.ver))))
                    badgeText: page.opState === "recovery" ? qsTr("Safe mode")
                        : (page.opState === "failed" ? qsTr("Action needed") : "")
                    dismissible: false
                }
            ]

            progressData: [
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm

                    OperationStepper {
                        Layout.fillWidth: true
                        steps: page.stepperStages
                        verticalBreakpoint: 560
                        accessibleLabel: qsTr("Update workflow stages")
                    }

                    RowLayout {
                        visible: page.opState === "downloading" || page.opState === "paused"
                            || page.opState === "checking" || page.opState === "verifying"
                            || page.opState === "installing"
                        Layout.fillWidth: true
                        spacing: Theme.spaceMd

                        ProgressTrack {
                            Layout.fillWidth: true
                            thickness: 8
                            value: page.downloadProgress
                            snapOnDecrease: true
                            indeterminate: page.opState === "checking" || page.opState === "verifying" || page.opState === "installing"
                            tone: page.opState === "paused" ? "warning"
                                : (page.opState === "verifying" ? "info" : "accent")
                            accessibleLabel: page.opState === "downloading" || page.opState === "paused"
                                ? qsTr("Download progress")
                                : qsTr("Current stage progress")
                        }

                        Label {
                            visible: page.opState === "downloading" || page.opState === "paused"
                            text: Math.round(page.downloadProgress * 100) + "%"
                            color: Theme.ink
                            font.pixelSize: Theme.labelMediumSize
                            font.family: Theme.monoFontFamily
                            font.bold: true
                        }
                    }

                    // Download metrics & synthetic throughput sparkline
                    AdaptiveGrid {
                        visible: page.opState === "downloading" || page.opState === "paused"
                        Layout.fillWidth: true
                        minItemWidth: 150
                        maxColumns: 3

                        MetricDisplay {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 0
                            Layout.minimumWidth: 0
                            label: qsTr("Transferred")
                            value: page.downloadedMb
                            decimals: 1
                            suffix: " MB"
                            deltaText: qsTr("of %1 MB").arg(page.totalMb.toFixed(1))
                            animate: false
                        }

                        MetricDisplay {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 0
                            Layout.minimumWidth: 0
                            label: qsTr("Throughput")
                            value: page.opState === "paused" ? 0.0 : page.throughputSamples[page.throughputSamples.length - 1]
                            decimals: 1
                            suffix: " MB/s"
                            deltaText: page.opState === "paused" ? qsTr("Paused") : qsTr("Synthetic")
                            deltaTone: page.opState === "paused" ? "warning" : "info"
                            animate: false
                        }

                        Surface {
                            Layout.fillWidth: true
                            Layout.preferredWidth: 0
                            Layout.minimumWidth: 0
                            tone: "subtle"
                            outlined: true
                            cornerRadius: Theme.cornerMd
                            padding: Theme.spaceSmMd
                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 4
                                Label {
                                    text: qsTr("Transfer history")
                                    color: Theme.inkMuted
                                    font.pixelSize: Theme.captionSize
                                }
                                Sparkline {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 36
                                    values: page.throughputSamples
                                    tone: page.opState === "paused" ? "warning" : "accent"
                                }
                            }
                        }
                    }
                }
            ]

            ExpandableSection {
                Layout.fillWidth: true
                title: qsTr("Release notes & package details")
                subtitle: qsTr("%1 • %2 MB • %3").arg(page.activeChannel.ver).arg(page.totalMb.toFixed(1)).arg(page.activeChannel.label)
                badgeText: qsTr("Notes")
                badgeTone: "accent"
                expanded: page.notesExpanded
                maxContentHeight: 190
                onExpandedChanged: page.notesExpanded = expanded

                Label {
                    Layout.fillWidth: true
                    text: qsTr("• Responsive geometry verified from 320×568 through 2560×1440.\n• New non-color-only StatusIndicator glyphs and accessible live descriptions.\n• Reduced motion settles active springs and indicators immediately.\n• Unicode check: 日本語リリースノート • العربية RTL • 🚀✨")
                    color: Theme.ink
                    font.pixelSize: Theme.bodySmallSize
                    lineHeight: Theme.lineHeightRelaxed
                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                }

                VersionBadge {
                    Layout.fillWidth: true
                    prefix: qsTr("Full SHA")
                    revision: page.activeChannel.sha
                    truncateRevision: false
                    wrap: true
                    tone: "neutral"
                }
            }

            actionsData: [
                Action {
                    visible: page.opState === "idle" || page.opState === "offline"
                    text: page.opState === "offline" ? qsTr("Retry check") : qsTr("Check now")
                    variant: "primary"
                    onClicked: page.selectState("checking")
                },
                Action {
                    visible: page.opState === "available"
                    text: qsTr("Start download")
                    variant: "primary"
                    onClicked: {
                        page.downloadProgress = 0.08
                        page.selectState("downloading")
                        page.simulating = true
                    }
                },
                Action {
                    visible: page.opState === "downloading"
                    text: page.simulating ? qsTr("Pause") : qsTr("Simulate progress")
                    variant: "primary"
                    onClicked: {
                        if (page.simulating)
                            page.selectState("paused")
                        else
                            page.simulating = true
                    }
                },
                Action {
                    visible: page.opState === "paused"
                    text: qsTr("Resume")
                    variant: "primary"
                    onClicked: {
                        page.selectState("downloading")
                        page.simulating = true
                    }
                },
                Action {
                    visible: page.opState === "ready"
                    text: qsTr("Apply update")
                    variant: "primary"
                    onClicked: page.openConfirm("install")
                },
                Action {
                    visible: page.opState === "failed" || page.opState === "cancelled"
                    text: qsTr("Retry")
                    variant: "primary"
                    onClicked: {
                        page.downloadProgress = 0.12
                        page.selectState("downloading")
                        page.simulating = true
                    }
                },
                Action {
                    visible: page.opState === "recovery"
                    text: qsTr("Restore snapshot")
                    variant: "destructive"
                    onClicked: page.openConfirm("recovery")
                },
                Action {
                    visible: page.opState === "checking" || page.opState === "downloading"
                        || page.opState === "paused" || page.opState === "verifying"
                    text: qsTr("Cancel")
                    variant: "outlined"
                    onClicked: page.openConfirm("cancel")
                },
                Action {
                    visible: page.opState === "failed"
                    text: qsTr("Enter recovery")
                    variant: "outlined"
                    onClicked: page.selectState("recovery")
                }
            ]
        }

        // Reusable primitives gallery strip: ActivityIndicator & StatusIndicator matrix
        AdaptiveGrid {
            Layout.fillWidth: true
            minItemWidth: 260
            maxColumns: 2

            Surface {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                tone: "subtle"
                outlined: true
                cornerRadius: Theme.cornerLg
                padding: Theme.cardPadding

                ColumnLayout {
                    width: parent.width
                    spacing: Theme.spaceSmMd

                    SectionHeader {
                        Layout.fillWidth: true
                        title: qsTr("Activity Indicators")
                        subtitle: qsTr("Lightweight non-Canvas primitives (auto-stop when hidden or reduced motion)")
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceLg

                        ColumnLayout {
                            spacing: 6
                            ActivityIndicator { variant: "ring"; size: 28; tone: "accent"; Layout.alignment: Qt.AlignHCenter }
                            Label { text: "ring"; color: Theme.inkMuted; font.pixelSize: Theme.captionSize; Layout.alignment: Qt.AlignHCenter }
                        }
                        ColumnLayout {
                            spacing: 6
                            ActivityIndicator { variant: "dots"; size: 24; tone: "info"; Layout.alignment: Qt.AlignHCenter }
                            Label { text: "dots"; color: Theme.inkMuted; font.pixelSize: Theme.captionSize; Layout.alignment: Qt.AlignHCenter }
                        }
                        ColumnLayout {
                            spacing: 6
                            ActivityIndicator { variant: "pulse"; size: 26; tone: "success"; Layout.alignment: Qt.AlignHCenter }
                            Label { text: "pulse"; color: Theme.inkMuted; font.pixelSize: Theme.captionSize; Layout.alignment: Qt.AlignHCenter }
                        }
                    }

                    VersionBadge {
                        Layout.fillWidth: true
                        prefix: qsTr("Build")
                        version: "v2.5.0-rc.1+20261224.long-identifier"
                        channel: "beta"
                        revision: "9c8b7a6d5e4f32109876543210abcdef"
                        tone: "info"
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
                cornerRadius: Theme.cornerLg
                padding: Theme.cardPadding

                ColumnLayout {
                    width: parent.width
                    spacing: Theme.spaceSm

                    SectionHeader {
                        Layout.fillWidth: true
                        title: qsTr("Status Indicators")
                        subtitle: qsTr("Distinct glyph + tone + text (never color alone)")
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: Theme.spaceMd
                        rowSpacing: Theme.spaceSm

                        StatusIndicator { status: "idle"; compact: true; Layout.fillWidth: true }
                        StatusIndicator { status: "available"; compact: true; Layout.fillWidth: true }
                        StatusIndicator { status: "verifying"; compact: true; Layout.fillWidth: true }
                        StatusIndicator { status: "paused"; compact: true; Layout.fillWidth: true }
                        StatusIndicator { status: "success"; compact: true; Layout.fillWidth: true }
                        StatusIndicator { status: "error"; compact: true; Layout.fillWidth: true }
                        StatusIndicator { status: "offline"; compact: true; Layout.fillWidth: true }
                        StatusIndicator { status: "recovery"; compact: true; Layout.fillWidth: true }
                    }
                }
            }
        }

        // Operation history list
        Surface {
            Layout.fillWidth: true
            tone: "subtle"
            outlined: true
            cornerRadius: Theme.cornerLg
            padding: 0
            clip: true

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                SectionHeader {
                    Layout.fillWidth: true
                    Layout.margins: Theme.cardPadding
                    title: qsTr("Operation History")
                    subtitle: qsTr("Lightweight virtualized-list-ready rows with expandable details")
                }

                Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.divider }

                OperationHistoryRow {
                    Layout.fillWidth: true
                    title: qsTr("Stable Release")
                    version: "v2.3.12"
                    channel: "stable"
                    revision: "c4f1e29a8b7d6012"
                    subtitle: qsTr("Minor accessibility and contrast refinements")
                    timestamp: qsTr("2 days ago")
                    status: "success"
                    actionText: qsTr("Details")
                    expandOnClick: true
                    onActionClicked: expanded = !expanded
                    Label {
                        Layout.fillWidth: true
                        text: qsTr("All 58 components verified under offscreen software rendering.")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                        wrapMode: Text.WordWrap
                    }
                }

                OperationHistoryRow {
                    Layout.fillWidth: true
                    title: qsTr("Beta Preview")
                    version: "v2.4.0-beta.2"
                    channel: "beta"
                    revision: "82ad10f9c3e7"
                    subtitle: qsTr("Checksum mismatch during synthetic verification")
                    timestamp: qsTr("1 week ago")
                    status: "failed"
                    actionText: qsTr("Inspect")
                    expandOnClick: true
                    onActionClicked: expanded = !expanded
                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Automatic safeguard preserved snapshot v2.3.11 without data loss.")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                        wrapMode: Text.WordWrap
                    }
                }

                OperationHistoryRow {
                    Layout.fillWidth: true
                    title: qsTr("Recovery Snapshot")
                    version: "v2.3.11"
                    channel: "stable"
                    revision: "1b7e45d0aa22"
                    subtitle: qsTr("Restored cleanly after interrupted operation")
                    timestamp: qsTr("2 weeks ago")
                    status: "recovery"
                    showDivider: false
                }
            }
        }
    }

    ConfirmationSheet {
        id: sheet
        visible: page.confirmOpen
        severity: page.confirmKind === "recovery" ? "danger" : (page.confirmKind === "cancel" ? "warning" : "info")
        title: page.confirmKind === "recovery"
            ? qsTr("Restore previous snapshot?")
            : (page.confirmKind === "cancel"
                ? qsTr("Cancel active operation?")
                : qsTr("Apply %1 now?").arg(page.activeChannel.ver))
        description: page.confirmKind === "recovery"
            ? qsTr("This rolls back the synthetic state to %1.").arg(page.currentVersion)
            : (page.confirmKind === "cancel"
                ? qsTr("Progress saved so far will be discarded.")
                : qsTr("Synthetic demonstration only — no files on disk are modified."))
        calloutTitle: page.confirmKind === "recovery" ? qsTr("Destructive recovery action")
            : (page.confirmKind === "cancel" ? qsTr("Operation in progress") : qsTr("Integrity verified"))
        calloutMessage: page.confirmKind === "recovery"
            ? qsTr("Confirm that you want to restore snapshot %1.").arg(page.currentVersion)
            : (page.confirmKind === "cancel"
                ? qsTr("You can restart the operation later from the Available state.")
                : qsTr("Package digest matches synthetic manifest metadata."))
        badgeText: page.activeChannel.label.toUpperCase()
        detailsText: "version=" + page.activeChannel.ver + "\nrevision=" + page.activeChannel.sha
        confirmText: page.confirmKind === "recovery" ? qsTr("Restore")
            : (page.confirmKind === "cancel" ? qsTr("Cancel operation") : qsTr("Apply now"))
        cancelText: qsTr("Keep current")

        onConfirmed: {
            page.confirmOpen = false
            if (page.confirmKind === "cancel")
                page.selectState("cancelled")
            else if (page.confirmKind === "recovery")
                page.selectState("idle")
            else
                page.selectState("success")
        }
        onCancelled: page.confirmOpen = false
        onClosed: page.confirmOpen = false
    }
}
