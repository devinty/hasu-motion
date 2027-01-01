#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uBaseColor;
    vec4 uEmissiveColor;
    vec4 uLightColor;
    vec4 uParams0;  // x=metalness, y=roughness, z=clearcoat, w=clearcoatRoughness
    vec4 uParams1;  // x=ambientOcclusion, y=emissiveIntensity, z=normalStrength, w=cornerRadius
    vec4 uLight;    // x=lightX, y=lightY, z=lightZ, w=lightIntensity
    vec4 uShape;    // x=sizeW, y=sizeH, z=shapeMode (0=panel,1=sphere,2=flat), w=patternMode (0=none,1=brushed,2=grain,3=ripple)
    vec4 uAlpha;    // x=alphaMode (0=opaque,1=blend,2=mask), y=alphaCutoff, z=alphaPattern (0=none,1=perforated,2=stripes,3=vignette,4=noise), w=opacityFactor
    vec4 uShadow;   // x=shadowEnabled (0/1), y=shadowStrength, z=shadowSoftness, w=shadowDistance
    vec4 uMapFlags; // x=hasNormalMap, y=hasAlphaMap, z=hasShadowMap, w=uvScale
    vec4 uIbl;      // x=iblIntensity, y=iblRotationRad, z=envPreset (0=none,1=studio,2=sunset,3=arctic,4=neon,5=overcast), w=hasEnvMap
    vec4 uEmissive; // x=pattern (0=solid,1=rim,2=grid,3=pulseBands,4=core), y=bloom (0..1), z=time, w=hasEmissiveMap
};

layout(binding = 1) uniform sampler2D uNormalMap;
layout(binding = 2) uniform sampler2D uAlphaMap;
layout(binding = 3) uniform sampler2D uShadowMap;
layout(binding = 4) uniform sampler2D uEnvMap;
layout(binding = 5) uniform sampler2D uEmissiveMap;

const float PI = 3.14159265359;

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float valueNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash21(i);
    float b = hash21(i + vec2(1.0, 0.0));
    float c = hash21(i + vec2(0.0, 1.0));
    float d = hash21(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float patternHeight(vec2 p, float patternMode) {
    if (patternMode > 2.5) {
        float r = length(p);
        return sin(r * 0.24) * 0.5 + 0.5;
    }
    if (patternMode > 1.5) {
        return valueNoise(p * 0.35) * 0.65 + valueNoise(p * 0.85) * 0.35;
    }
    if (patternMode > 0.5) {
        return valueNoise(vec2(p.x * 0.025, p.y * 0.75)) * 0.7 + valueNoise(vec2(p.x * 0.06, p.y * 1.6)) * 0.3;
    }
    return 0.5;
}

float proceduralAlpha(vec2 uv, vec2 centered, vec2 size, float alphaPattern) {
    if (alphaPattern > 3.5) {
        return valueNoise(centered * 0.075) * 0.7 + valueNoise(centered * 0.18) * 0.3;
    }
    if (alphaPattern > 2.5) {
        vec2 d = (uv - vec2(0.5)) * 2.0;
        return clamp(1.0 - smoothstep(0.35, 1.05, length(d)), 0.0, 1.0);
    }
    if (alphaPattern > 1.5) {
        float stripe = sin((centered.x * 0.75 + centered.y * 0.65) * 0.28) * 0.5 + 0.5;
        return clamp(stripe, 0.0, 1.0);
    }
    if (alphaPattern > 0.5) {
        float cell = 18.0;
        vec2 g = fract((centered + size * 0.5) / cell) - vec2(0.5);
        float holeDist = length(g);
        return smoothstep(0.18, 0.32, holeDist);
    }
    return 1.0;
}

float shapeMask(vec2 centered, vec2 size, float shapeMode, float r, float softnessPx) {
    float aa = max(0.75, softnessPx);
    if (shapeMode > 0.5 && shapeMode < 1.5) {
        float radius = min(size.x, size.y) * 0.44;
        return 1.0 - smoothstep(radius - aa, radius + aa, length(centered));
    }
    float edgeDist = sdRoundedBox(centered, size * 0.5, r);
    return 1.0 - smoothstep(-aa, aa, edgeDist);
}

vec3 srgbToLinear(vec3 c) {
    return pow(clamp(c, 0.0, 1.0), vec3(2.2));
}

vec3 linearToSrgb(vec3 c) {
    return pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2));
}

