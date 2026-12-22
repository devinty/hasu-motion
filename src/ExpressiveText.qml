pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property string text: ""
    property string role: "headline" // "display" | "headline" | "title" | "body" | "label" | "caption"
    property color color: Theme.ink
    property string mode: "words" // "words" | "chars" | "morph" | "simple"
    property bool revealed: true
    property bool emphasized: false
    property bool numeric: false
    property real value: 0
    property int decimals: 0
    property string prefix: ""
    property string suffix: ""
    property int staggerMs: 36
    property int horizontalAlignment: Text.AlignLeft
    property int wrapMode: Text.WordWrap
    property alias font: baseText.font

    property real _animatedValue: isFinite(value) ? value : 0
    property real _numericFrom: isFinite(value) ? value : 0
    property real _numericTarget: isFinite(value) ? value : 0
    property string _morphCurrent: text
    property string _morphPrevious: ""
    property real _morphProgress: 1.0
    property real _simpleProgress: revealed ? 1.0 : 0.0

    // Single wave driver replacing per-token Timer/Connections allocations.
    property real _waveElapsedMs: 0
    property bool _waveActive: false
    property real _waveDurationMs: 0
    property bool _initialized: false
    property bool _snapping: false

    readonly property int _rolePixelSize: {
        switch (role) {
        case "display":
            return Theme.displaySize
        case "headline":
            return Theme.headlineSize
        case "title":
            return Theme.titleSize
        case "label":
            return Theme.labelSize
        case "caption":
            return Theme.captionSize
        case "body":
        default:
            return Theme.bodySize
        }
    }

    readonly property bool _roleBold: role === "display" || role === "headline" || role === "title" || role === "label"
    readonly property real _targetTracking: emphasized && Theme.motionEnabled ? 1.6 * Theme.effectiveIntensity : 0.0
    property real _tracking: _targetTracking

    readonly property int _safeDecimals: isFinite(decimals) ? Math.max(0, Math.min(20, Math.round(decimals))) : 0
    readonly property real _clampedNumericValue: {
        var raw = isFinite(_animatedValue) ? _animatedValue : (isFinite(value) ? value : 0)
        var lo = Math.min(_numericFrom, _numericTarget)
        var hi = Math.max(_numericFrom, _numericTarget)
        return Math.max(lo, Math.min(hi, raw))
    }
    readonly property string displayText: numeric
        ? (prefix + _clampedNumericValue.toFixed(_safeDecimals) + suffix)
        : text

    readonly property bool _useTokenFlow: Theme.motionEnabled && !numeric && (mode === "words" || mode === "chars")
    readonly property bool _useMorph: Theme.motionEnabled && !numeric && mode === "morph"

    function _isCombiningCode(code) {
        return (code >= 0x0300 && code <= 0x036F)
            || (code >= 0x1AB0 && code <= 0x1AFF)
            || (code >= 0x1DC0 && code <= 0x1DFF)
            || (code >= 0x20D0 && code <= 0x20FF)
            || (code >= 0xFE00 && code <= 0xFE0F)
            || (code >= 0xFE20 && code <= 0xFE2F)
    }

    function _splitCodePoints(str) {
        var out = []
        for (var i = 0; i < str.length; ++i) {
            var code = str.charCodeAt(i)
            var unit = ""
            if (code >= 0xD800 && code <= 0xDBFF && i + 1 < str.length) {
                var low = str.charCodeAt(i + 1)
                if (low >= 0xDC00 && low <= 0xDFFF) {
                    unit = str.slice(i, i + 2)
                    ++i
                } else {
                    unit = str.charAt(i)
                }
            } else {
                unit = str.charAt(i)
            }
            if (out.length > 0 && unit.length === 1 && _isCombiningCode(unit.charCodeAt(0)))
                out[out.length - 1] += unit
            else
                out.push(unit)
        }
        return out
    }

    readonly property var _tokens: {
        if (!_useTokenFlow)
            return []
        if (mode === "chars")
            return _splitCodePoints(text)
        return text.length > 0 ? text.split(/(\s+)/).filter(function(t) { return t.length > 0 }) : []
    }

    function _tokenDelayMs(idx, total) {
        if (!Theme.motionEnabled)
            return 0
        var step = isFinite(staggerMs) ? Math.max(0, staggerMs) : 36
        if (revealed)
            return Theme.staggerDelay(idx, step)
        return Theme.staggerDelay(Math.max(0, total - 1 - idx), Math.round(step * 0.5))
    }

    function _startWave() {
        if (!_useTokenFlow || _tokens.length === 0 || !Theme.motionEnabled) {
            _waveActive = false
            _waveElapsedMs = 0
            return
        }
        var maxDelay = 0
        var total = _tokens.length
        for (var i = 0; i < total; ++i) {
            var d = _tokenDelayMs(i, total)
            if (d > maxDelay)
                maxDelay = d
        }
        _waveDurationMs = maxDelay
        _waveElapsedMs = 0
        _waveActive = maxDelay > 0
    }

    Accessible.role: Accessible.StaticText
    Accessible.name: displayText

    implicitWidth: _useTokenFlow ? tokenFlow.implicitWidth : baseText.implicitWidth
    implicitHeight: _useTokenFlow ? tokenFlow.implicitHeight : baseText.implicitHeight

    SpringDynamics {
        id: numericSpring
        preset: "custom"
        stiffness: Theme.motionEnabled ? 340 * (0.7 + 0.3 * Theme.effectiveIntensity) : 0
        dampingRatio: 1.0 // Critically damped: zero overshoot for numeric values/percentages
        enabled: Theme.motionEnabled && root.numeric
        onValueChanged: {
            if (root.numeric)
                root._animatedValue = value
        }
    }

    onValueChanged: {
        var next = isFinite(value) ? value : 0
        if (!numeric || !_initialized) {
            _numericFrom = next
            _numericTarget = next
            numericSpring.snap(next)
            _animatedValue = next
            return
        }
        _numericFrom = _clampedNumericValue
        _numericTarget = next
        if (!Theme.motionEnabled) {
            numericSpring.snap(next)
            _animatedValue = next
        } else {
            numericSpring.retarget(next, 0)
        }
    }

    Behavior on _tracking {
        enabled: Theme.motionEnabled && !root._snapping
        Spring { id: trackingSpring; preset: "snappy" }
    }

    Behavior on _simpleProgress {
        enabled: Theme.motionEnabled && !root._snapping
        Spring { id: simpleProgressSpring; preset: "expressive" }
    }

    SpringDynamics {
        id: morphSpring
        preset: "snappy"
        target: 1.0
        onValueChanged: root._morphProgress = value
    }

    FrameAnimation {
        running: root._waveActive && root._useTokenFlow && root.visible && Theme.motionEnabled
        onTriggered: {
            var dtMs = Math.min(Math.max(0, frameTime), 0.05) * 1000.0
            root._waveElapsedMs += dtMs
            if (root._waveElapsedMs >= root._waveDurationMs) {
                root._waveElapsedMs = root._waveDurationMs
                root._waveActive = false
            }
        }
    }

    Component.onCompleted: {
        _initialized = true
        var initVal = isFinite(value) ? value : 0
        _numericFrom = initVal
        _numericTarget = initVal
        numericSpring.snap(initVal)
        _animatedValue = initVal
        if (_useTokenFlow && revealed)
            _startWave()
    }

    onVisibleChanged: {
        if (!visible && _waveActive) {
            _waveActive = false
            _waveElapsedMs = _waveDurationMs
        }
    }

    onRevealedChanged: {
        if (_initialized)
            _startWave()
    }

    on_TokensChanged: {
        if (_initialized && _useTokenFlow && revealed)
            _startWave()
    }

    onTextChanged: {
        if (_useMorph && text !== _morphCurrent) {
            _morphPrevious = _morphCurrent
            _morphCurrent = text
            morphSpring.snap(0.0)
            _morphProgress = 0.0
            morphSpring.retarget(1.0, 0.0)
        } else {
            _morphCurrent = text
            _morphPrevious = ""
            morphSpring.snap(1.0)
            _morphProgress = 1.0
        }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                root._snapping = true
                root._waveActive = false
                root._waveElapsedMs = root._waveDurationMs
                if (trackingSpring.running)
                    trackingSpring.complete()
                if (simpleProgressSpring.running)
                    simpleProgressSpring.complete()
                if (baseColorAnim.running)
                    baseColorAnim.complete()
                var snappedVal = isFinite(root.value) ? root.value : 0
                root._numericFrom = snappedVal
                root._numericTarget = snappedVal
                numericSpring.snap(snappedVal)
                root._animatedValue = snappedVal
                morphSpring.snap(1.0)
                root._morphProgress = 1.0
                root._simpleProgress = Qt.binding(function() { return root.revealed ? 1.0 : 0.0 })
                root._tracking = Qt.binding(function() { return root._targetTracking })
                root._snapping = false
            }
        }
    }

    // Simple, numeric, and reduced-motion primary text (also serves as font metrics host)
    Text {
        id: baseText
        width: root.width > 0 ? root.width : implicitWidth
        text: root.displayText
        color: root.color
        horizontalAlignment: root.horizontalAlignment
        wrapMode: root.wrapMode
        font.pixelSize: root._rolePixelSize
        font.bold: root._roleBold
        font.letterSpacing: root._tracking

        visible: !root._useTokenFlow && !root._useMorph
        opacity: Theme.motionEnabled ? Math.max(0.0, Math.min(1.0, root._simpleProgress)) : (root.revealed ? 1.0 : 0.0)
        scale: Theme.motionEnabled ? (0.94 + 0.06 * root._simpleProgress) : 1.0
        transform: Translate {
            y: Theme.motionEnabled ? (1.0 - root._simpleProgress) * 10 : 0
        }

        Behavior on color {
            enabled: Theme.motionEnabled
            ColorAnimation { id: baseColorAnim; duration: Theme.scaledDuration(160) }
        }
    }

    // Morph mode layers
    Item {
        visible: root._useMorph
        width: root.width > 0 ? root.width : baseText.implicitWidth
        height: baseText.implicitHeight
        clip: true

        Text {
            width: parent.width
            text: root._morphPrevious
            color: root.color
            font: baseText.font
            horizontalAlignment: root.horizontalAlignment
            wrapMode: root.wrapMode
            opacity: root.revealed ? Math.max(0.0, 1.0 - root._morphProgress * 1.4) : 0.0
            transform: Translate {
                y: -root._morphProgress * 14
            }
        }

        Text {
            width: parent.width
            text: root._morphCurrent
            color: root.color
            font: baseText.font
            horizontalAlignment: root.horizontalAlignment
            wrapMode: root.wrapMode
            opacity: root.revealed ? Math.max(0.0, Math.min(1.0, root._morphProgress)) : 0.0
            transform: Translate {
                y: (1.0 - root._morphProgress) * 14
            }
        }
    }

    // Kinetic per-word / per-character staggered flow
    Flow {
        id: tokenFlow
        visible: root._useTokenFlow
        width: root.width > 0 ? root.width : implicitWidth
        spacing: 0

        Repeater {
            model: root._tokens

            delegate: Text {
                id: tokenItem
                required property string modelData
                required property int index

                text: modelData
                color: root.color
                font: baseText.font

                readonly property bool _isWhitespace: modelData.trim().length === 0
                readonly property real _delayMs: _isWhitespace ? 0 : root._tokenDelayMs(index, root._tokens.length)
                readonly property bool _tokenShown: !Theme.motionEnabled
                    ? root.revealed
                    : (root._waveActive
                        ? (root._waveElapsedMs >= _delayMs ? root.revealed : !root.revealed)
                        : root.revealed)
                property real _p: _tokenShown ? 1.0 : 0.0

                opacity: _isWhitespace ? 1.0 : Math.max(0.0, Math.min(1.0, _p))
                scale: _isWhitespace ? 1.0 : (0.88 + 0.12 * _p)
                transform: Translate {
                    y: tokenItem._isWhitespace ? 0 : (1.0 - tokenItem._p) * 14
                }

                Behavior on _p {
                    enabled: Theme.motionEnabled && !tokenItem._isWhitespace
                    Spring { preset: "expressive" }
                }
            }
        }
    }
}
