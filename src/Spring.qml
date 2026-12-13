import QtQuick

SpringAnimation {
    readonly property bool enabled: !Theme.reducedMotion
    spring: enabled ? 4.2 : 0
    damping: enabled ? 0.34 : 1
    epsilon: 0.01
}
