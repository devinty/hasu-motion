import QtQuick

Item {
    id: root

    property real size: 32
    property bool breathing: false

    implicitWidth: size
    implicitHeight: size

    Image {
        id: markImage
        anchors.fill: parent
        source: "qrc:/hasu/motion/mark.svg"
        sourceSize: Qt.size(Math.max(16, Math.round(root.size * 2)), Math.max(16, Math.round(root.size * 2)))
        fillMode: Image.PreserveAspectFit
        smooth: true

        property real _phase: 0

        FrameAnimation {
            running: root.breathing && Theme.motionEnabled
            onTriggered: {
                markImage._phase += frameTime * (1.2 * Theme.effectiveIntensity)
            }
        }

        rotation: root.breathing && Theme.motionEnabled ? Math.sin(markImage._phase) * 8.0 : 0
        scale: root.breathing && Theme.motionEnabled ? (1.0 + 0.06 * Math.sin(markImage._phase * 1.5)) : 1.0
    }
}
