pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls

Surface {
    id: root

    property var model: []
    property int currentIndex: 0
    property bool compact: false
    property string springPreset: "snappy"
    property real cornerRadiusOverride: compact ? Theme.cornerSmall : Theme.cornerMedium

    signal activated(int index)

    readonly property int count: Array.isArray(model) ? model.length : 0
    readonly property int safeIndex: count > 0 ? Math.max(0, Math.min(count - 1, currentIndex)) : 0
    readonly property real _innerHeight: compact ? 32 : 40

    function _labelAt(idx) {
        if (!Array.isArray(model) || idx < 0 || idx >= model.length)
            return ""
        var entry = model[idx]
        if (typeof entry === "string")
            return entry
        if (entry && entry.label !== undefined)
            return String(entry.label)
        if (entry && entry.text !== undefined)
            return String(entry.text)
        return String(entry)
    }

    function _select(idx, transferFocus) {
        if (!root.enabled || count <= 0)
            return
        var next = Math.max(0, Math.min(count - 1, idx))
        if (next !== root.currentIndex)
            root.currentIndex = next
        if (transferFocus) {
            var targetBtn = segRepeater.itemAt(next)
            if (targetBtn)
                targetBtn.forceActiveFocus(Qt.TabFocusReason)
        }
        root.activated(next)
    }

    tone: "subtle"
    outlined: true
    padding: 4
    cornerRadius: isFinite(cornerRadiusOverride) ? Math.max(0, cornerRadiusOverride) : 0
    implicitHeight: _innerHeight + topPadding + bottomPadding
    implicitWidth: Math.max(120, count * (compact ? 72 : 96) + leftPadding + rightPadding)
    Accessible.role: Accessible.PageTabList

    Keys.onLeftPressed: function(event) {
        if (count > 0) {
            _select((safeIndex - 1 + count) % count, true)
            event.accepted = true
        }
    }
    Keys.onRightPressed: function(event) {
        if (count > 0) {
            _select((safeIndex + 1) % count, true)
            event.accepted = true
        }
    }

    contentItem: Item {
        id: track
        implicitHeight: root._innerHeight
        implicitWidth: Math.max(112, root.count * (root.compact ? 64 : 88))
        readonly property real segWidth: root.count > 0 ? Math.max(0, width) / root.count : 0

        Rectangle {
            id: indicator
            visible: root.count > 0
            y: 0
            height: track.height
            width: Math.max(0, track.segWidth)
            x: root.safeIndex * track.segWidth
            radius: Math.max(0, root.cornerRadius - 4)
            color: Theme.surfaceElevated
            border.width: 1
            border.color: root.enabled ? Theme.outlineStrong : Theme.outline
            opacity: root.enabled ? 1.0 : 0.6

            Behavior on x {
                id: indicatorBehavior
                enabled: Theme.motionEnabled
                Spring { id: indicatorSpring; preset: root.springPreset }
            }
        }

        Connections {
            target: Theme
            function onMotionEnabledChanged() {
                if (!Theme.motionEnabled) {
                    indicatorBehavior.enabled = false
                    if (indicatorSpring.running)
                        indicatorSpring.complete()
                    indicator.x = Qt.binding(function() { return root.safeIndex * track.segWidth })
                } else {
                    indicatorBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
                }
            }
        }

        Row {
            anchors.fill: parent
            Repeater {
                id: segRepeater
                model: root.count
                delegate: AbstractButton {
                    id: segBtn
                    required property int index
                    readonly property bool isCurrent: index === root.safeIndex
                    readonly property string itemLabel: root._labelAt(index)

                    width: track.segWidth
                    height: track.height
                    enabled: root.enabled
                    activeFocusOnTab: true
                    hoverEnabled: true
                    Accessible.role: Accessible.PageTab
                    Accessible.name: itemLabel
                    onClicked: root._select(index, false)

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 2
                        radius: Math.max(0, root.cornerRadius - 6)
                        color: Theme.accent
                        opacity: segBtn.enabled && segBtn.hovered && !segBtn.isCurrent ? 0.06 : 0.0
                    }

                    FocusRing {
                        target: segBtn
                        active: segBtn.visualFocus
                        radius: Math.max(0, root.cornerRadius - 4)
                        strokeWidth: Theme.focusStrokeWidth
                        outset: 1
                    }

                    Label {
                        anchors.centerIn: parent
                        width: Math.max(0, segBtn.width - 14)
                        text: segBtn.itemLabel
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideRight
                        font.pixelSize: root.compact ? Theme.captionSize : Theme.labelSize
                        font.bold: segBtn.isCurrent
                        color: !segBtn.enabled
                            ? Theme.inkMuted
                            : (segBtn.isCurrent ? Theme.ink : Theme.inkMuted)
                    }
                }
            }
        }
    }
}
