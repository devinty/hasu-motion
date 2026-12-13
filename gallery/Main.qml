import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

ApplicationWindow {
    width: 640
    height: 420
    visible: true
    color: Theme.canvas
    title: qsTr("Hasu Motion Gallery")
    Surface {
        anchors.centerIn: parent
        ColumnLayout {
            spacing: Theme.unit * 2
            Label {
                text: qsTr("Hasu Motion")
                color: Theme.ink
                font.pixelSize: 36
                font.bold: true
            }
            Action {
                text: Theme.dark ? qsTr("Use light theme") : qsTr("Use dark theme")
                onClicked: Theme.dark = !Theme.dark
            }
            Switch {
                text: qsTr("Reduce motion")
                checked: Theme.reducedMotion
                onToggled: Theme.reducedMotion = checked
            }
        }
    }
}
