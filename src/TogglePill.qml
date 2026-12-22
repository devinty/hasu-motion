import QtQuick
import QtQuick.Controls

Switch {
    id: control

    property string springPreset: "bouncy"

    implicitWidth: Math.max(
        track.width,
        labelItem.text.length > 0 ? labelItem.implicitWidth : 0
    ) + control.leftPadding + control.rightPadding
    implicitHeight: Math.max(36, labelItem.implicitHeight + 8) + control.topPadding + control.bottomPadding
    spacing: 12
    font.pixelSize: Theme.bodySize

    Accessible.role: Accessible.CheckBox
    Accessible.name: control.text

    indicator: Item {
        id: indicatorBox
        x: control.leftPadding
        y: (control.height - height) * 0.5
        width: 56
        height: 32

        FocusRing {
            target: indicatorBox
            active: control.visualFocus
            radius: 16
        }

        Rectangle {
            id: track
            anchors.fill: parent
            radius: 16
            color: control.checked ? Theme.accent : Theme.surfaceHigh
            border.width: control.checked ? 0 : 2
            border.color: control.hovered ? Theme.accent : Theme.outlineStrong
            opacity: control.enabled ? 1.0 : 0.45

            Behavior on color {
                id: trackColorBehavior
                enabled: Theme.motionEnabled
                ColorAnimation { id: trackColorAnim; duration: Theme.scaledDuration(180) }
            }
            Behavior on border.color {
                id: trackBorderBehavior
                enabled: Theme.motionEnabled
                ColorAnimation { id: trackBorderAnim; duration: Theme.scaledDuration(140) }
            }

            Rectangle {
                id: thumb
                readonly property real baseSize: control.checked ? 24 : 20
                readonly property real stretchExtra: (control.down && Theme.motionEnabled) ? 6 : 0
                width: baseSize + stretchExtra
                height: baseSize - (control.down && Theme.motionEnabled ? 2 : 0)
                radius: height * 0.5
                y: (parent.height - height) * 0.5
                x: control.checked
                    ? (parent.width - width - 4)
                    : 6
                color: control.checked ? Theme.onAccent : Theme.ink

                Behavior on x {
                    id: thumbXBehavior
                    enabled: Theme.motionEnabled
                    Spring { id: thumbXSpring; preset: control.springPreset }
                }
                Behavior on width {
                    id: thumbWBehavior
                    enabled: Theme.motionEnabled
                    Spring { id: thumbWSpring; preset: "snappy" }
                }
                Behavior on height {
                    id: thumbHBehavior
                    enabled: Theme.motionEnabled
                    Spring { id: thumbHSpring; preset: "snappy" }
                }
                Behavior on color {
                    id: thumbColorBehavior
                    enabled: Theme.motionEnabled
                    ColorAnimation { id: thumbColorAnim; duration: Theme.scaledDuration(150) }
                }
            }
        }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            var active = Theme.motionEnabled
            trackColorBehavior.enabled = active
            trackBorderBehavior.enabled = active
            thumbXBehavior.enabled = active
            thumbWBehavior.enabled = active
            thumbHBehavior.enabled = active
            thumbColorBehavior.enabled = active
            if (!active) {
                if (thumbXSpring.running)
                    thumbXSpring.complete()
                if (thumbWSpring.running)
                    thumbWSpring.complete()
                if (thumbHSpring.running)
                    thumbHSpring.complete()
                if (thumbColorAnim.running)
                    thumbColorAnim.complete()
                if (trackColorAnim.running)
                    trackColorAnim.complete()
                if (trackBorderAnim.running)
                    trackBorderAnim.complete()
            }
        }
    }

    contentItem: Label {
        id: labelItem
        text: control.text
        font: control.font
        color: Theme.ink
        opacity: control.enabled ? 1.0 : 0.5
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        leftPadding: control.indicator.width + (text.length > 0 ? control.spacing : 0)
    }
}
