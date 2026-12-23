import QtQuick

// Generic drop insertion indicator for reorderable lists/grids.
Item {
    id: root

    property bool active: false
    property string orientation: "horizontal" // "horizontal" | "vertical"
    property color color: Theme.dropIndicator

    implicitWidth: orientation === "vertical" ? 8 : 160
    implicitHeight: orientation === "vertical" ? 160 : 8
    visible: active

    Rectangle {
        visible: root.orientation !== "vertical"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: 2
        radius: 1
        color: root.color

        Rectangle {
            width: 8
            height: 8
            radius: 4
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            color: root.color
        }
    }

    Rectangle {
        visible: root.orientation === "vertical"
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: 2
        radius: 1
        color: root.color

        Rectangle {
            width: 8
            height: 8
            radius: 4
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.color
        }
    }
}
