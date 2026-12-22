import QtQuick

Item {
    id: root

    property bool loading: true
    property string variant: "block" // "block" | "text" | "circle"
    property string tone: "subtle" // "subtle" | "high"
    property real cornerRadius: variant === "circle"
        ? Math.min(width, height) * 0.5
        : (variant === "text" ? 6 : Theme.cornerSmall)
    property color shimmerColor: Theme.ink
    property real shimmerIntensity: 0.14
    property int cycleDuration: 1500

    default property alias contentData: contentLayer.data

    implicitWidth: variant === "circle" ? 40 : (variant === "text" ? 160 : 200)
    implicitHeight: variant === "circle" ? 40 : (variant === "text" ? 14 : 64)

    readonly property color _baseColor: tone === "high" ? Theme.surfaceHigh : Theme.surfaceSubtle
    readonly property bool _shimmerActive: root.loading && root.visible && Theme.motionEnabled
        && root.width > 0 && root.height > 0 && root.opacity > 0.001

    property real _contentOpacity: loading ? 0.0 : 1.0
    Behavior on _contentOpacity {
        id: contentFadeBehavior
        enabled: Theme.motionEnabled
        NumberAnimation { id: contentFadeAnim; duration: Theme.scaledDuration(Theme.durationMedium); easing.type: Easing.OutCubic }
    }

    Connections {
        target: Theme
        function onMotionEnabledChanged() {
            if (!Theme.motionEnabled) {
                contentFadeBehavior.enabled = false
                if (contentFadeAnim.running)
                    contentFadeAnim.complete()
            } else {
                contentFadeBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
                root._contentOpacity = Qt.binding(function() { return root.loading ? 0.0 : 1.0 })
            }
        }
    }

    // Real content fades in smoothly once loading finishes
    Item {
        id: contentLayer
        anchors.fill: parent
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
        opacity: Theme.motionEnabled ? root._contentOpacity : (root.loading ? 0.0 : 1.0)
        visible: opacity > 0.01
        enabled: !root.loading
    }

    // Calm tonal placeholder + opt-in shimmer sweep (completely stopped when loaded)
    Rectangle {
        id: placeholder
        anchors.fill: parent
        radius: isFinite(root.cornerRadius) ? Math.max(0, root.cornerRadius) : 0
        color: root._baseColor
        opacity: Theme.motionEnabled ? (1.0 - root._contentOpacity) : (root.loading ? 1.0 : 0.0)
        visible: opacity > 0.01
        clip: true

        ShimmerEffect {
            anchors.fill: parent
            running: root._shimmerActive
            color: root.shimmerColor
            intensity: root.shimmerIntensity
            cornerRadius: placeholder.radius
            cycleDuration: root.cycleDuration
        }
    }
}
