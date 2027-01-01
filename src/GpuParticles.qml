pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property int count: 42 // 1..96
    property int seed: 2027
    property string emitter: "ambient" // "ambient" | "fountain" | "burst" | "vortex"
    property string shape: "glow" // "glow" | "dot" | "spark" | "diamond"
    property color startColor: Theme.accent
    property color endColor: Theme.accentSecondary
    property real particleSize: 10.0 // 2..48 px
    property real lifetime: 3.2 // 0.4..12 s
    property real speed: 1.0 // 0..10
    property real intensity: 0.90 // 0..1
    property real gravity: 110.0 // -400..400 px/s^2
    property real spread: 0.65 // 0.05..1.0
    property real turbulence: 0.25 // 0..1
    property bool additive: true
    property real cornerRadius: Theme.cornerLarge
    property bool interactive: true
    property bool running: true
    property bool paused: false
    property string accessibleLabel: ""

    // Safe clamped mirrors
    readonly property int safeCount: isFinite(count) ? Math.max(0, Math.min(96, Math.round(count))) : 42
    readonly property int _safeSeed: isFinite(seed) ? (Math.floor(seed) | 0) : 2027
    readonly property real safeSize: isFinite(particleSize) ? Math.max(2.0, Math.min(48.0, particleSize)) : 10.0
    readonly property real safeLifetime: isFinite(lifetime) ? Math.max(0.4, Math.min(12.0, lifetime)) : 3.2
    readonly property real safeSpeed: isFinite(speed) ? Math.max(0.0, Math.min(10.0, speed)) : 1.0
    readonly property real safeIntensity: isFinite(intensity) ? Math.max(0.0, Math.min(1.0, intensity)) : 0.90
    readonly property real safeGravity: isFinite(gravity) ? Math.max(-400.0, Math.min(400.0, gravity)) : 110.0
    readonly property real safeSpread: isFinite(spread) ? Math.max(0.05, Math.min(1.0, spread)) : 0.65
    readonly property real safeTurbulence: isFinite(turbulence) ? Math.max(0.0, Math.min(1.0, turbulence)) : 0.25
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0.0, cornerRadius) : 0.0

    readonly property int _emitterInt: {
        switch (emitter) {
        case "fountain":
            return 1
        case "burst":
            return 2
        case "vortex":
            return 3
        case "ambient":
        default:
            return 0
        }
    }
    readonly property int _shapeInt: {
        switch (shape) {
        case "dot":
            return 1
        case "spark":
            return 2
        case "diamond":
            return 3
        case "glow":
        default:
            return 0
        }
    }

    readonly property bool shaderSupported: GraphicsInfo.api !== GraphicsInfo.Software
        && GraphicsInfo.api !== GraphicsInfo.Null
        && GraphicsInfo.api !== GraphicsInfo.NullRhi
        && GraphicsInfo.api !== GraphicsInfo.Unknown

    property bool _shaderError: false
    readonly property bool shaderActive: shaderLoader.active
        && shaderLoader.status === Loader.Ready
        && shaderLoader.item !== null
        && !_shaderError

    property real _time: 0.0
    readonly property real time: _time
    property bool _pointerInside: false
    property real _pointerX: 0.5
    property real _pointerY: 0.5
    property real _pointerInfluence: 0.0

    readonly property bool pointerActive: enabled && interactive && Theme.motionEnabled && _pointerInside
    readonly property bool animating: running
        && !paused
        && safeCount > 0
        && safeSpeed > 0.0001
        && safeIntensity > 0.001
        && Theme.motionEnabled
        && visible
        && opacity > 0.001
        && width > 0
        && height > 0

    Behavior on _pointerInfluence {
        id: ptrBehavior
        enabled: Theme.motionEnabled
        Spring { id: ptrSpring; preset: "gentle" }
    }
    Behavior on _pointerX {
        enabled: Theme.motionEnabled
        Spring { preset: "gentle" }
    }
    Behavior on _pointerY {
        enabled: Theme.motionEnabled
        Spring { preset: "gentle" }
    }

    implicitWidth: 320
    implicitHeight: 200

    Accessible.role: Accessible.Graphic
    Accessible.name: accessibleLabel.length > 0
        ? accessibleLabel
        : qsTr("GPU particles (%1, %2)").arg(emitter).arg(safeCount)

    function _hash12(n, s) {
        var x = (n * 0.1031 * 0.1030)
        var y = (s * 0.0973 * 0.0973)
        x = x - Math.floor(x)
        y = y - Math.floor(y)
        var d = x * (y + 33.33) + y * (x + 33.33)
        x += d
        y += d
        var v = (x + y) * x
        return v - Math.floor(v)
    }

    function _fract(v) {
        return v - Math.floor(v)
    }

    // Analytical CPU twin matching assets/particles.frag for introspection, tests & software fallback
    function sampleParticle(index) {
        if (!isFinite(index) || index < 0 || index >= safeCount)
            return null
        var w = Math.max(1, width)
        var h = Math.max(1, height)
        var fi = Math.floor(index) + 1.0
        var r0 = _hash12(fi * 1.13, _safeSeed)
        var r1 = _hash12(fi * 2.37, _safeSeed + 17.0)
        var r2 = _hash12(fi * 3.71, _safeSeed + 31.0)
        var r3 = _hash12(fi * 5.09, _safeSeed + 53.0)

        var pLife = safeLifetime * (0.65 + 0.70 * r2)
        var age = _fract((_time / pLife) + r0)
        var ageSec = age * pLife
        var minDim = Math.min(w, h)
        var ox = w * 0.5 + (_pointerX * w - w * 0.5) * _pointerInfluence * 0.85
        var oy = h * 0.5 + (_pointerY * h - h * 0.5) * _pointerInfluence * 0.85
        var px = ox
        var py = oy

        if (_emitterInt === 3) {
            var baseAngle = r1 * Math.PI * 2.0
            var maxRad = minDim * (0.28 + 0.42 * safeSpread)
            var rad = maxRad * (1.0 - age * 0.88) * (0.45 + 0.55 * r3)
            var ang = baseAngle + ageSec * (1.8 + 1.6 * r2) + (1.0 - rad / Math.max(1.0, maxRad)) * 2.2
            px = ox + Math.cos(ang) * rad
            py = oy + Math.sin(ang) * rad
        } else if (_emitterInt === 2) {
            var bAng = r1 * Math.PI * 2.0
            var spd = (minDim * (0.18 + 0.48 * safeSpread)) * (0.4 + 0.9 * r3) / Math.max(0.5, safeLifetime * 0.55)
            px = ox + Math.cos(bAng) * spd * ageSec
            py = oy + Math.sin(bAng) * spd * ageSec + 0.5 * safeGravity * ageSec * ageSec * 0.55
        } else if (_emitterInt === 1) {
            var xOff = (r1 - 0.5) * w * 0.16 * safeSpread
            var startX = (w * 0.5 + (_pointerX * w - w * 0.5) * _pointerInfluence * 0.75) + xOff
            var startY = h * 0.92
            var vx = (r1 - 0.5) * w * (0.45 + 0.75 * safeSpread)
            var vy = -(minDim * (0.58 + 0.55 * r3)) / Math.max(0.5, safeLifetime * 0.52)
            px = startX + vx * ageSec
            py = startY + vy * ageSec + 0.5 * safeGravity * ageSec * ageSec
        } else {
            var driftX = Math.sin(_time * (0.45 + 0.65 * r2) + r3 * Math.PI * 2.0) * (18.0 + 36.0 * safeSpread)
            var rawY = -((_time * (12.0 + 28.0 * r3) + r2 * h) % (h + 40.0)) + 20.0 + r1 * h
            var spanY = h + 24.0
            px = r0 * w + driftX
            py = (((rawY % spanY) + spanY) % spanY) - 12.0
        }

        if (safeTurbulence > 0.001) {
            px += Math.sin(ageSec * 2.7 + r2 * Math.PI * 2.0) * 16.0 * safeTurbulence
            py += Math.cos(ageSec * 2.2 + r1 * Math.PI * 2.0) * 12.0 * safeTurbulence
        }

        var size = safeSize * (0.45 + 0.90 * r3) * (_emitterInt === 0 ? 1.0 : (1.15 - 0.55 * age))
        var env = (_emitterInt === 0)
            ? (0.55 + 0.45 * Math.sin(_time * (1.1 + r2) + r0 * Math.PI * 2.0))
            : (Math.min(1.0, age / 0.14) * (age <= 0.55 ? 1.0 : Math.max(0.0, 1.0 - (age - 0.55) / 0.45)))

        return {
            index: Math.floor(index),
            x: px,
            y: py,
            size: Math.max(1.0, size),
            age: age,
            opacity: Math.max(0.0, Math.min(1.0, env * safeIntensity)),
            color: Qt.tint(
                Qt.rgba(startColor.r, startColor.g, startColor.b, 1.0),
                Qt.rgba(endColor.r, endColor.g, endColor.b, _emitterInt === 0 ? r2 : age)
            )
        }
    }

    function restart() {
        _time = 0.0
    }

    function reseed(nextSeed) {
        if (typeof nextSeed === "number" && isFinite(nextSeed)) {
            seed = Math.floor(nextSeed) | 0
            return
        }
        var s = (_safeSeed + 0x9E3779B9) | 0
        s = Math.imul(s ^ (s >>> 16), 0x85EBCA6B)
        s = Math.imul(s ^ (s >>> 13), 0xC2B2AE35)
        seed = (s ^ (s >>> 16)) | 0
    }

    onPointerActiveChanged: {
        if (!pointerActive) {
            ptrBehavior.enabled = false
            if (ptrSpring.running)
                ptrSpring.complete()
            _pointerInfluence = 0.0
            _pointerX = 0.5
            _pointerY = 0.5
            ptrBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
        } else {
            _pointerInfluence = 1.0
        }
    }

    FrameAnimation {
        running: root.animating
        onTriggered: {
            var dt = Math.min(Math.max(0.0, frameTime), 0.05)
            root._time += dt * root.safeSpeed * (0.4 + 0.6 * Theme.effectiveIntensity)
            if (root._time > 3600.0)
                root._time = root._time % 3600.0
        }
    }

    HoverHandler {
        enabled: root.enabled && root.interactive && Theme.motionEnabled
        onPointChanged: {
            if (!hovered || root.width <= 0 || root.height <= 0)
                return
            root._pointerX = Math.max(0.0, Math.min(1.0, point.position.x / root.width))
            root._pointerY = Math.max(0.0, Math.min(1.0, point.position.y / root.height))
            root._pointerInside = true
        }
        onHoveredChanged: {
            if (hovered && root.width > 0 && root.height > 0) {
                root._pointerX = Math.max(0.0, Math.min(1.0, point.position.x / root.width))
                root._pointerY = Math.max(0.0, Math.min(1.0, point.position.y / root.height))
            }
            root._pointerInside = hovered
        }
    }

    // GPU single-draw-call shader path
    Loader {
        id: shaderLoader
        anchors.fill: parent
        active: root.shaderSupported
        onActiveChanged: {
            if (!active)
                root._shaderError = false
        }
        sourceComponent: ShaderEffect {
            id: fx
            property color uStartColor: root.startColor
            property color uEndColor: root.endColor
            property vector4d uParams0: Qt.vector4d(root._time, root.safeCount, root._safeSeed, root.safeLifetime)
            property vector4d uParams1: Qt.vector4d(root._emitterInt, root._shapeInt, root.safeSize, root.safeIntensity)
            property vector4d uParams2: Qt.vector4d(root.safeGravity, root.safeSpread, root.safeTurbulence, root._safeRadius)
            property vector4d uSize: Qt.vector4d(Math.max(1, root.width), Math.max(1, root.height), root._pointerX, root._pointerY)
            property vector4d uPtr: Qt.vector4d(root._pointerInfluence, root.additive ? 1.0 : 0.0, 0.0, 0.0)
            fragmentShader: "qrc:/hasu/motion/particles.frag.qsb"
            onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
            Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
        }
    }

    // Software fallback: bounded pure Qt Quick particle motes using exact analytical sampleParticle()
    Rectangle {
        id: softwareFallback
        anchors.fill: parent
        visible: !root.shaderActive
        color: "transparent"
        radius: root._safeRadius
        clip: true

        Repeater {
            model: !root.shaderActive ? Math.min(28, root.safeCount) : 0
            delegate: Rectangle {
                required property int index
                readonly property var p: root.sampleParticle(index)
                readonly property real sz: p ? p.size * (root._shapeInt === 0 ? 1.55 : 1.0) : 0
                visible: p !== null && p.opacity > 0.01
                width: root._shapeInt === 2 ? sz * 1.9 : sz
                height: root._shapeInt === 2 ? Math.max(2, sz * 0.42) : sz
                radius: root._shapeInt === 3 ? 2 : Math.min(width, height) * 0.5
                rotation: root._shapeInt === 3 ? 45 : 0
                x: p ? p.x - width * 0.5 : 0
                y: p ? p.y - height * 0.5 : 0
                color: p ? p.color : root.startColor
                opacity: p ? p.opacity * (root._shapeInt === 0 ? 0.65 : 0.92) : 0
            }
        }
    }
}
