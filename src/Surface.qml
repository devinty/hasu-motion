import QtQuick
import QtQuick.Controls

Pane {
    id: control
    property string tone: "default" // "default" | "subtle" | "elevated" | "high" | "accent"
    property int elevation: 0
    property bool outlined: false
    property real cornerRadius: Theme.corner
    property bool animateTone: false

    readonly property color resolvedColor: {
        switch (tone) {
        case "subtle":
            return Theme.surfaceSubtle
        case "elevated":
            return Theme.surfaceElevated
        case "high":
            return Theme.surfaceHigh
        case "accent":
            return Theme.accentSoft
        case "default":
        default:
            return Theme.surface
        }
    }

    padding: Theme.unit * 3

    background: Rectangle {
        id: bg
        color: control.resolvedColor
        radius: control.cornerRadius
        border.width: control.outlined ? 1 : (control.elevation > 0 ? 1 : 0)
        border.color: control.outlined
            ? Theme.outline
            : Qt.rgba(Theme.ink.r, Theme.ink.g, Theme.ink.b, Math.min(0.18, 0.05 * control.elevation))

        Behavior on color {
            id: colorBehavior
            enabled: control.animateTone && Theme.motionEnabled
            ColorAnimation { id: colorAnim; duration: Theme.scaledDuration(Theme.themeTransitionMs) }
        }
        Behavior on border.color {
            id: borderColorBehavior
            enabled: control.animateTone && Theme.motionEnabled
            ColorAnimation { id: borderColorAnim; duration: Theme.scaledDuration(Theme.themeTransitionMs) }
        }
        Behavior on radius {
            id: radiusBehavior
            enabled: Theme.motionEnabled
            Spring { id: radiusSpring; preset: "snappy" }
        }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                colorBehavior.enabled = false
                borderColorBehavior.enabled = false
                radiusBehavior.enabled = false
                if (colorAnim.running)
                    colorAnim.complete()
                if (borderColorAnim.running)
                    borderColorAnim.complete()
                if (radiusSpring.running)
                    radiusSpring.complete()
                bg.color = Qt.binding(function() { return control.resolvedColor })
                bg.border.color = Qt.binding(function() {
                    return control.outlined
                        ? Theme.outline
                        : Qt.rgba(Theme.ink.r, Theme.ink.g, Theme.ink.b, Math.min(0.18, 0.05 * control.elevation))
                })
                bg.radius = Qt.binding(function() { return control.cornerRadius })
            } else {
                colorBehavior.enabled = Qt.binding(function() { return control.animateTone && Theme.motionEnabled })
                borderColorBehavior.enabled = Qt.binding(function() { return control.animateTone && Theme.motionEnabled })
                radiusBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
            }
        }
    }
}
