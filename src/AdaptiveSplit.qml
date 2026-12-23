import QtQuick

Item {
    id: root

    property real stackBreakpoint: 720
    property real minFirstWidth: 220
    property real maxFirstWidth: 520
    property real preferredRatio: 0.42 // 0.1..0.9
    property real spacing: Theme.itemSpacing
    property bool resizable: false
    property bool singlePane: false
    property int selectedPane: 0 // 0 = first, 1 = second (used when singlePane is true)

    property alias firstContent: firstHost.data
    property alias secondContent: secondHost.data

    readonly property bool stacked: !singlePane && root.width > 0 && root.width < (isFinite(stackBreakpoint) ? stackBreakpoint : 720)
    readonly property real _safeSpacing: isFinite(spacing) ? Math.max(0, spacing) : 12
    readonly property real _safeMinFirst: isFinite(minFirstWidth) ? Math.max(80, minFirstWidth) : 220
    readonly property real _safeMaxFirst: isFinite(maxFirstWidth) ? Math.max(_safeMinFirst, maxFirstWidth) : 520
    readonly property real _dividerSize: resizable && !stacked && !singlePane ? 8 : 0

    property real _userRatio: isFinite(preferredRatio) ? Math.max(0.1, Math.min(0.9, preferredRatio)) : 0.42
    onPreferredRatioChanged: {
        if (!dragHandler.active && isFinite(preferredRatio))
            _userRatio = Math.max(0.1, Math.min(0.9, preferredRatio))
    }

    readonly property real firstPaneWidth: {
        if (singlePane)
            return selectedPane === 0 ? Math.max(0, width) : 0
        if (stacked)
            return Math.max(0, width)
        var avail = Math.max(0, width - _safeSpacing - _dividerSize)
        var desired = avail * _userRatio
        return Math.max(Math.min(_safeMinFirst, avail * 0.5), Math.min(_safeMaxFirst, desired, avail - Math.min(180, avail * 0.4)))
    }

    readonly property real secondPaneWidth: {
        if (singlePane)
            return selectedPane === 1 ? Math.max(0, width) : 0
        if (stacked)
            return Math.max(0, width)
        return Math.max(0, width - firstPaneWidth - _safeSpacing - _dividerSize)
    }

    implicitWidth: 640
    implicitHeight: stacked
        ? (firstHost.implicitHeight + _safeSpacing + secondHost.implicitHeight)
        : (singlePane
            ? (selectedPane === 0 ? firstHost.implicitHeight : secondHost.implicitHeight)
            : Math.max(firstHost.implicitHeight, secondHost.implicitHeight))

    // Both hosts stay alive so switching between side-by-side/stacked/single never destroys state.
    Item {
        id: firstHost
        visible: !root.singlePane || root.selectedPane === 0
        enabled: visible
        x: 0
        y: 0
        width: root.firstPaneWidth
        height: root.stacked ? implicitHeight : Math.max(0, root.height)
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
    }

    Item {
        id: dividerHandle
        visible: root.resizable && !root.stacked && !root.singlePane
        x: root.firstPaneWidth + (root._safeSpacing + root._dividerSize - width) * 0.5
        y: 0
        width: Math.max(8, root._dividerSize)
        height: Math.max(0, root.height)
        z: 5

        Rectangle {
            anchors.centerIn: parent
            width: dragHandler.active || hoverHandler.hovered ? 4 : 2
            height: Math.max(24, Math.min(64, parent.height * 0.35))
            radius: 2
            color: dragHandler.active ? Theme.accent : (hoverHandler.hovered ? Theme.outlineStrong : Theme.divider)
        }

        HoverHandler {
            id: hoverHandler
            cursorShape: Qt.SplitHCursor
        }

        DragHandler {
            id: dragHandler
            target: null
            yAxis.enabled: false
            onActiveTranslationChanged: {
                if (!active || root.width <= 0)
                    return
                var avail = Math.max(1, root.width - root._safeSpacing - root._dividerSize)
                var nextW = firstHost.width + centroid.position.x - dividerHandle.width * 0.5
                root._userRatio = Math.max(0.15, Math.min(0.85, nextW / avail))
            }
        }
    }

    Item {
        id: secondHost
        visible: !root.singlePane || root.selectedPane === 1
        enabled: visible
        x: (root.stacked || root.singlePane) ? 0 : (root.firstPaneWidth + root._safeSpacing + root._dividerSize)
        y: root.stacked ? (firstHost.height + root._safeSpacing) : 0
        width: root.secondPaneWidth
        height: root.stacked ? implicitHeight : Math.max(0, root.height)
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
    }
}
