import QtQuick

Item {
    id: root

    property SharedElementScope scope: null
    property string heroId: ""
    property bool active: true
    property real radius: Theme.cornerMedium
    property color color: Theme.surfaceElevated
    property color borderColor: "transparent"
    property real borderWidth: 0
    property string label: ""
    property color labelColor: Theme.ink
    property Component contentDelegate: null

    property bool _flying: false
    property bool _completed: false

    default property alias contentData: customLayer.data

    opacity: _flying ? 0.0 : (active ? 1.0 : 0.0)
    visible: active || _flying

    Component.onCompleted: {
        _completed = true
        if (scope && heroId.length > 0 && active)
            scope.recordDeactivated(heroId, root)
    }

    Component.onDestruction: {
        if (scope && heroId.length > 0)
            scope.elementDestroyed(heroId, root)
    }

    onActiveChanged: {
        if (!_completed || !scope || heroId.length === 0)
            return
        if (active) {
            scope.scheduleActivate(heroId, root)
        } else {
            scope.recordDeactivated(heroId, root)
            _flying = false
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: root.color
        border.color: root.borderColor
        border.width: root.borderWidth
        clip: true

        Loader {
            anchors.fill: parent
            sourceComponent: root.contentDelegate
        }

        Item {
            id: customLayer
            anchors.fill: parent
        }

        Text {
            anchors.centerIn: parent
            width: Math.max(0, parent.width - 24)
            text: root.label
            color: root.labelColor
            font.pixelSize: 16
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            visible: root.label.length > 0 && !root.contentDelegate
        }
    }
}
