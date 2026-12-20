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
    property bool _restarting: false

    signal restarted()

    function registerIndex(idx) {
        if (isFinite(idx) && idx > _highestIndex)
            _highestIndex = Math.floor(idx)
    }

    function restart() {
        _restartTimer.stop()
        if (!Theme.motionEnabled) {
            _restarting = true
            shown = true
            _restarting = false
            restarted()
            return
        }
        _restarting = true
        shown = false
        _restarting = false
        _restartTimer.restart()
    }

    onShownChanged: {
        // An explicit external change to `shown` cancels any pending restart().
        if (!_restarting && _restartTimer.running)
            _restartTimer.stop()
    }

    Component.onDestruction: {
        _restartTimer.stop()
    }

    property Timer _restartTimer: Timer {
        interval: 16
        repeat: false
        onTriggered: {
            root._restarting = true
            root.shown = true
            root._restarting = false
            root.restarted()
        }
    }
}
