import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Non-color-only semantic status indicator combining distinct glyph/activity icon, tonal color,
// readable label, and optional detail text with accessible semantics.
Item {
    id: root

    // "idle" | "active" | "loading" | "available" | "paused" | "verifying" |
    // "ready" | "success" | "warning" | "error" | "offline" | "cancelled" | "recovery" | "neutral"
    property string status: "neutral"
    property string tone: "" // optional override: "neutral" | "accent" | "info" | "success" | "warning" | "danger"
    property string label: ""
    property string detail: ""
    property bool busy: false
    property bool compact: false
    property bool pulse: false
    property bool showGlyph: true
    property string accessibleLabel: ""
    property string accessibleDescription: ""

    readonly property bool _isBusy: busy || status === "loading" || status === "verifying"
    readonly property string _resolvedTone: {
        if (tone.length > 0)
            return tone
        switch (status) {
        case "loading":
        case "active":
        case "verifying":
            return "info"
        case "available":
        case "ready":
            return "accent"
        case "success":
            return "success"
        case "paused":
        case "warning":
        case "offline":
        case "recovery":
            return "warning"
        case "error":
            return "danger"
        case "cancelled":
        case "idle":
        case "neutral":
        default:
            return "neutral"
        }
    }
    readonly property color _fgColor: {
        switch (_resolvedTone) {
        case "accent": return Theme.accent
        case "info": return Theme.info
        case "success": return Theme.success
        case "warning": return Theme.warning
        case "danger": return Theme.danger
        case "neutral":
        default: return Theme.inkMuted
        }
    }
    readonly property color _bgColor: {
        switch (_resolvedTone) {
        case "accent": return Theme.accentSoft
        case "info": return Theme.infoSoft
        case "success": return Theme.successSoft
        case "warning": return Theme.warningSoft
        case "danger": return Theme.dangerSoft
        case "neutral":
        default: return Theme.surfaceHigh
        }
    }
    readonly property string _glyph: {
        switch (status) {
        case "available": return "↑"
        case "ready": return "▸"
        case "success": return "✓"
        case "paused": return "‖"
        case "warning": return "!"
        case "error": return "×"
        case "offline": return "⊘"
        case "cancelled": return "–"
        case "recovery": return "↺"
        case "active": return "●"
        case "idle":
        case "neutral":
        default: return "○"
        }
    }
    readonly property string _defaultLabel: {
        switch (status) {
        case "idle": return qsTr("Idle")
        case "active": return qsTr("Active")
        case "loading": return qsTr("In progress")
        case "available": return qsTr("Available")
        case "paused": return qsTr("Paused")
        case "verifying": return qsTr("Verifying")
        case "ready": return qsTr("Ready")
        case "success": return qsTr("Complete")
        case "warning": return qsTr("Warning")
        case "error": return qsTr("Failed")
        case "offline": return qsTr("Offline")
        case "cancelled": return qsTr("Cancelled")
        case "recovery": return qsTr("Recovery")
        case "neutral":
        default: return qsTr("Status")
        }
    }
    readonly property string displayLabel: label.length > 0 ? label : _defaultLabel

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Accessible.role: status === "error" || status === "warning" || status === "recovery"
        ? Accessible.AlertMessage
        : Accessible.StaticText
    Accessible.name: accessibleLabel.length > 0
        ? accessibleLabel
        : (detail.length > 0 ? (displayLabel + ": " + detail) : displayLabel)
    Accessible.description: accessibleDescription

    RowLayout {
        id: row
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: root.compact ? 6 : 8

        Item {
            visible: root.showGlyph
            readonly property real badgeSize: root.compact ? 18 : 22
            Layout.preferredWidth: badgeSize
            Layout.preferredHeight: badgeSize
            Layout.alignment: Qt.AlignVCenter

            ActivityIndicator {
                visible: root._isBusy
                anchors.centerIn: parent
                active: root._isBusy && root.visible
                variant: "ring"
                tone: root._resolvedTone
                size: root.compact ? 15 : 18
                strokeWidth: 2
                accessibleLabel: root.displayLabel
            }

            Rectangle {
                id: glyphCircle
                visible: !root._isBusy
                anchors.fill: parent
                radius: width * 0.5
                color: root._bgColor
                border.width: Theme.isHighContrast ? 2 : 1
                border.color: root._fgColor

                Behavior on color {
                    id: circleBgBehavior
                    enabled: Theme.motionEnabled
                    ColorAnimation { id: circleBgAnim; duration: Theme.scaledDuration(200) }
                }
                Behavior on border.color {
                    id: circleBorderBehavior
                    enabled: Theme.motionEnabled
                    ColorAnimation { id: circleBorderAnim; duration: Theme.scaledDuration(200) }
                }

                Label {
                    visible: root.status !== "paused"
                    anchors.centerIn: parent
                    text: root._glyph
                    color: root._fgColor
                    font.pixelSize: root.compact ? Theme.captionSize - 1 : Theme.captionSize
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                // Crisp font-independent vector pause bars
                Row {
                    visible: root.status === "paused"
                    anchors.centerIn: parent
                    spacing: 2.5
                    Rectangle { width: 2.2; height: root.compact ? 8 : 10; radius: 1; color: root._fgColor }
                    Rectangle { width: 2.2; height: root.compact ? 8 : 10; radius: 1; color: root._fgColor }
                }
            }

            // Optional subtle pulse ring when active non-busy status explicitly requests it
            Rectangle {
                id: pulseRing
                visible: !root._isBusy && root.pulse && root.visible && Theme.motionEnabled
                anchors.centerIn: parent
                width: parent.width
                height: parent.height
                radius: width * 0.5
                color: "transparent"
                border.width: 1.5
                border.color: root._fgColor
                opacity: 0.0

                SequentialAnimation {
                    running: pulseRing.visible
                    loops: Animation.Infinite
                    ParallelAnimation {
                        NumberAnimation { target: pulseRing; property: "opacity"; from: 0.55; to: 0.0; duration: Math.max(700, Theme.scaledDuration(1200)); easing.type: Easing.OutCubic }
                        NumberAnimation { target: pulseRing; property: "scale"; from: 1.0; to: 1.45; duration: Math.max(700, Theme.scaledDuration(1200)); easing.type: Easing.OutCubic }
                    }
                    PauseAnimation { duration: 300 }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: 1

            Label {
                id: statusText
                Layout.fillWidth: true
                text: root.displayLabel
                color: Theme.isHighContrast ? Theme.ink : root._fgColor
                font.pixelSize: root.compact ? Theme.labelMediumSize : Theme.labelLargeSize
                font.bold: true
                wrapMode: Text.WordWrap

                Behavior on color {
                    id: textColorBehavior
                    enabled: Theme.motionEnabled
                    ColorAnimation { id: textColorAnim; duration: Theme.scaledDuration(200) }
                }
            }

            Label {
                visible: root.detail.length > 0
                Layout.fillWidth: true
                text: root.detail
                color: Theme.inkMuted
                font.pixelSize: root.compact ? Theme.captionSize - 1 : Theme.captionSize
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
            }
        }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                circleBgBehavior.enabled = false
                circleBorderBehavior.enabled = false
                textColorBehavior.enabled = false
                if (circleBgAnim.running) circleBgAnim.complete()
                if (circleBorderAnim.running) circleBorderAnim.complete()
                if (textColorAnim.running) textColorAnim.complete()
                glyphCircle.color = Qt.binding(function() { return root._bgColor })
                glyphCircle.border.color = Qt.binding(function() { return root._fgColor })
                statusText.color = Qt.binding(function() { return Theme.isHighContrast ? Theme.ink : root._fgColor })
            } else {
                circleBgBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
                circleBorderBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
                textColorBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
            }
        }
    }
}
