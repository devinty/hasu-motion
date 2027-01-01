pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}
    property bool shimmerRunning: true
    property bool glowPulsing: true
    property string noiseMode: "contours"
    property bool reflectionRipple: false
    property real reflectionRoughness: 0.22
    property string particleEmitter: "fountain"
    property string particleShape: "glow"
    property real particleCount: 48
    property bool bloomEnabled: true
    property bool bloomToneMap: true
    property real bloomThreshold: 0.45
    property real bloomIntensity: 1.15
    property real bloomRadius: 20
    property string blurMode: "directional"
    property real blurStrength: 0.72
    property real blurVelocity: 36
    property bool blurEnabled: true
    property real gradeSplit: 0.72
    property bool gradeEnabled: true
    readonly property var gradePresetOptions: [
        { label: qsTr("Neutral"), value: "neutral" },
        { label: qsTr("Cinema"), value: "cinematic" },
        { label: qsTr("Vintage"), value: "vintage" },
        { label: qsTr("Cyber"), value: "cyberpunk" },
        { label: qsTr("Noir"), value: "noir" },
        { label: qsTr("Golden"), value: "goldenHour" },
        { label: qsTr("Nordic"), value: "nordic" }
    ]
    readonly property var blurModeOptions: [
        { label: qsTr("Directional"), value: "directional" },
        { label: qsTr("Radial"), value: "radial" },
        { label: qsTr("Spin"), value: "spin" }
    ]
    readonly property var emitterOptions: [
        { label: qsTr("Ambient"), value: "ambient" },
        { label: qsTr("Fountain"), value: "fountain" },
        { label: qsTr("Burst"), value: "burst" },
        { label: qsTr("Vortex"), value: "vortex" }
    ]
    readonly property var particleShapeOptions: [
        { label: qsTr("Glow"), value: "glow" },
        { label: qsTr("Dot"), value: "dot" },
        { label: qsTr("Spark"), value: "spark" },
        { label: qsTr("Diamond"), value: "diamond" }
    ]
    function optionIndex(opts, val) {
        for (var i = 0; i < opts.length; ++i) {
            if (opts[i].value === val)
                return i
        }
        return 0
    }
    readonly property var noiseModes: [
        { label: qsTr("fBM"), value: "fbm" },
        { label: qsTr("Contours"), value: "contours" },
        { label: qsTr("Cells"), value: "cells" }
    ]
    function noiseModeIndex(val) {
        for (var i = 0; i < noiseModes.length; ++i) {
            if (noiseModes[i].value === val)
                return i
        }
        return 0
    }
    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

    ExpressiveText {
        Layout.fillWidth: true
        text: qsTr("Shaders & Software Fallbacks")
        role: "headline"
        mode: "words"
    }

    Label {
        text: qsTr("All GLSL shaders compile offline via Qt Shader Tools (.qsb) and gracefully fall back to pure Qt Quick layers when running under software rendering.")
        color: Theme.inkMuted
        font.pixelSize: Theme.bodySize
        wrapMode: Text.WordWrap
        Layout.fillWidth: true
    }

    // LiquidBackdrop interactive showcase
    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 220

        LiquidBackdrop {
            id: backdrop
            anchors.fill: parent
            cornerRadius: Theme.cornerLarge
            intensity: 0.65
            interactive: true
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.cornerLarge
            color: "transparent"
            border.width: 1
            border.color: Theme.outline
        }

        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: Theme.spaceMd
            width: Math.min(parent.width - Theme.spaceMd * 2, backdropCaption.implicitWidth + Theme.spaceLg * 2)
            height: backdropCaption.implicitHeight + Theme.spaceMd * 2
            radius: Theme.cornerMedium
            color: Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.86)
            border.width: 1
            border.color: Theme.outline

            ColumnLayout {
                id: backdropCaption
                anchors.fill: parent
                anchors.margins: Theme.spaceMd
                spacing: 4

                Label {
                    text: qsTr("LiquidBackdrop")
                    color: Theme.ink
                    font.pixelSize: Theme.titleSize
                    font.bold: true
                }
                Label {
                    text: backdrop.shaderActive
                        ? qsTr("Path: GLSL aurora.frag.qsb shader active — move pointer across surface")
                        : qsTr("Path: Software fallback active — smoothly animated layered lobes")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.bodySize
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.spaceMd

        // AuroraGlow card
        Surface {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            Layout.preferredHeight: 190
            tone: "subtle"
            outlined: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                    Label {
                        text: qsTr("AuroraGlow")
                        color: Theme.ink
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    TogglePill {
                        text: qsTr("Pulse")
                        checked: page.glowPulsing
                        onToggled: page.glowPulsing = checked
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    AuroraGlow {
                        id: glowItem
                        anchors.centerIn: parent
                        width: 130
                        height: 130
                        pulse: page.glowPulsing
                        color: Theme.accent
                    }
                    BrandMark {
                        anchors.centerIn: parent
                        size: 36
                        breathing: page.glowPulsing
                    }
                }

                Label {
                    text: glowItem.shaderActive ? qsTr("Shader: glow.frag.qsb") : qsTr("Fallback: concentric rings")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize
                }
            }
        }

        // ShimmerEffect card
        Surface {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            Layout.minimumWidth: 0
            Layout.preferredHeight: 190
            tone: "subtle"
            outlined: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                    Label {
                        text: qsTr("ShimmerEffect")
                        color: Theme.ink
                        font.bold: true
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    TogglePill {
                        text: qsTr("Sweep")
                        checked: page.shimmerRunning
                        onToggled: page.shimmerRunning = checked
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.cornerMedium
                    color: Theme.surfaceElevated
                    border.width: 1
                    border.color: Theme.outline

                    ShimmerEffect {
                        id: shimmerItem
                        anchors.fill: parent
                        cornerRadius: Theme.cornerMedium
                        running: page.shimmerRunning
                        color: Theme.accent
                        intensity: 0.28
                    }

                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Rectangle { Layout.preferredWidth: 160; Layout.preferredHeight: 14; radius: 7; color: Theme.surfaceHigh }
                        Rectangle { Layout.preferredWidth: 110; Layout.preferredHeight: 12; radius: 6; color: Theme.surfaceHigh }
                    }
                }

                Label {
                    text: shimmerItem.shaderActive ? qsTr("Shader: sheen.frag.qsb") : qsTr("Fallback: gradient sweep")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize
                }
            }
        }
    }

    // MeshGradient + FrostedGlass overlay showcase
    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: 200

        MeshGradient {
            id: meshItem
            anchors.fill: parent
            cornerRadius: Theme.cornerLarge
            warp: 0.65
            interactive: true
        }

        FrostedGlass {
            id: glassItem
            anchors.centerIn: parent
            width: Math.min(parent.width - Theme.spaceLg * 2, 420)
            height: 112
            cornerRadius: Theme.cornerMedium
            frostIntensity: 0.72
            refraction: 0.60
            chromaticAberration: 0.42
            interactive: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Theme.spaceMd
                spacing: 4

                Label {
                    text: qsTr("MeshGradient + FrostedGlass")
                    color: Theme.ink
                    font.pixelSize: Theme.titleSize
                    font.bold: true
                }
                Label {
                    text: (meshItem.shaderActive && glassItem.shaderActive)
                        ? qsTr("Shaders: mesh.frag.qsb + glass.frag.qsb")
                        : qsTr("Fallback: orbiting lobes + translucent Fresnel slab")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }
        }
    }

    // NoiseField showcase
    Surface {
        Layout.fillWidth: true
        Layout.preferredHeight: 220
        tone: "subtle"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceSm

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceSm

                Label {
                    text: qsTr("NoiseField")
                    color: Theme.ink
                    font.bold: true
                    Layout.fillWidth: true
                }
                SegmentedControl {
                    compact: true
                    Layout.preferredWidth: 260
                    model: page.noiseModes.map(function(m) { return m.label })
                    currentIndex: page.noiseModeIndex(page.noiseMode)
                    onActivated: function(idx) { page.noiseMode = page.noiseModes[idx].value }
                }
            }

            NoiseField {
                id: noiseItem
                Layout.fillWidth: true
                Layout.fillHeight: true
                mode: page.noiseMode
                cornerRadius: Theme.cornerMedium
                interactive: true
            }

            Label {
                text: noiseItem.shaderActive ? qsTr("Shader: noise.frag.qsb") : qsTr("Fallback: procedural bands / contours / cells")
                color: Theme.inkMuted
                font.pixelSize: Theme.captionSize
            }
        }
    }

    // PlanarReflection showcase
    Surface {
        Layout.fillWidth: true
        Layout.preferredHeight: 260
        tone: "recessed"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceSm

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceSm
                Label {
                    text: qsTr("PlanarReflection")
                    color: Theme.ink
                    font.bold: true
                    Layout.fillWidth: true
                }
                Label {
                    text: qsTr("Roughness")
                    color: Theme.inkMuted
                    font.pixelSize: Theme.captionSize
                }
                ValueSlider {
                    Layout.preferredWidth: 120
                    from: 0
                    to: 1
                    stepSize: 0.05
                    value: page.reflectionRoughness
                    onMoved: page.reflectionRoughness = value
                }
                TogglePill {
                    text: qsTr("Ripple")
                    checked: page.reflectionRipple
                    onToggled: page.reflectionRipple = checked
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 0

                Item {
                    id: reflSubject
                    Layout.fillWidth: true
                    Layout.preferredHeight: 92

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.cornerMedium
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: Theme.accent }
                            GradientStop { position: 0.55; color: Theme.accentSecondary }
                            GradientStop { position: 1.0; color: Theme.accentTertiary }
                        }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: Theme.spaceMd
                            BrandMark { size: 32; breathing: false }
                            Label {
                                text: qsTr("MIRROR PLANE")
                                color: Theme.onAccent
                                font.pixelSize: Theme.titleSize
                                font.bold: true
                            }
                        }
                    }
                }

                PlanarReflection {
                    id: reflectionItem
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    sourceItem: reflSubject
                    direction: "bottom"
                    reflectivity: 0.58
                    roughness: page.reflectionRoughness
                    fadeExponent: 1.5
                    fadeLength: 0.92
                    tintColor: Theme.surfaceRecessed
                    tintStrength: 0.22
                    rippleAmplitude: page.reflectionRipple ? 0.55 : 0.0
                    cornerRadius: Theme.cornerMedium
                }
            }

            Label {
                text: reflectionItem.shaderActive
                    ? qsTr("Shader: reflection.frag.qsb — roughness blur & optional ripple")
                    : qsTr("Fallback: mirrored capture + Fresnel fade gradient")
                color: Theme.inkMuted
                font.pixelSize: Theme.captionSize
            }
        }
    }

    // GpuParticles showcase
    Surface {
        Layout.fillWidth: true
        Layout.preferredHeight: 280
        tone: "recessed"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceSm

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceSm
                Label {
                    text: qsTr("GpuParticles")
                    color: Theme.ink
                    font.bold: true
                    Layout.fillWidth: true
                }
                Action {
                    text: qsTr("Reseed")
                    variant: "compact"
                    onClicked: particlesItem.reseed()
                }
                Action {
                    text: qsTr("Restart")
                    variant: "compact"
                    onClicked: particlesItem.restart()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: Theme.cornerMedium
                color: Theme.surfaceRecessed
                border.width: 1
                border.color: Theme.outline
                clip: true

                GpuParticles {
                    id: particlesItem
                    anchors.fill: parent
                    count: Math.round(page.particleCount)
                    emitter: page.particleEmitter
                    shape: page.particleShape
                    cornerRadius: Theme.cornerMedium
                    interactive: true
                }
            }

            AdaptiveGrid {
                Layout.fillWidth: true
                minItemWidth: 220
                maxColumns: 3
                gap: Theme.spaceSm

                SegmentedControl {
                    Layout.fillWidth: true
                    compact: true
                    model: page.emitterOptions.map(function(o) { return o.label })
                    currentIndex: page.optionIndex(page.emitterOptions, page.particleEmitter)
                    onActivated: function(idx) { page.particleEmitter = page.emitterOptions[idx].value }
                }

                SegmentedControl {
                    Layout.fillWidth: true
                    compact: true
                    model: page.particleShapeOptions.map(function(o) { return o.label })
                    currentIndex: page.optionIndex(page.particleShapeOptions, page.particleShape)
                    onActivated: function(idx) { page.particleShape = page.particleShapeOptions[idx].value }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXs
                    Label {
                        text: qsTr("Count %1").arg(particlesItem.safeCount)
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ValueSlider {
                        Layout.fillWidth: true
                        from: 4
                        to: 96
                        stepSize: 4
                        value: page.particleCount
                        onMoved: page.particleCount = value
                    }
                }
            }

            Label {
                text: particlesItem.shaderActive
                    ? qsTr("Shader: particles.frag.qsb — single-draw-call stateless GPU particles")
                    : qsTr("Fallback: analytical Qt Quick motes (%1 shown)").arg(Math.min(28, particlesItem.safeCount))
                color: Theme.inkMuted
                font.pixelSize: Theme.captionSize
            }
        }
    }

    // HdrBloom showcase
    Surface {
        Layout.fillWidth: true
        Layout.preferredHeight: 230
        tone: "recessed"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceSm

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceSm
                Label {
                    text: qsTr("HdrBloom")
                    color: Theme.ink
                    font.bold: true
                    Layout.fillWidth: true
                }
                TogglePill {
                    text: qsTr("ACES")
                    checked: page.bloomToneMap
                    onToggled: page.bloomToneMap = checked
                }
                TogglePill {
                    text: qsTr("Bloom")
                    checked: page.bloomEnabled
                    onToggled: page.bloomEnabled = checked
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Item {
                    id: bloomTarget
                    anchors.centerIn: parent
                    width: 240
                    height: 68
                    visible: false

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.cornerPill
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: "#f24be0" }
                            GradientStop { position: 0.5; color: "#ff7a33" }
                            GradientStop { position: 1.0; color: "#38f2c8" }
                        }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: Theme.spaceSm
                            BrandMark { size: 28; breathing: false }
                            Label {
                                text: qsTr("HDR GLOW")
                                color: "#ffffff"
                                font.pixelSize: Theme.titleSize
                                font.bold: true
                            }
                        }
                    }
                }

                HdrBloom {
                    id: bloomItem
                    anchors.centerIn: parent
                    width: bloomTarget.width
                    height: bloomTarget.height
                    sourceItem: bloomTarget
                    enabledBloom: page.bloomEnabled
                    toneMap: page.bloomToneMap
                    threshold: page.bloomThreshold
                    intensity: page.bloomIntensity
                    radius: page.bloomRadius
                    tintColor: Theme.accent
                    tintStrength: 0.22
                    cornerRadius: Theme.cornerPill
                }
            }

            AdaptiveGrid {
                Layout.fillWidth: true
                minItemWidth: 180
                maxColumns: 3
                gap: Theme.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXs
                    Label {
                        text: qsTr("Thresh %1").arg(bloomItem.safeThreshold.toFixed(2))
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ValueSlider {
                        Layout.fillWidth: true
                        from: 0
                        to: 1.2
                        stepSize: 0.05
                        value: page.bloomThreshold
                        onMoved: page.bloomThreshold = value
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXs
                    Label {
                        text: qsTr("Power %1").arg(bloomItem.safeIntensity.toFixed(2))
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ValueSlider {
                        Layout.fillWidth: true
                        from: 0
                        to: 2.5
                        stepSize: 0.05
                        value: page.bloomIntensity
                        onMoved: page.bloomIntensity = value
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXs
                    Label {
                        text: qsTr("Radius %1").arg(Math.round(bloomItem.safeRadius))
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ValueSlider {
                        Layout.fillWidth: true
                        from: 2
                        to: 48
                        stepSize: 2
                        value: page.bloomRadius
                        onMoved: page.bloomRadius = value
                    }
                }
            }

            Label {
                text: bloomItem.shaderActive
                    ? qsTr("Shader: bloom.frag.qsb — soft-knee bright-pass, 17-tap gather & ACES tone mapping")
                    : qsTr("Fallback: concentric bloom halo around live captured source")
                color: Theme.inkMuted
                font.pixelSize: Theme.captionSize
            }
        }
    }

    // MotionBlur showcase
    Surface {
        Layout.fillWidth: true
        Layout.preferredHeight: 230
        tone: "recessed"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceSm

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceSm
                Label {
                    text: qsTr("MotionBlur")
                    color: Theme.ink
                    font.bold: true
                    Layout.fillWidth: true
                }
                SegmentedControl {
                    compact: true
                    Layout.preferredWidth: 250
                    model: page.blurModeOptions.map(function(o) { return o.label })
                    currentIndex: page.optionIndex(page.blurModeOptions, page.blurMode)
                    onActivated: function(idx) { page.blurMode = page.blurModeOptions[idx].value }
                }
                TogglePill {
                    text: qsTr("Blur")
                    checked: page.blurEnabled
                    onToggled: page.blurEnabled = checked
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Item {
                    id: blurTarget
                    anchors.centerIn: parent
                    width: 240
                    height: 68
                    visible: false

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.cornerMedium
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: Theme.accentSecondary }
                            GradientStop { position: 1.0; color: Theme.accent }
                        }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: Theme.spaceSm
                            BrandMark { size: 28; breathing: false }
                            Label {
                                text: qsTr("VELOCITY")
                                color: Theme.onAccent
                                font.pixelSize: Theme.titleSize
                                font.bold: true
                            }
                        }
                    }
                }

                MotionBlur {
                    id: blurItem
                    anchors.centerIn: parent
                    width: blurTarget.width
                    height: blurTarget.height
                    sourceItem: blurTarget
                    mode: page.blurMode
                    enabledBlur: page.blurEnabled
                    strength: page.blurStrength
                    velocityX: page.blurVelocity
                    velocityY: page.blurVelocity * 0.18
                    autoTrackSource: false
                    cornerRadius: Theme.cornerMedium
                }
            }

            AdaptiveGrid {
                Layout.fillWidth: true
                minItemWidth: 220
                maxColumns: 2
                gap: Theme.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXs
                    Label {
                        text: qsTr("Strength %1").arg(blurItem.safeStrength.toFixed(2))
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ValueSlider {
                        Layout.fillWidth: true
                        from: 0
                        to: 1
                        stepSize: 0.05
                        value: page.blurStrength
                        onMoved: page.blurStrength = value
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXs
                    Label {
                        text: qsTr("Velocity %1").arg(Math.round(page.blurVelocity))
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ValueSlider {
                        Layout.fillWidth: true
                        from: -60
                        to: 60
                        stepSize: 2
                        value: page.blurVelocity
                        onMoved: page.blurVelocity = value
                    }
                }
            }

            Label {
                text: blurItem.shaderActive
                    ? qsTr("Shader: motionblur.frag.qsb — directional, radial & spin shutter blur")
                    : qsTr("Fallback: directional trailing echoes around live source")
                color: Theme.inkMuted
                font.pixelSize: Theme.captionSize
            }
        }
    }

    // ColorGrading showcase
    Surface {
        Layout.fillWidth: true
        Layout.preferredHeight: 300
        tone: "recessed"
        outlined: true

        ColumnLayout {
            anchors.fill: parent
            spacing: Theme.spaceSm

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spaceSm
                Label {
                    text: qsTr("ColorGrading")
                    color: Theme.ink
                    font.bold: true
                    Layout.fillWidth: true
                }
                TogglePill {
                    text: qsTr("Grade")
                    checked: page.gradeEnabled
                    onToggled: page.gradeEnabled = checked
                }
            }

            Flow {
                Layout.fillWidth: true
                spacing: Theme.spaceXs
                Repeater {
                    model: page.gradePresetOptions
                    delegate: FilterChip {
                        required property var modelData
                        text: modelData.label
                        compact: true
                        selected: gradeItem.preset === modelData.value
                        onClicked: gradeItem.applyPreset(modelData.value)
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                Item {
                    id: gradeTarget
                    anchors.fill: parent
                    visible: false

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.cornerMedium
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: "#2b4d8a" }
                            GradientStop { position: 0.38; color: "#7c52a8" }
                            GradientStop { position: 0.72; color: "#d96b6c" }
                            GradientStop { position: 1.0; color: "#f2c166" }
                        }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: Theme.spaceMd
                            BrandMark { size: 32; breathing: false }
                            ColumnLayout {
                                spacing: 2
                                Label {
                                    text: qsTr("CINEMA LUT")
                                    color: "#ffffff"
                                    font.pixelSize: Theme.titleSize
                                    font.bold: true
                                }
                                Label {
                                    text: qsTr("EV • WB • Lift/Gamma/Gain • ACES")
                                    color: Qt.rgba(1, 1, 1, 0.82)
                                    font.pixelSize: Theme.captionSize
                                }
                            }
                        }
                    }
                }

                ColorGrading {
                    id: gradeItem
                    anchors.fill: parent
                    sourceItem: gradeTarget
                    preset: "cinematic"
                    enabledGrade: page.gradeEnabled
                    splitPosition: page.gradeSplit
                    cornerRadius: Theme.cornerMedium
                }
            }

            AdaptiveGrid {
                Layout.fillWidth: true
                minItemWidth: 200
                maxColumns: 3
                gap: Theme.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXs
                    Label {
                        text: qsTr("EV %1").arg(gradeItem.safeExposure.toFixed(1))
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ValueSlider {
                        Layout.fillWidth: true
                        from: -2.0
                        to: 2.0
                        stepSize: 0.1
                        value: gradeItem.safeExposure
                        onMoved: gradeItem.exposure = value
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXs
                    Label {
                        text: qsTr("Sat %1").arg(gradeItem.safeSaturation.toFixed(2))
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ValueSlider {
                        Layout.fillWidth: true
                        from: 0
                        to: 2.0
                        stepSize: 0.05
                        value: gradeItem.safeSaturation
                        onMoved: gradeItem.saturation = value
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceXs
                    Label {
                        text: qsTr("Split %1%").arg(Math.round(page.gradeSplit * 100))
                        color: Theme.inkMuted
                        font.pixelSize: Theme.captionSize
                    }
                    ValueSlider {
                        Layout.fillWidth: true
                        from: 0
                        to: 1
                        stepSize: 0.02
                        value: page.gradeSplit
                        onMoved: page.gradeSplit = value
                    }
                }
            }

            Label {
                text: gradeItem.shaderActive
                    ? qsTr("Shader: colorgrade.frag.qsb — EV, WB, Lift/Gamma/Gain, vibrance, ACES/Filmic & A/B wipe")
                    : qsTr("Fallback: temperature wash, vignette & A/B split divider")
                color: Theme.inkMuted
                font.pixelSize: Theme.captionSize
            }
        }
    }
    }
}
