pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: root

    // Material preset catalog (read-only)
    readonly property var _presets: ({
        matteCeramic: {
            baseColor: "#ece9f2",
            metalness: 0.0,
            roughness: 0.72,
            clearcoat: 0.15,
            clearcoatRoughness: 0.25,
            normalPattern: "grain",
            normalStrength: 0.18
        },
        satinPlastic: {
            baseColor: "#6e5bd6",
            metalness: 0.0,
            roughness: 0.38,
            clearcoat: 0.35,
            clearcoatRoughness: 0.18,
            normalPattern: "none",
            normalStrength: 0.0
        },
        brushedAluminum: {
            baseColor: "#cfd4dc",
            metalness: 0.96,
            roughness: 0.34,
            clearcoat: 0.0,
            clearcoatRoughness: 0.12,
            normalPattern: "brushed",
            normalStrength: 0.42
        },
        polishedGold: {
            baseColor: "#f5c556",
            metalness: 1.0,
            roughness: 0.18,
            clearcoat: 0.0,
            clearcoatRoughness: 0.12,
            normalPattern: "none",
            normalStrength: 0.0
        },
        copper: {
            baseColor: "#d97b59",
            metalness: 0.98,
            roughness: 0.28,
            clearcoat: 0.0,
            clearcoatRoughness: 0.12,
            normalPattern: "brushed",
            normalStrength: 0.28
        },
        obsidian: {
            baseColor: "#1a1724",
            metalness: 0.08,
            roughness: 0.16,
            clearcoat: 0.92,
            clearcoatRoughness: 0.06,
            normalPattern: "none",
            normalStrength: 0.0
        },
        frostedGlass: {
            baseColor: "#c9d9eb",
            metalness: 0.0,
            roughness: 0.56,
            clearcoat: 0.65,
            clearcoatRoughness: 0.12,
            normalPattern: "grain",
            normalStrength: 0.22
        },
        velvet: {
            baseColor: "#7c3f6e",
            metalness: 0.0,
            roughness: 0.92,
            clearcoat: 0.0,
            clearcoatRoughness: 0.5,
            normalPattern: "grain",
            normalStrength: 0.55
        },
        emerald: {
            baseColor: "#2c9c78",
            metalness: 0.12,
            roughness: 0.20,
            clearcoat: 0.85,
            clearcoatRoughness: 0.08,
            normalPattern: "ripple",
            normalStrength: 0.18
        },
        titanium: {
            baseColor: "#8b909c",
            metalness: 0.94,
            roughness: 0.44,
            clearcoat: 0.0,
            clearcoatRoughness: 0.12,
            normalPattern: "brushed",
            normalStrength: 0.52
        },
        neonPlasma: {
            baseColor: "#24193a",
            metalness: 0.15,
            roughness: 0.22,
            clearcoat: 0.72,
            clearcoatRoughness: 0.10,
            normalPattern: "ripple",
            normalStrength: 0.25,
            emissiveColor: "#f24be0",
            emissiveIntensity: 1.65,
            emissivePattern: "rim",
            emissiveBloom: 0.72
        },
        moltenCore: {
            baseColor: "#2a1612",
            metalness: 0.08,
            roughness: 0.68,
            clearcoat: 0.0,
            clearcoatRoughness: 0.25,
            normalPattern: "grain",
            normalStrength: 0.55,
            emissiveColor: "#ff6b2b",
            emissiveIntensity: 2.1,
            emissivePattern: "core",
            emissiveBloom: 0.68
        },
        bioluminescent: {
            baseColor: "#0e2a2e",
            metalness: 0.05,
            roughness: 0.30,
            clearcoat: 0.55,
            clearcoatRoughness: 0.14,
            normalPattern: "none",
            normalStrength: 0.0,
            emissiveColor: "#38f2c8",
            emissiveIntensity: 1.45,
            emissivePattern: "pulseBands",
            emissiveBloom: 0.58
        }
    })

    readonly property var presetNames: [
        "matteCeramic",
        "satinPlastic",
        "brushedAluminum",
        "polishedGold",
        "copper",
        "obsidian",
        "frostedGlass",
        "velvet",
        "emerald",
        "titanium",
        "neonPlasma",
        "moltenCore",
        "bioluminescent"
    ]

    property string preset: ""
    readonly property var _presetDef: preset.length > 0 && _presets.hasOwnProperty(preset) ? _presets[preset] : null

    // Physically based material channels
    property color baseColor: _presetDef ? _presetDef.baseColor : Theme.surfaceElevated
    property real metalness: _presetDef ? _presetDef.metalness : 0.0
    property real roughness: _presetDef ? _presetDef.roughness : 0.42
    property real clearcoat: _presetDef ? _presetDef.clearcoat : 0.0
    property real clearcoatRoughness: _presetDef ? _presetDef.clearcoatRoughness : 0.12
    property real ambientOcclusion: 1.0

    // Emissive material channels (map + procedural pattern + optional pulse + outer bloom halo)
    property color emissiveColor: (_presetDef && _presetDef.emissiveColor !== undefined) ? _presetDef.emissiveColor : "transparent"
    property real emissiveIntensity: (_presetDef && _presetDef.emissiveIntensity !== undefined) ? _presetDef.emissiveIntensity : 0.0
    property url emissiveMap: ""
    property string emissivePattern: (_presetDef && _presetDef.emissivePattern !== undefined) ? _presetDef.emissivePattern : "solid" // "solid" | "rim" | "grid" | "pulseBands" | "core"
    property real emissiveBloom: (_presetDef && _presetDef.emissiveBloom !== undefined) ? _presetDef.emissiveBloom : 0.45
    property real emissivePulseSpeed: 0.0 // 0 = static (zero idle CPU)
    property real emissivePulseDepth: 0.35 // 0..1 modulation depth

    // Normal mapping (procedural relief + optional tangent-space texture)
    property string normalPattern: _presetDef ? _presetDef.normalPattern : "none" // "none" | "brushed" | "grain" | "ripple"
    property real normalStrength: _presetDef ? _presetDef.normalStrength : 0.35
    property url normalMap: ""
    property real mapUvScale: 1.0 // shared UV tiling for normal/alpha/shadow maps (0.1..16.0)

    // Alpha mapping (texture + procedural pattern + glTF-style opaque/blend/mask modes)
    property url alphaMap: ""
    property string alphaMode: "opaque" // "opaque" | "blend" | "mask"
    property string alphaPattern: "none" // "none" | "perforated" | "stripes" | "vignette" | "noise"
    property real alphaCutoff: 0.5
    property real opacityFactor: 1.0

    // Shadow mapping (texture visibility + directional cast shadow + relief self-shadow)
    property url shadowMap: ""
    property bool shadowEnabled: true
    property real shadowStrength: 0.55
    property real shadowSoftness: 0.45
    property real shadowDistance: 12.0

    // Geometry & presentation
    property string surfaceShape: "panel" // "panel" | "sphere" | "flat"
    property real cornerRadius: Theme.cornerMedium

    readonly property var environmentPresetNames: [
        "studio",
        "sunset",
        "arctic",
        "neon",
        "overcast",
        "none"
    ]

    // Image-Based Lighting (procedural environment presets + optional equirectangular HDR/LDR texture)
    property bool iblEnabled: true
    property string environmentPreset: "studio" // "studio" | "sunset" | "arctic" | "neon" | "overcast" | "none"
    property url environmentMap: ""
    property real iblIntensity: 1.0
    property real iblRotation: 0.0 // degrees (-180..180)

    // Lighting
    property color lightColor: "#ffffff"
    property real lightIntensity: 1.8
    property real lightAzimuth: -35.0 // degrees (-180..180)
    property real lightElevation: 52.0 // degrees (5..90)
    property bool interactive: true

    // Accessibility
    property string accessibleLabel: ""
    property string accessibleDescription: ""

    // Safe clamped mirrors
    readonly property real safeMetalness: isFinite(metalness) ? Math.max(0.0, Math.min(1.0, metalness)) : 0.0
    readonly property real safeRoughness: isFinite(roughness) ? Math.max(0.04, Math.min(1.0, roughness)) : 0.42
    readonly property real safeClearcoat: isFinite(clearcoat) ? Math.max(0.0, Math.min(1.0, clearcoat)) : 0.0
    readonly property real safeClearcoatRoughness: isFinite(clearcoatRoughness) ? Math.max(0.04, Math.min(1.0, clearcoatRoughness)) : 0.12
    readonly property real safeAmbientOcclusion: isFinite(ambientOcclusion) ? Math.max(0.0, Math.min(1.0, ambientOcclusion)) : 1.0
    readonly property real safeEmissiveIntensity: isFinite(emissiveIntensity) ? Math.max(0.0, Math.min(4.0, emissiveIntensity)) : 0.0
    readonly property real safeEmissiveBloom: isFinite(emissiveBloom) ? Math.max(0.0, Math.min(1.0, emissiveBloom)) : 0.45
    readonly property real safeEmissivePulseSpeed: isFinite(emissivePulseSpeed) ? Math.max(0.0, Math.min(10.0, emissivePulseSpeed)) : 0.0
    readonly property real safeEmissivePulseDepth: isFinite(emissivePulseDepth) ? Math.max(0.0, Math.min(1.0, emissivePulseDepth)) : 0.35
    readonly property real safeNormalStrength: isFinite(normalStrength) ? Math.max(0.0, Math.min(1.0, normalStrength)) : 0.35
    readonly property real safeMapUvScale: isFinite(mapUvScale) ? Math.max(0.1, Math.min(16.0, mapUvScale)) : 1.0
    readonly property real safeAlphaCutoff: isFinite(alphaCutoff) ? Math.max(0.0, Math.min(1.0, alphaCutoff)) : 0.5
    readonly property real safeOpacityFactor: isFinite(opacityFactor) ? Math.max(0.0, Math.min(1.0, opacityFactor)) : 1.0
    readonly property real safeShadowStrength: isFinite(shadowStrength) ? Math.max(0.0, Math.min(1.0, shadowStrength)) : 0.55
    readonly property real safeShadowSoftness: isFinite(shadowSoftness) ? Math.max(0.0, Math.min(1.0, shadowSoftness)) : 0.45
    readonly property real safeShadowDistance: isFinite(shadowDistance) ? Math.max(0.0, Math.min(40.0, shadowDistance)) : 12.0
    readonly property real safeIblIntensity: isFinite(iblIntensity) ? Math.max(0.0, Math.min(4.0, iblIntensity)) : 1.0
    readonly property real safeIblRotation: isFinite(iblRotation) ? Math.max(-180.0, Math.min(180.0, iblRotation)) : 0.0
    readonly property real safeLightIntensity: isFinite(lightIntensity) ? Math.max(0.0, Math.min(4.0, lightIntensity)) : 1.8
    readonly property real safeLightAzimuth: isFinite(lightAzimuth) ? Math.max(-180.0, Math.min(180.0, lightAzimuth)) : -35.0
    readonly property real safeLightElevation: isFinite(lightElevation) ? Math.max(5.0, Math.min(90.0, lightElevation)) : 52.0
    readonly property real _safeRadius: isFinite(cornerRadius) ? Math.max(0.0, cornerRadius) : 0.0

    readonly property bool hasNormalMap: normalMapImg.status === Image.Ready && normalMap.toString().length > 0
    readonly property bool hasAlphaMap: alphaMapImg.status === Image.Ready && alphaMap.toString().length > 0
    readonly property bool hasShadowMap: shadowMapImg.status === Image.Ready && shadowMap.toString().length > 0
    readonly property bool hasEnvironmentMap: envMapImg.status === Image.Ready && environmentMap.toString().length > 0
    readonly property bool hasEmissiveMap: emissiveMapImg.status === Image.Ready && emissiveMap.toString().length > 0

    readonly property int _emissivePatternInt: {
        switch (emissivePattern) {
        case "rim":
            return 1
        case "grid":
            return 2
        case "pulseBands":
            return 3
        case "core":
            return 4
        case "solid":
        default:
            return 0
        }
    }

    property real _emissiveTime: 0.0
    readonly property real emissiveTime: _emissiveTime
    readonly property bool emissiveAnimating: safeEmissiveIntensity > 0.005
        && emissiveColor.a > 0.005
        && (safeEmissivePulseSpeed > 0.001 || _emissivePatternInt === 3)
        && Theme.motionEnabled
        && visible
        && opacity > 0.001
        && width > 0
        && height > 0

    readonly property real effectiveEmissiveIntensity: {
        if (safeEmissiveIntensity <= 0.001 || emissiveColor.a <= 0.001)
            return 0.0
        if (!Theme.motionEnabled || safeEmissivePulseSpeed <= 0.001)
            return safeEmissiveIntensity
        var pulse = 1.0 - safeEmissivePulseDepth * (0.5 - 0.5 * Math.sin(_emissiveTime * 2.2))
        return Math.max(0.0, Math.min(4.0, safeEmissiveIntensity * pulse))
    }

    readonly property int _envPresetInt: {
        switch (environmentPreset) {
        case "studio":
            return 1
        case "sunset":
            return 2
        case "arctic":
            return 3
        case "neon":
            return 4
        case "overcast":
            return 5
        case "none":
        default:
            return 0
        }
    }

    readonly property var _envColors: {
        switch (environmentPreset) {
        case "sunset":
            return { sky: "#3b4085", horizon: "#ff7a33", ground: "#241714" }
        case "arctic":
            return { sky: "#85b8ff", horizon: "#d8ebff", ground: "#73859e" }
        case "neon":
            return { sky: "#190f3d", horizon: "#f238d9", ground: "#0f202c" }
        case "overcast":
            return { sky: "#949ead", horizon: "#b0b8c4", ground: "#2e3036" }
        case "none":
            return { sky: "#000000", horizon: "#000000", ground: "#000000" }
        case "studio":
        default:
            return { sky: "#686e7d", horizon: "#eae6df", ground: "#1a1a21" }
        }
    }

    readonly property int _shapeMode: surfaceShape === "sphere" ? 1 : (surfaceShape === "flat" ? 2 : 0)
    readonly property int _patternMode: {
        switch (normalPattern) {
        case "brushed":
            return 1
        case "grain":
            return 2
        case "ripple":
            return 3
        default:
            return 0
        }
    }
    readonly property int _alphaModeInt: alphaMode === "mask" ? 2 : (alphaMode === "blend" ? 1 : 0)
    readonly property int _alphaPatternInt: {
        switch (alphaPattern) {
        case "perforated":
            return 1
        case "stripes":
            return 2
        case "vignette":
            return 3
        case "noise":
            return 4
        default:
            return 0
        }
    }

    // Interactive light offset (spring-damped; resets to 0 on leave or reducedMotion)
    property real _pointerLightX: 0.0
    property real _pointerLightY: 0.0
    property bool _pointerInside: false
    readonly property bool pointerActive: enabled && interactive && Theme.motionEnabled && _pointerInside

    Behavior on _pointerLightX {
        id: lightXBehavior
        enabled: Theme.motionEnabled
        Spring { id: lightXSpring; preset: "gentle" }
    }
    Behavior on _pointerLightY {
        id: lightYBehavior
        enabled: Theme.motionEnabled
        Spring { id: lightYSpring; preset: "gentle" }
    }

    // Computed unit light direction vector (z > 0 faces viewer)
    readonly property vector3d lightDirection: {
        var az = safeLightAzimuth * Math.PI / 180.0
        var el = safeLightElevation * Math.PI / 180.0
        var lx = Math.cos(el) * Math.sin(az) + _pointerLightX * 0.65
        var ly = Math.cos(el) * Math.cos(az) + _pointerLightY * 0.65
        var lz = Math.max(0.18, Math.sin(el))
        var len = Math.sqrt(lx * lx + ly * ly + lz * lz)
        if (len < 0.0001)
            return Qt.vector3d(0, 0, 1)
        return Qt.vector3d(lx / len, ly / len, lz / len)
    }

    // Directional cast shadow offset opposing the key light
    readonly property point shadowOffset: {
        if (!shadowEnabled || safeShadowStrength <= 0.001 || safeShadowDistance <= 0.01)
            return Qt.point(0, 0)
        return Qt.point(-lightDirection.x * safeShadowDistance, -lightDirection.y * safeShadowDistance)
    }

    readonly property bool shaderSupported: GraphicsInfo.api !== GraphicsInfo.Software
        && GraphicsInfo.api !== GraphicsInfo.Null
        && GraphicsInfo.api !== GraphicsInfo.NullRhi
        && GraphicsInfo.api !== GraphicsInfo.Unknown

    property bool _shaderError: false
    readonly property bool shaderActive: shaderLoader.active
        && shaderLoader.status === Loader.Ready
        && shaderLoader.item !== null
        && !_shaderError

    implicitWidth: 200
    implicitHeight: 160

    Accessible.role: Accessible.Graphic
    Accessible.name: accessibleLabel.length > 0
        ? accessibleLabel
        : (preset.length > 0 ? qsTr("PBR material: %1").arg(preset) : qsTr("PBR material surface"))
    Accessible.description: accessibleDescription

    function presetData(name) {
        if (typeof name !== "string" || !_presets.hasOwnProperty(name))
            return null
        var p = _presets[name]
        return {
            name: name,
            baseColor: p.baseColor,
            metalness: p.metalness,
            roughness: p.roughness,
            clearcoat: p.clearcoat,
            clearcoatRoughness: p.clearcoatRoughness,
            normalPattern: p.normalPattern,
            normalStrength: p.normalStrength,
            emissiveColor: p.emissiveColor !== undefined ? p.emissiveColor : "transparent",
            emissiveIntensity: p.emissiveIntensity !== undefined ? p.emissiveIntensity : 0.0,
            emissivePattern: p.emissivePattern !== undefined ? p.emissivePattern : "solid",
            emissiveBloom: p.emissiveBloom !== undefined ? p.emissiveBloom : 0.45
        }
    }

    function applyPreset(name) {
        if (typeof name !== "string" || !_presets.hasOwnProperty(name))
            return false
        preset = name
        baseColor = Qt.binding(function() { return root._presetDef ? root._presetDef.baseColor : Theme.surfaceElevated })
        metalness = Qt.binding(function() { return root._presetDef ? root._presetDef.metalness : 0.0 })
        roughness = Qt.binding(function() { return root._presetDef ? root._presetDef.roughness : 0.42 })
        clearcoat = Qt.binding(function() { return root._presetDef ? root._presetDef.clearcoat : 0.0 })
        clearcoatRoughness = Qt.binding(function() { return root._presetDef ? root._presetDef.clearcoatRoughness : 0.12 })
        normalPattern = Qt.binding(function() { return root._presetDef ? root._presetDef.normalPattern : "none" })
        normalStrength = Qt.binding(function() { return root._presetDef ? root._presetDef.normalStrength : 0.35 })
        emissiveColor = Qt.binding(function() { return (root._presetDef && root._presetDef.emissiveColor !== undefined) ? root._presetDef.emissiveColor : "transparent" })
        emissiveIntensity = Qt.binding(function() { return (root._presetDef && root._presetDef.emissiveIntensity !== undefined) ? root._presetDef.emissiveIntensity : 0.0 })
        emissivePattern = Qt.binding(function() { return (root._presetDef && root._presetDef.emissivePattern !== undefined) ? root._presetDef.emissivePattern : "solid" })
        emissiveBloom = Qt.binding(function() { return (root._presetDef && root._presetDef.emissiveBloom !== undefined) ? root._presetDef.emissiveBloom : 0.45 })
        return true
    }

    // Analytical Cook-Torrance GGX BRDF (CPU twin of assets/pbr.frag)
    function evaluateBrdf(nDotV, nDotL, nDotH, hDotV) {
        var pi = Math.PI
        var nv = isFinite(nDotV) ? Math.max(0.001, Math.min(1.0, nDotV)) : 0.001
        var nl = isFinite(nDotL) ? Math.max(0.0, Math.min(1.0, nDotL)) : 0.0
        var nh = isFinite(nDotH) ? Math.max(0.0, Math.min(1.0, nDotH)) : 0.0
        var hv = isFinite(hDotV) ? Math.max(0.0, Math.min(1.0, hDotV)) : 0.0

        var r = safeRoughness
        var a = r * r
        var a2 = a * a
        var denom = (nh * a2 - nh) * nh + 1.0
        var ratio = a / Math.max(denom, 1e-6)
        var D = (ratio * ratio) / pi

        var k = ((r + 1.0) * (r + 1.0)) * 0.125
        var G = (nv / Math.max(nv * (1.0 - k) + k, 0.0001)) * (nl / Math.max(nl * (1.0 - k) + k, 0.0001))

        var f0 = 0.04 * (1.0 - safeMetalness) + safeMetalness
        var F = f0 + (1.0 - f0) * Math.pow(Math.max(0.0, 1.0 - hv), 5.0)
        var spec = nl > 0.0 ? (D * G * F) / Math.max(4.0 * nv * nl, 0.001) : 0.0

        var kD = (1.0 - F) * (1.0 - safeMetalness)
        var diff = kD / pi

        var coat = 0.0
        if (safeClearcoat > 0.001 && nl > 0.0) {
            var cr = safeClearcoatRoughness
            var ca = cr * cr
            var ca2 = ca * ca
            var cd = (nh * ca2 - nh) * nh + 1.0
            var cratio = ca / Math.max(cd, 1e-6)
            var Dc = (cratio * cratio) / pi
            var ck = ((cr + 1.0) * (cr + 1.0)) * 0.125
            var Gc = (nv / Math.max(nv * (1.0 - ck) + ck, 0.0001)) * (nl / Math.max(nl * (1.0 - ck) + ck, 0.0001))
            var Fc = (0.04 + 0.96 * Math.pow(Math.max(0.0, 1.0 - hv), 5.0)) * safeClearcoat
            coat = (Dc * Gc * Fc) / Math.max(4.0 * nv * nl, 0.001)
        }

        return {
            diffuse: diff,
            specular: spec,
            clearcoat: coat,
            fresnel: F,
            ndf: D,
            geometry: G,
            total: (diff + spec) * nl + coat * nl
        }
    }

    // Analytical alpha-mapping evaluator (opaque / blend / mask cutout)
    function evaluateAlpha(rawAlpha) {
        if (alphaMode === "opaque")
            return 1.0
        var a = isFinite(rawAlpha) ? Math.max(0.0, Math.min(1.0, rawAlpha)) : 1.0
        var scaled = Math.max(0.0, Math.min(1.0, a * safeOpacityFactor))
        if (alphaMode === "mask")
            return scaled >= safeAlphaCutoff ? 1.0 : 0.0
        return scaled
    }

    // Analytical shadow-mapping visibility evaluator (height occlusion * shadow map)
    function evaluateShadow(nDotL, heightDiff, mapSample) {
        if (!shadowEnabled || safeShadowStrength <= 0.001)
            return 1.0
        var nl = isFinite(nDotL) ? Math.max(0.0, Math.min(1.0, nDotL)) : 0.0
        if (nl <= 0.0)
            return 0.0
        var ms = isFinite(mapSample) ? Math.max(0.0, Math.min(1.0, mapSample)) : 1.0
        var hd = isFinite(heightDiff) ? Math.max(0.0, heightDiff) : 0.0
        var mapVis = 1.0 - (1.0 - ms) * safeShadowStrength
        var reliefVis = Math.max(0.15, Math.min(1.0, 1.0 - hd * safeNormalStrength * safeShadowStrength * 1.45))
        return Math.max(0.0, Math.min(1.0, mapVis * reliefVis))
    }

    // Analytical split-sum IBL evaluator (CPU twin of assets/pbr.frag)
    function evaluateIbl(nDotV) {
        var intensity = iblEnabled ? safeIblIntensity : 0.0
        if (intensity <= 0.001 || (!hasEnvironmentMap && _envPresetInt === 0)) {
            return {
                irradiance: 0.0,
                specular: 0.0,
                brdfScale: 0.0,
                brdfBias: 0.0,
                fresnel: 0.0,
                diffuse: 0.0,
                total: 0.0
            }
        }
        var nv = isFinite(nDotV) ? Math.max(0.001, Math.min(1.0, nDotV)) : 0.001
        var r = safeRoughness
        var f0 = 0.04 * (1.0 - safeMetalness) + safeMetalness
        var maxF = Math.max(1.0 - r, f0)
        var fresnel = f0 + (maxF - f0) * Math.pow(Math.max(0.0, 1.0 - nv), 5.0)
        var kD = (1.0 - fresnel) * (1.0 - safeMetalness)

        // Karis/Lazarov envBRDFApprox
        var rx = r * -1.0 + 1.0
        var ry = r * -0.0275 + 0.0425
        var rz = r * -0.572 + 1.04
        var rw = r * 0.022 - 0.04
        var a004 = Math.min(rx * rx, Math.pow(2.0, -9.28 * nv)) * rx + ry
        var brdfScale = Math.max(0.0, Math.min(1.0, -1.04 * a004 + rz))
        var brdfBias = Math.max(0.0, Math.min(1.0, 1.04 * a004 + rw))

        var envLuma = 0.55
        if (_envPresetInt === 2) envLuma = 0.68
        else if (_envPresetInt === 3) envLuma = 0.85
        else if (_envPresetInt === 4) envLuma = 0.42
        else if (_envPresetInt === 5) envLuma = 0.52

        var diffuse = envLuma * kD * intensity * safeAmbientOcclusion
        var specular = envLuma * (fresnel * brdfScale + brdfBias) * intensity * safeAmbientOcclusion
        return {
            irradiance: envLuma,
            specular: specular,
            brdfScale: brdfScale,
            brdfBias: brdfBias,
            fresnel: fresnel,
            diffuse: diffuse,
            total: diffuse + specular
        }
    }

    // Analytical emissive & bloom evaluator (CPU twin of assets/pbr.frag)
    function evaluateEmissive(edgeDistancePx, phaseRad) {
        if (safeEmissiveIntensity <= 0.001 || emissiveColor.a <= 0.001) {
            return { intensity: 0.0, bloom: 0.0, pulseFactor: 1.0 }
        }
        var ph = isFinite(phaseRad) ? phaseRad : _emissiveTime * 2.2
        var pulseFactor = (Theme.motionEnabled && safeEmissivePulseSpeed > 0.001)
            ? (1.0 - safeEmissivePulseDepth * (0.5 - 0.5 * Math.sin(ph)))
            : 1.0
        var effInt = Math.max(0.0, Math.min(4.0, safeEmissiveIntensity * pulseFactor))
        var ed = isFinite(edgeDistancePx) ? Math.max(0.0, edgeDistancePx) : 0.0
        var spread = 6.0 + safeEmissiveBloom * 22.0
        var bloom = safeEmissiveBloom > 0.001
            ? Math.max(0.0, Math.min(0.85, Math.exp(-ed / spread) * safeEmissiveBloom * Math.min(1.0, effInt * 0.52) * emissiveColor.a))
            : 0.0
        return {
            intensity: effInt,
            bloom: bloom,
            pulseFactor: pulseFactor
        }
    }

    function _resetPointerLight() {
        root._pointerLightX = 0.0
        root._pointerLightY = 0.0
    }

    onPointerActiveChanged: {
        if (!pointerActive) {
            lightXBehavior.enabled = false
            lightYBehavior.enabled = false
            if (lightXSpring.running)
                lightXSpring.complete()
            if (lightYSpring.running)
                lightYSpring.complete()
            _resetPointerLight()
            lightXBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
            lightYBehavior.enabled = Qt.binding(function() { return Theme.motionEnabled })
        }
    }

    // Optional external map loaders (always safe when empty/invalid)
    Image {
        id: normalMapImg
        visible: false
        source: root.normalMap
        cache: true
    }
    Image {
        id: alphaMapImg
        visible: false
        source: root.alphaMap
        cache: true
    }
    Image {
        id: shadowMapImg
        visible: false
        source: root.shadowMap
        cache: true
    }
    Image {
        id: envMapImg
        visible: false
        source: root.environmentMap
        cache: true
    }
    Image {
        id: emissiveMapImg
        visible: false
        source: root.emissiveMap
        cache: true
    }

    // 1x1 neutral texture fallbacks so ShaderEffect sampler uniforms are always bound cleanly
    Rectangle { id: defaultNormalTex; width: 1; height: 1; visible: false; layer.enabled: true; color: "#8080ff" }
    Rectangle { id: defaultAlphaTex; width: 1; height: 1; visible: false; layer.enabled: true; color: "#ffffff" }
    Rectangle { id: defaultShadowTex; width: 1; height: 1; visible: false; layer.enabled: true; color: "#ffffff" }
    Rectangle { id: defaultEnvTex; width: 1; height: 1; visible: false; layer.enabled: true; color: "#808088" }
    Rectangle { id: defaultEmissiveTex; width: 1; height: 1; visible: false; layer.enabled: true; color: "#ffffff" }

    FrameAnimation {
        running: root.emissiveAnimating
        onTriggered: {
            var dt = Math.min(Math.max(0.0, frameTime), 0.05)
            var rate = root.safeEmissivePulseSpeed > 0.001 ? root.safeEmissivePulseSpeed : 1.0
            var next = root._emissiveTime + dt * rate * (0.4 + 0.6 * Theme.effectiveIntensity)
            var period = 200.0 * Math.PI
            root._emissiveTime = ((next % period) + period) % period
        }
    }

    HoverHandler {
        id: hoverHandler
        enabled: root.enabled && root.interactive && Theme.motionEnabled
        onPointChanged: {
            if (!hovered || root.width <= 0 || root.height <= 0)
                return
            root._pointerLightX = (point.position.x / root.width) * 2.0 - 1.0
            root._pointerLightY = (point.position.y / root.height) * 2.0 - 1.0
            root._pointerInside = true
        }
        onHoveredChanged: {
            if (hovered && root.width > 0 && root.height > 0) {
                root._pointerLightX = (point.position.x / root.width) * 2.0 - 1.0
                root._pointerLightY = (point.position.y / root.height) * 2.0 - 1.0
            }
            root._pointerInside = hovered
        }
    }

    Item {
        id: surfaceContainer
        anchors.fill: parent

        Loader {
            id: shaderLoader
            anchors.fill: parent
            active: root.shaderSupported
            onActiveChanged: {
                if (!active)
                    root._shaderError = false
            }
            sourceComponent: ShaderEffect {
                id: fx
                property color uBaseColor: root.baseColor
                property color uEmissiveColor: root.emissiveColor
                property color uLightColor: root.lightColor
                property vector4d uParams0: Qt.vector4d(root.safeMetalness, root.safeRoughness, root.safeClearcoat, root.safeClearcoatRoughness)
                property vector4d uParams1: Qt.vector4d(root.safeAmbientOcclusion, root.effectiveEmissiveIntensity, root.safeNormalStrength, root._safeRadius)
                property vector4d uLight: Qt.vector4d(root.lightDirection.x, root.lightDirection.y, root.lightDirection.z, root.safeLightIntensity)
                property vector4d uShape: Qt.vector4d(Math.max(1, root.width), Math.max(1, root.height), root._shapeMode, root._patternMode)
                property vector4d uAlpha: Qt.vector4d(root._alphaModeInt, root.safeAlphaCutoff, root._alphaPatternInt, root.safeOpacityFactor)
                property vector4d uShadow: Qt.vector4d(root.shadowEnabled ? 1.0 : 0.0, root.safeShadowStrength, root.safeShadowSoftness, root.safeShadowDistance)
                property vector4d uMapFlags: Qt.vector4d(root.hasNormalMap ? 1.0 : 0.0, root.hasAlphaMap ? 1.0 : 0.0, root.hasShadowMap ? 1.0 : 0.0, root.safeMapUvScale)
                property vector4d uIbl: Qt.vector4d(root.iblEnabled ? root.safeIblIntensity : 0.0, root.safeIblRotation * Math.PI / 180.0, root._envPresetInt, root.hasEnvironmentMap ? 1.0 : 0.0)
                property vector4d uEmissive: Qt.vector4d(root._emissivePatternInt, root.safeEmissiveBloom, root._emissiveTime, root.hasEmissiveMap ? 1.0 : 0.0)
                property var uNormalMap: root.hasNormalMap ? normalMapImg : defaultNormalTex
                property var uAlphaMap: root.hasAlphaMap ? alphaMapImg : defaultAlphaTex
                property var uShadowMap: root.hasShadowMap ? shadowMapImg : defaultShadowTex
                property var uEnvMap: root.hasEnvironmentMap ? envMapImg : defaultEnvTex
                property var uEmissiveMap: root.hasEmissiveMap ? emissiveMapImg : defaultEmissiveTex
                fragmentShader: "qrc:/hasu/motion/pbr.frag.qsb"
                onStatusChanged: root._shaderError = (fx.status === ShaderEffect.Error)
                Component.onCompleted: root._shaderError = (fx.status === ShaderEffect.Error)
            }
        }

        // Software-rendering fallback matching normal relief, alpha mode/pattern, and directional cast shadow
        Item {
            id: softwareFallback
            anchors.fill: parent
            visible: !root.shaderActive

            readonly property real specFocus: Math.max(0.16, 1.0 - root.safeRoughness * 0.80)
            readonly property real fresnelAmt: (0.14 + 0.52 * root.safeMetalness + 0.28 * root.safeClearcoat) * (1.0 - root.safeRoughness * 0.45)
            readonly property real lightX: 0.5 + root.lightDirection.x * 0.34
            readonly property real lightY: 0.5 + root.lightDirection.y * 0.34
            readonly property bool isSphere: root._shapeMode === 1
            readonly property real shapeW: isSphere ? Math.min(width, height) * 0.88 : width
            readonly property real shapeH: isSphere ? shapeW : height
            readonly property real shapeR: isSphere ? shapeW * 0.5 : root._safeRadius
            readonly property real fallbackAlpha: root.alphaMode === "opaque"
                ? 1.0
                : (root.alphaMode === "mask"
                    ? (root.safeOpacityFactor >= root.safeAlphaCutoff ? 1.0 : 0.0)
                    : root.safeOpacityFactor)

            // Directional soft cast shadow opposing key light
            Item {
                visible: root.shadowEnabled && root.safeShadowStrength > 0.001 && root.safeShadowDistance > 0.1
                x: (softwareFallback.width - softwareFallback.shapeW) * 0.5 + root.shadowOffset.x
                y: (softwareFallback.height - softwareFallback.shapeH) * 0.5 + root.shadowOffset.y
                width: softwareFallback.shapeW
                height: softwareFallback.shapeH

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -(2 + root.safeShadowSoftness * 10)
                    radius: softwareFallback.shapeR + (2 + root.safeShadowSoftness * 10)
                    color: "#000000"
                    opacity: root.safeShadowStrength * 0.20 * softwareFallback.fallbackAlpha
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -(1 + root.safeShadowSoftness * 4)
                    radius: softwareFallback.shapeR + (1 + root.safeShadowSoftness * 4)
                    color: "#000000"
                    opacity: root.safeShadowStrength * 0.28 * softwareFallback.fallbackAlpha
                }
            }

            // Soft outer HDR-inspired emissive bloom halo (software fallback)
            Rectangle {
                visible: root.effectiveEmissiveIntensity > 0.005 && root.safeEmissiveBloom > 0.01 && root.emissiveColor.a > 0.005
                anchors.centerIn: baseShape
                width: softwareFallback.shapeW + (10 + root.safeEmissiveBloom * 28)
                height: softwareFallback.shapeH + (10 + root.safeEmissiveBloom * 28)
                radius: softwareFallback.shapeR + (5 + root.safeEmissiveBloom * 14)
                color: root.emissiveColor
                opacity: Math.min(0.45, root.safeEmissiveBloom * root.effectiveEmissiveIntensity * 0.20) * softwareFallback.fallbackAlpha
            }

            Rectangle {
                id: baseShape
                width: softwareFallback.shapeW
                height: softwareFallback.shapeH
                anchors.centerIn: parent
                radius: softwareFallback.shapeR
                opacity: softwareFallback.fallbackAlpha
                color: Qt.darker(root.baseColor, 1.18 + (1.0 - root.safeAmbientOcclusion) * 0.35 + root.safeMetalness * 0.14)
                clip: true
                border.width: root._shapeMode === 2 ? 0 : 1
                border.color: Qt.rgba(root.lightColor.r, root.lightColor.g, root.lightColor.b, Math.min(0.75, softwareFallback.fresnelAmt * 0.65))

                // Directional ambient shading gradient
                Rectangle {
                    anchors.fill: parent
                    radius: baseShape.radius
                    gradient: Gradient {
                        orientation: Gradient.Vertical
                        GradientStop { position: 0.0; color: Qt.rgba(root.baseColor.r, root.baseColor.g, root.baseColor.b, 0.92) }
                        GradientStop { position: 0.55; color: Qt.rgba(root.baseColor.r, root.baseColor.g, root.baseColor.b, 0.72) }
                        GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.30 * root.safeAmbientOcclusion) }
                    }
                }

                // IBL environment reflection wash (software fallback matching active preset & rotation)
                Rectangle {
                    anchors.fill: parent
                    radius: baseShape.radius
                    visible: root.iblEnabled && root.safeIblIntensity > 0.005 && (root._envPresetInt > 0 || root.hasEnvironmentMap)
                    opacity: Math.min(0.72, root.safeIblIntensity * (0.14 + 0.34 * root.safeMetalness + 0.16 * root.safeClearcoat) * (1.0 - root.safeRoughness * 0.45))
                    rotation: root.safeIblRotation * 0.25
                    gradient: Gradient {
                        orientation: Gradient.Vertical
                        GradientStop { position: 0.0; color: root._envColors.sky }
                        GradientStop { position: 0.48; color: root._envColors.horizon }
                        GradientStop { position: 1.0; color: root._envColors.ground }
                    }
                }

                // Brushed horizontal micro-normal lines
                Item {
                    anchors.fill: parent
                    visible: root._patternMode === 1 && root.safeNormalStrength > 0.01
                    opacity: Math.min(0.28, root.safeNormalStrength * 0.42)
                    Repeater {
                        model: 12
                        delegate: Rectangle {
                            required property int index
                            width: parent.width
                            height: 1
                            y: (index + 0.5) * (parent.height / 12.0)
                            color: index % 2 === 0 ? "#ffffff" : "#000000"
                        }
                    }
                }

                // Subtle ripple rings for ripple normal pattern
                Item {
                    anchors.fill: parent
                    visible: root._patternMode === 3 && root.safeNormalStrength > 0.01
                    opacity: Math.min(0.24, root.safeNormalStrength * 0.35)
                    Repeater {
                        model: 4
                        delegate: Rectangle {
                            required property int index
                            anchors.centerIn: parent
                            width: Math.min(baseShape.width, baseShape.height) * (0.28 + index * 0.22)
                            height: width
                            radius: width * 0.5
                            color: "transparent"
                            border.width: 1
                            border.color: index % 2 === 0 ? "#ffffff" : "#000000"
                        }
                    }
                }

                // Primary GGX-inspired specular lobe
                Rectangle {
                    readonly property real sz: Math.max(baseShape.width, baseShape.height) * (0.34 + root.safeRoughness * 0.78)
                    width: sz
                    height: sz
                    radius: sz * 0.5
                    x: softwareFallback.lightX * baseShape.width - width * 0.5
                    y: softwareFallback.lightY * baseShape.height - height * 0.5
                    color: root.safeMetalness > 0.5
                        ? Qt.lighter(root.baseColor, 1.45)
                        : root.lightColor
                    opacity: Math.min(0.85, softwareFallback.specFocus * (0.28 + 0.50 * root.safeMetalness) * Math.min(1.5, root.safeLightIntensity * 0.55))
                }

                // Sharp clearcoat secondary highlight
                Rectangle {
                    visible: root.safeClearcoat > 0.02
                    readonly property real sz: Math.min(baseShape.width, baseShape.height) * (0.14 + root.safeClearcoatRoughness * 0.36)
                    width: sz
                    height: sz
                    radius: sz * 0.5
                    x: softwareFallback.lightX * baseShape.width - width * 0.5
                    y: softwareFallback.lightY * baseShape.height - height * 0.5
                    color: root.lightColor
                    opacity: Math.min(0.92, root.safeClearcoat * (1.0 - root.safeClearcoatRoughness * 0.6) * 0.78)
                }

                // Alpha pattern preview overlay (software fallback for perforated/stripes)
                Grid {
                    anchors.centerIn: parent
                    visible: root.alphaMode !== "opaque" && root._alphaPatternInt === 1
                    columns: 6
                    spacing: Math.max(6, Math.min(baseShape.width, baseShape.height) * 0.08)
                    Repeater {
                        model: 24
                        delegate: Rectangle {
                            width: Math.max(4, Math.min(baseShape.width, baseShape.height) * 0.055)
                            height: width
                            radius: width * 0.5
                            color: Theme.surfaceRecessed
                            opacity: root.alphaMode === "mask" ? 0.92 : 0.45
                        }
                    }
                }

                // Emissive wash (pattern-aware software fallback)
                Rectangle {
                    anchors.fill: parent
                    radius: baseShape.radius
                    visible: root.effectiveEmissiveIntensity > 0.005 && root.emissiveColor.a > 0.005
                    color: root._emissivePatternInt === 1 ? "transparent" : root.emissiveColor
                    border.width: root._emissivePatternInt === 1 ? Math.max(2, Math.min(8, baseShape.width * 0.06)) : 0
                    border.color: root.emissiveColor
                    opacity: root._emissivePatternInt === 1
                        ? Math.min(0.95, root.effectiveEmissiveIntensity * 0.55)
                        : (root._emissivePatternInt === 4
                            ? 0.0
                            : Math.min(0.85, root.effectiveEmissiveIntensity * 0.36))
                }
                Rectangle {
                    anchors.centerIn: parent
                    visible: root._emissivePatternInt === 4 && root.effectiveEmissiveIntensity > 0.005 && root.emissiveColor.a > 0.005
                    width: Math.min(baseShape.width, baseShape.height) * 0.56
                    height: width
                    radius: width * 0.5
                    color: root.emissiveColor
                    opacity: Math.min(0.92, root.effectiveEmissiveIntensity * 0.48)
                }
            }
        }
    }
}
