import QtQuick

Item {
    id: root

    property real value: 0.0 // 0.0..1.0
    property bool indeterminate: false
    property string tone: "accent" // "accent" | "secondary" | "success" | "warning" | "danger" | "info"
    property real thickness: 6
    property real cornerRadius: Math.max(0, thickness * 0.5)
    property color trackColor: Theme.outline
    property string accessibleLabel: ""

    readonly property real _safeThickness: isFinite(thickness) ? Math.max(2, thickness) : 6
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0, cornerRadius) : 0
    readonly property real clampedValue: isFinite(value) ? Math.max(0.0, Math.min(1.0, value)) : 0.0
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

    property real _displayValue: clampedValue
    property real _sweep: -0.35
    readonly property bool _indeterminateRunning: root.indeterminate && root.visible && root.opacity > 0.001
        && root.width > 0 && Theme.motionEnabled

    implicitWidth: 200
    implicitHeight: _safeThickness

    Accessible.role: Accessible.ProgressBar
    Accessible.name: accessibleLabel.length > 0
        ? accessibleLabel
        : (indeterminate ? qsTr("Loading") : qsTr("%1%").arg(Math.round(clampedValue * 100)))

    // Critically damped progress spring prevents overshoot past 0% or 100%.
    SpringDynamics {
        id: valueSpring
        preset: "custom"
        target: root.clampedValue
        stiffness: Theme.motionEnabled ? 300 * (0.7 + 0.3 * Theme.effectiveIntensity) : 0
        dampingRatio: 1.0
        enabled: Theme.motionEnabled && !root.indeterminate
        onValueChanged: {
            if (!root.indeterminate)
                root._displayValue = Math.max(0.0, Math.min(1.0, value))
        }
    }

    onClampedValueChanged: {
        if (!Theme.motionEnabled || root.indeterminate) {
            valueSpring.snap(clampedValue)
            _displayValue = clampedValue
        }
    }

    Component.onCompleted: {
        valueSpring.snap(clampedValue)
        _displayValue = clampedValue
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                valueSpring.snap(root.clampedValue)
                root._displayValue = root.clampedValue
                root._sweep = 0.32
            }
        }
    }

    SequentialAnimation {
        running: root._indeterminateRunning
        loops: Animation.Infinite
        NumberAnimation {
            target: root
            property: "_sweep"
            from: -0.35
            to: 1.0
            duration: Math.max(400, Theme.scaledDuration(1200))
            easing.type: Easing.InOutCubic
        }
    }

    Rectangle {
        id: track
        anchors.fill: parent
        radius: root._safeRadius
        color: root.trackColor
        clip: true

        // Determinate fill
        Rectangle {
            visible: !root.indeterminate
            height: parent.height
            width: Math.max(root._displayValue > 0.002 ? Math.min(parent.width, parent.height) : 0,
                            parent.width * root._displayValue)
            radius: root._safeRadius
            color: root.fillColor
        }

        // Indeterminate indicator (calm centered bar when reducedMotion is active)
        Rectangle {
            visible: root.indeterminate
            height: parent.height
            width: Math.min(parent.width, Math.max(parent.height * 2, parent.width * 0.34))
            x: Theme.motionEnabled
                ? (root._sweep * parent.width)
                : ((parent.width - width) * 0.5)
            radius: root._safeRadius
            color: root.fillColor
            opacity: Theme.motionEnabled ? 1.0 : 0.72
        }
    }
}
