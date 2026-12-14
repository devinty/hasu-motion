import QtQuick

QtObject {
    id: root

    property bool shown: true
    property int stepDelay: 45
    property bool reverseOnExit: true
    property string mode: "slideUp"
    property real distance: 20
    property string springPreset: "expressive"

    property int _highestIndex: 0

    signal restarted()

    function registerIndex(idx) {
        if (idx > _highestIndex)
            _highestIndex = idx
    }

    function restart() {
        shown = false
        _restartTimer.restart()
    }

    property Timer _restartTimer: Timer {
        interval: 16
        repeat: false
        onTriggered: {
            root.shown = true
            root.restarted()
        }
    }
}
