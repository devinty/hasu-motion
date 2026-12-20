import QtQuick

SpringAnimation {
    id: root
    property string preset: "expressive"
    property real intensityScale: 1.0
    readonly property bool enabled: Theme.motionEnabled
    readonly property var _base: Theme.springPresetParams(preset)
    readonly property var _scaled: Theme.scaledSpring(
        _base.spring * (isFinite(intensityScale) ? Math.max(0.0, intensityScale) : 1.0),
        _base.damping
    )

    spring: enabled ? _scaled.spring : 0
    damping: enabled ? _scaled.damping : 1
    epsilon: 0.01
}
