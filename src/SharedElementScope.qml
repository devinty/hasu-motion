pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: scope

    property string springPreset: "snappy"
    default property alias contentData: contentLayer.data

    property var _snapshots: ({})
    property var _snapshotOrder: []
    property var _pendingTargets: ({})
    property var _activeProxies: ({})
    property bool _flushScheduled: false
    readonly property int _maxSnapshots: 64

    function _touchSnapshotKey(heroId) {
        var idx = _snapshotOrder.indexOf(heroId)
        if (idx >= 0)
            _snapshotOrder.splice(idx, 1)
        _snapshotOrder.push(heroId)
        while (_snapshotOrder.length > _maxSnapshots) {
            var oldest = _snapshotOrder.shift()
            if (!_activeProxies[oldest])
                delete _snapshots[oldest]
        }
    }

    function clearSnapshots() {
        _snapshots = ({})
        _snapshotOrder = []
    }

    function recordDeactivated(heroId, element) {
        if (!heroId || !element)
            return
        // Preserve in-flight proxy state or previously valid snapshot during rapid flips.
        if (_activeProxies[heroId])
            return
        if (_pendingTargets[heroId] === element) {
            delete _pendingTargets[heroId]
            return
        }
        if (element.width <= 0 || element.height <= 0)
            return
        var pt = element.mapToItem(scope, 0, 0)
        if (!isFinite(pt.x) || !isFinite(pt.y))
            return
        _snapshots[heroId] = {
            owner: element,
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
        _touchSnapshotKey(heroId)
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

    function elementDestroyed(heroId, element) {
        if (!heroId)
            return
        clearPending(heroId, element)
        var snap = _snapshots[heroId]
        if (snap && snap.owner === element) {
            // Keep geometry/color snapshot for cross-view navigation, drop Component reference.
            snap.owner = null
            snap.contentDelegate = null
        }
        var active = _activeProxies[heroId]
        if (active && active.targetElement === element)
            active.finishImmediately()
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
        if (!Theme.motionEnabled || !scope.visible) {
            if (_activeProxies[heroId]) {
                _activeProxies[heroId].finishImmediately()
                delete _activeProxies[heroId]
            }
            target._flying = false
            return
        }

        if (!isFinite(target.width) || !isFinite(target.height) || target.width <= 0 || target.height <= 0) {
            target._flying = false
            return
        }

        var pt = target.mapToItem(scope, 0, 0)
        if (!isFinite(pt.x) || !isFinite(pt.y)) {
            target._flying = false
            return
        }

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
            startWidth: Math.max(1, isFinite(start.width) ? start.width : 1),
            startHeight: Math.max(1, isFinite(start.height) ? start.height : 1),
            startRadius: isFinite(start.radius) ? Math.max(0, start.radius) : 0,
            startColor: start.color,
            startBorderColor: start.borderColor,
            startBorderWidth: isFinite(start.borderWidth) ? Math.max(0, start.borderWidth) : 0,
            startLabel: start.label,
            startLabelColor: start.labelColor,
            startDelegate: start.contentDelegate,
            targetX: pt.x,
            targetY: pt.y,
            targetWidth: Math.max(1, target.width),
            targetHeight: Math.max(1, target.height)
        })
        if (proxy) {
            _activeProxies[heroId] = proxy
            proxy.launch()
        } else {
            target._flying = false
        }
    }

    onVisibleChanged: {
        if (!visible)
            finishAllFlights()
    }

    Component.onDestruction: {
        finishAllFlights()
        _pendingTargets = ({})
        clearSnapshots()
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
            property real targetWidth: 40
            property real targetHeight: 40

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

            function _applyTargetGeometry(nx, ny) {
                if (!targetElement)
                    return
                var tw = Math.max(1, isFinite(targetElement.width) ? targetElement.width : 1)
                var th = Math.max(1, isFinite(targetElement.height) ? targetElement.height : 1)
                targetX = nx
                targetY = ny
                targetWidth = tw
                targetHeight = th
                x = targetX
                y = targetY
                width = tw
                height = th
                radius = isFinite(targetElement.radius) ? Math.max(0, targetElement.radius) : 0
                color = targetElement.color
                border.color = targetElement.borderColor
                border.width = isFinite(targetElement.borderWidth) ? Math.max(0, targetElement.borderWidth) : 0
            }

            Component.onDestruction: {
                if (!_finished) {
                    _finished = true
                    if (targetElement)
                        targetElement._flying = false
                    if (scope._activeProxies[heroId] === proxy)
                        delete scope._activeProxies[heroId]
                }
            }

            function launch() {
                if (!targetElement) {
                    finishImmediately()
                    return
                }
                _launched = true
                _applyTargetGeometry(targetX, targetY)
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
                _applyTargetGeometry(nx, ny)
            }

            function finishImmediately() {
                if (_finished)
                    return
                _finished = true
                if (xSpring.running)
                    xSpring.complete()
                if (ySpring.running)
                    ySpring.complete()
                if (wSpring.running)
                    wSpring.complete()
                if (hSpring.running)
                    hSpring.complete()
                if (rSpring.running)
                    rSpring.complete()
                if (colorAnim.running)
                    colorAnim.complete()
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
                Spring { id: rSpring; preset: scope.springPreset }
            }
            Behavior on color {
                enabled: proxy._launched && Theme.motionEnabled
                ColorAnimation { id: colorAnim; duration: Theme.scaledDuration(200) }
            }

            Loader {
                anchors.fill: parent
                enabled: false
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

            FrameAnimation {
                running: proxy._launched && !proxy._finished && Theme.motionEnabled
                onTriggered: {
                    if (!proxy.targetElement) {
                        proxy.finishImmediately()
                        return
                    }
                    // Track live target position/size if layout moved or resized it mid-flight.
                    var livePt = proxy.targetElement.mapToItem(scope, 0, 0)
                    var liveW = Math.max(1, isFinite(proxy.targetElement.width) ? proxy.targetElement.width : 1)
                    var liveH = Math.max(1, isFinite(proxy.targetElement.height) ? proxy.targetElement.height : 1)
                    if (isFinite(livePt.x) && isFinite(livePt.y)) {
                        if (Math.abs(livePt.x - proxy.targetX) > 0.5) {
                            proxy.targetX = livePt.x
                            proxy.x = livePt.x
                        }
                        if (Math.abs(livePt.y - proxy.targetY) > 0.5) {
                            proxy.targetY = livePt.y
                            proxy.y = livePt.y
                        }
                    }
                    if (Math.abs(liveW - proxy.targetWidth) > 0.5) {
                        proxy.targetWidth = liveW
                        proxy.width = liveW
                    }
                    if (Math.abs(liveH - proxy.targetHeight) > 0.5) {
                        proxy.targetHeight = liveH
                        proxy.height = liveH
                    }

                    var dx = Math.abs(proxy.x - proxy.targetX)
                    var dy = Math.abs(proxy.y - proxy.targetY)
                    var dw = Math.abs(proxy.width - proxy.targetWidth)
                    var dh = Math.abs(proxy.height - proxy.targetHeight)
                    if (dx < 0.75 && dy < 0.75 && dw < 0.75 && dh < 0.75
                            && !xSpring.running && !ySpring.running && !wSpring.running && !hSpring.running
                            && !colorAnim.running) {
                        proxy.finishImmediately()
                    }
                }
            }
        }
    }
}
