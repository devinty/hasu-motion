pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls

Flickable {
    id: root

    property var model: [] // Array of strings or { label }
    property string separator: "/"

    signal activated(int index)

    readonly property int count: Array.isArray(model) ? model.length : 0

    function _labelAt(idx) {
        if (!Array.isArray(model) || idx < 0 || idx >= model.length)
            return ""
        var e = model[idx]
        if (typeof e === "string")
            return e
        return (e && e.label !== undefined) ? String(e.label) : String(e)
    }

    implicitWidth: crumbRow.implicitWidth
    implicitHeight: Math.max(28, crumbRow.implicitHeight)
    contentWidth: crumbRow.implicitWidth
    contentHeight: height
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.HorizontalFlick

    Row {
        id: crumbRow
        height: root.height
        spacing: 6

        Repeater {
            model: root.count
            delegate: Row {
                id: crumb
                required property int index
                readonly property bool isCurrent: index === root.count - 1
                readonly property string itemLabel: root._labelAt(index)
                height: crumbRow.height
                spacing: 6

                Label {
                    visible: crumb.index > 0
                    text: root.separator
                    color: Theme.inkSupporting
                    font.pixelSize: Theme.labelMediumSize
                    anchors.verticalCenter: parent.verticalCenter
                }

                AbstractButton {
                    id: crumbBtn
                    enabled: !crumb.isCurrent && root.enabled
                    anchors.verticalCenter: parent.verticalCenter
                    implicitHeight: 28
                    implicitWidth: Math.min(220, lbl.implicitWidth + 10)
                    hoverEnabled: true
                    activeFocusOnTab: !crumb.isCurrent
                    Accessible.role: crumb.isCurrent ? Accessible.StaticText : Accessible.Link
                    Accessible.name: crumb.itemLabel
                    onClicked: root.activated(crumb.index)

                    background: Rectangle {
                        radius: Theme.cornerXs
                        color: crumbBtn.enabled && crumbBtn.hovered ? Theme.hoverLayer : "transparent"
                        border.width: crumbBtn.visualFocus ? Theme.focusStrokeWidth : 0
                        border.color: Theme.focusIndicator
                    }

                    contentItem: Label {
                        id: lbl
                        text: crumb.itemLabel
                        color: crumb.isCurrent ? Theme.ink : (crumbBtn.hovered ? Theme.accent : Theme.inkMuted)
                        font.pixelSize: Theme.labelMediumSize
                        font.bold: crumb.isCurrent
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }
        }
    }
}
