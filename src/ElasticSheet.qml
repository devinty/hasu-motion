import QtQuick

Item {
    id: root

    property string detent: "collapsed" // "collapsed" | "half" | "expanded"
    property real collapsedHeight: 72
    property real halfRatio: 0.48
    property real expandedRatio: 0.88
    property bool scrimEnabled: true
    property string springPreset: "snappy"

    default property alias contentData: bodyContainer.data

    readonly property real _safeCollapsedHeight: isFinite(collapsedHeight) ? Math.max(40, collapsedHeight) : 72
    readonly property real _safeHalfRatio: isFinite(halfRatio) ? Math.max(0.1, Math.min(0.95, halfRatio)) : 0.48
    readonly property real _safeExpandedRatio: isFinite(expandedRatio) ? Math.max(_safeHalfRatio, Math.min(1.0, expandedRatio)) : 0.88

    readonly property real halfHeight: Math.max(_safeCollapsedHeight + 40, Math.max(0, height) * _safeHalfRatio)
    readonly property real expandedHeight: Math.max(halfHeight + 40, Math.max(0, height) * _safeExpandedRatio)
    readonly property real currentHeight: heightSpring.value
    readonly property real progress: {
        var span = Math.max(1, expandedHeight - _safeCollapsedHeight)
        return Math.max(0.0, Math.min(1.0, (heightSpring.value - _safeCollapsedHeight) / span))
    }

    property real _dragStartHeight: _safeCollapsedHeight
    property real _lastVy: 0
    property bool _completed: false
    property real _pendingVelocity: 0
    property bool _hasPendingVelocity: false

    function _clampVelocity(v) {
        if (!isFinite(v))
            return 0
        var maxV = 4000
        return Math.max(-maxV, Math.min(maxV, v))
    }

    function _heightForDetent(name) {
        switch (name) {
        case "expanded":
            return expandedHeight
        case "half":
            return halfHeight
        case "collapsed":
        default:
            return _safeCollapsedHeight
        }
    }

    function openHalf() {
        detent = "half"
    }

    function expand() {
        detent = "expanded"
    }

    function collapse() {
        detent = "collapsed"
    }

    function cycleDetent() {
        if (detent === "collapsed")
            detent = "half"
        else if (detent === "half")
            detent = "expanded"
        else
            detent = "collapsed"
    }

    readonly property real _targetHeight: _heightForDetent(detent)

    SpringDynamics {
        id: heightSpring
        preset: root.springPreset
    }

    Component.onCompleted: {
        _completed = true
        heightSpring.target = _targetHeight
        heightSpring.snap(_targetHeight)
    }

    onDetentChanged: {
        if (!_completed || dragHandler.active)
            return
        var vel = _hasPendingVelocity ? _pendingVelocity : undefined
        _hasPendingVelocity = false
        _pendingVelocity = 0
        heightSpring.retarget(_heightForDetent(detent), vel)
    }

    onHeightChanged: {
        if (!_completed || dragHandler.active)
            return
        if (!heightSpring.running)
            heightSpring.snap(_targetHeight)
        else
            heightSpring.retarget(_targetHeight)
    }

    onCollapsedHeightChanged: {
        if (_completed && !dragHandler.active)
            heightSpring.retarget(_targetHeight)
    }

    onHalfRatioChanged: {
        if (_completed && !dragHandler.active && detent === "half")
            heightSpring.retarget(_targetHeight)
    }

    onExpandedRatioChanged: {
        if (_completed && !dragHandler.active && detent === "expanded")
            heightSpring.retarget(_targetHeight)
    }

    // Backdrop scrim
    Rectangle {
        anchors.fill: parent
        color: Theme.scrim
        opacity: root.scrimEnabled ? Math.min(1.0, root.progress * 1.35) : 0.0
        visible: opacity > 0.01

        TapHandler {
            enabled: root.scrimEnabled && root.detent !== "collapsed"
            onTapped: root.collapse()
        }
    }

    // Sheet surface
    Surface {
        id: sheet
        width: Math.max(0, root.width)
        height: Math.max(root._safeCollapsedHeight * 0.7, heightSpring.value)
        anchors.bottom: parent.bottom
        padding: 0
        tone: "elevated"
        outlined: true
        cornerRadius: Theme.cornerLarge
        clip: true
        activeFocusOnTab: true
        Accessible.role: Accessible.Pane
        Accessible.name: qsTr("Bottom sheet")

        Keys.onEscapePressed: function(event) {
            if (root.detent !== "collapsed") {
                root.collapse()
                event.accepted = true
            }
        }
        Keys.onUpPressed: function(event) {
            if (root.detent === "collapsed")
                root.openHalf()
            else if (root.detent === "half")
                root.expand()
            event.accepted = true
        }
        Keys.onDownPressed: function(event) {
            if (root.detent === "expanded")
                root.openHalf()
            else if (root.detent === "half")
                root.collapse()
            event.accepted = true
        }

        FocusRing {
            target: sheet
            active: sheet.visualFocus
            radius: sheet.cornerRadius
        }

        // Top drag handle bar
        Item {
            id: handleArea
            width: parent.width
            height: 44
            z: 2
            Accessible.role: Accessible.Button
            Accessible.name: qsTr("Resize sheet")

            Rectangle {
                width: 44
                height: 5
                radius: 2.5
                anchors.centerIn: parent
                color: dragHandler.active ? Theme.accent : Theme.outlineStrong
                Behavior on color {
                    enabled: Theme.motionEnabled
                    ColorAnimation { id: handleColorAnim; duration: Theme.scaledDuration(120) }
                }
            }

            Connections {
                target: Theme
                function onMotionEnabledChanged() {
                    if (!Theme.motionEnabled && handleColorAnim.running)
                        handleColorAnim.complete()
                }
            }

            TapHandler {
                onTapped: root.cycleDetent()
            }

            DragHandler {
                id: dragHandler
                target: null
                dragThreshold: 4
                xAxis.enabled: false
                yAxis.enabled: true

                onActiveChanged: {
                    if (active) {
                        root._dragStartHeight = heightSpring.value
                        root._lastVy = 0
                        heightSpring.snap(heightSpring.value)
                    } else {
                        var velocityHeight = root._clampVelocity(-root._lastVy)
                        var projected = heightSpring.value + velocityHeight * 0.14
                        var cDist = Math.abs(projected - root._safeCollapsedHeight)
                        var hDist = Math.abs(projected - root.halfHeight)
                        var eDist = Math.abs(projected - root.expandedHeight)

                        var nextDetent = "collapsed"
                        if (eDist <= hDist && eDist <= cDist)
                            nextDetent = "expanded"
                        else if (hDist <= cDist)
                            nextDetent = "half"

                        if (root.detent !== nextDetent) {
                            root._pendingVelocity = velocityHeight
                            root._hasPendingVelocity = true
                            root.detent = nextDetent
                        } else {
                            heightSpring.retarget(root._heightForDetent(nextDetent), velocityHeight)
                        }
                    }
                }

                onActiveTranslationChanged: {
                    if (!active)
                        return
                    var rawH = root._dragStartHeight - activeTranslation.y
                    var clampedH = rawH
                    if (rawH > root.expandedHeight) {
                        clampedH = root.expandedHeight + (rawH - root.expandedHeight) * 0.25
                    } else if (rawH < root._safeCollapsedHeight) {
                        clampedH = root._safeCollapsedHeight - (root._safeCollapsedHeight - rawH) * 0.25
                    }
                    heightSpring.snap(Math.max(40, clampedH))
                    root._lastVy = root._clampVelocity(centroid.velocity.y)
                }
            }
        }

        Item {
            id: bodyContainer
            anchors.top: handleArea.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: Theme.spaceLg
            anchors.rightMargin: Theme.spaceLg
            anchors.bottomMargin: Theme.spaceMd
            visible: root.detent !== "collapsed" || root.progress > 0.01
            enabled: root.detent !== "collapsed" || root.progress > 0.05
        }
    }
}
