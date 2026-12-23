import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property string label: ""
    property real value: 0
    property bool hasValue: true
    property string missingText: "—"
    property int decimals: 0
    property string prefix: ""
    property string suffix: ""
    property string deltaText: ""
    property string deltaTone: "neutral"
    property string role: "headline"
    property bool animate: true
    property color valueColor: Theme.ink

    readonly property bool isValidValue: hasValue && isFinite(value)
    readonly property int _safeDecimals: isFinite(decimals) ? Math.max(0, Math.min(8, Math.round(decimals))) : 0

    implicitWidth: Math.max(120, col.implicitWidth)
    implicitHeight: col.implicitHeight
    Accessible.role: Accessible.StaticText
    Accessible.name: label.length > 0
        ? (label + ": " + (isValidValue ? (prefix + value.toFixed(_safeDecimals) + suffix) : missingText))
        : (isValidValue ? (prefix + value.toFixed(_safeDecimals) + suffix) : missingText)

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 4

        Label {
            visible: root.label.length > 0
            Layout.fillWidth: true
            text: root.label
            color: Theme.inkMuted
            font.pixelSize: Theme.captionSize
            elide: Text.ElideRight
        }

        Flow {
            Layout.fillWidth: true
            spacing: Theme.spaceSm

            ExpressiveText {
                visible: root.isValidValue
                numeric: root.animate
                value: root.isValidValue ? root.value : 0
                decimals: root._safeDecimals
                prefix: root.prefix
                suffix: root.suffix
                text: root.isValidValue ? (root.prefix + root.value.toFixed(root._safeDecimals) + root.suffix) : ""
                role: root.role
                mode: "simple"
                tabularNums: true
                color: root.valueColor
            }

            Label {
                visible: !root.isValidValue
                text: root.missingText
                color: Theme.inkMuted
                font.pixelSize: Theme.headlineSize
                font.bold: true
            }

            StateBadge {
                visible: root.deltaText.length > 0
                text: root.deltaText
                tone: root.deltaTone
                compact: true
            }
        }
    }
}
