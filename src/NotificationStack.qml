pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    property int maxVisible: 3
    property int defaultDurationMs: 4200
    property real spacing: Theme.spaceSm

    readonly property int count: itemsModel.count

    signal actionTriggered(int id)
    signal notificationDismissed(int id)

    property int _nextId: 1
    readonly property int _safeMax: isFinite(maxVisible) ? Math.max(1, Math.floor(maxVisible)) : 3

    function show(opts) {
        if (!opts)
            return -1
        var nid = _nextId++
        var tone = opts.tone ? String(opts.tone) : "info"
        var persistent = opts.persistent !== undefined ? Boolean(opts.persistent) : (tone === "danger")
        var dur = (opts.durationMs !== undefined && isFinite(opts.durationMs))
            ? Math.max(0, Math.floor(opts.durationMs))
            : defaultDurationMs
        if (persistent)
            dur = 0

        while (itemsModel.count >= _safeMax)
            itemsModel.remove(0)

        itemsModel.append({
            nid: nid,
            tone: tone,
            title: opts.title ? String(opts.title) : "",
            message: opts.message ? String(opts.message) : "",
            actionText: opts.actionText ? String(opts.actionText) : "",
            durationMs: dur
        })
        return nid
    }

    function dismiss(nid) {
        for (var i = 0; i < itemsModel.count; ++i) {
            if (itemsModel.get(i).nid === nid) {
                itemsModel.remove(i)
                notificationDismissed(nid)
                return true
            }
        }
        return false
    }

    function clear() {
        itemsModel.clear()
    }

    implicitWidth: 360
    implicitHeight: stackCol.implicitHeight
    z: 200

    ListModel { id: itemsModel }

    Column {
        id: stackCol
        width: root.width
        spacing: root.spacing

        Repeater {
            model: itemsModel
            delegate: InlineMessage {
                id: toast
                required property int nid
                required property string tone
                required property string title
                required property string message
                required property string actionText
                required property int durationMs

                width: stackCol.width
                tone: toast.tone
                title: toast.title
                message: toast.message
                actionText: toast.actionText
                dismissible: true
                onActionClicked: root.actionTriggered(toast.nid)
                onDismissed: root.dismiss(toast.nid)

                Timer {
                    running: toast.durationMs > 0
                    interval: Math.max(100, toast.durationMs)
                    repeat: false
                    onTriggered: root.dismiss(toast.nid)
                }
            }
        }
    }
}
