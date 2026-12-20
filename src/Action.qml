import QtQuick
import QtQuick.Controls

Button {
    id: control
    property bool emphasized: true
    property bool outlined: false
    property bool glow: false
    property bool magnetic: false
    property string springPreset: "expressive"

    property real _hoverOffsetX: 0
    property real _hoverOffsetY: 0

    readonly property bool _motionActive: Theme.motionEnabled
    readonly property bool _magneticActive: control.enabled && control.magnetic && control._motionActive

    function _resetMagneticOffset() {
        control._hoverOffsetX = 0
        control._hoverOffsetY = 0
    }

    on_MagneticActiveChanged: {
        if (!_magneticActive)
            _resetMagneticOffset()
    }

    on_MotionActiveChanged: {
        // Set behavior enablement synchronously before completing running animations so
        // binding re-evaluation on control.scale/radius does not trigger a new spring.
        scaleBehavior.enabled = _motionActive
        radiusBehavior.enabled = _motionActive
        offsetXBehavior.enabled = _motionActive
        offsetYBehavior.enabled = _motionActive
        glowScaleBehavior.enabled = _motionActive
        stateOpacityBehavior.enabled = _motionActive
        labelColorBehavior.enabled = _motionActive
        if (!_motionActive) {
            _resetMagneticOffset()
            if (scaleSpring.running)
                scaleSpring.complete()
            if (radiusSpring.running)
                radiusSpring.complete()
            if (offsetXSpring.running)
                offsetXSpring.complete()
            if (offsetYSpring.running)
                offsetYSpring.complete()
            if (glowScaleSpring.running)
                glowScaleSpring.complete()
            if (stateOpacityAnim.running)
                stateOpacityAnim.complete()
            if (labelColorAnim.running)
                labelColorAnim.complete()
        }
    }

    implicitHeight: Math.max(48, implicitContentHeight + topPadding + bottomPadding)
    leftPadding: 20
    rightPadding: 20
    font.bold: true

    Accessible.role: Accessible.Button

    contentItem: Label {
        text: control.text
        font: control.font
        color: control.emphasized ? Theme.onAccent : Theme.ink
        opacity: control.enabled ? 1 : 0.55
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight

        Behavior on color {
            id: labelColorBehavior
            enabled: control._motionActive
            ColorAnimation { id: labelColorAnim; duration: Theme.scaledDuration(160) }
        }
    }

    background: Rectangle {
        id: bg
        color: control.emphasized ? Theme.accent : Theme.surface
        opacity: control.enabled ? 1 : 0.5
        radius: control.down ? 16 : 24
        border.width: control.visualFocus ? 3 : (control.outlined && !control.emphasized ? 1 : 0)
        border.color: control.visualFocus
            ? (control.emphasized ? Theme.onAccent : Theme.accent)
            : Theme.outline
        clip: true

        Behavior on radius {
            id: radiusBehavior
            enabled: control._motionActive
            Spring { id: radiusSpring; preset: control.springPreset }
        }

        // Expressive state layer for hover & press
        Rectangle {
            anchors.fill: parent
            radius: bg.radius
            color: control.emphasized ? Theme.onAccent : Theme.accent
            opacity: !control.enabled ? 0 : (control.down ? 0.16 : (control.hovered ? 0.08 : 0.0))
            Behavior on opacity {
                id: stateOpacityBehavior
                enabled: control._motionActive
                NumberAnimation { id: stateOpacityAnim; duration: Theme.scaledDuration(140) }
            }
        }

        // Optional radial aura on hover/press
        Rectangle {
            visible: control.glow && control.enabled && (control.hovered || control.down)
            width: Math.max(bg.width, bg.height) * 1.4
            height: width
            radius: width * 0.5
            anchors.centerIn: parent
            color: control.emphasized ? Theme.onAccent : Theme.accent
            opacity: control.down ? 0.16 : 0.09
            scale: control.down ? 0.92 : 1.0
            Behavior on scale {
                id: glowScaleBehavior
                enabled: control._motionActive
                Spring { id: glowScaleSpring; preset: "snappy" }
            }
        }
    }

    transform: Translate {
        x: control._magneticActive ? control._hoverOffsetX : 0
        y: control._magneticActive ? control._hoverOffsetY : 0
        Behavior on x {
            id: offsetXBehavior
            enabled: control._motionActive
            Spring { id: offsetXSpring; preset: "snappy" }
        }
        Behavior on y {
            id: offsetYBehavior
            enabled: control._motionActive
            Spring { id: offsetYSpring; preset: "snappy" }
        }
    }

    HoverHandler {
        id: hoverHandler
        enabled: control._magneticActive
        onPointChanged: {
            if (!hovered || control.width <= 0 || control.height <= 0)
                return
            var nx = (point.position.x / control.width - 0.5) * 2.0
            var ny = (point.position.y / control.height - 0.5) * 2.0
            var maxShift = 4.5 * Theme.effectiveIntensity
            control._hoverOffsetX = Math.max(-maxShift, Math.min(maxShift, nx * maxShift))
            control._hoverOffsetY = Math.max(-maxShift, Math.min(maxShift, ny * maxShift))
        }
        onHoveredChanged: {
            if (!hovered)
                control._resetMagneticOffset()
        }
    }

    scale: !control._motionActive || !control.enabled ? 1 : (control.down ? 0.96 : (control.hovered ? 1.02 : 1))
    Behavior on scale {
        id: scaleBehavior
        enabled: control._motionActive
        Spring { id: scaleSpring; preset: control.springPreset }
    }
}