float distributionGGX(float NdotH, float roughness) {
    float a = roughness * roughness;
    float a2 = a * a;
    float denom = (NdotH * a2 - NdotH) * NdotH + 1.0;
    float ratio = a / max(denom, 1e-6);
    return (ratio * ratio) / PI;
}

float geometrySchlickGGX(float NdotX, float roughness) {
    float r = roughness + 1.0;
    float k = (r * r) * 0.125;
    return NdotX / max(NdotX * (1.0 - k) + k, 0.0001);
}

float geometrySmith(float NdotV, float NdotL, float roughness) {
    return geometrySchlickGGX(NdotV, roughness) * geometrySchlickGGX(NdotL, roughness);
}

vec3 fresnelSchlick(float cosTheta, vec3 F0) {
    float t = pow(clamp(1.0 - cosTheta, 0.0, 1.0), 5.0);
    return F0 + (1.0 - F0) * t;
}

vec3 fresnelSchlickRoughness(float cosTheta, vec3 F0, float roughness) {
    float t = pow(clamp(1.0 - cosTheta, 0.0, 1.0), 5.0);
    vec3 maxF = max(vec3(1.0 - roughness), F0);
    return F0 + (maxF - F0) * t;
}

// Analytical Karis/Lazarov split-sum BRDF LUT approximation (zero texture lookup)
vec2 envBRDFApprox(float roughness, float NdotV) {
    const vec4 c0 = vec4(-1.0, -0.0275, -0.572, 0.022);
    const vec4 c1 = vec4(1.0, 0.0425, 1.04, -0.04);
    vec4 r = roughness * c0 + c1;
    float a004 = min(r.x * r.x, exp2(-9.28 * NdotV)) * r.x + r.y;
    return clamp(vec2(-1.04, 1.04) * a004 + r.zw, 0.0, 1.0);
}

vec3 rotateY(vec3 v, float rad) {
    float c = cos(rad);
    float s = sin(rad);
    return vec3(c * v.x + s * v.z, v.y, -s * v.x + c * v.z);
}

vec2 dirToEquirectUv(vec3 dir) {
    float phi = atan(dir.x, dir.z);
    float theta = acos(clamp(dir.y, -1.0, 1.0));
    return vec2(fract(phi / (2.0 * PI) + 0.5), clamp(theta / PI, 0.0, 1.0));
}

