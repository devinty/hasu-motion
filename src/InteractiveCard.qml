import QtQuick
import QtQuick.Controls

AbstractButton {
    id: control

    property string tone: "elevated" // "default" | "subtle" | "elevated" | "high" | "accent"
    property bool selected: false
    property bool outlined: true
    property bool ripple: true
    property real cornerRadius: Theme.cornerMedium
    property real pressScale: 0.985
    property real hoverScale: 1.008
    property string springPreset: "snappy"
    property bool animateTone: false

    default property alias cardContent: bodyLayer.data

    padding: Theme.spaceMd
    hoverEnabled: true
    activeFocusOnTab: true
    Accessible.role: Accessible.Button

    implicitWidth: Math.max(120, implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(56, implicitContentHeight + topPadding + bottomPadding)

    readonly property bool _motionActive: Theme.motionEnabled
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0, cornerRadius) : 0
    readonly property real _safePressScale: isFinite(pressScale) ? pressScale : 1.0
    readonly property real _safeHoverScale: isFinite(hoverScale) ? hoverScale : 1.0

    on_MotionActiveChanged: {
        scaleBehavior.enabled = _motionActive
        borderBehavior.enabled = _motionActive
        stateLayerBehavior.enabled = _motionActive
        if (!_motionActive) {
            if (scaleSpring.running)
                scaleSpring.complete()
            if (borderAnim.running)
                borderAnim.complete()
            if (stateLayerAnim.running)
                stateLayerAnim.complete()
            control.scale = Qt.binding(function() {
                return !control._motionActive || !control.enabled
                    ? 1.0
                    : (control.down ? control._safePressScale : (control.hovered ? control._safeHoverScale : 1.0))
            })
        }
    }

    scale: !_motionActive || !control.enabled
        ? 1.0
        : (control.down ? control._safePressScale : (control.hovered ? control._safeHoverScale : 1.0))

    Behavior on scale {
        id: scaleBehavior
        enabled: control._motionActive
        Spring { id: scaleSpring; preset: control.springPreset }
    }

    background: Surface {
        id: surfaceBg
        tone: control.selected ? "accent" : control.tone
        outlined: control.outlined && !control.selected
        cornerRadius: control._safeRadius
        animateTone: control.animateTone
        padding: 0
        opacity: control.enabled ? 1.0 : 0.55

        Rectangle {
            anchors.fill: parent
            radius: surfaceBg.cornerRadius
            color: "transparent"
            border.width: control.selected ? 2 : (control.hovered && control.enabled ? 1 : 0)
            border.color: control.selected ? Theme.accent : Theme.outlineStrong

            Behavior on border.color {
                id: borderBehavior
                enabled: control._motionActive
                ColorAnimation { id: borderAnim; duration: Theme.scaledDuration(Theme.durationFast) }
            }
        }

        // Restrained hover & press tonal overlay
        Rectangle {
            anchors.fill: parent
            radius: surfaceBg.cornerRadius
            color: Theme.accent
            opacity: !control.enabled
                ? 0.0
                : (control.down ? 0.10 : (control.hovered ? 0.05 : 0.0))

            Behavior on opacity {
                id: stateLayerBehavior
                enabled: control._motionActive
                NumberAnimation { id: stateLayerAnim; duration: Theme.scaledDuration(Theme.durationFast) }
            }
        }

        InkHalo {
            id: halo
            anchors.fill: parent
            visible: control.ripple && control.enabled
            cornerRadius: surfaceBg.cornerRadius
            color: Theme.accent
            maxOpacity: 0.16
        }

        FocusRing {
            target: surfaceBg
            active: control.visualFocus
            radius: control._safeRadius
            strokeWidth: Theme.focusStrokeWidth
            outset: Theme.focusOutset
        }
    }

    onPressed: {
        if (control.ripple && control.enabled)
            halo.burst(control.pressX, control.pressY)
    }
    onReleased: halo.release()
    onCanceled: halo.release()

    contentItem: Item {
        id: bodyLayer
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
        opacity: control.enabled ? 1.0 : 0.65
    }
}
