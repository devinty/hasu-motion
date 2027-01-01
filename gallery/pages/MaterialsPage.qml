pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Hasu.Motion 1.0

Control {
    id: page
    padding: Theme.spaceLg
    background: Item {}

    property string selectedShape: "sphere"
    property bool interactiveLight: true

    readonly property var shapeOptions: [
        { label: qsTr("Panel"), value: "panel" },
        { label: qsTr("Sphere"), value: "sphere" },
        { label: qsTr("Flat"), value: "flat" }
    ]
    readonly property var patternOptions: [
        { label: qsTr("None"), value: "none" },
        { label: qsTr("Brushed"), value: "brushed" },
        { label: qsTr("Grain"), value: "grain" },
        { label: qsTr("Ripple"), value: "ripple" }
    ]
    readonly property var alphaModeOptions: [
        { label: qsTr("Opaque"), value: "opaque" },
        { label: qsTr("Blend"), value: "blend" },
        { label: qsTr("Mask"), value: "mask" }
    ]
    readonly property var alphaPatternOptions: [
        { label: qsTr("None"), value: "none" },
        { label: qsTr("Dots"), value: "perforated" },
        { label: qsTr("Stripes"), value: "stripes" },
        { label: qsTr("Vignette"), value: "vignette" },
        { label: qsTr("Noise"), value: "noise" }
    ]
    readonly property var envPresetOptions: [
        { label: qsTr("Studio"), value: "studio" },
        { label: qsTr("Sunset"), value: "sunset" },
        { label: qsTr("Arctic"), value: "arctic" },
        { label: qsTr("Neon"), value: "neon" },
        { label: qsTr("Overcast"), value: "overcast" },
        { label: qsTr("None"), value: "none" }
    ]
    readonly property var emissivePatternOptions: [
        { label: qsTr("Solid"), value: "solid" },
        { label: qsTr("Rim"), value: "rim" },
        { label: qsTr("Grid"), value: "grid" },
        { label: qsTr("Bands"), value: "pulseBands" },
        { label: qsTr("Core"), value: "core" }
    ]
    readonly property var presetLabels: ({
        matteCeramic: qsTr("Ceramic"),
        satinPlastic: qsTr("Plastic"),
        brushedAluminum: qsTr("Aluminum"),
        polishedGold: qsTr("Gold"),
        copper: qsTr("Copper"),
        obsidian: qsTr("Obsidian"),
        frostedGlass: qsTr("Glass"),
        velvet: qsTr("Velvet"),
        emerald: qsTr("Emerald"),
        titanium: qsTr("Titanium"),
        neonPlasma: qsTr("Plasma"),
        moltenCore: qsTr("Molten"),
        bioluminescent: qsTr("Biolum")
    })

    function indexOfOption(opts, val) {
        for (var i = 0; i < opts.length; ++i) {
            if (opts[i].value === val)
                return i
        }
        return 0
    }

    contentItem: ColumnLayout {
        spacing: Theme.spaceLg

        ExpressiveText {
            Layout.fillWidth: true
            text: qsTr("PBR Materials")
            role: "headline"
            mode: "words"
        }

        Label {
            text: qsTr("Physically based Cook-Torrance GGX shading with split-sum Image-Based Lighting (procedural environments & equirectangular maps), tangent-space & procedural normal mapping, alpha mapping (opaque / blend / cutout mask), and directional cast & relief shadow mapping.")
            color: Theme.inkMuted
            font.pixelSize: Theme.bodySize
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }

        // Hero material stage + live parameter inspector
        AdaptiveGrid {
            Layout.fillWidth: true
            minItemWidth: 280
            maxColumns: 2
            gap: Theme.spaceMd

            Surface {
                Layout.fillWidth: true
                Layout.preferredWidth: 0
                Layout.minimumWidth: 0
                Layout.preferredHeight: 320
                tone: "recessed"
                outlined: true
                padding: Theme.spaceMd

                Item {
                    anchors.fill: parent

                    PbrMaterial {
                        id: heroMaterial
                        anchors.fill: parent
                        anchors.bottomMargin: 44
                        preset: "polishedGold"
                        surfaceShape: page.selectedShape
                        cornerRadius: Theme.cornerLarge
                        interactive: page.interactiveLight
                    }

                    RowLayout {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        spacing: Theme.spaceSm

                        Label {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            color: Theme.inkMuted
                            font.pixelSize: Theme.captionSize
                            text: heroMaterial.shaderActive
                                ? qsTr("GLSL pbr.frag.qsb • M:%1 R:%2 C:%3 • IBL:%4 • S:%5")
                                    .arg(heroMaterial.safeMetalness.toFixed(2))
                                    .arg(heroMaterial.safeRoughness.toFixed(2))
                                    .arg(heroMaterial.safeClearcoat.toFixed(2))
                                    .arg(heroMaterial.iblEnabled ? heroMaterial.environmentPreset : qsTr("off"))
                                    .arg(heroMaterial.shadowEnabled ? qsTr("on") : qsTr("off"))
                                : qsTr("Software fallback • M:%1 R:%2 C:%3 • IBL:%4 • S:%5")
                                    .arg(heroMaterial.safeMetalness.toFixed(2))
                                    .arg(heroMaterial.safeRoughness.toFixed(2))
                                    .arg(heroMaterial.safeClearcoat.toFixed(2))
                                    .arg(heroMaterial.iblEnabled ? heroMaterial.environmentPreset : qsTr("off"))
                                    .arg(heroMaterial.shadowEnabled ? qsTr("on") : qsTr("off"))
                        }

                        TogglePill {
                            text: qsTr("Light")
                            checked: page.interactiveLight
                            onToggled: page.interactiveLight = checked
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
                    spacing: Theme.spaceSm

                    SectionHeader {
                        Layout.fillWidth: true
                        title: qsTr("Material Channels")
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Shape")
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 88
                        }
                        SegmentedControl {
                            Layout.fillWidth: true
                            compact: true
                            model: page.shapeOptions.map(function(o) { return o.label })
                            currentIndex: page.indexOfOption(page.shapeOptions, page.selectedShape)
                            onActivated: function(idx) { page.selectedShape = page.shapeOptions[idx].value }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Normal")
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 88
                        }
                        SegmentedControl {
                            Layout.fillWidth: true
                            compact: true
                            model: page.patternOptions.map(function(o) { return o.label })
                            currentIndex: page.indexOfOption(page.patternOptions, heroMaterial.normalPattern)
                            onActivated: function(idx) { heroMaterial.normalPattern = page.patternOptions[idx].value }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Metal (%1)").arg(heroMaterial.safeMetalness.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            from: 0
                            to: 1
                            stepSize: 0.02
                            value: heroMaterial.safeMetalness
                            onMoved: heroMaterial.metalness = value
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Rough (%1)").arg(heroMaterial.safeRoughness.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            from: 0.04
                            to: 1
                            stepSize: 0.02
                            value: heroMaterial.safeRoughness
                            onMoved: heroMaterial.roughness = value
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Coat (%1)").arg(heroMaterial.safeClearcoat.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            from: 0
                            to: 1
                            stepSize: 0.02
                            value: heroMaterial.safeClearcoat
                            onMoved: heroMaterial.clearcoat = value
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Light (%1)").arg(heroMaterial.safeLightIntensity.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            from: 0
                            to: 3.5
                            stepSize: 0.05
                            value: heroMaterial.safeLightIntensity
                            onMoved: heroMaterial.lightIntensity = value
                        }
                    }
                }
            }
        }

        // Normal / Alpha / Shadow mapping controls
        AdaptiveGrid {
            Layout.fillWidth: true
            minItemWidth: 280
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
                    spacing: Theme.spaceSm

                    SectionHeader {
                        Layout.fillWidth: true
                        title: qsTr("Normal & Alpha Mapping")
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Normal (%1)").arg(heroMaterial.safeNormalStrength.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            from: 0
                            to: 1
                            stepSize: 0.02
                            value: heroMaterial.safeNormalStrength
                            onMoved: heroMaterial.normalStrength = value
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Alpha mode")
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        SegmentedControl {
                            Layout.fillWidth: true
                            compact: true
                            model: page.alphaModeOptions.map(function(o) { return o.label })
                            currentIndex: page.indexOfOption(page.alphaModeOptions, heroMaterial.alphaMode)
                            onActivated: function(idx) { heroMaterial.alphaMode = page.alphaModeOptions[idx].value }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Alpha map")
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        SegmentedControl {
                            Layout.fillWidth: true
                            compact: true
                            model: page.alphaPatternOptions.map(function(o) { return o.label })
                            currentIndex: page.indexOfOption(page.alphaPatternOptions, heroMaterial.alphaPattern)
                            onActivated: function(idx) { heroMaterial.alphaPattern = page.alphaPatternOptions[idx].value }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: heroMaterial.alphaMode === "mask"
                                ? qsTr("Cutoff (%1)").arg(heroMaterial.safeAlphaCutoff.toFixed(2))
                                : qsTr("Opacity (%1)").arg(heroMaterial.safeOpacityFactor.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            enabled: heroMaterial.alphaMode !== "opaque"
                            from: 0
                            to: 1
                            stepSize: 0.02
                            value: heroMaterial.alphaMode === "mask" ? heroMaterial.safeAlphaCutoff : heroMaterial.safeOpacityFactor
                            onMoved: {
                                if (heroMaterial.alphaMode === "mask")
                                    heroMaterial.alphaCutoff = value
                                else
                                    heroMaterial.opacityFactor = value
                            }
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
                    spacing: Theme.spaceSm

                    RowLayout {
                        Layout.fillWidth: true
                        SectionHeader {
                            Layout.fillWidth: true
                            title: qsTr("Shadow Mapping")
                        }
                        TogglePill {
                            text: qsTr("Enabled")
                            checked: heroMaterial.shadowEnabled
                            onToggled: heroMaterial.shadowEnabled = checked
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Strength (%1)").arg(heroMaterial.safeShadowStrength.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            enabled: heroMaterial.shadowEnabled
                            from: 0
                            to: 1
                            stepSize: 0.02
                            value: heroMaterial.safeShadowStrength
                            onMoved: heroMaterial.shadowStrength = value
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Softness (%1)").arg(heroMaterial.safeShadowSoftness.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            enabled: heroMaterial.shadowEnabled
                            from: 0
                            to: 1
                            stepSize: 0.02
                            value: heroMaterial.safeShadowSoftness
                            onMoved: heroMaterial.shadowSoftness = value
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Distance (%1)").arg(Math.round(heroMaterial.safeShadowDistance))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            enabled: heroMaterial.shadowEnabled
                            from: 0
                            to: 36
                            stepSize: 1
                            value: heroMaterial.safeShadowDistance
                            onMoved: heroMaterial.shadowDistance = value
                        }
                    }
                }
            }
        }

        // Image-Based Lighting controls
        Surface {
            Layout.fillWidth: true
            tone: "default"
            outlined: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    SectionHeader {
                        Layout.fillWidth: true
                        title: qsTr("Image-Based Lighting (IBL)")
                    }
                    TogglePill {
                        text: qsTr("Enabled")
                        checked: heroMaterial.iblEnabled
                        onToggled: heroMaterial.iblEnabled = checked
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                    Label {
                        text: qsTr("Environment")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.labelSize
                        Layout.preferredWidth: 112
                    }
                    SegmentedControl {
                        Layout.fillWidth: true
                        compact: true
                        enabled: heroMaterial.iblEnabled
                        model: page.envPresetOptions.map(function(o) { return o.label })
                        currentIndex: page.indexOfOption(page.envPresetOptions, heroMaterial.environmentPreset)
                        onActivated: function(idx) { heroMaterial.environmentPreset = page.envPresetOptions[idx].value }
                    }
                }

                AdaptiveGrid {
                    Layout.fillWidth: true
                    minItemWidth: 240
                    maxColumns: 2
                    gap: Theme.spaceMd

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Intensity (%1)").arg(heroMaterial.safeIblIntensity.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            enabled: heroMaterial.iblEnabled
                            from: 0
                            to: 3.0
                            stepSize: 0.05
                            value: heroMaterial.safeIblIntensity
                            onMoved: heroMaterial.iblIntensity = value
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Rotation (%1°)").arg(Math.round(heroMaterial.safeIblRotation))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 112
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            enabled: heroMaterial.iblEnabled
                            from: -180
                            to: 180
                            stepSize: 5
                            value: heroMaterial.safeIblRotation
                            onMoved: heroMaterial.iblRotation = value
                        }
                    }
                }
            }
        }

        // Emissive Materials controls
        Surface {
            Layout.fillWidth: true
            tone: "default"
            outlined: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceSm

                RowLayout {
                    Layout.fillWidth: true
                    SectionHeader {
                        Layout.fillWidth: true
                        title: qsTr("Emissive Material & Bloom")
                    }
                    Flow {
                        spacing: Theme.spaceXs
                        Repeater {
                            model: ["#f24be0", "#ff6b2b", "#38f2c8", "#8ebbff"]
                            delegate: AbstractButton {
                                id: emSwatch
                                required property string modelData
                                implicitWidth: 22
                                implicitHeight: 22
                                Accessible.role: Accessible.Button
                                Accessible.name: emSwatch.modelData
                                onClicked: {
                                    heroMaterial.emissiveColor = emSwatch.modelData
                                    if (heroMaterial.safeEmissiveIntensity <= 0.05)
                                        heroMaterial.emissiveIntensity = 1.5
                                }
                                background: Rectangle {
                                    radius: 11
                                    color: emSwatch.modelData
                                    border.width: heroMaterial.emissiveColor === Qt.color(emSwatch.modelData) ? 2 : 1
                                    border.color: Theme.ink
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spaceSm
                    Label {
                        text: qsTr("Pattern")
                        color: Theme.inkMuted
                        font.pixelSize: Theme.labelSize
                        Layout.preferredWidth: 112
                    }
                    SegmentedControl {
                        Layout.fillWidth: true
                        compact: true
                        model: page.emissivePatternOptions.map(function(o) { return o.label })
                        currentIndex: page.indexOfOption(page.emissivePatternOptions, heroMaterial.emissivePattern)
                        onActivated: function(idx) { heroMaterial.emissivePattern = page.emissivePatternOptions[idx].value }
                    }
                }

                AdaptiveGrid {
                    Layout.fillWidth: true
                    minItemWidth: 200
                    maxColumns: 3
                    gap: Theme.spaceMd

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Glow (%1)").arg(heroMaterial.safeEmissiveIntensity.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 96
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            from: 0
                            to: 3.5
                            stepSize: 0.05
                            value: heroMaterial.safeEmissiveIntensity
                            onMoved: {
                                heroMaterial.emissiveIntensity = value
                                if (value > 0.05 && heroMaterial.emissiveColor.a < 0.05)
                                    heroMaterial.emissiveColor = "#f24be0"
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Bloom (%1)").arg(heroMaterial.safeEmissiveBloom.toFixed(2))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 96
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            from: 0
                            to: 1
                            stepSize: 0.02
                            value: heroMaterial.safeEmissiveBloom
                            onMoved: heroMaterial.emissiveBloom = value
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spaceSm
                        Label {
                            text: qsTr("Pulse (%1)").arg(heroMaterial.safeEmissivePulseSpeed.toFixed(1))
                            color: Theme.inkMuted
                            font.pixelSize: Theme.labelSize
                            Layout.preferredWidth: 96
                        }
                        ValueSlider {
                            Layout.fillWidth: true
                            from: 0
                            to: 5
                            stepSize: 0.2
                            value: heroMaterial.safeEmissivePulseSpeed
                            onMoved: heroMaterial.emissivePulseSpeed = value
                        }
                    }
                }
            }
        }

        // Preset swatch grid
        Surface {
            Layout.fillWidth: true
            tone: "subtle"
            outlined: true

            ColumnLayout {
                anchors.fill: parent
                spacing: Theme.spaceMd

                SectionHeader {
                    Layout.fillWidth: true
                    title: qsTr("Material Presets")
                }

                AdaptiveGrid {
                    Layout.fillWidth: true
                    minItemWidth: 132
                    maxColumns: 5
                    gap: Theme.spaceSm

                    Repeater {
                        model: heroMaterial.presetNames
                        delegate: AbstractButton {
                            id: swatchBtn
                            required property string modelData
                            readonly property bool isCurrent: heroMaterial.preset === modelData
                            Layout.fillWidth: true
                            implicitHeight: 112
                            hoverEnabled: true
                            activeFocusOnTab: true
                            Accessible.role: Accessible.Button
                            Accessible.name: page.presetLabels[modelData] || modelData
                            onClicked: heroMaterial.applyPreset(modelData)

                            background: Rectangle {
                                radius: Theme.cornerMedium
                                color: swatchBtn.isCurrent ? Theme.selectionLayer : (swatchBtn.hovered ? Theme.hoverLayer : Theme.surface)
                                border.width: swatchBtn.visualFocus ? Theme.focusStrokeWidth : 1
                                border.color: swatchBtn.visualFocus ? Theme.focusIndicator : (swatchBtn.isCurrent ? Theme.accent : Theme.outline)
                            }

                            contentItem: ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: Theme.spaceSm
                                spacing: 4

                                PbrMaterial {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    preset: swatchBtn.modelData
                                    surfaceShape: "sphere"
                                    interactive: false
                                }

                                Label {
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                    text: page.presetLabels[swatchBtn.modelData] || swatchBtn.modelData
                                    color: swatchBtn.isCurrent ? Theme.ink : Theme.inkMuted
                                    font.pixelSize: Theme.captionSize
                                    font.bold: swatchBtn.isCurrent
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
