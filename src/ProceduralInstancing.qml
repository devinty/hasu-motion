pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    // Generation & layout
    property int count: 36
    property int maxInstances: 512
    property int seed: 1337
    property string pattern: "grid" // "grid" | "radial" | "spiral" | "wave" | "scatter"
    property int columns: 0 // 0 = auto aspect-ratio fitted grid
    property real innerRadius: 0.18 // normalized 0..1 for "radial" | "spiral"
    property real outerRadius: 0.90 // normalized 0..1 for "radial" | "spiral"
    property bool staggerRows: false // brick/hex row offset for "grid"
    property real jitter: 0.0 // 0..1 deterministic spatial jitter
    property real padding: 16

    // Per-instance visual variation
    property real baseSize: 10
    property real sizeVariance: 0.35 // 0..1
    property real rotationVariance: 0 // 0..360 degrees
    property real minOpacity: 0.35 // 0..1
    property real maxOpacity: 0.95 // 0..1
    property var palette: [] // Empty = reactive Theme accent palette
    property string shape: "dot" // "dot" | "square" | "ring" | "diamond" | "pill" | "line" | "cross"
    property real strokeWidth: 1.5
    property real connectDistance: 0 // > 0 draws faint links between nearby instances (Canvas mode)
    property real connectOpacity: 0.28 // 0..1

    // Procedural animation (single shared FrameAnimation driver)
    property string animation: "float" // "none" | "float" | "pulse" | "orbit" | "wave"
    property real speed: 1.0
    property real amplitude: 10.0
    property bool paused: false

    // Optional interactive pointer force field
    property bool interactive: false
    property string pointerMode: "repel" // "repel" | "attract"
    property real pointerRadius: 110
    property real pointerStrength: 28

    // Optional custom QML delegate (null = built-in Canvas renderer)
    property Component delegate: null

    // Accessibility
    property string accessibleLabel: ""
    property string accessibleDescription: ""

    // Safe clamped mirrors (guard against NaN/Infinity and extreme inputs)
    readonly property int _safeMaxInstances: isFinite(maxInstances) ? Math.max(0, Math.min(1024, Math.floor(maxInstances))) : 512
    readonly property int safeCount: isFinite(count) ? Math.max(0, Math.min(_safeMaxInstances, Math.floor(count))) : 0
    readonly property int _safeSeed: isFinite(seed) ? (Math.floor(seed) | 0) : 0
    readonly property int _safeColumns: isFinite(columns) ? Math.max(0, Math.floor(columns)) : 0
    readonly property real _safeInnerRadius: isFinite(innerRadius) ? Math.max(0.0, Math.min(1.0, innerRadius)) : 0.18
    readonly property real _safeOuterRadius: isFinite(outerRadius) ? Math.max(_safeInnerRadius, Math.min(1.0, outerRadius)) : 0.90
    readonly property real _safeJitter: isFinite(jitter) ? Math.max(0.0, Math.min(1.0, jitter)) : 0.0
    readonly property real _safePadding: isFinite(padding) ? Math.max(0.0, padding) : 16.0
    readonly property real _safeBaseSize: isFinite(baseSize) ? Math.max(1.0, Math.min(256.0, baseSize)) : 10.0
    readonly property real _safeSizeVariance: isFinite(sizeVariance) ? Math.max(0.0, Math.min(1.0, sizeVariance)) : 0.35
    readonly property real _safeRotationVariance: isFinite(rotationVariance) ? Math.max(0.0, Math.min(360.0, rotationVariance)) : 0.0
    readonly property real _safeMinOpacity: isFinite(minOpacity) ? Math.max(0.0, Math.min(1.0, minOpacity)) : 0.35
    readonly property real _safeMaxOpacity: isFinite(maxOpacity) ? Math.max(_safeMinOpacity, Math.min(1.0, maxOpacity)) : 0.95
    readonly property real _safeStrokeWidth: isFinite(strokeWidth) ? Math.max(0.5, Math.min(12.0, strokeWidth)) : 1.5
    readonly property real _safeConnectDistance: isFinite(connectDistance) ? Math.max(0.0, Math.min(600.0, connectDistance)) : 0.0
    readonly property real _safeConnectOpacity: isFinite(connectOpacity) ? Math.max(0.0, Math.min(1.0, connectOpacity)) : 0.28
    readonly property real _safeSpeed: isFinite(speed) ? Math.max(0.0, Math.min(10.0, speed)) : 1.0
    readonly property real _safeAmplitude: isFinite(amplitude) ? Math.max(0.0, Math.min(200.0, amplitude)) : 10.0
    readonly property real _safePointerRadius: isFinite(pointerRadius) ? Math.max(1.0, Math.min(1000.0, pointerRadius)) : 110.0
    readonly property real _safePointerStrength: isFinite(pointerStrength) ? Math.max(0.0, Math.min(240.0, pointerStrength)) : 28.0

    readonly property bool usingDelegate: delegate !== null
    readonly property bool pointerActive: enabled && interactive && Theme.motionEnabled && _pointerInside
    readonly property bool animating: !paused
        && animation !== "none"
        && _safeSpeed > 0.0001
        && Theme.motionEnabled
        && visible
        && opacity > 0.001
        && safeCount > 0
        && width > 0
        && height > 0

    readonly property var activePalette: {
        if (Array.isArray(palette) && palette.length > 0)
            return palette
        return [Theme.accent, Theme.accentSecondary, Theme.accentTertiary]
    }

    // Read-only exposed animation clock for delegates & tests
    property real _time: 0.0
    readonly property real time: _time

    // Internal pointer tracking
    property bool _pointerInside: false
    property real _pointerX: width * 0.5
    property real _pointerY: height * 0.5
    property real _pointerInfluence: 0.0

    Behavior on _pointerInfluence {
        id: pointerBehavior
        enabled: Theme.motionEnabled
        Spring { id: pointerSpring; preset: "snappy" }
    }

    implicitWidth: 320
    implicitHeight: 200

    Accessible.role: Accessible.Graphic
    Accessible.name: accessibleLabel.length > 0
        ? accessibleLabel
        : qsTr("Procedural field (%1 instances)").arg(safeCount)
    Accessible.description: accessibleDescription

    // Mulberry32 deterministic PRNG returning floats in [0, 1).
    function _makeRng(seedValue) {
        var state = (seedValue | 0) >>> 0
        return function() {
            state = (state + 0x6D2B79F5) | 0
            var t = state
            t = Math.imul(t ^ (t >>> 15), t | 1)
            t ^= t + Math.imul(t ^ (t >>> 7), t | 61)
            return ((t ^ (t >>> 14)) >>> 0) / 4294967296.0
        }
    }

    function _clamp(v, lo, hi) {
        if (!isFinite(v))
            return lo
        return Math.max(lo, Math.min(hi, v))
    }

    function _toColor(entry) {
        if (entry === undefined || entry === null)
            return Theme.accent
        return entry
    }

    // Deterministic base instances — recomputed ONLY when layout/seed/count/bounds/palette change.
    readonly property var instances: {
        var n = safeCount
        var w = Math.max(0, width)
        var h = Math.max(0, height)
        if (n <= 0 || w <= 0 || h <= 0)
            return []

        var pad = Math.min(_safePadding, Math.min(w, h) * 0.45)
        var innerW = Math.max(1, w - pad * 2)
        var innerH = Math.max(1, h - pad * 2)
        var cx = w * 0.5
        var cy = h * 0.5
        var maxRad = Math.max(1, Math.min(innerW, innerH) * 0.5)
        var rng = _makeRng(_safeSeed)
        var pal = activePalette
        var pat = pattern
        var out = []

        var cols = 1
        var rows = 1
        if (pat === "grid") {
            if (_safeColumns > 0) {
                cols = Math.max(1, _safeColumns)
            } else {
                var aspect = innerW / innerH
                cols = Math.max(1, Math.ceil(Math.sqrt(n * aspect)))
            }
            rows = Math.max(1, Math.ceil(n / cols))
        }

        var goldenAngle = Math.PI * (3.0 - Math.sqrt(5.0))
        var cellW = cols > 1 ? innerW / (cols - 1) : 0
        var cellH = rows > 1 ? innerH / (rows - 1) : 0
        var jitterScaleX = pat === "grid" ? Math.min(innerW * 0.25, (cols > 1 ? cellW : innerW) * 0.48) : innerW * 0.08
        var jitterScaleY = pat === "grid" ? Math.min(innerH * 0.25, (rows > 1 ? cellH : innerH) * 0.48) : innerH * 0.08

        var ringCount = Math.max(1, Math.round(Math.sqrt(n / 3.0)))
        var waveRows = Math.max(1, Math.min(5, Math.round(Math.sqrt(n / 8.0))))

        for (var i = 0; i < n; ++i) {
            var norm = n > 1 ? i / (n - 1) : 0.5
            var bx = cx
            var by = cy
            var row = 0
            var col = 0
            var rRand1 = rng()
            var rRand2 = rng()
            var rRand3 = rng()
            var rRand4 = rng()
            var rRand5 = rng()
            var rRand6 = rng()

            if (pat === "radial") {
                if (ringCount <= 1 || n <= 6) {
                    var angleOnly = (i / Math.max(1, n)) * Math.PI * 2.0
                    var radOnly = maxRad * _safeOuterRadius
                    bx = cx + Math.cos(angleOnly) * radOnly
                    by = cy + Math.sin(angleOnly) * radOnly
                    row = 0
                    col = i
                } else {
                    var tRing = Math.floor(norm * ringCount)
                    if (tRing >= ringCount)
                        tRing = ringCount - 1
                    var startIdx = Math.floor(tRing * n / ringCount)
                    var endIdx = Math.floor((tRing + 1) * n / ringCount)
                    var inRing = Math.max(1, endIdx - startIdx)
                    var idxInRing = i - startIdx
                    var ringFrac = ringCount > 1 ? tRing / (ringCount - 1) : 1.0
                    var radius = maxRad * (_safeInnerRadius + (_safeOuterRadius - _safeInnerRadius) * ringFrac)
                    var angleOffset = (tRing % 2 === 1) ? (Math.PI / inRing) : 0.0
                    var theta = (idxInRing / inRing) * Math.PI * 2.0 + angleOffset
                    bx = cx + Math.cos(theta) * radius
                    by = cy + Math.sin(theta) * radius
                    row = tRing
                    col = idxInRing
                }
            } else if (pat === "spiral") {
                var frac = Math.sqrt((i + 0.5) / n)
                var sRadius = maxRad * (_safeInnerRadius + (_safeOuterRadius - _safeInnerRadius) * frac)
                var sAngle = i * goldenAngle
                bx = cx + Math.cos(sAngle) * sRadius
                by = cy + Math.sin(sAngle) * sRadius
                row = Math.floor(frac * 8)
                col = i
            } else if (pat === "wave") {
                var perRow = Math.max(1, Math.ceil(n / waveRows))
                row = Math.floor(i / perRow)
                col = i % perRow
                var actualInRow = (row === waveRows - 1) ? Math.max(1, n - row * perRow) : perRow
                var u = actualInRow > 1 ? col / (actualInRow - 1) : 0.5
                var v = waveRows > 1 ? row / (waveRows - 1) : 0.5
                var phaseWave = u * Math.PI * 2.0 + row * 0.85
                var bandAmp = innerH * (waveRows > 1 ? 0.14 : 0.28)
                bx = pad + u * innerW
                by = pad + v * innerH + Math.sin(phaseWave) * bandAmp
            } else if (pat === "scatter") {
                bx = pad + rRand1 * innerW
                by = pad + rRand2 * innerH
                row = Math.floor(rRand2 * 8)
                col = Math.floor(rRand1 * 8)
            } else {
                // "grid"
                row = Math.floor(i / cols)
                col = i % cols
                var gx = cols > 1 ? pad + col * cellW : cx
                var gy = rows > 1 ? pad + row * cellH : cy
                if (staggerRows && (row % 2 === 1) && cols > 1) {
                    gx += cellW * 0.5
                    if (gx > w - pad)
                        gx -= innerW
                }
                bx = gx
                by = gy
            }

            if (_safeJitter > 0.0) {
                bx += (rRand3 * 2.0 - 1.0) * _safeJitter * jitterScaleX
                by += (rRand4 * 2.0 - 1.0) * _safeJitter * jitterScaleY
            }

            bx = _clamp(bx, 0, w)
            by = _clamp(by, 0, h)

            var sizeFactor = 1.0 + (rRand5 * 2.0 - 1.0) * _safeSizeVariance
            var sz = Math.max(1.0, _safeBaseSize * sizeFactor)
            var rot = (rRand6 * 2.0 - 1.0) * _safeRotationVariance
            var op = _safeMinOpacity + (_safeMaxOpacity - _safeMinOpacity) * rRand5
            var phase = rRand1 * Math.PI * 2.0
            var colorIdx = Math.floor(rRand6 * pal.length) % pal.length
            var colVal = _toColor(pal[colorIdx])

            out.push({
                index: i,
                count: n,
                normalizedIndex: norm,
                row: row,
                col: col,
                baseX: bx,
                baseY: by,
                x: bx,
                y: by,
                size: sz,
                scale: 1.0,
                rotation: rot,
                baseRotation: rot,
                opacity: op,
                baseOpacity: op,
                phase: phase,
                color: colVal
            })
        }
        return out
    }

    function _evaluate(item, t, ptrActive, ptrInf, ptrX, ptrY) {
        if (!item)
            return null
        var x = item.baseX
        var y = item.baseY
        var scale = 1.0
        var rotation = item.baseRotation
        var opacity = item.baseOpacity

        var motionScale = Theme.motionEnabled ? Math.min(1.5, Theme.effectiveIntensity) : 0.0
        var amp = _safeAmplitude * motionScale
        var ph = item.phase
        var anim = animation

        if (motionScale > 0.001 && anim !== "none") {
            if (anim === "float") {
                x += Math.sin(t * 0.9 + ph) * amp * 0.55
                y += Math.cos(t * 0.7 + ph * 1.3) * amp * 0.85
                rotation += Math.sin(t * 0.45 + ph) * 8.0 * motionScale
            } else if (anim === "pulse") {
                var pWave = 0.5 + 0.5 * Math.sin(t * 1.8 + ph)
                scale = 0.78 + 0.44 * pWave * motionScale + (1.0 - motionScale) * 0.22
                opacity = _clamp(item.baseOpacity * (0.65 + 0.35 * pWave), 0.0, 1.0)
            } else if (anim === "orbit") {
                x += Math.cos(t * 1.15 + ph) * amp * 0.9
                y += Math.sin(t * 1.15 + ph) * amp * 0.9
                rotation += Math.sin(t * 1.15 + ph) * 14.0 * motionScale
            } else if (anim === "wave") {
                var wPhase = t * 1.7 + item.normalizedIndex * Math.PI * 3.0
                y += Math.sin(wPhase) * amp
                scale = 0.86 + 0.26 * (0.5 + 0.5 * Math.cos(wPhase))
            }
        }

        if (ptrInf > 0.001 && _safePointerStrength > 0.001 && _safePointerRadius > 0.0) {
            var dx = x - ptrX
            var dy = y - ptrY
            var distSq = dx * dx + dy * dy
            var rad = _safePointerRadius
            if (distSq < rad * rad) {
                var dist = Math.sqrt(distSq)
                var falloff = 1.0 - dist / rad
                var push = falloff * falloff * _safePointerStrength * ptrInf
                var dir = pointerMode === "attract" ? -1.0 : 1.0
                if (dist > 0.001) {
                    x += (dx / dist) * push * dir
                    y += (dy / dist) * push * dir
                } else {
                    x += Math.cos(ph) * push * dir
                    y += Math.sin(ph) * push * dir
                }
                scale += falloff * 0.22 * ptrInf
            }
        }

        // Keep coordinates strictly inside container bounds
        x = _clamp(x, 0, Math.max(0, width))
        y = _clamp(y, 0, Math.max(0, height))

        return {
            index: item.index,
            count: item.count,
            normalizedIndex: item.normalizedIndex,
            row: item.row,
            col: item.col,
            baseX: item.baseX,
            baseY: item.baseY,
            x: x,
            y: y,
            size: item.size,
            scale: scale,
            rotation: rotation,
            opacity: opacity,
            phase: item.phase,
            color: item.color
        }
    }

    function sampleInstance(index) {
        var arr = instances
        if (!Array.isArray(arr) || index < 0 || index >= arr.length)
            return null
        return _evaluate(arr[index], _time, pointerActive, _pointerInfluence, _pointerX, _pointerY)
    }

    function reseed(nextSeed) {
        if (typeof nextSeed === "number" && isFinite(nextSeed)) {
            seed = Math.floor(nextSeed) | 0
            return
        }
        // Deterministic advance using Mulberry32 mixing
        var s = (_safeSeed + 0x9E3779B9) | 0
        s = Math.imul(s ^ (s >>> 16), 0x85EBCA6B)
        s = Math.imul(s ^ (s >>> 13), 0xC2B2AE35)
        seed = (s ^ (s >>> 16)) | 0
    }

    function reset() {
        pointerBehavior.enabled = false
        if (pointerSpring.running)
            pointerSpring.complete()
        _time = 0.0
        _pointerInside = false
        _pointerInfluence = 0.0
        pointerBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
        if (!usingDelegate)
            canvas.requestPaint()
    }

    onPointerActiveChanged: {
        _pointerInfluence = pointerActive ? 1.0 : 0.0
        if (!pointerActive && pointerSpring.running)
            pointerSpring.complete()
        if (!usingDelegate)
            canvas.requestPaint()
    }

    onInstancesChanged: {
        if (!usingDelegate)
            canvas.requestPaint()
    }
    onShapeChanged: { if (!usingDelegate) canvas.requestPaint() }
    onStrokeWidthChanged: { if (!usingDelegate) canvas.requestPaint() }
    onConnectDistanceChanged: { if (!usingDelegate) canvas.requestPaint() }
    onConnectOpacityChanged: { if (!usingDelegate) canvas.requestPaint() }
    onAnimationChanged: { if (!usingDelegate) canvas.requestPaint() }
    onAmplitudeChanged: { if (!usingDelegate) canvas.requestPaint() }
    onPointerModeChanged: { if (!usingDelegate) canvas.requestPaint() }
    onPointerRadiusChanged: { if (!usingDelegate) canvas.requestPaint() }
    onPointerStrengthChanged: { if (!usingDelegate) canvas.requestPaint() }
    on_TimeChanged: { if (!usingDelegate) canvas.requestPaint() }
    on_PointerXChanged: { if (!usingDelegate && _pointerInfluence > 0.001) canvas.requestPaint() }
    on_PointerYChanged: { if (!usingDelegate && _pointerInfluence > 0.001) canvas.requestPaint() }
    on_PointerInfluenceChanged: { if (!usingDelegate) canvas.requestPaint() }
    onUsingDelegateChanged: {
        if (!usingDelegate)
            canvas.requestPaint()
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                pointerBehavior.enabled = false
                if (pointerSpring.running)
                    pointerSpring.complete()
                root._time = 0.0
                root._pointerInfluence = 0.0
                pointerBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
            }
            if (!root.usingDelegate)
                canvas.requestPaint()
        }
        function onEffectiveIntensityChanged() {
            if (!root.usingDelegate)
                canvas.requestPaint()
        }
    }

    Component.onCompleted: {
        if (!usingDelegate)
            canvas.requestPaint()
    }

    // Single shared frame driver (zero per-instance timers)
    FrameAnimation {
        running: root.animating
        onTriggered: {
            var dt = Math.min(Math.max(0.0, frameTime), 0.05)
            var period = 200.0 * Math.PI
            var next = root._time + dt * root._safeSpeed * (0.4 + 0.6 * Theme.effectiveIntensity)
            root._time = ((next % period) + period) % period
        }
    }

    HoverHandler {
        id: pointerHandler
        enabled: root.enabled && root.interactive && Theme.motionEnabled
        onPointChanged: {
            if (!hovered)
                return
            root._pointerX = root._clamp(point.position.x, 0, Math.max(0, root.width))
            root._pointerY = root._clamp(point.position.y, 0, Math.max(0, root.height))
            root._pointerInside = true
        }
        onHoveredChanged: {
            if (hovered) {
                root._pointerX = root._clamp(point.position.x, 0, Math.max(0, root.width))
                root._pointerY = root._clamp(point.position.y, 0, Math.max(0, root.height))
            }
            root._pointerInside = hovered
        }
    }

    // Fast zero-QObject built-in renderer
    Canvas {
        id: canvas
        anchors.fill: parent
        visible: !root.usingDelegate
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            var arr = root.instances
            if (w <= 0 || h <= 0 || !Array.isArray(arr) || arr.length === 0)
                return

            var n = arr.length
            var t = root._time
            var pAct = root.pointerActive
            var pInf = root._pointerInfluence
            var pX = root._pointerX
            var pY = root._pointerY
            var evaluated = new Array(n)
            for (var i = 0; i < n; ++i)
                evaluated[i] = root._evaluate(arr[i], t, pAct, pInf, pX, pY)

            // Optional constellation connections (bounded pairwise check)
            var connDist = root._safeConnectDistance
            var connOp = root._safeConnectOpacity
            if (connDist > 1.0 && connOp > 0.005 && n > 1) {
                var connLimit = Math.min(n, 128)
                var distSqMax = connDist * connDist
                ctx.lineWidth = Math.max(0.75, root._safeStrokeWidth * 0.65)
                var lineBase = Theme.outlineStrong
                ctx.strokeStyle = Qt.rgba(lineBase.r, lineBase.g, lineBase.b, 1.0)
                for (var a = 0; a < connLimit; ++a) {
                    var ea = evaluated[a]
                    for (var b = a + 1; b < connLimit; ++b) {
                        var eb = evaluated[b]
                        var dx = ea.x - eb.x
                        var dy = ea.y - eb.y
                        var dSq = dx * dx + dy * dy
                        if (dSq <= distSqMax) {
                            var alpha = connOp * (1.0 - Math.sqrt(dSq) / connDist) * Math.min(ea.opacity, eb.opacity)
                            if (alpha > 0.01) {
                                ctx.globalAlpha = alpha
                                ctx.beginPath()
                                ctx.moveTo(ea.x, ea.y)
                                ctx.lineTo(eb.x, eb.y)
                                ctx.stroke()
                            }
                        }
                    }
                }
            }

            // Draw instances
            var sh = root.shape
            var sw = root._safeStrokeWidth
            var twoPi = Math.PI * 2.0
            for (var k = 0; k < n; ++k) {
                var inst = evaluated[k]
                if (!inst || inst.opacity <= 0.005)
                    continue
                var s = inst.size * inst.scale
                if (s <= 0.25)
                    continue
                var half = s * 0.5
                ctx.save()
                ctx.globalAlpha = inst.opacity
                ctx.translate(inst.x, inst.y)
                if (Math.abs(inst.rotation) > 0.01)
                    ctx.rotate(inst.rotation * Math.PI / 180.0)

                if (sh === "square") {
                    ctx.fillStyle = inst.color
                    ctx.fillRect(-half, -half, s, s)
                } else if (sh === "ring") {
                    ctx.strokeStyle = inst.color
                    ctx.lineWidth = sw
                    ctx.beginPath()
                    ctx.arc(0, 0, Math.max(0.5, half - sw * 0.5), 0, twoPi)
                    ctx.stroke()
                } else if (sh === "diamond") {
                    ctx.fillStyle = inst.color
                    ctx.beginPath()
                    ctx.moveTo(0, -half)
                    ctx.lineTo(half, 0)
                    ctx.lineTo(0, half)
                    ctx.lineTo(-half, 0)
                    ctx.closePath()
                    ctx.fill()
                } else if (sh === "pill") {
                    var pw = s * 1.65
                    var ph = Math.max(2.0, s * 0.62)
                    var pr = ph * 0.5
                    ctx.fillStyle = inst.color
                    ctx.beginPath()
                    ctx.roundedRect(-pw * 0.5, -ph * 0.5, pw, ph, pr, pr)
                    ctx.fill()
                } else if (sh === "line") {
                    ctx.strokeStyle = inst.color
                    ctx.lineWidth = sw
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.moveTo(-half * 1.35, 0)
                    ctx.lineTo(half * 1.35, 0)
                    ctx.stroke()
                } else if (sh === "cross") {
                    ctx.strokeStyle = inst.color
                    ctx.lineWidth = sw
                    ctx.lineCap = "round"
                    ctx.beginPath()
                    ctx.moveTo(-half, 0)
                    ctx.lineTo(half, 0)
                    ctx.moveTo(0, -half)
                    ctx.lineTo(0, half)
                    ctx.stroke()
                } else {
                    // "dot"
                    ctx.fillStyle = inst.color
                    ctx.beginPath()
                    ctx.arc(0, 0, half, 0, twoPi)
                    ctx.fill()
                }
                ctx.restore()
            }
        }
    }

    // Custom declarative QML delegate renderer (stable model — zero delegate churn during animation)
    Item {
        id: delegateLayer
        anchors.fill: parent
        visible: root.usingDelegate

        Repeater {
            model: root.usingDelegate ? root.instances : []
            delegate: root.delegate
        }
    }
}
