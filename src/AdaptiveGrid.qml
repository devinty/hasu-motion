import QtQuick
import QtQuick.Layouts

GridLayout {
    id: root

    property real minItemWidth: 220
    property int maxColumns: 4
    property real gap: Theme.itemSpacing

    readonly property real _safeMinW: isFinite(minItemWidth) ? Math.max(60, minItemWidth) : 220
    readonly property int _safeMaxCols: isFinite(maxColumns) ? Math.max(1, Math.floor(maxColumns)) : 4
    readonly property real _safeGap: isFinite(gap) ? Math.max(0, gap) : 12

    readonly property int computedColumns: {
        if (width <= 0)
            return Math.min(_safeMaxCols, 2)
        var raw = Math.floor((width + _safeGap) / (_safeMinW + _safeGap))
        return Math.max(1, Math.min(_safeMaxCols, raw))
    }

    columns: computedColumns
    columnSpacing: _safeGap
    rowSpacing: _safeGap
}
