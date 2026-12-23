pragma ComponentBehavior: Bound
import QtQuick

// Generic reorder drag handle affordance (consumer owns all model mutation).
Item {
    id: root

    property bool active: false
    property string accessibleLabel: qsTr("Reorder handle")

    implicitWidth: 24
    implicitHeight: 28
    Accessible.role: Accessible.Button
    Accessible.name: accessibleLabel

    Column {
        anchors.centerIn: parent
        spacing: 3
        opacity: root.enabled ? (root.active ? 1.0 : (hoverHandler.hovered ? 0.9 : 0.55)) : 0.3

        Repeater {
            model: 3
            delegate: Row {
                spacing: 3
                Rectangle { width: 4; height: 4; radius: 2; color: root.active ? Theme.accent : Theme.dragIndicator }
                Rectangle { width: 4; height: 4; radius: 2; color: root.active ? Theme.accent : Theme.dragIndicator }
            }
        }
    }

    HoverHandler {
        id: hoverHandler
        enabled: root.enabled
        cursorShape: root.active ? Qt.ClosedHandCursor : Qt.OpenHandCursor
    }
}
