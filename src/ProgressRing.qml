import QtQuick

Item {
    id: root

    property real value: 0.0
    property real minimum: 0.0
    property real maximum: 1.0
    property bool indeterminate: false
    property real size: 88
    property real thickness: 8
    property string tone: "accent" // "accent" | "secondary" | "success" | "warning" | "danger" | "info"
    property color trackColor: Theme.outline
    property bool snapOnDecrease: false
    property string accessibleLabel: ""
    property string accessibleDescription: ""

    default property alias centerData: centerHost.data

    readonly property real _safeSize: isFinite(size) ? Math.max(24, size) : 88
    readonly property real _safeThickness: isFinite(thickness) ? Math.max(2, Math.min(_safeSize * 0.4, thickness)) : 8
    readonly property real _safeSpan: (isFinite(maximum) && isFinite(minimum) && maximum > minimum) ? (maximum - minimum) : 1.0
    readonly property real normalizedValue: isFinite(value)
        ? Math.max(0.0, Math.min(1.0, (value - (isFinite(minimum) ? minimum : 0.0)) / _safeSpan))
        : 0.0

    readonly property color fillColor: {
        switch (tone) {
        case "secondary":
            return Theme.accentSecondary
        case "success":
            return Theme.success
        case "warning":
            return Theme.warning
        case "danger":
            return Theme.danger
        case "info":
            return Theme.info
        case "accent":
        default:
            return Theme.accent
        }
    }

    property real _displayValue: normalizedValue
    property real _lastNormalizedValue: normalizedValue
    property real _spinAngle: 0

    readonly property bool _spinning: root.indeterminate && root.visible && root.opacity > 0.001 && Theme.motionEnabled

    function _requestRingPaint() {
        if (root.visible && root.width > 0 && root.height > 0)
            canvas.requestPaint()
    }

    implicitWidth: _safeSize
    implicitHeight: _safeSize
    Accessible.role: Accessible.ProgressBar
    Accessible.name: accessibleLabel.length > 0
        ? accessibleLabel
        : (indeterminate ? qsTr("In progress") : qsTr("%1%").arg(Math.round(normalizedValue * 100)))
    Accessible.description: accessibleDescription

    SpringDynamics {
        id: valSpring
        preset: "custom"
        target: root.normalizedValue
        stiffness: Theme.motionEnabled ? 300 : 0
        dampingRatio: 1.0 // zero overshoot
        enabled: Theme.motionEnabled && root.visible && !root.indeterminate
        onValueChanged: {
            if (!root.indeterminate) {
                root._displayValue = Math.max(0.0, Math.min(1.0, value))
                root._requestRingPaint()
            }
        }
    }

    NumberAnimation {
        target: root
        property: "_spinAngle"
        from: 0
        to: Math.PI * 2
        duration: Math.max(600, Theme.scaledDuration(1100))
        loops: Animation.Infinite
        running: root._spinning
    }

    on_SpinAngleChanged: _requestRingPaint()
    onNormalizedValueChanged: {
        var decreased = normalizedValue < _lastNormalizedValue
        _lastNormalizedValue = normalizedValue
        if (!Theme.motionEnabled || !root.visible || root.indeterminate || (root.snapOnDecrease && decreased)) {
            valSpring.snap(normalizedValue)
            _displayValue = normalizedValue
            _requestRingPaint()
        }
    }
    onVisibleChanged: {
        if (!visible) {
            valSpring.snap(normalizedValue)
            _displayValue = normalizedValue
        } else {
            _requestRingPaint()
        }
    }
    onFillColorChanged: _requestRingPaint()
    onTrackColorChanged: _requestRingPaint()
    onIndeterminateChanged: _requestRingPaint()
    on_SafeThicknessChanged: _requestRingPaint()
    onWidthChanged: _requestRingPaint()
    onHeightChanged: _requestRingPaint()

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                valSpring.snap(root.normalizedValue)
                root._displayValue = root.normalizedValue
                root._spinAngle = 0
                root._requestRingPaint()
            }
        }
    }

    Component.onCompleted: {
        _lastNormalizedValue = normalizedValue
        valSpring.snap(normalizedValue)
        _displayValue = normalizedValue
        _requestRingPaint()
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            if (w <= 0 || h <= 0)
                return
            var cx = w * 0.5
            var cy = h * 0.5
            var lw = root._safeThickness
            var r = Math.max(1, Math.min(w, h) * 0.5 - lw * 0.5 - 1)

            ctx.lineWidth = lw
            ctx.lineCap = "round"

            // Track ring
            ctx.beginPath()
            ctx.strokeStyle = root.trackColor
            ctx.arc(cx, cy, r, 0, Math.PI * 2, false)
            ctx.stroke()

            // Active arc
            var start = -Math.PI * 0.5
            var end = start + Math.PI * 2 * root._displayValue
            if (root.indeterminate) {
                start = root._spinAngle - Math.PI * 0.5
                end = start + (Theme.motionEnabled ? Math.PI * 0.65 : Math.PI * 0.5)
            }
            if (root.indeterminate) {
                // Opposite subtle tail arc distinguishes indeterminate rings from determinate arcs.
                ctx.save()
                ctx.globalAlpha = 0.32
                ctx.beginPath()
                ctx.strokeStyle = root.fillColor
                ctx.arc(cx, cy, r, start + Math.PI, start + Math.PI * 1.28, false)
                ctx.stroke()
                ctx.restore()
            }
            if (root.indeterminate || root._displayValue > 0.002) {
                ctx.beginPath()
                ctx.strokeStyle = root.fillColor
                ctx.arc(cx, cy, r, start, end, false)
                ctx.stroke()
            }
        }
    }

    Item {
        id: centerHost
        anchors.centerIn: parent
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
    }
}
