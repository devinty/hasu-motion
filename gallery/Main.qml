import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

ApplicationWindow {
    id: win
    width: 1120
    height: 760
    minimumWidth: 760
    minimumHeight: 540
    visible: true
    color: Theme.canvas
    title: qsTr("Hasu Motion — Radical Expressive Gallery")

    property int currentPage: 0

    readonly property var pages: [
        { title: qsTr("Overview"), subtitle: qsTr("Tokens, surfaces & mark"), source: "qrc:/pages/OverviewPage.qml" },
        { title: qsTr("Workspace"), subtitle: qsTr("Complete desktop console"), source: "qrc:/pages/WorkspacePage.qml" },
        { title: qsTr("Navigation"), subtitle: qsTr("Tabs, theme & settings flow"), source: "qrc:/pages/NavigationDemoPage.qml" },
        { title: qsTr("Springs"), subtitle: qsTr("Presets & interruptibility"), source: "qrc:/pages/SpringsPage.qml" },
        { title: qsTr("Feedback"), subtitle: qsTr("Hover, press, focus & magnetic"), source: "qrc:/pages/FeedbackPage.qml" },
        { title: qsTr("Morph & Hero"), subtitle: qsTr("ContainerTransform & SharedElement"), source: "qrc:/pages/MorphPage.qml" },
        { title: qsTr("Choreography"), subtitle: qsTr("Reveal & StaggerGroup"), source: "qrc:/pages/ChoreographyPage.qml" },
        { title: qsTr("Typography"), subtitle: qsTr("ExpressiveText & counters"), source: "qrc:/pages/TypographyPage.qml" },
        { title: qsTr("Shaders"), subtitle: qsTr("GLSL effects & software fallback"), source: "qrc:/pages/ShadersPage.qml" },
        { title: qsTr("Gestures"), subtitle: qsTr("GestureCard & ElasticSheet"), source: "qrc:/pages/GesturesPage.qml" },
        { title: qsTr("Layouts"), subtitle: qsTr("Adaptive unequal Surfaces"), source: "qrc:/pages/LayoutsPage.qml" }
    ]

    readonly property bool shaderSupported: rendererProbe.shaderSupported

    Behavior on color {
        enabled: Theme.motionEnabled
        ColorAnimation { duration: Theme.scaledDuration(220) }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Theme.spaceMd
        spacing: Theme.spaceMd

        // Probe GraphicsInfo on a scene-graph Item (not ApplicationWindow) for accurate API reporting.
        Item {
            id: rendererProbe
            visible: false
            readonly property bool shaderSupported: GraphicsInfo.api !== GraphicsInfo.Software
                && GraphicsInfo.api !== GraphicsInfo.Null
                && GraphicsInfo.api !== GraphicsInfo.NullRhi
                && GraphicsInfo.api !== GraphicsInfo.Unknown
        }

        // Navigation & global motion controls rail
        Surface {
            Layout.preferredWidth: 272
            Layout.fillHeight: true
            tone: "subtle"
            outlined: true
            padding: Theme.spaceMd

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceMd

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm

                    Item {
                        Layout.preferredWidth: 44
                        Layout.preferredHeight: 44
                        AuroraGlow {
                            anchors.centerIn: parent
                            width: 56
                            height: 56
                            pulse: false
                            intensity: 0.42
                        }
                        BrandMark {
                            anchors.centerIn: parent
                            size: 28
                            breathing: false
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Label {
                            text: qsTr("Hasu Motion")
                            color: Theme.ink
                            font.pixelSize: Theme.titleSize
                            font.bold: true
                        }
                        Label {
                            text: qsTr("Design System • 1.0")
                            color: Theme.inkMuted
                            font.pixelSize: Theme.captionSize
                        }
                    }
                }

                // Navigation list
                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    ColumnLayout {
                        width: parent.width
                        spacing: 6

                        Repeater {
                            model: win.pages
                            delegate: Rectangle {
                                id: navItem
                                required property var modelData
                                required property int index
                                readonly property bool selected: win.currentPage === index

                                Layout.fillWidth: true
                                height: 50
                                radius: selected ? Theme.cornerMedium : Theme.cornerSmall
                                color: selected ? Theme.accentSoft : (navHover.hovered ? Theme.surface : "transparent")
                                border.width: navBtn.visualFocus ? 2 : (selected ? 1 : 0)
                                border.color: navBtn.visualFocus ? Theme.accent : Theme.outline

                                Behavior on color {
                                    enabled: Theme.motionEnabled
                                    ColorAnimation { duration: Theme.scaledDuration(140) }
                                }
                                Behavior on radius {
                                    enabled: Theme.motionEnabled
                                    Spring { preset: "snappy" }
                                }

                                AbstractButton {
                                    id: navBtn
                                    anchors.fill: parent
                                    Accessible.name: navItem.modelData.title
                                    onClicked: win.currentPage = navItem.index
                                }

                                HoverHandler { id: navHover }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    spacing: 10

                                    Item {
                                        Layout.preferredWidth: 8
                                        Layout.preferredHeight: 22
                                        Rectangle {
                                            width: 8
                                            height: navItem.selected ? 22 : 8
                                            anchors.centerIn: parent
                                            radius: 4
                                            color: navItem.selected ? Theme.accent : Theme.outlineStrong
                                            Behavior on height {
                                                enabled: Theme.motionEnabled
                                                Spring { preset: "bouncy" }
                                            }
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Label {
                                            text: navItem.modelData.title
                                            color: navItem.selected ? Theme.ink : Theme.inkMuted
                                            font.pixelSize: Theme.bodySize
                                            font.bold: navItem.selected
                                        }
                                        Label {
                                            text: navItem.modelData.subtitle
                                            color: Theme.inkMuted
                                            font.pixelSize: Theme.captionSize - 1
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Global controls panel
                Surface {
                    Layout.fillWidth: true
                    tone: "default"
                    outlined: true
                    cornerRadius: Theme.cornerMedium
                    padding: Theme.spaceMd

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: Theme.spaceSm

                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                text: qsTr("Dark theme")
                                color: Theme.ink
                                font.pixelSize: Theme.labelSize
                                Layout.fillWidth: true
                            }
                            TogglePill {
                                checked: Theme.dark
                                onToggled: Theme.dark = checked
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                text: qsTr("Reduce motion")
                                color: Theme.ink
                                font.pixelSize: Theme.labelSize
                                Layout.fillWidth: true
                            }
                            TogglePill {
                                checked: Theme.reducedMotion
                                onToggled: Theme.reducedMotion = checked
                            }
                        }

                        Label {
                            text: qsTr("Intensity: %1x").arg(Theme.effectiveIntensity.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.captionSize
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Repeater {
                                model: [
                                    { label: "0", val: 0.0 },
                                    { label: "0.5", val: 0.5 },
                                    { label: "1.0", val: 1.0 },
                                    { label: "1.4", val: 1.4 }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool active: Math.abs(Theme.motionIntensity - modelData.val) < 0.05
                                    Layout.fillWidth: true
                                    height: 28
                                    radius: Theme.cornerSmall
                                    color: active ? Theme.accent : Theme.surfaceHigh
                                    Label {
                                        anchors.centerIn: parent
                                        text: modelData.label
                                        color: active ? Theme.onAccent : Theme.ink
                                        font.pixelSize: Theme.captionSize
                                        font.bold: active
                                    }
                                    TapHandler {
                                        onTapped: {
                                            Theme.reducedMotion = false
                                            Theme.motionIntensity = modelData.val
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 28
                            radius: Theme.cornerSmall
                            color: Theme.surfaceSubtle
                            border.width: 1
                            border.color: Theme.outline
                            Label {
                                anchors.centerIn: parent
                                text: win.shaderSupported ? qsTr("Renderer: GPU RHI Shaders") : qsTr("Renderer: Software Fallback")
                                color: win.shaderSupported ? Theme.success : Theme.accentSecondary
                                font.pixelSize: Theme.captionSize - 1
                                font.bold: true
                            }
                        }
                    }
                }
            }
        }

        // Active page host
        Surface {
            Layout.fillWidth: true
            Layout.fillHeight: true
            tone: "default"
            outlined: true
            padding: 0
            clip: true

            ScrollView {
                anchors.fill: parent
                contentWidth: availableWidth
                clip: true

                NavigationHost {
                    width: parent.width
                    implicitHeight: pageLoader.implicitHeight
                    transitionKey: win.currentPage
                    slideDistance: 16

                    Loader {
                        id: pageLoader
                        width: parent.width
                        source: win.pages[win.currentPage].source
                    }
                }
            }
        }
    }
}