// Procedural HDR-inspired environment presets (zero external asset dependency)
vec3 sampleProceduralEnv(vec3 dir, float preset, float roughness) {
    float y = clamp(dir.y, -1.0, 1.0);
    float sharp = mix(28.0, 2.2, roughness * roughness);
    float horizon = exp(-abs(y) * mix(7.0, 1.8, roughness));

    if (preset < 0.5) {
        return vec3(0.0);
    }
    if (preset > 4.5) {
        // 5: overcast
        vec3 sky = vec3(0.58, 0.62, 0.68);
        vec3 gnd = vec3(0.18, 0.19, 0.21);
        vec3 col = mix(gnd, sky, smoothstep(-0.25, 0.65, y));
        return col + vec3(0.10, 0.11, 0.13) * horizon;
    }
    if (preset > 3.5) {
        // 4: neon
        vec3 sky = vec3(0.08, 0.05, 0.20);
        vec3 gnd = vec3(0.05, 0.04, 0.11);
        vec3 col = mix(gnd, sky, smoothstep(-0.3, 0.5, y));
        float band1 = pow(max(0.0, dot(dir, normalize(vec3(0.75, 0.22, 0.62)))), sharp);
        float band2 = pow(max(0.0, dot(dir, normalize(vec3(-0.78, 0.15, 0.60)))), sharp);
        col += vec3(0.95, 0.22, 0.85) * (band1 * 1.45 + horizon * 0.22 * clamp(dir.x + 0.5, 0.0, 1.0));
        col += vec3(0.18, 0.90, 0.95) * (band2 * 1.35 + horizon * 0.24 * clamp(-dir.x + 0.5, 0.0, 1.0));
        return col;
    }
    if (preset > 2.5) {
        // 3: arctic
        vec3 sky = vec3(0.52, 0.72, 1.0);
        vec3 gnd = vec3(0.45, 0.52, 0.62);
        vec3 col = mix(gnd, sky, smoothstep(-0.15, 0.7, y));
        float sun = pow(max(0.0, dot(dir, normalize(vec3(-0.35, 0.68, 0.64)))), sharp);
        col += vec3(0.95, 0.98, 1.0) * sun * 1.4 + vec3(0.65, 0.78, 0.95) * horizon * 0.35;
        return col;
    }
    if (preset > 1.5) {
        // 2: sunset
        vec3 sky = vec3(0.18, 0.20, 0.45);
        vec3 gnd = vec3(0.14, 0.09, 0.08);
        vec3 col = mix(gnd, sky, smoothstep(-0.2, 0.7, y));
        float sun = pow(max(0.0, dot(dir, normalize(vec3(0.55, 0.16, 0.82)))), sharp);
        col += vec3(1.15, 0.48, 0.20) * (horizon * 0.58 + sun * 1.65);
        col += vec3(0.55, 0.32, 0.62) * smoothstep(0.0, 0.6, y) * 0.22;
        return col;
    }
    // 1: studio (neutral overhead softbox + warm/cool side cards)
    vec3 sky = vec3(0.32, 0.34, 0.40);
    vec3 gnd = vec3(0.10, 0.10, 0.13);
    vec3 col = mix(gnd, sky, smoothstep(-0.2, 0.55, y));
    float topBox = pow(max(0.0, dot(dir, normalize(vec3(0.0, 0.88, 0.47)))), sharp * 0.65);
    float keyCard = pow(max(0.0, dot(dir, normalize(vec3(-0.72, 0.36, 0.59)))), sharp * 0.8);
    float rimCard = pow(max(0.0, dot(dir, normalize(vec3(0.76, 0.22, 0.61)))), sharp * 0.8);
    col += vec3(1.00, 0.98, 0.95) * topBox * 1.25;
    col += vec3(1.00, 0.90, 0.80) * keyCard * 0.95;
    col += vec3(0.76, 0.86, 1.00) * rimCard * 0.85;
    col += vec3(0.30, 0.32, 0.36) * horizon * 0.25;
    return col;
}

// Multi-tap roughness-filtered environment sample (supports equirectangular uEnvMap OR procedural presets)
vec3 sampleEnvFiltered(vec3 dir, float rotRad, float preset, bool hasEnvMap, float roughness) {
    vec3 rDir = rotateY(normalize(dir), rotRad);
    if (hasEnvMap) {
        vec2 uv = dirToEquirectUv(rDir);
        float spread = roughness * roughness * 0.09;
        if (spread < 0.002) {
            return srgbToLinear(texture(uEnvMap, uv).rgb);
        }
        vec3 acc = srgbToLinear(texture(uEnvMap, uv).rgb) * 0.36;
        acc += srgbToLinear(texture(uEnvMap, vec2(fract(uv.x + spread), clamp(uv.y, 0.0, 1.0))).rgb) * 0.16;
        acc += srgbToLinear(texture(uEnvMap, vec2(fract(uv.x - spread), clamp(uv.y, 0.0, 1.0))).rgb) * 0.16;
        acc += srgbToLinear(texture(uEnvMap, vec2(uv.x, clamp(uv.y + spread * 0.8, 0.0, 1.0))).rgb) * 0.16;
        acc += srgbToLinear(texture(uEnvMap, vec2(uv.x, clamp(uv.y - spread * 0.8, 0.0, 1.0))).rgb) * 0.16;
        return acc;
    }
    return sampleProceduralEnv(rDir, preset, roughness);
}

