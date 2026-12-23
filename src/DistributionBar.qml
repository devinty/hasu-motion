pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property var segments: [] // Array of { label, value, color }
    property real barHeight: 12
    property bool showLegend: true
    property string emptyText: qsTr("No data")

    readonly property real _safeBarH: isFinite(barHeight) ? Math.max(4, barHeight) : 12
    readonly property real total: {
        if (!Array.isArray(segments))
            return 0
        var s = 0
        for (var i = 0; i < segments.length; ++i) {
            var v = Number(segments[i] && segments[i].value)
            if (isFinite(v) && v > 0)
                s += v
        }
        return s
    }

    implicitWidth: 260
    implicitHeight: col.implicitHeight
    Accessible.role: Accessible.Chart
    Accessible.name: {
        if (total <= 0)
            return emptyText
        var parts = []
        for (var i = 0; i < segments.length; ++i) {
            var seg = segments[i]
            if (seg)
                parts.push(String(seg.label || "") + ": " + String(seg.value || 0))
        }
        return parts.join(", ")
    }

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: Theme.spaceSm

        Rectangle {
            id: barTrack
            Layout.fillWidth: true
            Layout.preferredHeight: root._safeBarH
            radius: root._safeBarH * 0.5
            color: Theme.surfaceHigh
            border.width: Theme.isHighContrast ? 1 : 0
            border.color: Theme.outline
            clip: true

            Row {
                anchors.fill: parent
                spacing: 2
                visible: root.total > 0

                Repeater {
                    model: Array.isArray(root.segments) ? root.segments : []
                    delegate: Rectangle {
                        required property var modelData
                        readonly property real v: Math.max(0, isFinite(Number(modelData && modelData.value)) ? Number(modelData.value) : 0)
                        height: barTrack.height
                        width: root.total > 0 && v > 0 ? Math.max(2, (barTrack.width) * (v / root.total)) : 0
                        visible: v > 0
                        color: modelData && modelData.color ? modelData.color : Theme.accent
                    }
                }
            }
        }

        Label {
            visible: root.total <= 0
            text: root.emptyText
            color: Theme.inkMuted
            font.pixelSize: Theme.captionSize
        }

        Flow {
            visible: root.showLegend && root.total > 0
            Layout.fillWidth: true
            spacing: Theme.spaceMd

            Repeater {
                model: Array.isArray(root.segments) ? root.segments : []
                delegate: Row {
                    id: legItem
                    required property var modelData
                    readonly property real v: Math.max(0, isFinite(Number(modelData && modelData.value)) ? Number(modelData.value) : 0)
                    readonly property string pct: root.total > 0 ? Math.round((v / root.total) * 100) + "%" : "0%"
                    spacing: 6

                    Rectangle {
                        width: 10
                        height: 10
                        radius: 5
                        anchors.verticalCenter: parent.verticalCenter
                        color: legItem.modelData && legItem.modelData.color ? legItem.modelData.color : Theme.accent
                    }

                    Label {
                        text: (legItem.modelData && legItem.modelData.label ? String(legItem.modelData.label) : "") + " (" + legItem.pct + ")"
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }
    }
}
