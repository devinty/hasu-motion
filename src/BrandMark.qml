import QtQuick

Item {
    id: root

    property real size: 32
    property bool breathing: false

    readonly property real _safeSize: isFinite(size) ? Math.max(0, size) : 32

    implicitWidth: _safeSize
    implicitHeight: _safeSize

    Image {
        id: markImage
        anchors.fill: parent
        source: "qrc:/hasu/motion/mark.svg"
        sourceSize: Qt.size(Math.max(16, Math.round(root._safeSize * 2)), Math.max(16, Math.round(root._safeSize * 2)))
        fillMode: Image.PreserveAspectFit
        smooth: true

        property real _phase: 0
        readonly property bool _animating: root.breathing && Theme.motionEnabled && root.visible && root.opacity > 0.001

        on_AnimatingChanged: {
            if (!_animating)
                _phase = 0
        }

        FrameAnimation {
            running: markImage._animating
            onTriggered: {
                var dt = Math.min(Math.max(0, frameTime), 0.05)
                var next = markImage._phase + dt * (1.2 * Theme.effectiveIntensity)
                var period = Math.PI * 4.0
                markImage._phase = next >= period ? (next % period) : next
            }
        }

        rotation: root.breathing && Theme.motionEnabled ? Math.sin(markImage._phase) * 8.0 : 0
        scale: root.breathing && Theme.motionEnabled ? (1.0 + 0.06 * Math.sin(markImage._phase * 1.5)) : 1.0
    }
}
