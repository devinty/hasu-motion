pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

ApplicationWindow {
    id: win
    width: 1180
    height: 780
    minimumWidth: 760
    minimumHeight: 540
    visible: true
    color: Theme.canvas
    title: qsTr("Hasu Motion — Next-Gen Expressive Design System")

    property int currentPage: 0
    property bool railCollapsed: false
    readonly property bool effectiveRailCollapsed: railCollapsed || width < 820

    readonly property var pages: [
        { id: "overview", group: qsTr("Foundations"), icon: "◆", title: qsTr("Overview"), subtitle: qsTr("Tokens, surfaces & mark"), source: "qrc:/pages/OverviewPage.qml" },
        { id: "foundations", group: qsTr("Foundations"), icon: "◈", title: qsTr("Foundations"), subtitle: qsTr("Profiles, density & type"), source: "qrc:/pages/FoundationsPage.qml" },
        { id: "controls", group: qsTr("Controls"), icon: "▣", title: qsTr("Controls"), subtitle: qsTr("Inputs, chips, dialogs & cards"), source: "qrc:/pages/ControlsPage.qml" },
        { id: "studio", group: qsTr("Demos"), icon: "⊞", title: qsTr("Studio App"), subtitle: qsTr("Master-detail workspace"), source: "qrc:/pages/StudioWorkspacePage.qml" },
        { id: "insights", group: qsTr("Demos"), icon: "◔", title: qsTr("Insights"), subtitle: qsTr("Visualization dashboard"), source: "qrc:/pages/InsightsPage.qml" },
        { id: "workflow", group: qsTr("Demos"), icon: "▷", title: qsTr("Workflow"), subtitle: qsTr("Multi-step configuration"), source: "qrc:/pages/WorkflowPage.qml" },
        { id: "operations", group: qsTr("Demos"), icon: "↻", title: qsTr("Operations"), subtitle: qsTr("Updates, states & history"), badge: "1", badgeTone: "accent", source: "qrc:/pages/OperationsPage.qml" },
        { id: "workspace", group: qsTr("Legacy"), icon: "▦", title: qsTr("Workspace"), subtitle: qsTr("Original console demo"), source: "qrc:/pages/WorkspacePage.qml" },
        { id: "navigation", group: qsTr("Legacy"), icon: "⇄", title: qsTr("Navigation"), subtitle: qsTr("Tabs, theme & settings"), source: "qrc:/pages/NavigationDemoPage.qml" },
        { id: "springs", group: qsTr("Motion"), icon: "∿", title: qsTr("Springs"), subtitle: qsTr("Presets & interruptibility"), source: "qrc:/pages/SpringsPage.qml" },
        { id: "feedback", group: qsTr("Motion"), icon: "◎", title: qsTr("Feedback"), subtitle: qsTr("Hover, press & focus"), source: "qrc:/pages/FeedbackPage.qml" },
        { id: "morph", group: qsTr("Motion"), icon: "⬡", title: qsTr("Morph & Hero"), subtitle: qsTr("Container & SharedElement"), source: "qrc:/pages/MorphPage.qml" },
        { id: "choreography", group: qsTr("Motion"), icon: "▤", title: qsTr("Choreography"), subtitle: qsTr("Reveal & StaggerGroup"), source: "qrc:/pages/ChoreographyPage.qml" },
        { id: "typography", group: qsTr("Rendering"), icon: "Aa", title: qsTr("Typography"), subtitle: qsTr("ExpressiveText & bidi"), source: "qrc:/pages/TypographyPage.qml" },
        { id: "shaders", group: qsTr("Rendering"), icon: "✦", title: qsTr("Shaders"), subtitle: qsTr("GLSL & software fallback"), source: "qrc:/pages/ShadersPage.qml" },
        { id: "instancing", group: qsTr("Rendering"), icon: "⋮", title: qsTr("Instancing"), subtitle: qsTr("Procedural scatter & delegates"), source: "qrc:/pages/InstancingPage.qml" },
        { id: "materials", group: qsTr("Rendering"), icon: "◐", title: qsTr("PBR Materials"), subtitle: qsTr("Cook-Torrance GGX & presets"), source: "qrc:/pages/MaterialsPage.qml" },
        { id: "gestures", group: qsTr("Interaction"), icon: "⇆", title: qsTr("Gestures"), subtitle: qsTr("GestureCard & ElasticSheet"), source: "qrc:/pages/GesturesPage.qml" },
        { id: "layouts", group: qsTr("Interaction"), icon: "◫", title: qsTr("Layouts"), subtitle: qsTr("Adaptive unequal Surfaces"), source: "qrc:/pages/LayoutsPage.qml" }
    ]

    readonly property bool shaderSupported: rendererProbe.shaderSupported
    readonly property string rendererLabel: rendererProbe.rendererLabel

    Behavior on color {
        enabled: Theme.motionEnabled
        ColorAnimation { duration: Theme.scaledDuration(220) }
    }

    // Probe GraphicsInfo on a scene-graph Item (not ApplicationWindow) for accurate API reporting.
    Item {
        id: rendererProbe
        visible: false
        readonly property bool shaderSupported: GraphicsInfo.api !== GraphicsInfo.Software
            && GraphicsInfo.api !== GraphicsInfo.Null
            && GraphicsInfo.api !== GraphicsInfo.NullRhi
            && GraphicsInfo.api !== GraphicsInfo.Unknown
        readonly property string rendererLabel: {
            switch (GraphicsInfo.api) {
            case GraphicsInfo.OpenGL:
                return qsTr("OpenGL RHI")
            case GraphicsInfo.Vulkan:
                return qsTr("Vulkan RHI")
            case GraphicsInfo.Direct3D11:
                return qsTr("D3D11 RHI")
            case GraphicsInfo.Direct3D12:
                return qsTr("D3D12 RHI")
            case GraphicsInfo.Metal:
                return qsTr("Metal RHI")
            case GraphicsInfo.Software:
                return qsTr("Software Fallback")
            default:
                return qsTr("Unknown Renderer")
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Theme.spaceMd
        spacing: Theme.spaceMd

        NavigationRail {
            id: rail
            Layout.fillHeight: true
            model: win.pages
            currentIndex: win.currentPage
            collapsed: win.effectiveRailCollapsed
            expandedWidth: 268
            collapsedWidth: 72
            onActivated: function(idx) { win.currentPage = idx }

            headerData: [
                RowLayout {
                    width: parent.width
                    spacing: Theme.spaceSm

                    Item {
                        Layout.preferredWidth: 40
                        Layout.preferredHeight: 40
                        AuroraGlow {
                            anchors.centerIn: parent
                            width: 48
                            height: 48
                            pulse: false
                            intensity: Theme.ambientEffectsEnabled ? 0.36 : 0.0
                        }
                        BrandMark {
                            anchors.centerIn: parent
                            size: 26
                            breathing: false
                        }
                    }

                    ColumnLayout {
                        visible: !win.effectiveRailCollapsed
                        Layout.fillWidth: true
                        spacing: 1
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

                    AbstractButton {
                        visible: !win.effectiveRailCollapsed
                        implicitWidth: 28
                        implicitHeight: 28
                        Accessible.name: qsTr("Collapse sidebar")
                        onClicked: win.railCollapsed = true
                        background: Rectangle {
                            radius: 8
                            color: parent.hovered ? Theme.hoverLayer : "transparent"
                        }
                        contentItem: Label {
                            text: "‹"
                            color: Theme.inkMuted
                            font.pixelSize: 18
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            ]

            footerData: [
                ColumnLayout {
                    width: parent.width
                    spacing: Theme.spaceXs

                    Action {
                        visible: win.effectiveRailCollapsed
                        Layout.alignment: Qt.AlignHCenter
                        variant: "icon"
                        iconText: "›"
                        Accessible.name: qsTr("Expand sidebar")
                        onClicked: win.railCollapsed = false
                    }

                    Surface {
                        visible: !win.effectiveRailCollapsed
                        Layout.fillWidth: true
                        tone: "default"
                        outlined: true
                        cornerRadius: Theme.cornerMd
                        padding: Theme.spaceSmMd

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 6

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

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Repeater {
                                    model: ["aurora", "studio", "highContrast"]
                                    delegate: Rectangle {
                                        required property string modelData
                                        readonly property bool active: Theme.profile === modelData
                                        Layout.fillWidth: true
                                        height: 24
                                        radius: Theme.cornerXs
                                        color: active ? Theme.accent : Theme.surfaceHigh
                                        Label {
                                            anchors.centerIn: parent
                                            text: modelData === "highContrast" ? "HC" : (modelData === "aurora" ? "Aurora" : "Studio")
                                            color: active ? Theme.onAccent : Theme.ink
                                            font.pixelSize: Theme.captionSize - 1
                                            font.bold: active
                                        }
                                        TapHandler {
                                            onTapped: Theme.profile = modelData
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 26
                                radius: Theme.cornerXs
                                color: Theme.surfaceSubtle
                                border.width: 1
                                border.color: Theme.outline
                                Label {
                                    anchors.centerIn: parent
                                    text: win.rendererLabel + " • " + win.width + "×" + win.height
                                    color: win.shaderSupported ? Theme.success : Theme.accentSecondary
                                    font.pixelSize: Theme.captionSize - 1
                                    font.bold: true
                                }
                            }
                        }
                    }
                }
            ]
        }

        // Active page host + compact developer diagnostics strip
        Surface {
            Layout.fillWidth: true
            Layout.fillHeight: true
            tone: "default"
            outlined: true
            padding: 0
            clip: true

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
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

                // Developer diagnostics footer bar
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 28
                    color: Theme.surfaceSubtle
                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 1
                        color: Theme.divider
                    }
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.spaceMd
                        anchors.rightMargin: Theme.spaceMd
                        spacing: Theme.spaceMd

                        Label {
                            text: qsTr("profile: %1  |  scheme: %2  |  density: %3  |  font: %4%  |  motion: %5")
                                .arg(Theme.profile)
                                .arg(Theme.dark ? "dark" : "light")
                                .arg(Theme.density)
                                .arg(Math.round(Theme.safeFontScale * 100))
                                .arg(Theme.motionEnabled ? (Theme.effectiveIntensity.toFixed(1) + "x") : "reduced")
                            color: Theme.inkSupporting
                            font.pixelSize: Theme.captionSize - 1
                            font.family: Theme.monoFontFamily
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                        }

                        Label {
                            text: qsTr("%1 • %2×%3 @ %4x")
                                .arg(win.rendererLabel)
                                .arg(win.width)
                                .arg(win.height)
                                .arg(win.screen ? win.screen.devicePixelRatio.toFixed(2) : "1.00")
                            color: Theme.inkSupporting
                            font.pixelSize: Theme.captionSize - 1
                            font.family: Theme.monoFontFamily
                            elide: Text.ElideRight
                            Layout.maximumWidth: Math.max(120, win.width * 0.55)
                        }
                    }
                }
            }
        }
    }
}
