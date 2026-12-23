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
    property int maxAnimatedTokens: 64
    property bool tabularNums: false
    property bool selectable: false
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
        case "displayLarge":
            return Theme.displayLargeSize
        case "displayMedium":
            return Theme.displayMediumSize
        case "displaySmall":
            return Theme.displaySmallSize
        case "display":
            return Theme.displaySize
        case "headlineLarge":
            return Theme.headlineLargeSize
        case "headlineMedium":
            return Theme.headlineMediumSize
        case "headline":
            return Theme.headlineSize
        case "headlineSmall":
            return Theme.headlineSmallSize
        case "titleLarge":
            return Theme.titleLargeSize
        case "title":
            return Theme.titleSize
        case "titleMedium":
            return Theme.titleMediumSize
        case "titleSmall":
            return Theme.titleSmallSize
        case "bodyLarge":
            return Theme.bodyLargeSize
        case "bodySmall":
            return Theme.bodySmallSize
        case "labelLarge":
            return Theme.labelLargeSize
        case "labelMedium":
        case "label":
            return Theme.labelSize
        case "caption":
            return Theme.captionSize
        case "mono":
            return Theme.monoSize
        case "bodyMedium":
        case "body":
        default:
            return Theme.bodySize
        }
    }

    readonly property bool _roleBold: role === "display" || role === "displayLarge" || role === "displayMedium"
        || role === "displaySmall" || role === "headline" || role === "headlineLarge" || role === "headlineMedium"
        || role === "headlineSmall" || role === "title" || role === "titleLarge" || role === "titleMedium"
        || role === "titleSmall" || role === "label" || role === "labelLarge" || role === "labelMedium"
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

    readonly property int _safeMaxTokens: isFinite(maxAnimatedTokens) ? Math.max(0, Math.floor(maxAnimatedTokens)) : 64
    readonly property var _candidateTokens: {
        if (numeric || selectable || (mode !== "words" && mode !== "chars") || _safeMaxTokens <= 0)
            return []
        if (_hasBidiOrRtl(text))
            return []
        if (mode === "chars") {
            if (_hasComplexShaping(text) || text.length > _safeMaxTokens * 8)
                return []
            return _splitCodePoints(text)
        }
        if (text.length === 0 || text.length > _safeMaxTokens * 32)
            return []
        return text.split(/(\s+)/).filter(function(t) { return t.length > 0 })
    }
    readonly property bool _exceedsTokenLimit: {
        if (numeric || (mode !== "words" && mode !== "chars"))
            return false
        if (_safeMaxTokens <= 0)
            return true
        if (mode === "chars")
            return text.length > _safeMaxTokens * 8 || _candidateTokens.length > _safeMaxTokens
        return text.length > _safeMaxTokens * 32 || _candidateTokens.length > _safeMaxTokens
    }
    readonly property bool _requiresNativeWholeText: {
        if (numeric || (mode !== "words" && mode !== "chars"))
            return false
        if (selectable || _exceedsTokenLimit)
            return true
        if (_hasBidiOrRtl(text))
            return true
        if (mode === "chars" && _hasComplexShaping(text))
            return true
        return false
    }
    readonly property bool _useTokenFlow: Theme.motionEnabled && !numeric
        && (mode === "words" || mode === "chars") && !_requiresNativeWholeText
    readonly property bool _useMorph: Theme.motionEnabled && !numeric && mode === "morph"

    function _hasBidiOrRtl(str) {
        for (var i = 0; i < str.length; ++i) {
            var code = str.charCodeAt(i)
            // Hebrew, Arabic, Syriac, Thaana, N'Ko, Samaritan/Mandaic, Arabic Extended
            if ((code >= 0x0590 && code <= 0x08FF)
                || (code >= 0xFB1D && code <= 0xFDFF)
                || (code >= 0xFE70 && code <= 0xFEFF)
                || code === 0x200E || code === 0x200F
                || (code >= 0x202A && code <= 0x202E)
                || (code >= 0x2066 && code <= 0x2069)) {
                return true
            }
        }
        return false
    }

    function _hasComplexShaping(str) {
        for (var i = 0; i < str.length; ++i) {
            var code = str.charCodeAt(i)
            // Devanagari..Malayalam, Sinhala, Thai, Lao, Tibetan, Myanmar, Khmer, Mongolian
            if ((code >= 0x0900 && code <= 0x109F)
                || (code >= 0x1780 && code <= 0x18AF)) {
                return true
            }
        }
        return false
    }

    function _isCombiningOrExtend(unit) {
        if (unit.length === 1) {
            var code = unit.charCodeAt(0)
            return (code >= 0x0300 && code <= 0x036F)
                || (code >= 0x1AB0 && code <= 0x1AFF)
                || (code >= 0x1DC0 && code <= 0x1DFF)
                || (code >= 0x20D0 && code <= 0x20FF)
                || code === 0x20E3
                || (code >= 0xFE00 && code <= 0xFE0F)
                || (code >= 0xFE20 && code <= 0xFE2F)
        }
        if (unit.length === 2) {
            var hi = unit.charCodeAt(0)
            var lo = unit.charCodeAt(1)
            // Emoji skin-tone modifiers (U+1F3FB..U+1F3FF)
            if (hi === 0xD83C && lo >= 0xDFFB && lo <= 0xDFFF)
                return true
            // Variation selectors supplement (U+E0100..U+E01EF)
            if (hi === 0xDB40 && lo >= 0xDD00 && lo <= 0xDDEF)
                return true
        }
        return false
    }

    function _isRegionalIndicator(unit) {
        return unit.length === 2 && unit.charCodeAt(0) === 0xD83C
            && unit.charCodeAt(1) >= 0xDDE6 && unit.charCodeAt(1) <= 0xDDFF
    }

    function _splitCodePoints(str) {
        var raw = []
        for (var i = 0; i < str.length; ++i) {
            var code = str.charCodeAt(i)
            if (code >= 0xD800 && code <= 0xDBFF && i + 1 < str.length) {
                var low = str.charCodeAt(i + 1)
                if (low >= 0xDC00 && low <= 0xDFFF) {
                    raw.push(str.slice(i, i + 2))
                    ++i
                    continue
                }
            }
            raw.push(str.charAt(i))
        }
        var out = []
        var riCount = 0
        for (var j = 0; j < raw.length; ++j) {
            var u = raw[j]
            if (out.length > 0 && u === "\u200D") {
                // Join ZWJ and the following code point into the active grapheme cluster
                out[out.length - 1] += u
                if (j + 1 < raw.length) {
                    ++j
                    out[out.length - 1] += raw[j]
                }
                riCount = 0
                continue
            }
            if (out.length > 0 && _isCombiningOrExtend(u)) {
                out[out.length - 1] += u
                continue
            }
            if (_isRegionalIndicator(u)) {
                if (riCount === 1 && out.length > 0) {
                    out[out.length - 1] += u
                    riCount = 0
                } else {
                    out.push(u)
                    riCount = 1
                }
                continue
            }
            riCount = 0
            out.push(u)
        }
        return out
    }

    readonly property var _tokens: _useTokenFlow ? _candidateTokens : []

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

    readonly property real _unwrappedTokenWidth: {
        if (!_useTokenFlow)
            return 0
        var count = tokenRepeater.count
        var sum = 0
        for (var i = 0; i < count; ++i) {
            var item = tokenRepeater.itemAt(i)
            if (item)
                sum += item.implicitWidth
        }
        return Math.ceil(sum)
    }

    implicitWidth: _useTokenFlow
        ? Math.max(Math.ceil(baseText.implicitWidth), _unwrappedTokenWidth)
        : Math.ceil(baseText.implicitWidth)
    implicitHeight: _useTokenFlow
        ? Math.max(tokenFlow.implicitHeight, baseText.implicitHeight)
        : baseText.implicitHeight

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
    TextEdit {
        id: selectableHost
        visible: root.selectable && !root._useTokenFlow && !root._useMorph
        width: root.width > 0 ? root.width : baseText.implicitWidth
        height: baseText.implicitHeight
        readOnly: true
        selectByMouse: true
        text: root.displayText
        color: root.color
        horizontalAlignment: root.horizontalAlignment
        wrapMode: root.wrapMode
        font: baseText.font
        selectionColor: Theme.accentSoft
        selectedTextColor: Theme.ink
        activeFocusOnTab: root.selectable
    }

    Text {
        id: baseText
        width: root.width > 0 ? root.width : implicitWidth
        text: root.displayText
        color: root.color
        horizontalAlignment: root.horizontalAlignment
        wrapMode: root.wrapMode
        font.pixelSize: root._rolePixelSize
        font.bold: root._roleBold
        font.family: root.role === "mono" ? Theme.monoFontFamily : ""
        font.letterSpacing: root._tracking
        font.features: root.tabularNums ? ({ "tnum": 1 }) : ({})

        visible: !root.selectable && !root._useTokenFlow && !root._useMorph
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
        width: root.width > 0 ? root.width : root.implicitWidth
        spacing: 0

        Repeater {
            id: tokenRepeater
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
