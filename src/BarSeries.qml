pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property var model: [] // Array of { label, value, color }
    property string orientation: "horizontal" // "horizontal" | "vertical"
    property int selectedIndex: -1
    property bool showValues: true
    property string emptyText: qsTr("No data")
    property int decimals: 0

    signal activated(int index)

    readonly property int count: Array.isArray(model) ? model.length : 0
    readonly property int _safeDecimals: isFinite(decimals) ? Math.max(0, Math.min(6, Math.round(decimals))) : 0
    readonly property real _minVal: {
        if (!Array.isArray(model) || model.length === 0)
            return 0
        var m = 0
        for (var i = 0; i < model.length; ++i) {
            var v = Number(model[i] && model[i].value)
            if (isFinite(v) && v < m)
                m = v
        }
        return m
    }
    readonly property real _maxVal: {
        if (!Array.isArray(model) || model.length === 0)
            return 1
        var m = 0
        for (var i = 0; i < model.length; ++i) {
            var v = Number(model[i] && model[i].value)
            if (isFinite(v) && v > m)
                m = v
        }
        return m === _minVal ? _minVal + 1 : m
    }
    readonly property real _span: Math.max(0.0001, _maxVal - _minVal)
    readonly property real _zeroPos: (0 - _minVal) / _span

    implicitWidth: 280
    implicitHeight: count === 0 ? 48 : (orientation === "vertical" ? 160 : col.implicitHeight)
    Accessible.role: Accessible.Chart
    Accessible.name: count === 0 ? emptyText : qsTr("Bar series (%1 items)").arg(count)

    Label {
        visible: root.count === 0
        anchors.centerIn: parent
        text: root.emptyText
        color: Theme.inkMuted
        font.pixelSize: Theme.captionSize
    }

    // Horizontal orientation
    ColumnLayout {
        id: col
        visible: root.count > 0 && root.orientation !== "vertical"
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Theme.spaceSm

        Repeater {
            model: root.orientation !== "vertical" && Array.isArray(root.model) ? root.model : []
            delegate: AbstractButton {
                id: hBar
                required property var modelData
                required property int index
                readonly property real v: isFinite(Number(modelData && modelData.value)) ? Number(modelData.value) : 0
                readonly property bool isSel: index === root.selectedIndex
                readonly property color barCol: modelData && modelData.color
                    ? modelData.color
                    : (v < 0 ? Theme.danger : Theme.accent)

                Layout.fillWidth: true
                implicitHeight: Math.max(26, lbl.implicitHeight + 8)
                hoverEnabled: true
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: (modelData && modelData.label ? String(modelData.label) : "") + ": " + v.toFixed(root._safeDecimals)
                onClicked: {
                    root.selectedIndex = hBar.index
                    root.activated(hBar.index)
                }

                background: Rectangle {
                    radius: Theme.cornerXs
                    color: hBar.isSel ? Theme.selectionLayer : (hBar.hovered ? Theme.hoverLayer : "transparent")
                    border.width: hBar.visualFocus ? Theme.focusStrokeWidth : 0
                    border.color: Theme.focusIndicator
                }

                contentItem: RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 4
                    anchors.rightMargin: 4
                    spacing: Theme.spaceSm

                    Label {
                        id: lbl
                        Layout.preferredWidth: Math.min(110, Math.max(60, col.width * 0.28))
                        text: hBar.modelData && hBar.modelData.label ? String(hBar.modelData.label) : ""
                        color: hBar.isSel ? Theme.ink : Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                        font.bold: hBar.isSel
                        elide: Text.ElideRight
                    }

                    Item {
                        id: trackArea
                        Layout.fillWidth: true
                        Layout.preferredHeight: 12

                        Rectangle {
                            anchors.fill: parent
                            radius: 6
                            color: Theme.surfaceHigh
                        }

                        // Common zero baseline marker when negatives exist
                        Rectangle {
                            visible: root._minVal < 0
                            x: trackArea.width * root._zeroPos - 0.5
                            width: 1
                            height: parent.height + 4
                            y: -2
                            color: Theme.outlineStrong
                        }

                        Rectangle {
                            readonly property real zPx: trackArea.width * root._zeroPos
                            readonly property real vPx: trackArea.width * ((hBar.v - root._minVal) / root._span)
                            x: Math.min(zPx, vPx)
                            width: Math.max(hBar.v === 0 ? 0 : 2, Math.abs(vPx - zPx))
                            height: parent.height
                            radius: 6
                            color: hBar.barCol
                        }
                    }

                    Label {
                        visible: root.showValues
                        Layout.preferredWidth: 48
                        horizontalAlignment: Text.AlignRight
                        text: hBar.v.toFixed(root._safeDecimals)
                        color: Theme.ink
                        font.pixelSize: Theme.captionSize
                        font.bold: hBar.isSel
                    }
                }
            }
        }
    }

    // Vertical orientation
    RowLayout {
        visible: root.count > 0 && root.orientation === "vertical"
        anchors.fill: parent
        spacing: Theme.spaceSm

        Repeater {
            model: root.orientation === "vertical" && Array.isArray(root.model) ? root.model : []
            delegate: AbstractButton {
                id: vBar
                required property var modelData
                required property int index
                readonly property real v: isFinite(Number(modelData && modelData.value)) ? Number(modelData.value) : 0
                readonly property bool isSel: index === root.selectedIndex
                readonly property color barCol: modelData && modelData.color
                    ? modelData.color
                    : (v < 0 ? Theme.danger : Theme.accent)

                Layout.fillWidth: true
                Layout.fillHeight: true
                hoverEnabled: true
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: (modelData && modelData.label ? String(modelData.label) : "") + ": " + v.toFixed(root._safeDecimals)
                onClicked: {
                    root.selectedIndex = vBar.index
                    root.activated(vBar.index)
                }

                background: Rectangle {
                    radius: Theme.cornerXs
                    color: vBar.isSel ? Theme.selectionLayer : (vBar.hovered ? Theme.hoverLayer : "transparent")
                    border.width: vBar.visualFocus ? Theme.focusStrokeWidth : 0
                    border.color: Theme.focusIndicator
                }

                contentItem: ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 4
                    spacing: 4

                    Label {
                        visible: root.showValues
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: vBar.v.toFixed(root._safeDecimals)
                        color: Theme.ink
                        font.pixelSize: Theme.captionSize - 1
                        elide: Text.ElideRight
                    }

                    Item {
                        id: vTrack
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Math.min(28, Math.max(8, parent.width * 0.55))
                            height: parent.height
                            radius: 6
                            color: Theme.surfaceHigh

                            Rectangle {
                                readonly property real zPy: parent.height * (1.0 - root._zeroPos)
                                readonly property real vPy: parent.height * (1.0 - (vBar.v - root._minVal) / root._span)
                                y: Math.min(zPy, vPy)
                                height: Math.max(vBar.v === 0 ? 0 : 2, Math.abs(vPy - zPy))
                                width: parent.width
                                radius: 6
                                color: vBar.barCol
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: vBar.modelData && vBar.modelData.label ? String(vBar.modelData.label) : ""
                        color: vBar.isSel ? Theme.ink : Theme.inkMuted
                        font.pixelSize: Theme.captionSize - 1
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
