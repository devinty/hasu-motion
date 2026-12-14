import QtQuick
import QtQuick.Controls
import Hasu.Motion 1.0

Window {
    id: root
    width: 640
    height: 480
    visible: true
    color: Theme.canvas

    property alias springDynamics: dyn
    property alias revealItem: reveal
    property alias staggerGroup: sGroup
    property alias staggerItem0: sItem0
    property alias staggerItem1: sItem1
    property alias staggerItem2: sItem2
    property alias morphCard: morph
    property alias heroScope: hScope
    property alias heroA: hA
    property alias heroB: hB
    property alias togglePill: pill
    property alias expressiveText: expText
    property alias numericText: numText
    property alias auroraGlow: glow
    property alias liquidBackdrop: backdrop
    property alias shimmerEffect: shimmer
    property alias gestureCard: gCard
    property alias elasticSheet: eSheet
    property alias inkHalo: halo

    property bool heroShowB: false
    property int dismissedDirs: 0
    property int snappedCount: 0

    SpringDynamics {
        id: dyn
        preset: "snappy"
        target: 0
    }

    Reveal {
        id: reveal
        x: 10
        y: 10
        width: 100
        height: 40
        shown: false
        mode: "slideUp"
        Rectangle { anchors.fill: parent; color: Theme.accent }
    }

    StaggerGroup {
        id: sGroup
        shown: false
        stepDelay: 35
        reverseOnExit: true
    }

    Row {
        x: 10
        y: 60
        spacing: 8
        StaggerItem {
            id: sItem0
            group: sGroup
            index: 0
            count: 3
            width: 30
            height: 20
            Rectangle { anchors.fill: parent; color: Theme.accent }
        }
        StaggerItem {
            id: sItem1
            group: sGroup
            index: 1
            count: 3
            width: 30
            height: 20
            Rectangle { anchors.fill: parent; color: Theme.accent }
        }
        StaggerItem {
            id: sItem2
            group: sGroup
            index: 2
            count: 3
            width: 30
            height: 20
            Rectangle { anchors.fill: parent; color: Theme.accent }
        }
    }

    ContainerTransform {
        id: morph
        x: 20
        y: 100
        compactWidth: 120
        compactHeight: 40
        expandedWidth: 260
        expandedHeight: 140
        compactContent: Component { Item { } }
        expandedContent: Component { Item { } }
    }

    SharedElementScope {
        id: hScope
        x: 300
        y: 20
        width: 300
        height: 160

        SharedElement {
            id: hA
            scope: hScope
            heroId: "card"
            active: !root.heroShowB
            x: 10
            y: 10
            width: 80
            height: 50
            color: Theme.accent
            label: "A"
        }

        SharedElement {
            id: hB
            scope: hScope
            heroId: "card"
            active: root.heroShowB
            x: 160
            y: 40
            width: 130
            height: 110
            color: Theme.accentSecondary
            label: "B"
        }
    }

    TogglePill {
        id: pill
        x: 20
        y: 160
        text: "Motion"
        checked: false
    }

    ExpressiveText {
        id: expText
        x: 20
        y: 210
        width: 240
        text: "Hello Motion"
        role: "title"
        mode: "words"
    }

    ExpressiveText {
        id: numText
        x: 20
        y: 250
        numeric: true
        value: 100
        decimals: 0
        suffix: "%"
    }

    AuroraGlow {
        id: glow
        x: 20
        y: 290
        width: 80
        height: 80
        pulse: true
    }

    LiquidBackdrop {
        id: backdrop
        x: 110
        y: 290
        width: 120
        height: 80
    }

    ShimmerEffect {
        id: shimmer
        x: 240
        y: 290
        width: 120
        height: 80
    }

    InkHalo {
        id: halo
        x: 370
        y: 290
        width: 80
        height: 80
    }

    GestureCard {
        id: gCard
        x: 340
        y: 190
        width: 140
        height: 80
        dismissible: true
        dismissThreshold: 80
        dismissDistance: 280
        onDismissed: function(dir) { root.dismissedDirs = dir }
        onSnappedBack: ++root.snappedCount
    }

    ElasticSheet {
        id: eSheet
        x: 490
        y: 200
        width: 140
        height: 260
        collapsedHeight: 48
    }
}
