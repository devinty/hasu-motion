import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

AbstractButton {
    id: control

    property bool selected: false
    property bool removable: false
    property bool hasCount: false
    property int count: 0
    property bool compact: false
    property string tone: "accent" // "accent" | "neutral" | "info" | "success" | "warning" | "danger"

    signal removed()

    readonly property color _fg: {
        if (!control.enabled)
            return Theme.inkDisabled
        if (selected) {
            switch (tone) {
            case "success":
                return Theme.success
            case "warning":
                return Theme.warning
            case "danger":
                return Theme.danger
            case "info":
                return Theme.info
            case "neutral":
                return Theme.ink
            case "accent":
            default:
                return Theme.accent
            }
        }
        return Theme.ink
    }
    readonly property color _bg: {
        if (!control.enabled)
            return Theme.surfaceDisabled
        if (selected) {
            switch (tone) {
            case "success":
                return Theme.successSoft
            case "warning":
                return Theme.warningSoft
            case "danger":
                return Theme.dangerSoft
            case "info":
                return Theme.infoSoft
            case "neutral":
                return Theme.surfaceHigh
            case "accent":
            default:
                return Theme.accentSoft
            }
        }
        return control.hovered ? Theme.surfaceHigh : Theme.surfaceSubtle
    }

    readonly property real _padX: compact ? 10 : 12

    implicitHeight: Math.max(compact ? 26 : Theme.chipHeight, labelItem.implicitHeight + (compact ? 8 : 12))
    implicitWidth: Math.max(implicitHeight, contentRow.implicitWidth + leftPadding + rightPadding + 4)
    leftPadding: _padX
    rightPadding: removable ? 6 : _padX
    hoverEnabled: true
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.checked: selected
    Accessible.name: hasCount ? qsTr("%1 (%2)").arg(text).arg(count) : text

    onClicked: control.toggled()

    background: Rectangle {
        id: bg
        radius: height * 0.5
        color: control._bg
        border.width: control.selected || Theme.isHighContrast ? 1 : 1
        border.color: control.enabled && control.selected
            ? control._fg
            : (control.hovered && control.enabled ? Theme.outlineStrong : Theme.outline)

        FocusRing {
            target: bg
            active: control.visualFocus
            radius: bg.radius
            strokeWidth: Theme.focusStrokeWidth
            outset: 2
        }
    }

    contentItem: RowLayout {
        id: contentRow
        spacing: 6

        Label {
            id: labelItem
            text: control.text
            color: control._fg
            font.pixelSize: control.compact ? Theme.captionSize : Theme.labelMediumSize
            font.bold: control.selected
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            visible: control.hasCount
            implicitWidth: Math.max(18, countLbl.implicitWidth + 8)
            implicitHeight: 18
            radius: 9
            color: control.selected ? control._fg : Theme.surfaceHigh
            Label {
                id: countLbl
                anchors.centerIn: parent
                text: String(control.count)
                font.pixelSize: Theme.captionSize - 1
                font.bold: true
                color: control.selected
                    ? (control.tone === "accent" ? Theme.onAccent : (Theme.dark ? "#161124" : "#ffffff"))
                    : Theme.inkMuted
            }
        }

        // Remove button stops event propagation so removing never toggles selection.
        Item {
            visible: control.removable
            Layout.preferredWidth: 18
            Layout.preferredHeight: 18
            Layout.alignment: Qt.AlignVCenter

            Rectangle {
                anchors.fill: parent
                radius: 9
                color: rmMouse.containsMouse ? Theme.pressLayer : "transparent"
                Label {
                    anchors.centerIn: parent
                    text: "×"
                    color: control._fg
                    font.pixelSize: 13
                    font.bold: true
                }
            }

            MouseArea {
                id: rmMouse
                anchors.fill: parent
                hoverEnabled: control.enabled
                enabled: control.enabled
                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Remove %1").arg(control.text)
                onClicked: function(mouse) {
                    mouse.accepted = true
                    control.removed()
                }
            }
        }
    }
}
