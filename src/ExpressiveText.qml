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

    property real _animatedValue: value
    property string _morphCurrent: text
    property string _morphPrevious: ""
    property real _morphProgress: 1.0
    property real _simpleProgress: revealed ? 1.0 : 0.0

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

    readonly property string displayText: numeric
        ? (prefix + _animatedValue.toFixed(decimals) + suffix)
        : text

    readonly property bool _useTokenFlow: Theme.motionEnabled && !numeric && (mode === "words" || mode === "chars")
    readonly property bool _useMorph: Theme.motionEnabled && !numeric && mode === "morph"

    readonly property var _tokens: {
        if (!_useTokenFlow)
            return []
        if (mode === "chars")
            return text.split("")
        return text.length > 0 ? text.split(/(\s+)/).filter(function(t) { return t.length > 0 }) : []
    }

    Accessible.role: Accessible.StaticText
    Accessible.name: displayText

    implicitWidth: _useTokenFlow ? tokenFlow.implicitWidth : baseText.implicitWidth
    implicitHeight: _useTokenFlow ? tokenFlow.implicitHeight : baseText.implicitHeight

    Behavior on _animatedValue {
        enabled: Theme.motionEnabled
        Spring { preset: "snappy" }
    }

    Behavior on _tracking {
        enabled: Theme.motionEnabled
        Spring { preset: "snappy" }
    }

    Behavior on _simpleProgress {
        enabled: Theme.motionEnabled
        Spring { preset: "expressive" }
    }

    Behavior on _morphProgress {
        enabled: Theme.motionEnabled
        Spring { preset: "snappy" }
    }

    onTextChanged: {
        if (_useMorph && text !== _morphCurrent) {
            _morphPrevious = _morphCurrent
            _morphCurrent = text
            _morphProgress = 0.0
            _morphProgress = 1.0
        } else {
            _morphCurrent = text
        }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                root._animatedValue = root.value
                root._morphProgress = 1.0
                root._simpleProgress = root.revealed ? 1.0 : 0.0
                root._tracking = root._targetTracking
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
            ColorAnimation { duration: Theme.scaledDuration(160) }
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

                property bool _tokenShown: false
                property real _p: _tokenShown ? 1.0 : 0.0

                opacity: Math.max(0.0, Math.min(1.0, _p))
                scale: 0.88 + 0.12 * _p
                transform: Translate {
                    y: (1.0 - tokenItem._p) * 14
                }

                Behavior on _p {
                    enabled: Theme.motionEnabled
                    Spring { preset: "expressive" }
                }

                function _syncToken(immediate) {
                    tokenTimer.stop()
                    if (immediate || !Theme.motionEnabled) {
                        _tokenShown = root.revealed
                        return
                    }
                    var delay = root.revealed
                        ? Theme.staggerDelay(index, root.staggerMs)
                        : Theme.staggerDelay(Math.max(0, root._tokens.length - 1 - index), Math.round(root.staggerMs * 0.5))
                    if (delay <= 0) {
                        _tokenShown = root.revealed
                    } else {
                        tokenTimer.interval = delay
                        tokenTimer.restart()
                    }
                }

                Component.onCompleted: _syncToken(false)

                Connections {
                    target: root
                    function onRevealedChanged() {
                        tokenItem._syncToken(false)
                    }
                }

                Connections {
                    target: Theme
                    function onMotionEnabledChanged() {
                        if (!Theme.motionEnabled)
                            tokenItem._syncToken(true)
                    }
                }

                Timer {
                    id: tokenTimer
                    repeat: false
                    onTriggered: tokenItem._tokenShown = root.revealed
                }
            }
        }
    }
}
