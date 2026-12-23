import QtQuick
import QtQuick.Controls

Item {
    id: root

    property var values: [] // Array of numbers; null/undefined/NaN produce genuine gaps (never interpolated)
    property bool autoDomain: true
    property real minValue: 0
    property real maxValue: 100
    property string tone: "accent" // "accent" | "secondary" | "success" | "warning" | "danger" | "info"
    property int highlightIndex: -1
    property bool showArea: true
    property real strokeWidth: 2
    property string emptyText: qsTr("No data")
    property int maxPoints: 256

    readonly property color lineColor: {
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

    readonly property int validCount: {
        if (!Array.isArray(values))
            return 0
        var c = 0
        for (var i = 0; i < values.length; ++i) {
            var v = values[i]
            if (v !== null && v !== undefined && isFinite(Number(v)))
                ++c
        }
        return c
    }

    implicitWidth: 220
    implicitHeight: 56
    Accessible.role: Accessible.Chart
    Accessible.name: validCount > 0 ? qsTr("Trend line (%1 samples)").arg(validCount) : emptyText

    onValuesChanged: canvas.requestPaint()
    onAutoDomainChanged: canvas.requestPaint()
    onMinValueChanged: canvas.requestPaint()
    onMaxValueChanged: canvas.requestPaint()
    onLineColorChanged: canvas.requestPaint()
    onHighlightIndexChanged: canvas.requestPaint()
    onShowAreaChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()
    Component.onCompleted: canvas.requestPaint()

    Label {
        visible: root.validCount === 0
        anchors.centerIn: parent
        text: root.emptyText
        color: Theme.inkMuted
        font.pixelSize: Theme.captionSize
    }

    Canvas {
        id: canvas
        anchors.fill: parent
        visible: root.validCount > 0
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            if (w <= 0 || h <= 0 || !Array.isArray(root.values) || root.values.length === 0)
                return

            var src = root.values
            var cap = isFinite(root.maxPoints) ? Math.max(8, Math.floor(root.maxPoints)) : 256
            var stepSample = src.length > cap ? Math.ceil(src.length / cap) : 1
            var pts = []
            for (var i = 0; i < src.length; i += stepSample)
                pts.push(src[i])

            var lo = isFinite(root.minValue) ? root.minValue : 0
            var hi = isFinite(root.maxValue) ? root.maxValue : 100
            if (root.autoDomain) {
                var found = false
                for (var j = 0; j < pts.length; ++j) {
                    var pv = pts[j]
                    if (pv === null || pv === undefined || !isFinite(Number(pv)))
                        continue
                    var num = Number(pv)
                    if (!found) {
                        lo = num
                        hi = num
                        found = true
                    } else {
                        if (num < lo) lo = num
                        if (num > hi) hi = num
                    }
                }
                if (!found)
                    return
            }
            if (hi <= lo) {
                lo -= 0.5
                hi += 0.5
            }

            var pad = 6
            var plotW = Math.max(1, w - pad * 2)
            var plotH = Math.max(1, h - pad * 2)
            var n = pts.length

            function xAt(idx) {
                return n <= 1 ? (w * 0.5) : (pad + (idx / (n - 1)) * plotW)
            }
            function yAt(val) {
                var t = (val - lo) / (hi - lo)
                return pad + (1.0 - Math.max(0.0, Math.min(1.0, t))) * plotH
            }

            // Build contiguous segments breaking strictly on null/undefined/NaN (never interpolating missing samples).
            var segments = []
            var cur = []
            for (var k = 0; k < n; ++k) {
                var raw = pts[k]
                if (raw === null || raw === undefined || !isFinite(Number(raw))) {
                    if (cur.length > 0) {
                        segments.push(cur)
                        cur = []
                    }
                    continue
                }
                cur.push({ idx: k, x: xAt(k), y: yAt(Number(raw)) })
            }
            if (cur.length > 0)
                segments.push(cur)

            ctx.lineWidth = isFinite(root.strokeWidth) ? Math.max(1, root.strokeWidth) : 2
            ctx.lineJoin = "round"
            ctx.lineCap = "round"

            for (var s = 0; s < segments.length; ++s) {
                var seg = segments[s]
                if (seg.length === 1) {
                    ctx.beginPath()
                    ctx.fillStyle = root.lineColor
                    ctx.arc(seg[0].x, seg[0].y, 3, 0, Math.PI * 2, false)
                    ctx.fill()
                    continue
                }
                if (root.showArea) {
                    ctx.beginPath()
                    ctx.moveTo(seg[0].x, h - pad)
                    for (var a = 0; a < seg.length; ++a)
                        ctx.lineTo(seg[a].x, seg[a].y)
                    ctx.lineTo(seg[seg.length - 1].x, h - pad)
                    ctx.closePath()
                    ctx.fillStyle = Qt.rgba(root.lineColor.r, root.lineColor.g, root.lineColor.b, 0.14)
                    ctx.fill()
                }
                ctx.beginPath()
                ctx.strokeStyle = root.lineColor
                ctx.moveTo(seg[0].x, seg[0].y)
                for (var p = 1; p < seg.length; ++p)
                    ctx.lineTo(seg[p].x, seg[p].y)
                ctx.stroke()
            }

            if (root.highlightIndex >= 0 && root.highlightIndex < n) {
                var hv = pts[root.highlightIndex]
                if (hv !== null && hv !== undefined && isFinite(Number(hv))) {
                    ctx.beginPath()
                    ctx.fillStyle = root.lineColor
                    ctx.arc(xAt(root.highlightIndex), yAt(Number(hv)), 4.5, 0, Math.PI * 2, false)
                    ctx.fill()
                    ctx.beginPath()
                    ctx.strokeStyle = Theme.surface
                    ctx.lineWidth = 1.5
                    ctx.arc(xAt(root.highlightIndex), yAt(Number(hv)), 4.5, 0, Math.PI * 2, false)
                    ctx.stroke()
                }
            }
        }
    }
}
