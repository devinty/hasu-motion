import QtQuick

Item {
    id: root

    property color color: Theme.accent
    property real maxOpacity: 0.22
    property real cornerRadius: Theme.cornerMedium

    property real _originX: width * 0.5
    property real _originY: height * 0.5
    property real _maxRadius: 1
    property real _progress: 0
    property real _fade: 0

    clip: true

    function burst(px, py) {
        _originX = (px !== undefined) ? px : width * 0.5
        _originY = (py !== undefined) ? py : height * 0.5
        var dx = Math.max(_originX, width - _originX)
        var dy = Math.max(_originY, height - _originY)
        _maxRadius = Math.max(16, Math.sqrt(dx * dx + dy * dy))

        if (!Theme.motionEnabled) {
            _progress = 1.0
            _fade = maxOpacity
            return
        }
        burstAnim.stop()
        fadeAnim.stop()
        _progress = 0.08
        _fade = maxOpacity
        burstAnim.start()
    }

    function release() {
        if (!Theme.motionEnabled) {
            _fade = 0.0
            _progress = 0.0
            return
        }
        fadeAnim.restart()
    }

    NumberAnimation {
        id: burstAnim
        target: root
        property: "_progress"
        to: 1.0
        duration: Theme.scaledDuration(320)
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: fadeAnim
        target: root
        property: "_fade"
        to: 0.0
        duration: Theme.scaledDuration(260)
        easing.type: Easing.OutQuad
    }

    Rectangle {
        anchors.fill: parent
        radius: root.cornerRadius
        color: "transparent"
        clip: true

        Rectangle {
            readonly property real r: root._maxRadius * root._progress
            x: root._originX - r
            y: root._originY - r
            width: r * 2
            height: r * 2
            radius: r
            color: root.color
            opacity: root._fade
            visible: opacity > 0.002 && width > 0
        }
    }
}
