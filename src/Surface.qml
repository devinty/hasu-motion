import QtQuick
import QtQuick.Controls

Pane {
    id: control
    property string tone: "default" // "default" | "subtle" | "elevated" | "high" | "accent"
    property int elevation: 0
    property bool outlined: false
    property real cornerRadius: Theme.corner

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
        color: control.resolvedColor
        radius: control.cornerRadius
        border.width: control.outlined ? 1 : (control.elevation > 0 ? 1 : 0)
        border.color: control.outlined
            ? Theme.outline
            : Qt.rgba(Theme.ink.r, Theme.ink.g, Theme.ink.b, Math.min(0.18, 0.05 * control.elevation))

        Behavior on radius {
            enabled: Theme.motionEnabled
            Spring { id: radiusSpring; preset: "snappy" }
        }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled && radiusSpring.running)
                radiusSpring.complete()
        }
    }
}
