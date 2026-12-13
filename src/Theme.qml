pragma Singleton
import QtQuick

QtObject {
    property bool dark: true
    property bool reducedMotion: false
    readonly property color canvas: dark ? "#171329" : "#f7efff"
    readonly property color surface: dark ? "#29213f" : "#ffffff"
    readonly property color ink: dark ? "#fff4fd" : "#211633"
    readonly property color accent: dark ? "#e9abfa" : "#713586"
    readonly property color onAccent: dark ? "#30123d" : "#ffffff"
    readonly property int unit: 8
    readonly property int corner: 32
}
