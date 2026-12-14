import QtQuick

Item {
    id: scope

    property string springPreset: "snappy"
    default property alias contentData: contentLayer.data

    property var _snapshots: ({})
    property var _pendingTargets: ({})
    property var _activeProxies: ({})
    property bool _flushScheduled: false

    function recordDeactivated(heroId, element) {
        if (!heroId || !element)
            return
        if (element.width <= 0 || element.height <= 0)
            return
        var pt = element.mapToItem(scope, 0, 0)
        _snapshots[heroId] = {
            x: pt.x,
            y: pt.y,
            width: element.width,
            height: element.height,
            radius: element.radius,
            color: element.color,
            borderColor: element.borderColor,
            borderWidth: element.borderWidth,
            label: element.label,
            labelColor: element.labelColor,
            contentDelegate: element.contentDelegate
        }
    }

    function scheduleActivate(heroId, element) {
        if (!heroId || !element)
            return
        _pendingTargets[heroId] = element
        if (!_flushScheduled) {
            _flushScheduled = true
            Qt.callLater(_flushTransitions)
        }
    }

    function clearPending(heroId, element) {
        if (_pendingTargets[heroId] === element)
            delete _pendingTargets[heroId]
    }

    function finishAllFlights() {
        var keys = Object.keys(_activeProxies)
        for (var i = 0; i < keys.length; ++i) {
            var p = _activeProxies[keys[i]]
            if (p)
                p.finishImmediately()
        }
        _activeProxies = ({})
    }

    function _flushTransitions() {
        _flushScheduled = false
        var keys = Object.keys(_pendingTargets)
        for (var i = 0; i < keys.length; ++i) {
            var heroId = keys[i]
            var target = _pendingTargets[heroId]
            delete _pendingTargets[heroId]
            if (!target || !target.active)
                continue
            _startOrRetarget(heroId, target)
        }
    }

    function _startOrRetarget(heroId, target) {
        if (!Theme.motionEnabled) {
            if (_activeProxies[heroId]) {
                _activeProxies[heroId].finishImmediately()
                delete _activeProxies[heroId]
            }
            target._flying = false
            return
        }

        if (target.width <= 0 || target.height <= 0) {
            target._flying = false
            return
        }

        var pt = target.mapToItem(scope, 0, 0)
        var existing = _activeProxies[heroId]
        if (existing) {
            existing.retarget(target, pt.x, pt.y)
            return
        }

        var start = _snapshots[heroId]
        if (!start) {
            target._flying = false
            return
        }

        target._flying = true
        var proxy = proxyComponent.createObject(overlayLayer, {
            heroId: heroId,
            targetElement: target,
            startX: start.x,
            startY: start.y,
            startWidth: start.width,
            startHeight: start.height,
            startRadius: start.radius,
            startColor: start.color,
            startBorderColor: start.borderColor,
            startBorderWidth: start.borderWidth,
            startLabel: start.label,
            startLabelColor: start.labelColor,
            startDelegate: start.contentDelegate,
            targetX: pt.x,
            targetY: pt.y
        })
        if (proxy) {
            _activeProxies[heroId] = proxy
            proxy.launch()
        } else {
            target._flying = false
        }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled)
                scope.finishAllFlights()
        }
    }

    Item {
        id: contentLayer
        anchors.fill: parent
    }

    Item {
        id: overlayLayer
        anchors.fill: parent
        z: 100
    }

    Component {
        id: proxyComponent

        Rectangle {
            id: proxy
            property string heroId: ""
            property var targetElement: null

            property real startX: 0
            property real startY: 0
            property real startWidth: 40
            property real startHeight: 40
            property real startRadius: 16
            property color startColor: Theme.surface
            property color startBorderColor: "transparent"
            property real startBorderWidth: 0
            property string startLabel: ""
            property color startLabelColor: Theme.ink
            property Component startDelegate: null

            property real targetX: 0
            property real targetY: 0

            property bool _launched: false
            property bool _finished: false

            x: startX
            y: startY
            width: startWidth
            height: startHeight
            radius: startRadius
            color: startColor
            border.color: startBorderColor
            border.width: startBorderWidth
            clip: true

            function launch() {
                if (!targetElement) {
                    finishImmediately()
                    return
                }
                _launched = true
                x = targetX
                y = targetY
                width = targetElement.width
                height = targetElement.height
                radius = targetElement.radius
                color = targetElement.color
                border.color = targetElement.borderColor
                border.width = targetElement.borderWidth
                settlePoll.restart()
            }

            function retarget(newTarget, nx, ny) {
                if (targetElement && targetElement !== newTarget)
                    targetElement._flying = false
                targetElement = newTarget
                if (!targetElement) {
                    finishImmediately()
                    return
                }
                targetElement._flying = true
                targetX = nx
                targetY = ny
                x = targetX
                y = targetY
                width = targetElement.width
                height = targetElement.height
                radius = targetElement.radius
                color = targetElement.color
                border.color = targetElement.borderColor
                border.width = targetElement.borderWidth
                settlePoll.restart()
            }

            function finishImmediately() {
                if (_finished)
                    return
                _finished = true
                settlePoll.stop()
                if (targetElement)
                    targetElement._flying = false
                if (scope._activeProxies[heroId] === proxy)
                    delete scope._activeProxies[heroId]
                proxy.destroy()
            }

            Behavior on x {
                enabled: proxy._launched && Theme.motionEnabled
                Spring { id: xSpring; preset: scope.springPreset }
            }
            Behavior on y {
                enabled: proxy._launched && Theme.motionEnabled
                Spring { id: ySpring; preset: scope.springPreset }
            }
            Behavior on width {
                enabled: proxy._launched && Theme.motionEnabled
                Spring { id: wSpring; preset: scope.springPreset }
            }
            Behavior on height {
                enabled: proxy._launched && Theme.motionEnabled
                Spring { id: hSpring; preset: scope.springPreset }
            }
            Behavior on radius {
                enabled: proxy._launched && Theme.motionEnabled
                Spring { preset: scope.springPreset }
            }
            Behavior on color {
                enabled: proxy._launched && Theme.motionEnabled
                ColorAnimation { duration: Theme.scaledDuration(200) }
            }

            Loader {
                anchors.fill: parent
                sourceComponent: proxy.targetElement && proxy.targetElement.contentDelegate
                    ? proxy.targetElement.contentDelegate
                    : proxy.startDelegate
            }

            Text {
                anchors.centerIn: parent
                width: Math.max(0, parent.width - 24)
                text: proxy.targetElement && proxy.targetElement.label.length > 0
                    ? proxy.targetElement.label
                    : proxy.startLabel
                color: proxy.targetElement ? proxy.targetElement.labelColor : proxy.startLabelColor
                font.pixelSize: 16
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                visible: text.length > 0 && !(proxy.targetElement && proxy.targetElement.contentDelegate) && !proxy.startDelegate
            }

            Timer {
                id: settlePoll
                interval: 16
                repeat: true
                onTriggered: {
                    if (!proxy.targetElement) {
                        proxy.finishImmediately()
                        return
                    }
                    var dx = Math.abs(proxy.x - proxy.targetX)
                    var dy = Math.abs(proxy.y - proxy.targetY)
                    var dw = Math.abs(proxy.width - proxy.targetElement.width)
                    var dh = Math.abs(proxy.height - proxy.targetElement.height)
                    if (dx < 0.75 && dy < 0.75 && dw < 0.75 && dh < 0.75
                        && !xSpring.running && !ySpring.running && !wSpring.running && !hSpring.running) {
                        proxy.finishImmediately()
                    }
                }
            }
        }
    }
}