// Orthonormal tangent-space normal perturbation
vec3 perturbNormalTBN(vec3 baseN, vec3 mapN) {
    vec3 up = abs(baseN.z) < 0.99 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
    vec3 T = normalize(cross(up, baseN));
    vec3 B = cross(baseN, T);
    return normalize(T * mapN.x + B * mapN.y + baseN * max(0.05, mapN.z));
}

float proceduralEmissive(vec2 uv, vec2 centered, vec2 size, float shapeMode, float r, float NdotV, float pattern, float t) {
    if (pattern > 3.5) {
        // 4: core glow radiating from center
        float rad = max(1.0, min(size.x, size.y) * 0.5);
        float d = length(centered) / rad;
        return clamp(exp(-d * d * 2.8), 0.0, 1.0);
    }
    if (pattern > 2.5) {
        // 3: traveling energy pulse bands
        float band = sin((uv.x * 0.7 + uv.y * 0.3) * 14.0 - t * 2.2) * 0.5 + 0.5;
        return smoothstep(0.45, 0.95, band);
    }
    if (pattern > 1.5) {
        // 2: emissive micro-grid / circuit lattice
        vec2 cell = abs(fract((centered + size * 0.5) / 22.0) - vec2(0.5));
        float line = min(cell.x, cell.y);
        return 1.0 - smoothstep(0.03, 0.08, line);
    }
    if (pattern > 0.5) {
        // 1: Fresnel rim glow around edges / silhouette
        float fres = pow(clamp(1.0 - NdotV, 0.0, 1.0), 2.4);
        float edgeGlow = 0.0;
        if (shapeMode < 0.5 || shapeMode > 1.5) {
            float ed = sdRoundedBox(centered, size * 0.5, r);
            edgeGlow = 1.0 - smoothstep(-14.0, 0.0, ed);
        }
        return clamp(max(fres, edgeGlow * 0.95), 0.0, 1.0);
    }
    // 0: solid uniform emission
    return 1.0;
}

