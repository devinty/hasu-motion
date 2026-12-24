pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Multi-stage operation progress stepper with automatic responsive horizontal <-> vertical layout,
// non-color state glyphs, optional activity spinner, and accessible step descriptions.
Item {
    id: root

    // Array of strings or { label, subtitle, state, detail }
    // state: "pending" | "active" | "loading" | "complete" | "warning" | "failed" | "skipped"
    property var steps: []
    property int currentIndex: 0
    property string orientation: "auto" // "auto" | "horizontal" | "vertical"
    property real verticalBreakpoint: 560
    property bool compact: false
    property bool interactive: false
    property string accessibleLabel: ""

    signal stepActivated(int index)

    readonly property int count: Array.isArray(steps) ? steps.length : 0
    readonly property bool isVertical: orientation === "vertical"
        || (orientation === "auto" && (width <= 0 || width < (isFinite(verticalBreakpoint) ? verticalBreakpoint : 560)))

    function _stepEntry(idx) {
        if (!Array.isArray(steps) || idx < 0 || idx >= steps.length)
            return null
        return steps[idx]
    }

    function _labelAt(idx) {
        var e = _stepEntry(idx)
        if (e === null) return ""
        if (typeof e === "string") return e
        return e.label !== undefined ? String(e.label) : (e.title !== undefined ? String(e.title) : "")
    }

    function _subtitleAt(idx) {
        var e = _stepEntry(idx)
        if (e === null || typeof e === "string") return ""
        return e.subtitle !== undefined ? String(e.subtitle) : (e.detail !== undefined ? String(e.detail) : "")
    }

    function _stateAt(idx) {
        var e = _stepEntry(idx)
        if (e && typeof e === "object" && e.state !== undefined && String(e.state).length > 0)
            return String(e.state)
        if (idx < currentIndex) return "complete"
        if (idx === currentIndex) return "active"
        return "pending"
    }

    function _toneForState(st) {
        switch (st) {
        case "complete": return "success"
        case "loading":
        case "active": return "accent"
        case "warning": return "warning"
        case "failed": return "danger"
        case "skipped":
        case "pending":
        default: return "neutral"
        }
    }

    function _colorForState(st) {
        switch (st) {
        case "complete": return Theme.success
        case "loading":
        case "active": return Theme.accent
        case "warning": return Theme.warning
        case "failed": return Theme.danger
        case "skipped":
        case "pending":
        default: return Theme.outlineStrong
        }
    }

    function _bgForState(st) {
        switch (st) {
        case "complete": return Theme.successSoft
        case "loading":
        case "active": return Theme.accentSoft
        case "warning": return Theme.warningSoft
        case "failed": return Theme.dangerSoft
        case "skipped":
        case "pending":
        default: return Theme.surfaceHigh
        }
    }

    function _glyphForState(st, idx) {
        switch (st) {
        case "complete": return "✓"
        case "warning": return "!"
        case "failed": return "×"
        case "skipped": return "–"
        case "loading":
        case "active":
        case "pending":
        default: return String(idx + 1)
        }
    }

    function _stateWord(st) {
        switch (st) {
        case "complete": return qsTr("Completed")
        case "loading": return qsTr("In progress")
        case "active": return qsTr("Current step")
        case "warning": return qsTr("Warning")
        case "failed": return qsTr("Failed")
        case "skipped": return qsTr("Skipped")
        case "pending":
        default: return qsTr("Pending")
        }
    }

    implicitWidth: isVertical ? 280 : Math.max(280, count * (compact ? 110 : 136))
    implicitHeight: isVertical ? verticalCol.implicitHeight : horizontalRow.implicitHeight

    Accessible.role: Accessible.List
    Accessible.name: accessibleLabel.length > 0
        ? accessibleLabel
        : qsTr("Operation progress: %1 steps").arg(count)

    // Horizontal layout (wide viewports)
    RowLayout {
        id: horizontalRow
        visible: !root.isVertical
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 0

        Repeater {
            model: root.isVertical ? 0 : root.count
            delegate: Item {
                id: hStep
                required property int index
                readonly property string st: root._stateAt(index)
                readonly property string lbl: root._labelAt(index)
                readonly property string sub: root._subtitleAt(index)
                readonly property color fg: root._colorForState(st)
                readonly property color bg: root._bgForState(st)
                readonly property real dotSize: root.compact ? 24 : 30

                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.minimumWidth: 0
                implicitHeight: hCol.implicitHeight

                Accessible.role: root.interactive ? Accessible.Button : Accessible.ListItem
                Accessible.name: qsTr("Step %1 of %2: %3, %4").arg(index + 1).arg(root.count).arg(lbl).arg(root._stateWord(st))
                Accessible.description: sub

                // Left connector
                Rectangle {
                    visible: hStep.index > 0
                    height: 2
                    color: root._stateAt(hStep.index - 1) === "complete" ? Theme.success : Theme.outline
                    anchors.top: parent.top
                    anchors.topMargin: hStep.dotSize * 0.5 - 1
                    anchors.left: parent.left
                    anchors.right: parent.horizontalCenter
                    anchors.rightMargin: hStep.dotSize * 0.5 + 4
                }

                // Right connector
                Rectangle {
                    visible: hStep.index < root.count - 1
                    height: 2
                    color: hStep.st === "complete" ? Theme.success : Theme.outline
                    anchors.top: parent.top
                    anchors.topMargin: hStep.dotSize * 0.5 - 1
                    anchors.left: parent.horizontalCenter
                    anchors.leftMargin: hStep.dotSize * 0.5 + 4
                    anchors.right: parent.right
                }

                AbstractButton {
                    id: hBtn
                    width: parent.width
                    implicitHeight: hCol.implicitHeight
                    enabled: root.interactive
                    hoverEnabled: root.interactive
                    activeFocusOnTab: root.interactive
                    padding: 0
                    onClicked: root.stepActivated(hStep.index)

                    background: Rectangle {
                        visible: hBtn.visualFocus
                        color: "transparent"
                        radius: Theme.cornerSm
                        border.width: Theme.focusStrokeWidth
                        border.color: Theme.focusIndicator
                    }

                    contentItem: ColumnLayout {
                        id: hCol
                        spacing: 6

                        Item {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.preferredWidth: hStep.dotSize
                            Layout.preferredHeight: hStep.dotSize

                            Rectangle {
                                anchors.fill: parent
                                radius: width * 0.5
                                color: hStep.bg
                                border.width: (hStep.st === "active" || hStep.st === "loading" || Theme.isHighContrast) ? 2 : 1
                                border.color: hStep.fg
                            }

                            ActivityIndicator {
                                visible: hStep.st === "loading"
                                anchors.centerIn: parent
                                active: hStep.st === "loading" && root.visible && !root.isVertical
                                variant: "ring"
                                tone: "accent"
                                size: hStep.dotSize - 8
                                strokeWidth: 2
                            }

                            Label {
                                visible: hStep.st !== "loading"
                                anchors.centerIn: parent
                                text: root._glyphForState(hStep.st, hStep.index)
                                color: hStep.st === "pending" || hStep.st === "skipped" ? Theme.inkMuted : hStep.fg
                                font.pixelSize: root.compact ? Theme.captionSize - 1 : Theme.captionSize
                                font.bold: true
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            Layout.leftMargin: 4
                            Layout.rightMargin: 4
                            text: hStep.lbl
                            horizontalAlignment: Text.AlignHCenter
                            color: hStep.st === "pending" || hStep.st === "skipped" ? Theme.inkMuted : Theme.ink
                            font.pixelSize: root.compact ? Theme.captionSize : Theme.labelMediumSize
                            font.bold: hStep.st === "active" || hStep.st === "loading" || hStep.st === "failed"
                            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        }

                        Label {
                            visible: hStep.sub.length > 0
                            Layout.fillWidth: true
                            Layout.leftMargin: 4
                            Layout.rightMargin: 4
                            text: hStep.sub
                            horizontalAlignment: Text.AlignHCenter
                            color: Theme.inkSupporting
                            font.pixelSize: Math.max(9, Theme.captionSize - 1)
                            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        }
                    }
                }
            }
        }
    }

    // Vertical layout (narrow viewports or explicit vertical mode)
    ColumnLayout {
        id: verticalCol
        visible: root.isVertical
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 0

        Repeater {
            model: root.isVertical ? root.count : 0
            delegate: Item {
                id: vStep
                required property int index
                readonly property string st: root._stateAt(index)
                readonly property string lbl: root._labelAt(index)
                readonly property string sub: root._subtitleAt(index)
                readonly property color fg: root._colorForState(st)
                readonly property color bg: root._bgForState(st)
                readonly property real dotSize: root.compact ? 22 : 28

                Layout.fillWidth: true
                implicitHeight: Math.max(dotSize + (vStep.index < root.count - 1 ? 14 : 4), vRow.implicitHeight + (vStep.index < root.count - 1 ? 12 : 4))

                Accessible.role: root.interactive ? Accessible.Button : Accessible.ListItem
                Accessible.name: qsTr("Step %1 of %2: %3, %4").arg(index + 1).arg(root.count).arg(lbl).arg(root._stateWord(st))
                Accessible.description: sub

                // Vertical connector line below marker
                Rectangle {
                    visible: vStep.index < root.count - 1
                    width: 2
                    color: vStep.st === "complete" ? Theme.success : Theme.outline
                    x: vStep.dotSize * 0.5 - 1
                    y: vStep.dotSize + 3
                    height: Math.max(0, vStep.height - vStep.dotSize - 6)
                }

                AbstractButton {
                    id: vBtn
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    implicitHeight: vRow.implicitHeight
                    enabled: root.interactive
                    hoverEnabled: root.interactive
                    activeFocusOnTab: root.interactive
                    padding: 0
                    onClicked: root.stepActivated(vStep.index)

                    background: Rectangle {
                        visible: vBtn.visualFocus
                        color: "transparent"
                        radius: Theme.cornerSm
                        border.width: Theme.focusStrokeWidth
                        border.color: Theme.focusIndicator
                    }

                    contentItem: RowLayout {
                        id: vRow
                        spacing: Theme.itemSpacing

                        Item {
                            Layout.alignment: Qt.AlignTop
                            Layout.preferredWidth: vStep.dotSize
                            Layout.preferredHeight: vStep.dotSize

                            Rectangle {
                                anchors.fill: parent
                                radius: width * 0.5
                                color: vStep.bg
                                border.width: (vStep.st === "active" || vStep.st === "loading" || Theme.isHighContrast) ? 2 : 1
                                border.color: vStep.fg
                            }

                            ActivityIndicator {
                                visible: vStep.st === "loading"
                                anchors.centerIn: parent
                                active: vStep.st === "loading" && root.visible && root.isVertical
                                variant: "ring"
                                tone: "accent"
                                size: vStep.dotSize - 8
                                strokeWidth: 2
                            }

                            Label {
                                visible: vStep.st !== "loading"
                                anchors.centerIn: parent
                                text: root._glyphForState(vStep.st, vStep.index)
                                color: vStep.st === "pending" || vStep.st === "skipped" ? Theme.inkMuted : vStep.fg
                                font.pixelSize: root.compact ? Theme.captionSize - 1 : Theme.captionSize
                                font.bold: true
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.alignment: Qt.AlignTop
                            Layout.topMargin: 2
                            spacing: 2

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Theme.spaceSm

                                Label {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    text: vStep.lbl
                                    color: vStep.st === "pending" || vStep.st === "skipped" ? Theme.inkMuted : Theme.ink
                                    font.pixelSize: root.compact ? Theme.bodySmallSize : Theme.bodyMediumSize
                                    font.bold: vStep.st === "active" || vStep.st === "loading" || vStep.st === "failed"
                                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                                }

                                Label {
                                    visible: vStep.st === "failed" || vStep.st === "warning" || vStep.st === "loading" || vStep.st === "complete"
                                    text: root._stateWord(vStep.st)
                                    color: vStep.fg
                                    font.pixelSize: Math.max(9, Theme.captionSize - 1)
                                    font.bold: true
                                }
                            }

                            Label {
                                visible: vStep.sub.length > 0
                                Layout.fillWidth: true
                                text: vStep.sub
                                color: Theme.inkSupporting
                                font.pixelSize: Theme.captionSize
                                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                            }
                        }
                    }
                }
            }
        }
    }
}
