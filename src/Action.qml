import QtQuick
import QtQuick.Controls

Button {
    id: control
    property bool emphasized: true
    property bool outlined: false
    property bool glow: false
    property bool magnetic: false
    property string springPreset: "expressive"
    // Additive Theme 2.0 opt-in variants ("" preserves exact legacy emphasized/outlined behavior)
    property string variant: "" // "" | "primary" | "secondary" | "outlined" | "text" | "destructive" | "compact" | "icon"
    property bool loading: false
    property string iconText: ""

    readonly property bool _isPrimary: variant === "primary" || (variant === "" && emphasized)
    readonly property bool _isSecondary: variant === "secondary"
    readonly property bool _isOutlined: variant === "outlined" || (variant === "" && outlined && !emphasized)
    readonly property bool _isTextOnly: variant === "text"
    readonly property bool _isDestructive: variant === "destructive"
    readonly property bool _isCompact: variant === "compact"
    readonly property bool _isIconOnly: variant === "icon"
    readonly property bool _interactive: control.enabled && !control.loading

    readonly property color _bgColor: {
        if (_isDestructive)
            return Theme.danger
        if (_isSecondary)
            return Theme.accentSoft
        if (_isTextOnly || _isIconOnly || _isOutlined)
            return _isOutlined ? Theme.surface : "transparent"
        if (_isPrimary)
            return Theme.accent
        return Theme.surface
    }
    readonly property color _fgColor: {
        if (_isDestructive)
            return Theme.dark ? "#2b0c12" : "#ffffff"
        if (_isPrimary)
            return Theme.onAccent
        if (_isTextOnly)
            return Theme.accent
        return Theme.ink
    }

    property real _hoverOffsetX: 0
    property real _hoverOffsetY: 0

    readonly property bool _motionActive: Theme.motionEnabled
    readonly property bool _magneticActive: control.enabled && control.magnetic && control._motionActive

    function _resetMagneticOffset() {
        control._hoverOffsetX = 0
        control._hoverOffsetY = 0
    }

    on_MagneticActiveChanged: {
        if (!_magneticActive)
            _resetMagneticOffset()
    }

    on_MotionActiveChanged: {
        // Set behavior enablement synchronously before completing running animations so
        // binding re-evaluation on control.scale/radius does not trigger a new spring.
        scaleBehavior.enabled = _motionActive
        radiusBehavior.enabled = _motionActive
        offsetXBehavior.enabled = _motionActive
        offsetYBehavior.enabled = _motionActive
        glowScaleBehavior.enabled = _motionActive
        stateOpacityBehavior.enabled = _motionActive
        labelColorBehavior.enabled = _motionActive
        if (!_motionActive) {
            _resetMagneticOffset()
            if (scaleSpring.running)
                scaleSpring.complete()
            if (radiusSpring.running)
                radiusSpring.complete()
            if (offsetXSpring.running)
                offsetXSpring.complete()
            if (offsetYSpring.running)
                offsetYSpring.complete()
            if (glowScaleSpring.running)
                glowScaleSpring.complete()
            if (stateOpacityAnim.running)
                stateOpacityAnim.complete()
            if (labelColorAnim.running)
                labelColorAnim.complete()
        }
    }

    readonly property real _basePadX: _isIconOnly ? 8 : (_isCompact ? 14 : 20)
    readonly property real _leadingExtra: (loading ? 22 : 0) + (iconText.length > 0 && !_isIconOnly ? Math.round(font.pixelSize * 0.9) + 8 : 0)

    implicitHeight: _isCompact || _isIconOnly
        ? Math.max(Theme.compactControlHeight, implicitContentHeight + topPadding + bottomPadding)
        : Math.max(48, implicitContentHeight + topPadding + bottomPadding)
    implicitWidth: _isIconOnly
        ? Math.max(Theme.compactControlHeight, implicitHeight)
        : Math.max(_isCompact ? 48 : 64, implicitContentWidth + leftPadding + rightPadding)
    leftPadding: _basePadX + _leadingExtra
    rightPadding: _basePadX
    font.bold: !_isTextOnly

    Accessible.role: Accessible.Button
    Accessible.name: control.loading ? qsTr("%1 (loading)").arg(control.text) : control.text

    Keys.onSpacePressed: function(event) {
        if (control.loading)
            event.accepted = true
        else
            event.accepted = false
    }
    Keys.onReturnPressed: function(event) {
        if (control.loading)
            event.accepted = true
        else
            event.accepted = false
    }

    contentItem: Label {
        text: control._isIconOnly ? control.iconText : control.text
        font: control.font
        color: control._fgColor
        opacity: control.enabled ? 1 : 0.55
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight

        Behavior on color {
            id: labelColorBehavior
            enabled: control._motionActive
            ColorAnimation { id: labelColorAnim; duration: Theme.scaledDuration(160) }
        }
    }

    // Loading spinner and leading icon overlay (keeps contentItem strictly as Label for compatibility)
    Row {
        visible: control.loading || (control.iconText.length > 0 && !control._isIconOnly)
        x: control._basePadX
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        z: 2

        Item {
            visible: control.loading
            width: 14
            height: 14
            anchors.verticalCenter: parent.verticalCenter
            Rectangle {
                anchors.fill: parent
                radius: 7
                color: "transparent"
                border.width: 2
                border.color: Qt.rgba(control._fgColor.r, control._fgColor.g, control._fgColor.b, 0.35)
                Rectangle {
                    width: 6
                    height: 6
                    radius: 3
                    x: 4
                    y: -1
                    color: control._fgColor
                }
                RotationAnimator on rotation {
                    running: control.loading && control.visible && Theme.motionEnabled
                    from: 0; to: 360; duration: 750; loops: Animation.Infinite
                }
            }
        }
        Label {
            visible: control.iconText.length > 0 && !control._isIconOnly
            text: control.iconText
            font: control.font
            color: control._fgColor
            opacity: control._interactive ? 1 : 0.55
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    // Block repeat pointer activation while loading without overwriting consumer `enabled` binding
    MouseArea {
        anchors.fill: parent
        visible: control.loading
        acceptedButtons: Qt.AllButtons
        z: 3
        onPressed: function(mouse) { mouse.accepted = true }
    }

    background: Rectangle {
        id: bg
        color: control._bgColor
        opacity: control.enabled ? (control.loading ? 0.85 : 1) : 0.5
        radius: control.down && control._interactive ? 16 : (control._isCompact ? 16 : 24)
        border.width: control.visualFocus
            ? Math.max(2, Theme.focusStrokeWidth + 1)
            : (control._isOutlined ? (Theme.isHighContrast ? 2 : 1) : 0)
        border.color: control.visualFocus
            ? (control._isPrimary || control._isDestructive ? control._fgColor : Theme.accent)
            : (Theme.isHighContrast ? Theme.outlineStrong : Theme.outline)
        clip: true

        Behavior on radius {
            id: radiusBehavior
            enabled: control._motionActive
            Spring { id: radiusSpring; preset: control.springPreset }
        }

        // Expressive state layer for hover & press
        Rectangle {
            anchors.fill: parent
            radius: bg.radius
            color: (control._isPrimary || control._isDestructive) ? control._fgColor : Theme.accent
            opacity: !control._interactive ? 0 : (control.down ? 0.16 : (control.hovered ? 0.08 : 0.0))
            Behavior on opacity {
                id: stateOpacityBehavior
                enabled: control._motionActive
                NumberAnimation { id: stateOpacityAnim; duration: Theme.scaledDuration(140) }
            }
        }

        // Optional radial aura on hover/press
        Rectangle {
            visible: control.glow && control._interactive && (control.hovered || control.down)
            width: Math.max(bg.width, bg.height) * 1.4
            height: width
            radius: width * 0.5
            anchors.centerIn: parent
            color: (control._isPrimary || control._isDestructive) ? control._fgColor : Theme.accent
            opacity: control.down ? 0.16 : 0.09
            scale: control.down ? 0.92 : 1.0
            Behavior on scale {
                id: glowScaleBehavior
                enabled: control._motionActive
                Spring { id: glowScaleSpring; preset: "snappy" }
            }
        }
    }

    transform: Translate {
        x: control._magneticActive ? control._hoverOffsetX : 0
        y: control._magneticActive ? control._hoverOffsetY : 0
        Behavior on x {
            id: offsetXBehavior
            enabled: control._motionActive
            Spring { id: offsetXSpring; preset: "snappy" }
        }
        Behavior on y {
            id: offsetYBehavior
            enabled: control._motionActive
            Spring { id: offsetYSpring; preset: "snappy" }
        }
    }

    HoverHandler {
        id: hoverHandler
        enabled: control._magneticActive
        onPointChanged: {
            if (!hovered || control.width <= 0 || control.height <= 0)
                return
            var nx = (point.position.x / control.width - 0.5) * 2.0
            var ny = (point.position.y / control.height - 0.5) * 2.0
            var maxShift = 4.5 * Theme.effectiveIntensity
            control._hoverOffsetX = Math.max(-maxShift, Math.min(maxShift, nx * maxShift))
            control._hoverOffsetY = Math.max(-maxShift, Math.min(maxShift, ny * maxShift))
        }
        onHoveredChanged: {
            if (!hovered)
                control._resetMagneticOffset()
        }
    }

    scale: !control._motionActive || !control.enabled ? 1 : (control.down ? 0.96 : (control.hovered ? 1.02 : 1))
    Behavior on scale {
        id: scaleBehavior
        enabled: control._motionActive
        Spring { id: scaleSpring; preset: control.springPreset }
    }
}