void main() {
    vec2 size = max(vec2(1.0), uShape.xy);
    vec2 uv = qt_TexCoord0;
    vec2 px = uv * size;
    vec2 centered = px - size * 0.5;
    float shapeMode = uShape.z;
    float patternMode = uShape.w;

    float metalness = clamp(uParams0.x, 0.0, 1.0);
    float roughness = clamp(uParams0.y, 0.04, 1.0);
    float clearcoat = clamp(uParams0.z, 0.0, 1.0);
    float clearcoatRoughness = clamp(uParams0.w, 0.04, 1.0);
    float ao = clamp(uParams1.x, 0.0, 1.0);
    float emissiveInt = clamp(uParams1.y, 0.0, 4.0);
    float normalStr = clamp(uParams1.z, 0.0, 1.0);
    float r = clamp(uParams1.w, 0.0, min(size.x, size.y) * 0.5);

    float alphaMode = uAlpha.x;
    float alphaCutoff = clamp(uAlpha.y, 0.0, 1.0);
    float alphaPat = uAlpha.z;
    float opacityFactor = clamp(uAlpha.w, 0.0, 1.0);

    bool shadowEnabled = uShadow.x > 0.5;
    float shadowStrength = clamp(uShadow.y, 0.0, 1.0);
    float shadowSoftness = clamp(uShadow.z, 0.0, 1.0);
    float shadowDistance = clamp(uShadow.w, 0.0, 40.0);

    bool hasNormalMap = uMapFlags.x > 0.5;
    bool hasAlphaMap = uMapFlags.y > 0.5;
    bool hasShadowMap = uMapFlags.z > 0.5;
    float uvScale = clamp(uMapFlags.w, 0.1, 16.0);

    float iblIntensity = clamp(uIbl.x, 0.0, 4.0);
    float iblRotRad = uIbl.y;
    float envPreset = uIbl.z;
    bool hasEnvMap = uIbl.w > 0.5;

    float emissivePat = uEmissive.x;
    float emissiveBloom = clamp(uEmissive.y, 0.0, 1.0);
    float emissiveTime = uEmissive.z;
    bool hasEmissiveMap = uEmissive.w > 0.5;

    vec2 mapUv = fract(uv * uvScale);
    vec3 L = normalize(vec3(uLight.x, -uLight.y, max(0.08, uLight.z)));

    // Cast shadow behind the shape along the opposite light direction
    float castShadow = 0.0;
    if (shadowEnabled && shadowStrength > 0.001 && shadowDistance > 0.1) {
        vec2 shadowOffset = vec2(L.x, -L.y) * shadowDistance;
        float blurPx = 2.0 + shadowSoftness * 18.0;
        vec2 sCentered = centered + shadowOffset;
        float sMask = shapeMask(sCentered, size, shapeMode, r, blurPx);
        castShadow = sMask * shadowStrength * 0.55;
    }

    // Geometric shape mask & base normal
    float mask = shapeMask(centered, size, shapeMode, r, 0.75);
    vec3 N = vec3(0.0, 0.0, 1.0);
    float edgeAO = 1.0;

    if (shapeMode > 0.5 && shapeMode < 1.5) {
        float radius = min(size.x, size.y) * 0.44;
        vec2 np = centered / max(radius, 1.0);
        float zSq = max(0.0, 1.0 - dot(np, np));
        N = normalize(vec3(np.x, -np.y, sqrt(zSq) + 0.0001));
        edgeAO = mix(0.65, 1.0, sqrt(zSq));
    } else if (shapeMode < 0.5) {
        float edgeDist = sdRoundedBox(centered, size * 0.5, r);
        float bevel = clamp(min(size.x, size.y) * 0.14, 6.0, 28.0);
        float bevelFactor = 1.0 - smoothstep(-bevel, 0.0, edgeDist);
        vec2 grad = vec2(
            sdRoundedBox(centered + vec2(1.0, 0.0), size * 0.5, r) - sdRoundedBox(centered - vec2(1.0, 0.0), size * 0.5, r),
            sdRoundedBox(centered + vec2(0.0, 1.0), size * 0.5, r) - sdRoundedBox(centered - vec2(0.0, 1.0), size * 0.5, r)
        );
        float glen = length(grad);
        if (glen > 0.001) {
            vec2 gdir = grad / glen;
            float tilt = (1.0 - bevelFactor) * 0.58;
            N = normalize(vec3(gdir.x * tilt, -gdir.y * tilt, sqrt(max(0.05, 1.0 - tilt * tilt))));
        }
        edgeAO = mix(0.84, 1.0, bevelFactor);
    }

    // Normal mapping
    if (hasNormalMap && normalStr > 0.001) {
        vec3 mapN = texture(uNormalMap, mapUv).xyz * 2.0 - 1.0;
        mapN.xy *= normalStr * 1.4;
        N = perturbNormalTBN(N, mapN);
    }
    if (patternMode > 0.5 && normalStr > 0.001) {
        float eps = 1.0;
        float hC = patternHeight(centered, patternMode);
        float hX = patternHeight(centered + vec2(eps, 0.0), patternMode);
        float hY = patternHeight(centered + vec2(0.0, eps), patternMode);
        vec3 bump = vec3((hC - hX) * normalStr * 2.4, -(hC - hY) * normalStr * 2.4, 1.0);
        N = perturbNormalTBN(N, bump);
    }

    // Alpha mapping
    float surfaceAlpha = 1.0;
    if (alphaMode > 0.5) {
        float rawAlpha = 1.0;
        if (hasAlphaMap) {
            vec4 aTex = texture(uAlphaMap, mapUv);
            rawAlpha *= aTex.r * aTex.a;
        }
        if (alphaPat > 0.5) {
            rawAlpha *= proceduralAlpha(uv, centered, size, alphaPat);
        }
        rawAlpha = clamp(rawAlpha * opacityFactor, 0.0, 1.0);
        if (alphaMode > 1.5) {
            float edge = 0.04;
            surfaceAlpha = smoothstep(alphaCutoff - edge, alphaCutoff + edge, rawAlpha);
        } else {
            surfaceAlpha = rawAlpha;
        }
    }

    // Shadow mapping
    float shadowVis = 1.0;
    if (shadowEnabled && shadowStrength > 0.001) {
        if (hasShadowMap) {
            float sTex = clamp(texture(uShadowMap, mapUv).r, 0.0, 1.0);
            shadowVis *= mix(1.0, sTex, shadowStrength);
        }
        if (patternMode > 0.5 && normalStr > 0.01) {
            float h0 = patternHeight(centered, patternMode);
            float occ = 0.0;
            vec2 stepDir = normalize(vec2(L.x, -L.y) + vec2(0.0001)) * (2.5 + shadowSoftness * 4.5);
            for (int i = 1; i <= 5; ++i) {
                float fi = float(i);
                float hs = patternHeight(centered + stepDir * fi, patternMode);
                float diff = (hs - h0) * normalStr;
                if (diff > 0.02) {
                    occ += diff * (1.0 - fi / 6.0);
                }
            }
            float selfShadow = clamp(1.0 - occ * shadowStrength * 1.45, 0.15, 1.0);
            shadowVis *= selfShadow;
        }
    }

    vec3 V = vec3(0.0, 0.0, 1.0);
    vec3 R = reflect(-V, N);
    vec3 H = normalize(V + L);

    float NdotV = max(dot(N, V), 0.001);
    float NdotL = max(dot(N, L), 0.0);
    float NdotH = max(dot(N, H), 0.0);
    float HdotV = max(dot(H, V), 0.0);

    vec3 albedo = srgbToLinear(uBaseColor.rgb);
    vec3 lightCol = srgbToLinear(uLightColor.rgb) * clamp(uLight.w, 0.0, 4.0);
    vec3 F0 = mix(vec3(0.04), albedo, metalness);

    // Direct Cook-Torrance specular + diffuse BRDF
    float D = distributionGGX(NdotH, roughness);
    float G = geometrySmith(NdotV, NdotL, roughness);
    vec3 F = fresnelSchlick(HdotV, F0);
    vec3 specular = (D * G * F) / max(4.0 * NdotV * NdotL, 0.001);
    vec3 kD = (vec3(1.0) - F) * (1.0 - metalness);
    vec3 diffuse = kD * albedo / PI;
    vec3 Lo = (diffuse + specular) * lightCol * NdotL * shadowVis;

    if (clearcoat > 0.001) {
        float Dc = distributionGGX(NdotH, clearcoatRoughness);
        float Gc = geometrySmith(NdotV, NdotL, clearcoatRoughness);
        vec3 Fc = fresnelSchlick(HdotV, vec3(0.04)) * clearcoat;
        vec3 coatSpec = (Dc * Gc * Fc) / max(4.0 * NdotV * NdotL, 0.001);
        Lo = Lo * (1.0 - Fc) + coatSpec * lightCol * NdotL * shadowVis;
    }

    // Split-sum Image-Based Lighting (diffuse irradiance + prefiltered specular + clearcoat env reflection)
    vec3 ambient = vec3(0.0);
    if (iblIntensity > 0.001 && (hasEnvMap || envPreset > 0.5)) {
        vec3 irradiance = sampleEnvFiltered(N, iblRotRad, envPreset, hasEnvMap, 0.92);
        vec3 prefiltered = sampleEnvFiltered(R, iblRotRad, envPreset, hasEnvMap, roughness);
        vec3 F_ibl = fresnelSchlickRoughness(NdotV, F0, roughness);
        vec3 kD_ibl = (vec3(1.0) - F_ibl) * (1.0 - metalness);
        vec2 brdf = envBRDFApprox(roughness, NdotV);
        vec3 iblDiffuse = irradiance * albedo * kD_ibl;
        vec3 iblSpecular = prefiltered * (F_ibl * brdf.x + brdf.y);
        vec3 iblCombined = iblDiffuse + iblSpecular;

        if (clearcoat > 0.001) {
            vec3 coatEnv = sampleEnvFiltered(R, iblRotRad, envPreset, hasEnvMap, clearcoatRoughness);
            vec3 Fc_ibl = fresnelSchlickRoughness(NdotV, vec3(0.04), clearcoatRoughness) * clearcoat;
            vec2 coatBrdf = envBRDFApprox(clearcoatRoughness, NdotV);
            iblCombined = iblCombined * (1.0 - Fc_ibl) + coatEnv * (Fc_ibl * coatBrdf.x + coatBrdf.y);
        }
        ambient = iblCombined * iblIntensity * ao * edgeAO * mix(0.68, 1.0, shadowVis);
    }

    // Emissive contribution (texture + procedural pattern + Fresnel rim/core/bands)
    vec3 emissiveBase = srgbToLinear(uEmissiveColor.rgb) * clamp(uEmissiveColor.a, 0.0, 1.0);
    vec3 emissive = vec3(0.0);
    float bloomAlpha = 0.0;
    if (emissiveInt > 0.001 && uEmissiveColor.a > 0.001) {
        vec3 emMap = hasEmissiveMap ? srgbToLinear(texture(uEmissiveMap, mapUv).rgb) : vec3(1.0);
        float emPat = proceduralEmissive(uv, centered, size, shapeMode, r, NdotV, emissivePat, emissiveTime);
        emissive = emissiveBase * emMap * (emPat * emissiveInt);

        // Soft outer HDR-inspired bloom halo bleeding past the SDF silhouette
        if (emissiveBloom > 0.001) {
            float signedDist = (shapeMode > 0.5 && shapeMode < 1.5)
                ? (length(centered) - min(size.x, size.y) * 0.44)
                : sdRoundedBox(centered, size * 0.5, r);
            float haloSpread = 6.0 + emissiveBloom * 22.0;
            float outerHalo = exp(-max(0.0, signedDist) / haloSpread) * (1.0 - mask);
            bloomAlpha = clamp(outerHalo * emissiveBloom * min(1.0, emissiveInt * 0.52) * uEmissiveColor.a, 0.0, 0.85);
        }
    }

    vec3 color = ambient + Lo + emissive;
    color = color / (color + vec3(1.0)) * 1.38;
    color = clamp(linearToSrgb(color), 0.0, 1.0);

    float fgAlpha = clamp(uBaseColor.a * mask * surfaceAlpha, 0.0, 1.0);
    float bgShadowAlpha = clamp(castShadow * (1.0 - fgAlpha), 0.0, 1.0);
    float outAlpha = clamp(max(fgAlpha + bgShadowAlpha, bloomAlpha) * qt_Opacity, 0.0, 1.0);
    vec3 emHaloRgb = clamp(uEmissiveColor.rgb, 0.0, 1.0) * (bloomAlpha * (1.0 - fgAlpha) * qt_Opacity);
    vec3 outPremul = color * (fgAlpha * qt_Opacity) + emHaloRgb;
    fragColor = vec4(clamp(outPremul, 0.0, 1.0), outAlpha);
}
