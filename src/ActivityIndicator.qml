pragma ComponentBehavior: Bound
import QtQuick

// Lightweight non-Canvas indeterminate activity indicator (ring | dots | pulse).
// Zero shaders, zero Canvas allocations, and immediately halts when hidden, inactive, or reduced-motion.
Item {
    id: root

    property bool active: true
    property string variant: "ring" // "ring" | "dots" | "pulse"
    property string tone: "accent" // "accent" | "secondary" | "info" | "success" | "warning" | "danger" | "neutral"
    property real size: 20
    property real strokeWidth: 2.5
    property string accessibleLabel: ""
    property string accessibleDescription: ""

    readonly property real _safeSize: isFinite(size) ? Math.max(10, size) : 20
    readonly property real _safeStroke: isFinite(strokeWidth) ? Math.max(1.5, Math.min(_safeSize * 0.28, strokeWidth)) : 2.5
    readonly property color _color: {
        switch (tone) {
        case "secondary":
            return Theme.accentSecondary
        case "info":
            return Theme.info
        case "success":
            return Theme.success
        case "warning":
            return Theme.warning
        case "danger":
            return Theme.danger
        case "neutral":
            return Theme.inkMuted
        case "accent":
        default:
            return Theme.accent
        }
    }
    readonly property bool _animating: root.active && root.visible && root.opacity > 0.001 && Theme.motionEnabled

    property real _phase: 0

    implicitWidth: variant === "dots" ? Math.round(_safeSize * 1.9) : _safeSize
    implicitHeight: variant === "dots" ? Math.round(_safeSize * 0.55) : _safeSize

    Accessible.role: Accessible.Indicator
    Accessible.name: accessibleLabel.length > 0 ? accessibleLabel : (active ? qsTr("Working") : qsTr("Idle"))
    Accessible.description: accessibleDescription

    NumberAnimation {
        id: ringAnim
        target: ringContainer
        property: "rotation"
        from: 0
        to: 360
        duration: Math.max(550, Theme.scaledDuration(900))
        loops: Animation.Infinite
        running: root._animating && root.variant === "ring"
    }

    NumberAnimation {
        id: phaseAnim
        target: root
        property: "_phase"
        from: 0
        to: 1
        duration: Math.max(700, Theme.scaledDuration(1150))
        loops: Animation.Infinite
        running: root._animating && (root.variant === "dots" || root.variant === "pulse")
    }

    on_AnimatingChanged: {
        if (!_animating) {
            ringContainer.rotation = 0
            root._phase = 0.25
        }
    }

    // Ring variant: pure Rectangle track + rotating head dot/pill (zero Canvas overhead)
    Item {
        id: ringContainer
        visible: root.variant === "ring"
        anchors.centerIn: parent
        width: root._safeSize
        height: root._safeSize

        Rectangle {
            anchors.fill: parent
            radius: width * 0.5
            color: "transparent"
            border.width: root._safeStroke
            border.color: Qt.rgba(root._color.r, root._color.g, root._color.b, 0.22)
        }

        // Primary arc cap
        Rectangle {
            width: Math.max(root._safeStroke * 1.5, root._safeSize * 0.36)
            height: root._safeStroke
            radius: height * 0.5
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            color: root._color
            opacity: root.active ? 1.0 : 0.45
        }

        // Secondary subtle marker helps distinguish active ring even in static/reduced-motion snapshots
        Rectangle {
            width: root._safeStroke * 1.15
            height: root._safeStroke * 1.15
            radius: width * 0.5
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            color: root._color
            opacity: root.active ? 0.52 : 0.22
        }
    }

    // Dots variant: 3 rhythmic dots with phase-shifted opacity/scale
    Row {
        id: dotsRow
        visible: root.variant === "dots"
        anchors.centerIn: parent
        spacing: Math.max(3, Math.round(root._safeSize * 0.22))

        Repeater {
            model: 3
            delegate: Rectangle {
                id: dotDelegate
                required property int index
                readonly property real wave: root._animating
                    ? (0.5 + 0.5 * Math.sin((root._phase * Math.PI * 2) - dotDelegate.index * 0.95))
                    : (root.active ? 0.72 : 0.35)
                width: Math.max(4, Math.round(root._safeSize * 0.34))
                height: width
                radius: width * 0.5
                color: root._color
                opacity: 0.32 + 0.68 * dotDelegate.wave
                scale: 0.8 + 0.25 * dotDelegate.wave
                anchors.verticalCenter: dotsRow.verticalCenter
            }
        }
    }

    // Pulse variant: concentric tonal halo + solid core
    Item {
        id: pulseContainer
        visible: root.variant === "pulse"
        anchors.centerIn: parent
        width: root._safeSize
        height: root._safeSize

        Rectangle {
            anchors.centerIn: parent
            width: root._safeSize
            height: root._safeSize
            radius: width * 0.5
            color: root._color
            opacity: root._animating
                ? Math.max(0.0, 0.38 * (1.0 - root._phase))
                : (root.active ? 0.20 : 0.0)
            scale: root._animating ? (0.55 + 0.55 * root._phase) : 0.92
        }

        Rectangle {
            anchors.centerIn: parent
            width: Math.max(6, Math.round(root._safeSize * 0.48))
            height: width
            radius: width * 0.5
            color: root._color
            opacity: root.active ? 1.0 : 0.45
        }
    }
}
