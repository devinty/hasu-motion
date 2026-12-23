pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property var model: [] // Array of strings or { label, disabled }
    property int currentIndex: 0
    property bool closable: false
    property string springPreset: "snappy"

    signal activated(int index)
    signal closeRequested(int index)

    readonly property int count: Array.isArray(model) ? model.length : 0
    readonly property int safeIndex: count > 0 ? Math.max(0, Math.min(count - 1, currentIndex)) : 0

    function _labelAt(idx) {
        if (!Array.isArray(model) || idx < 0 || idx >= model.length)
            return ""
        var e = model[idx]
        if (typeof e === "string")
            return e
        return (e && e.label !== undefined) ? String(e.label) : String(e)
    }

    function _disabledAt(idx) {
        if (!Array.isArray(model) || idx < 0 || idx >= model.length)
            return false
        var e = model[idx]
        return Boolean(e && typeof e === "object" && e.disabled)
    }

    function _select(idx) {
        if (!root.enabled || count <= 0)
            return
        var next = Math.max(0, Math.min(count - 1, idx))
        if (_disabledAt(next))
            return
        if (next !== root.currentIndex)
            root.currentIndex = next
        root.activated(next)
    }

    function _stepEnabled(delta) {
        if (count <= 0)
            return
        for (var step = 1; step <= count; ++step) {
            var cand = (safeIndex + delta * step + count * step) % count
            if (!_disabledAt(cand)) {
                _select(cand)
                return
            }
        }
    }

    implicitWidth: 320
    implicitHeight: Math.max(40, Theme.controlHeight)
    Accessible.role: Accessible.PageTabList

    Keys.onLeftPressed: function(event) {
        if (count > 0) {
            _stepEnabled(-1)
            event.accepted = true
        }
    }
    Keys.onRightPressed: function(event) {
        if (count > 0) {
            _stepEnabled(1)
            event.accepted = true
        }
    }
    Keys.onPressed: function(event) {
        if (count <= 0)
            return
        if (event.key === Qt.Key_Home) {
            for (var i = 0; i < count; ++i) {
                if (!_disabledAt(i)) {
                    _select(i)
                    break
                }
            }
            event.accepted = true
        } else if (event.key === Qt.Key_End) {
            for (var j = count - 1; j >= 0; --j) {
                if (!_disabledAt(j)) {
                    _select(j)
                    break
                }
            }
            event.accepted = true
        }
    }

    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: tabRow.implicitWidth
        contentHeight: height
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.HorizontalFlick

        Row {
            id: tabRow
            height: flick.height
            spacing: 4

            Repeater {
                id: tabRepeater
                model: root.count
                delegate: AbstractButton {
                    id: tabBtn
                    required property int index
                    readonly property bool isCurrent: index === root.safeIndex
                    readonly property bool itemDisabled: root._disabledAt(index)
                    readonly property string itemLabel: root._labelAt(index)

                    height: tabRow.height
                    implicitWidth: Math.max(72, tabContent.implicitWidth + 28)
                    enabled: root.enabled && !itemDisabled
                    hoverEnabled: true
                    activeFocusOnTab: true
                    Accessible.role: Accessible.PageTab
                    Accessible.name: itemLabel
                    onClicked: root._select(index)

                    background: Rectangle {
                        color: tabBtn.hovered && tabBtn.enabled && !tabBtn.isCurrent ? Theme.hoverLayer : "transparent"
                        radius: Theme.cornerXs
                        border.width: tabBtn.visualFocus ? Theme.focusStrokeWidth : 0
                        border.color: Theme.focusIndicator
                    }

                    RowLayout {
                        id: tabContent
                        anchors.centerIn: parent
                        spacing: 6

                        Label {
                            text: tabBtn.itemLabel
                            color: !tabBtn.enabled
                                ? Theme.inkDisabled
                                : (tabBtn.isCurrent ? Theme.accent : Theme.inkMuted)
                            font.pixelSize: Theme.labelLargeSize
                            font.bold: tabBtn.isCurrent
                            elide: Text.ElideRight
                        }

                        AbstractButton {
                            id: closeBtn
                            visible: root.closable && tabBtn.enabled
                            implicitWidth: 18
                            implicitHeight: 18
                            Accessible.role: Accessible.Button
                            Accessible.name: qsTr("Close %1").arg(tabBtn.itemLabel)
                            onClicked: root.closeRequested(tabBtn.index)
                            background: Rectangle {
                                radius: 9
                                color: closeBtn.hovered ? Theme.pressLayer : "transparent"
                            }
                            contentItem: Label {
                                text: "×"
                                color: Theme.inkMuted
                                font.pixelSize: 13
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }
                }
            }
        }

        // Bottom track divider
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            width: Math.max(flick.width, tabRow.implicitWidth)
            height: 1
            color: Theme.divider
        }

        // Animated active underline indicator
        Rectangle {
            id: underline
            readonly property Item activeItem: root.count > 0 ? tabRepeater.itemAt(root.safeIndex) : null
            visible: activeItem !== null
            height: 3
            radius: 1.5
            color: root.enabled ? Theme.accent : Theme.outlineStrong
            anchors.bottom: parent.bottom
            x: activeItem ? activeItem.x + 8 : 0
            width: activeItem ? Math.max(0, activeItem.width - 16) : 0

            Behavior on x {
                enabled: Theme.motionEnabled
                Spring { preset: root.springPreset }
            }
            Behavior on width {
                enabled: Theme.motionEnabled
                Spring { preset: root.springPreset }
            }
        }
    }
}
