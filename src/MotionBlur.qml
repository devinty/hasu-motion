pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property Item sourceItem: null
    property string mode: "directional" // "directional" | "radial" | "spin"
    property real velocityX: 0.0 // px/frame-scaled velocity (-2000..2000)
    property real velocityY: 0.0 // px/frame-scaled velocity (-2000..2000)
    property real strength: 0.65 // 0..1 shutter blur factor
    property real maxBlurPx: 32.0 // 0..96 px clamp
    property real centerX: 0.5 // 0..1 focal point for radial / spin
    property real centerY: 0.5 // 0..1 focal point for radial / spin
    property int samples: 11 // 3..25
    property bool centered: true // true = symmetric shutter, false = trailing smear
    property bool autoTrackSource: true // automatically tracks sourceItem.x/y motion
    property real velocityScale: 1.0 // 0..4 multiplier
    property bool enabledBlur: true
    property real cornerRadius: Theme.cornerMedium
    property string accessibleLabel: ""

    // Safe clamped mirrors
    readonly property real safeVelocityX: isFinite(velocityX) ? Math.max(-2000.0, Math.min(2000.0, velocityX)) : 0.0
    readonly property real safeVelocityY: isFinite(velocityY) ? Math.max(-2000.0, Math.min(2000.0, velocityY)) : 0.0
    readonly property real safeStrength: isFinite(strength) ? Math.max(0.0, Math.min(1.0, strength)) : 0.65
    readonly property real safeMaxBlurPx: isFinite(maxBlurPx) ? Math.max(0.0, Math.min(96.0, maxBlurPx)) : 32.0
    readonly property real safeCenterX: isFinite(centerX) ? Math.max(0.0, Math.min(1.0, centerX)) : 0.5
    readonly property real safeCenterY: isFinite(centerY) ? Math.max(0.0, Math.min(1.0, centerY)) : 0.5
    readonly property int safeSamples: isFinite(samples) ? Math.max(3, Math.min(25, Math.round(samples))) : 11
    readonly property real safeVelocityScale: isFinite(velocityScale) ? Math.max(0.0, Math.min(4.0, velocityScale)) : 1.0
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0.0, cornerRadius) : 0.0

    readonly property int _modeInt: mode === "spin" ? 2 : (mode === "radial" ? 1 : 0)

    // Self-reference guard prevents recursive ShaderEffectSource capture loops
    readonly property Item _validSource: (sourceItem !== null && sourceItem !== root) ? sourceItem : null
    readonly property bool hasSource: _validSource !== null

    readonly property bool shaderSupported: GraphicsInfo.api !== GraphicsInfo.Software
        && GraphicsInfo.api !== GraphicsInfo.Null
        && GraphicsInfo.api !== GraphicsInfo.NullRhi
        && GraphicsInfo.api !== GraphicsInfo.Unknown

    property bool _shaderError: false
    readonly property bool shaderActive: shaderLoader.active
        && shaderLoader.status === Loader.Ready
        && shaderLoader.item !== null
        && !_shaderError

    // Auto-tracked source velocity (decays cleanly to 0; zero idle CPU when stationary)
    property real _lastSrcX: 0.0
    property real _lastSrcY: 0.0
    property bool _srcPosInitialized: false
    property real _autoVelX: 0.0
    property real _autoVelY: 0.0

    readonly property bool trackingActive: autoTrackSource
        && hasSource
        && enabledBlur
        && Theme.motionEnabled
        && visible
        && opacity > 0.001
        && (Math.abs(_autoVelX) > 0.1 || Math.abs(_autoVelY) > 0.1)

    readonly property point effectiveVelocity: {
        if (!enabledBlur || !Theme.motionEnabled || safeStrength <= 0.001 || safeMaxBlurPx <= 0.05)
            return Qt.point(0.0, 0.0)
        var intensity = Math.min(1.5, Theme.effectiveIntensity)
        var vx = (safeVelocityX + (autoTrackSource ? _autoVelX : 0.0)) * safeVelocityScale * intensity
        var vy = (safeVelocityY + (autoTrackSource ? _autoVelY : 0.0)) * safeVelocityScale * intensity
        return Qt.point(vx, vy)
    }

    readonly property real effectiveBlurPx: {
        if (!enabledBlur || !Theme.motionEnabled || safeStrength <= 0.001 || safeMaxBlurPx <= 0.05)
            return 0.0
        if (_modeInt !== 0)
            return safeMaxBlurPx * safeStrength
        var mag = Math.sqrt(effectiveVelocity.x * effectiveVelocity.x + effectiveVelocity.y * effectiveVelocity.y) * safeStrength
        return Math.min(safeMaxBlurPx, mag)
    }

    implicitWidth: 240
    implicitHeight: 140

    Accessible.role: Accessible.Graphic
    Accessible.name: accessibleLabel.length > 0 ? accessibleLabel : qsTr("Motion blur surface (%1)").arg(mode)

    // Analytical CPU twin of per-pixel blur vector in assets/motionblur.frag
    function evaluateBlurVector(normX, normY) {
        if (!enabledBlur || !Theme.motionEnabled || safeStrength <= 0.001 || safeMaxBlurPx <= 0.05)
            return { dx: 0.0, dy: 0.0, magnitudePx: 0.0 }
        var u = isFinite(normX) ? Math.max(0.0, Math.min(1.0, normX)) : 0.5
        var v = isFinite(normY) ? Math.max(0.0, Math.min(1.0, normY)) : 0.5
        var dx = 0.0
        var dy = 0.0
        if (_modeInt === 2) {
            var sx = u - safeCenterX
            var sy = v - safeCenterY
            var sDist = Math.sqrt(sx * sx + sy * sy)
            var sMag = Math.min(safeMaxBlurPx, safeMaxBlurPx * safeStrength * sDist * 2.4)
            if (sDist > 0.0001) {
                dx = (-sy / sDist) * sMag
                dy = (sx / sDist) * sMag
            }
        } else if (_modeInt === 1) {
            var rx = u - safeCenterX
            var ry = v - safeCenterY
            var rDist = Math.sqrt(rx * rx + ry * ry)
            var rMag = Math.min(safeMaxBlurPx, safeMaxBlurPx * safeStrength * rDist * 2.2)
            if (rDist > 0.0001) {
                dx = (rx / rDist) * rMag
                dy = (ry / rDist) * rMag
            }
        } else {
            var vx = effectiveVelocity.x * safeStrength
            var vy = effectiveVelocity.y * safeStrength
            var vLen = Math.sqrt(vx * vx + vy * vy)
            if (vLen > safeMaxBlurPx && vLen > 0.0001) {
                dx = (vx / vLen) * safeMaxBlurPx
                dy = (vy / vLen) * safeMaxBlurPx
            } else {
                dx = vx
                dy = vy
            }
        }
        return {
            dx: dx,
            dy: dy,
            magnitudePx: Math.sqrt(dx * dx + dy * dy)
        }
    }

    function _sampleSourcePosition() {
        if (!_validSource || !autoTrackSource || !Theme.motionEnabled || !enabledBlur)
            return
        var nx = isFinite(_validSource.x) ? _validSource.x : 0.0
        var ny = isFinite(_validSource.y) ? _validSource.y : 0.0
        if (!_srcPosInitialized) {
            _lastSrcX = nx
            _lastSrcY = ny
            _srcPosInitialized = true
            return
        }
        var dx = nx - _lastSrcX
        var dy = ny - _lastSrcY
        _lastSrcX = nx
        _lastSrcY = ny
        if (Math.abs(dx) > 0.01 || Math.abs(dy) > 0.01) {
            _autoVelX = Math.max(-2000.0, Math.min(2000.0, _autoVelX * 0.35 + dx * 2.2))
            _autoVelY = Math.max(-2000.0, Math.min(2000.0, _autoVelY * 0.35 + dy * 2.2))
        }
    }

    on_ValidSourceChanged: {
        _srcPosInitialized = false
        _autoVelX = 0.0
        _autoVelY = 0.0
        _sampleSourcePosition()
    }

    Connections {
        target: root._validSource
        enabled: root.autoTrackSource && root.enabledBlur && Theme.motionEnabled
        function onXChanged() { root._sampleSourcePosition() }
        function onYChanged() { root._sampleSourcePosition() }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                root._autoVelX = 0.0
                root._autoVelY = 0.0
            }
        }
    }

    // Decay-only frame driver (idle when source is stationary)
    FrameAnimation {
        running: root.trackingActive
        onTriggered: {
            var dt = Math.min(Math.max(0.0, frameTime), 0.05)
            var damp = Math.exp(-dt * 10.0)
            root._autoVelX *= damp
            root._autoVelY *= damp
            if (Math.abs(root._autoVelX) <= 0.1)
                root._autoVelX = 0.0
            if (Math.abs(root._autoVelY) <= 0.1)
                root._autoVelY = 0.0
        }
    }

    // Source capture (active only on GPU shader path)
    ShaderEffectSource {
        id: sourceCapture
        anchors.fill: parent
        visible: false
        sourceItem: root.shaderActive ? root._validSource : null
        live: root.shaderActive && root.hasSource && root.visible && root.opacity > 0.001 && root.width > 0 && root.height > 0
        hideSource: false
        mipmap: false
        smooth: true
    }

    // GPU shader path
    Loader {
        id: shaderLoader
        anchors.fill: parent
        active: root.shaderSupported && root.hasSource
        onActiveChanged: {
            if (!active)
                root._shaderError = false
        }
        sourceComponent: ShaderEffect {
            id: fx
            property var uSource: sourceCapture
            property vector4d uParams0: Qt.vector4d(root._modeInt, root.safeStrength, root.safeMaxBlurPx, root.safeSamples)
            property vector4d uParams1: Qt.vector4d(root.effectiveVelocity.x, root.effectiveVelocity.y, root.safeCenterX, root.safeCenterY)
            property vector4d uParams2: Qt.vector4d(root.centered ? 1.0 : 0.0, (root.enabledBlur && Theme.motionEnabled) ? 1.0 : 0.0, root._safeRadius, 0.0)
            property vector4d uSize: Qt.vector4d(Math.max(1, root.width), Math.max(1, root.height), 0, 0)
            fragmentShader: "qrc:/hasu/motion/motionblur.frag.qsb"
            onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
            Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
        }
    }

    // Software fallback: single live source capture + lightweight directional streak indicator echoes
    Item {
        id: softwareFallback
        anchors.fill: parent
        visible: !root.shaderActive && root.hasSource

        readonly property var sampleVec: root.evaluateBlurVector(0.82, 0.5)

        Repeater {
            model: (root.enabledBlur && Theme.motionEnabled && root.effectiveBlurPx > 1.0) ? 3 : 0
            delegate: Rectangle {
                required property int index
                readonly property real frac: (index + 1) / 3.0
                anchors.fill: parent
                anchors.horizontalCenterOffset: -softwareFallback.sampleVec.dx * frac * 0.45
                anchors.verticalCenterOffset: -softwareFallback.sampleVec.dy * frac * 0.45
                radius: root._safeRadius
                color: Theme.accent
                opacity: 0.14 * (1.0 - frac * 0.65)
            }
        }

        ShaderEffectSource {
            anchors.fill: parent
            sourceItem: root._validSource
            live: softwareFallback.visible && root.hasSource && root.visible && root.opacity > 0.001
            hideSource: false
        }
    }
}
