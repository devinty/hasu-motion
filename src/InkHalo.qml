import QtQuick

Item {
    id: root

    property color color: Theme.accent
    property real maxOpacity: 0.22
    property real cornerRadius: Theme.cornerMedium

    readonly property real _safeMaxOpacity: isFinite(maxOpacity) ? Math.max(0.0, Math.min(1.0, maxOpacity)) : 0.0
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0.0, cornerRadius) : 0.0

    property real _originX: width * 0.5
    property real _originY: height * 0.5
    property real _maxRadius: 1
    property real _progress: 0
    property real _fade: 0

    clip: true

    function _stopAndReset() {
        burstAnim.stop()
        fadeAnim.stop()
        _fade = 0.0
        _progress = 0.0
    }

    function burst(px, py) {
        if (width <= 0 || height <= 0) {
            _stopAndReset()
            return
        }
        var cx = (px !== undefined && isFinite(px)) ? px : width * 0.5
        var cy = (py !== undefined && isFinite(py)) ? py : height * 0.5
        _originX = cx
        _originY = cy
        var dx = Math.max(_originX, width - _originX)
        var dy = Math.max(_originY, height - _originY)
        _maxRadius = Math.max(16, Math.sqrt(dx * dx + dy * dy))

        if (!Theme.motionEnabled) {
            burstAnim.stop()
            fadeAnim.stop()
            _progress = 1.0
            _fade = _safeMaxOpacity
            return
        }
        burstAnim.stop()
        fadeAnim.stop()
        _progress = 0.08
        _fade = _safeMaxOpacity
        burstAnim.start()
    }

    function release() {
        if (!Theme.motionEnabled) {
            _stopAndReset()
            return
        }
        fadeAnim.restart()
    }

    onVisibleChanged: {
        if (!visible)
            _stopAndReset()
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled)
                root._stopAndReset()
        }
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
        radius: root._safeRadius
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
