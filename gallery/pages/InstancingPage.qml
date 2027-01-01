pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}

    property string currentPattern: "spiral"
    property string currentShape: "dot"
    property string currentAnimation: "float"
    property string currentPointerMode: "repel"
    property bool interactiveField: true
    property bool showLinks: true
    property bool useCustomDelegate: false
    property real instanceCount: 56
    property real jitterAmount: 0.12
    property real motionAmplitude: 10
    property int currentSeed: 1337

    readonly property var patternOptions: [
        { label: qsTr("Grid"), value: "grid" },
        { label: qsTr("Radial"), value: "radial" },
        { label: qsTr("Spiral"), value: "spiral" },
        { label: qsTr("Wave"), value: "wave" },
        { label: qsTr("Scatter"), value: "scatter" }
    ]
    readonly property var shapeOptions: [
        { label: qsTr("Dot"), value: "dot" },
        { label: qsTr("Square"), value: "square" },
        { label: qsTr("Ring"), value: "ring" },
        { label: qsTr("Diamond"), value: "diamond" },
        { label: qsTr("Pill"), value: "pill" },
        { label: qsTr("Line"), value: "line" },
        { label: qsTr("Cross"), value: "cross" }
    ]
    readonly property var animationOptions: [
        { label: qsTr("Float"), value: "float" },
        { label: qsTr("Pulse"), value: "pulse" },
        { label: qsTr("Orbit"), value: "orbit" },
        { label: qsTr("Wave"), value: "wave" },
        { label: qsTr("None"), value: "none" }
    ]

    function indexOfOption(opts, val) {
        for (var i = 0; i < opts.length; ++i) {
            if (opts[i].value === val)
                return i
        }
        return 0
    }

    Component {
        id: badgeDelegate
        Item {
            id: delegateItem
            required property var modelData
            readonly property var live: field.sampleInstance(modelData.index)
            readonly property real sz: live ? Math.max(16, live.size * 2.2 * live.scale) : 20
            x: live ? live.x - width * 0.5 : 0
            y: live ? live.y - height * 0.5 : 0
            width: sz
            height: sz
            rotation: live ? live.rotation : 0
            opacity: live ? live.opacity : 0

            Rectangle {
                anchors.fill: parent
                radius: Math.min(Theme.cornerSm, width * 0.35)
                color: delegateItem.live ? Qt.rgba(delegateItem.live.color.r, delegateItem.live.color.g, delegateItem.live.color.b, 0.22) : Theme.accentSoft
                border.width: 1
                border.color: delegateItem.live ? delegateItem.live.color : Theme.accent

                Label {
                    anchors.centerIn: parent
                    text: String(delegateItem.modelData.index + 1)
                    color: Theme.ink
                    font.pixelSize: Math.max(8, Math.min(11, Math.round(parent.width * 0.36)))
                    font.bold: true
                }
            }
        }
    }

    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

        ExpressiveText {
            Layout.fillWidth: true
            text: qsTr("Procedural Instancing")
            role: "headline"
            mode: "words"
        }

        Label {
            text: qsTr("Deterministic seeded distributions with a single shared frame driver, interactive pointer force fields, optional constellation links, built-in Canvas shapes, and zero-churn custom QML delegates.")
            color: Theme.inkMuted
            font.pixelSize: Theme.bodySize
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }

        // Main interactive stage
        Surface {
            Layout.fillWidth: true
            Layout.preferredHeight: 310
            tone: "subtle"
            outlined: true
            padding: 0
            clip: true

            ProceduralInstancing {
                id: field
                anchors.fill: parent
                count: page.useCustomDelegate ? Math.min(48, Math.round(page.instanceCount)) : Math.round(page.instanceCount)
                seed: page.currentSeed
                pattern: page.currentPattern
                shape: page.currentShape
                animation: page.currentAnimation
                amplitude: page.motionAmplitude
                jitter: page.jitterAmount
                baseSize: 12
                sizeVariance: 0.45
                rotationVariance: page.currentShape === "dot" || page.currentShape === "ring" ? 0 : 28
                connectDistance: page.showLinks ? 72 : 0
                connectOpacity: 0.32
                interactive: page.interactiveField
                pointerMode: page.currentPointerMode
                pointerRadius: 120
                pointerStrength: 36
                delegate: page.useCustomDelegate ? badgeDelegate : null
                accessibleLabel: qsTr("Procedural instancing preview field")
            }

            // Live diagnostics pill
            Rectangle {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.margins: Theme.spaceMd
                radius: Theme.cornerSm
                color: Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.88)
                border.width: 1
                border.color: Theme.outline
                implicitWidth: diagLabel.implicitWidth + Theme.spaceMd * 2
                implicitHeight: diagLabel.implicitHeight + Theme.spaceSm * 2

                Label {
                    id: diagLabel
                    anchors.centerIn: parent
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize
                    text: qsTr("%1 instances • seed %2 • %3 • %4")
                        .arg(field.safeCount)
                        .arg(field.seed)
                        .arg(field.usingDelegate ? qsTr("Delegate") : qsTr("Canvas"))
                        .arg(field.animating ? qsTr("Animating") : qsTr("Idle"))
                }
            }

            // Reseed button overlay
            Action {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: Theme.spaceMd
                text: qsTr("Reseed")
                variant: "secondary"
                onClicked: {
                    field.reseed()
                    page.currentSeed = field.seed
                }
            }
        }

        // Controls
        AdaptiveGrid {
            Layout.fillWidth: true
            minItemWidth: 260
            maxColumns: 2
            gap: Theme.spaceMd

            Surface {
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                tone: "default"
                outlined: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.spaceMd

                    SectionHeader {
                        Layout.fillWidth: true
                        title: qsTr("Distribution & Shape")
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Pattern")
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 72
                        }
                        SegmentedControl {
                            Layout.fillWidth: true
                            model: page.patternOptions.map(function(o) { return o.label })
                            currentIndex: page.indexOfOption(page.patternOptions, page.currentPattern)
                            onActivated: function(idx) { page.currentPattern = page.patternOptions[idx].value }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Shape")
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 72
                        }
                        Flow {
                            Layout.fillWidth: true
                            spacing: Theme.spaceXs
                            Repeater {
                                model: page.shapeOptions
                                delegate: FilterChip {
                                    required property var modelData
                                    text: modelData.label
                                    selected: page.currentShape === modelData.value
                                    enabled: !page.useCustomDelegate
                                    onClicked: page.currentShape = modelData.value
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Count (%1)").arg(Math.round(page.instanceCount))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 96
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            from: 8
                            to: 160
                            stepSize: 4
                            value: page.instanceCount
                            onMoved: page.instanceCount = value
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Jitter (%1%)").arg(Math.round(page.jitterAmount * 100))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 96
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            from: 0
                            to: 1
                            stepSize: 0.02
                            value: page.jitterAmount
                            onMoved: page.jitterAmount = value
                        }
                    }
                }
            }

            Surface {
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                tone: "default"
                outlined: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.spaceMd

                    SectionHeader {
                        Layout.fillWidth: true
                        title: qsTr("Motion & Renderer")
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Motion")
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 72
                        }
                        SegmentedControl {
                            Layout.fillWidth: true
                            model: page.animationOptions.map(function(o) { return o.label })
                            currentIndex: page.indexOfOption(page.animationOptions, page.currentAnimation)
                            onActivated: function(idx) { page.currentAnimation = page.animationOptions[idx].value }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Amplitude (%1)").arg(Math.round(page.motionAmplitude))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 96
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            from: 0
                            to: 28
                            stepSize: 1
                            value: page.motionAmplitude
                            onMoved: page.motionAmplitude = value
                        }
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm

                        TogglePill {
                            text: qsTr("Links")
                            checked: page.showLinks
                            enabled: !page.useCustomDelegate
                            onToggled: page.showLinks = checked
                        }
                        TogglePill {
                            text: qsTr("Pointer field")
                            checked: page.interactiveField
                            onToggled: page.interactiveField = checked
                        }
                        TogglePill {
                            text: page.currentPointerMode === "repel" ? qsTr("Repel") : qsTr("Attract")
                            checked: page.currentPointerMode === "attract"
                            enabled: page.interactiveField
                            onToggled: page.currentPointerMode = checked ? "attract" : "repel"
                        }
                        TogglePill {
                            text: qsTr("Custom delegate")
                            checked: page.useCustomDelegate
                            onToggled: page.useCustomDelegate = checked
                        }
                    }
                }
            }
        }
    }
}
