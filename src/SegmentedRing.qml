import QtQuick

Item {
    id: root

    property var segments: [] // Array of { label, value, color }
    property real size: 120
    property real thickness: 14
    property real gapDegrees: 3
    property color emptyColor: Theme.outline

    default property alias centerData: centerHost.data

    readonly property real _safeSize: isFinite(size) ? Math.max(32, size) : 120
    readonly property real _safeThickness: isFinite(thickness) ? Math.max(2, Math.min(_safeSize * 0.4, thickness)) : 14
    readonly property real total: {
        if (!Array.isArray(segments))
            return 0
        var s = 0
        for (var i = 0; i < segments.length; ++i) {
            var v = Number(segments[i] && segments[i].value)
            if (isFinite(v) && v > 0)
                s += v
        }
        return s
    }

    implicitWidth: _safeSize
    implicitHeight: _safeSize
    Accessible.role: Accessible.Chart
    Accessible.name: {
        if (!Array.isArray(segments) || segments.length === 0 || total <= 0)
            return qsTr("Empty segmented ring")
        var parts = []
        for (var i = 0; i < segments.length; ++i) {
            var seg = segments[i]
            if (seg && seg.label)
                parts.push(String(seg.label) + ": " + String(seg.value))
        }
        return parts.join(", ")
    }

    onSegmentsChanged: canvas.requestPaint()
    onEmptyColorChanged: canvas.requestPaint()
    onGapDegreesChanged: canvas.requestPaint()
    on_SafeThicknessChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()
    Component.onCompleted: canvas.requestPaint()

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
            ctx.lineCap = "butt"

            if (!Array.isArray(root.segments) || root.total <= 0) {
                ctx.beginPath()
                ctx.strokeStyle = root.emptyColor
                ctx.arc(cx, cy, r, 0, Math.PI * 2, false)
                ctx.stroke()
                return
            }

            var positive = []
            for (var i = 0; i < root.segments.length; ++i) {
                var val = Number(root.segments[i] && root.segments[i].value)
                if (isFinite(val) && val > 0)
                    positive.push(root.segments[i])
            }
            var gapRad = positive.length > 1
                ? Math.max(0, Math.min(0.18, (isFinite(root.gapDegrees) ? root.gapDegrees : 0) * Math.PI / 180.0))
                : 0
            var angle = -Math.PI * 0.5
            for (var j = 0; j < positive.length; ++j) {
                var seg = positive[j]
                var sweep = (Number(seg.value) / root.total) * Math.PI * 2
                var s0 = angle + gapRad * 0.5
                var s1 = angle + sweep - gapRad * 0.5
                if (s1 > s0) {
                    ctx.beginPath()
                    ctx.strokeStyle = seg.color ? seg.color : Theme.accent
                    ctx.arc(cx, cy, r, s0, s1, false)
                    ctx.stroke()
                }
                angle += sweep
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
