import QtQuick
import Hasu.Motion 1.0

Window {
    width: 320
    height: 220
    visible: true
    color: Theme.canvas
    property alias action: action
    property int activations: 0
    property bool dark: true
    property bool reduced: false
    onDarkChanged: Theme.dark = dark
    onReducedChanged: Theme.reducedMotion = reduced

    Action {
        id: action
        anchors.centerIn: parent
        text: "Activate"
        onClicked: ++activations
    }
}
