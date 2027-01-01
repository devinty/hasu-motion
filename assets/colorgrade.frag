#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uLift;     // rgb shadow offset around 0.5
    vec4 uGamma;    // rgb midtone power around 0.5
    vec4 uGain;     // rgb highlight gain around 0.5
    vec4 uParams0;  // x=exposureEV, y=temperature, z=tint, w=contrast
    vec4 uParams1;  // x=saturation, y=vibrance, z=gradeStrength, w=toneCurve (0=none,1=aces,2=filmic)
    vec4 uParams2;  // x=vignette, y=grain, z=splitPosition, w=enabled (0/1)
    vec4 uSize;     // xy=size in px, z=cornerRadius, w=0
};

layout(binding = 1) uniform sampler2D uSource;

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float hash21(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

vec3 srgbToLinear(vec3 c) {
    return pow(clamp(c, 0.0, 1.0), vec3(2.2));
}

vec3 linearToSrgb(vec3 c) {
    return pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2));
}

vec3 acesToneMap(vec3 x) {
    const float a = 2.51;
    const float b = 0.03;
    const float c = 2.43;
    const float d = 0.59;
    const float e = 0.14;
    return clamp((x * (a * x + b)) / (x * (c * x + d) + e), 0.0, 1.0);
}

vec3 filmicCurve(vec3 x) {
    vec3 v = max(vec3(0.0), x - vec3(0.004));
    return clamp((v * (6.2 * v + 0.5)) / (v * (6.2 * v + 1.7) + 0.06), 0.0, 1.0);
}

void main() {
    vec2 size = max(vec2(1.0), uSize.xy);
    vec2 uv = qt_TexCoord0;
    vec2 px = uv * size;
    float cornerR = clamp(uSize.z, 0.0, min(size.x, size.y) * 0.5);
    float mask = (cornerR > 0.0) ? (1.0 - smoothstep(-0.75, 0.75, sdRoundedBox(px - size * 0.5, size * 0.5, cornerR))) : 1.0;

    vec4 srcTex = texture(uSource, clamp(uv, vec2(0.0), vec2(1.0)));
    vec3 origSrgb = srcTex.a > 0.001 ? clamp(srcTex.rgb / srcTex.a, 0.0, 1.0) : vec3(0.0);

    bool enabled = uParams2.w > 0.5;
    float strength = clamp(uParams1.z, 0.0, 1.0);
    float splitPos = clamp(uParams2.z, 0.0, 1.0);

    if (!enabled || strength <= 0.001 || uv.x > splitPos) {
        float outA = clamp(srcTex.a * mask * qt_Opacity, 0.0, 1.0);
        // Draw crisp 1px A/B split divider when splitCompare is active
        if (enabled && splitPos > 0.01 && splitPos < 0.99 && abs(uv.x - splitPos) * size.x < 1.0) {
            fragColor = vec4(vec3(1.0) * outA, outA);
            return;
        }
        fragColor = vec4(origSrgb * outA, outA);
        return;
    }

    float exposureEV = clamp(uParams0.x, -3.0, 3.0);
    float temp = clamp(uParams0.y, -1.0, 1.0);
    float tint = clamp(uParams0.z, -1.0, 1.0);
    float contrast = clamp(uParams0.w, 0.25, 2.5);
    float sat = clamp(uParams1.x, 0.0, 2.0);
    float vib = clamp(uParams1.y, -1.0, 1.0);
    float curve = uParams1.w;
    float vignette = clamp(uParams2.x, 0.0, 1.0);
    float grainAmt = clamp(uParams2.y, 0.0, 0.25);

    vec3 col = srgbToLinear(origSrgb);

    // 1. Exposure in EV stops
    col *= pow(2.0, exposureEV);

    // 2. White balance (temperature & tint)
    col.r *= (1.0 + temp * 0.28 + tint * 0.10);
    col.g *= (1.0 - tint * 0.16);
    col.b *= (1.0 - temp * 0.28 + tint * 0.10);
    col = max(vec3(0.0), col);

    // 3. Contrast around mid-gray pivot (0.18 linear)
    const vec3 pivot = vec3(0.18);
    col = max(vec3(0.0), (col - pivot) * contrast + pivot);

    // 4. Lift / Gamma / Gain (3-way grading centered around #808080 = 0.5)
    vec3 liftOffset = (clamp(uLift.rgb, 0.0, 1.0) - vec3(0.5)) * 0.35;
    vec3 gammaShift = clamp(uGamma.rgb, 0.0, 1.0) - vec3(0.5);
    vec3 gainMult = vec3(1.0) + (clamp(uGain.rgb, 0.0, 1.0) - vec3(0.5)) * 1.1;
    vec3 lumaW = vec3(dot(col, vec3(0.2126, 0.7152, 0.0722)));
    float shadowMask = clamp(1.0 - lumaW.x * 2.0, 0.0, 1.0);
    float highMask = clamp(lumaW.x * 2.0 - 0.5, 0.0, 1.0);
    col = max(vec3(0.0), col + liftOffset * shadowMask);
    col = pow(max(vec3(0.0), col), clamp(vec3(1.0) - gammaShift * 0.75, 0.45, 2.2));
    col = mix(col, col * max(vec3(0.1), gainMult), highMask);

    // 5. Saturation & intelligent vibrance
    float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
    float maxC = max(col.r, max(col.g, col.b));
    float minC = min(col.r, min(col.g, col.b));
    float currSat = maxC - minC;
    float vibScale = 1.0 + vib * (1.0 - clamp(currSat, 0.0, 1.0));
    col = max(vec3(0.0), mix(vec3(lum), col, sat * max(0.0, vibScale)));

    // 6. Optional tone curve
    if (curve > 1.5) {
        col = filmicCurve(col);
    } else if (curve > 0.5) {
        col = acesToneMap(col);
    }

    vec3 gradedSrgb = clamp(linearToSrgb(clamp(col, 0.0, 1.0)), 0.0, 1.0);

    // 7. Optional subtle vignette & film grain
    if (vignette > 0.001) {
        float dist = length((uv - vec2(0.5)) * 2.0);
        float vig = 1.0 - smoothstep(0.55, 1.45, dist) * vignette * 0.72;
        gradedSrgb *= vig;
    }
    if (grainAmt > 0.001) {
        float n = (hash21(floor(px)) - 0.5) * grainAmt;
        gradedSrgb = clamp(gradedSrgb + vec3(n), 0.0, 1.0);
    }

    vec3 finalRgb = mix(origSrgb, gradedSrgb, strength);
    float outAlpha = clamp(srcTex.a * mask * qt_Opacity, 0.0, 1.0);
    if (splitPos > 0.01 && splitPos < 0.99 && abs(uv.x - splitPos) * size.x < 1.0) {
        finalRgb = vec3(1.0);
    }
    fragColor = vec4(finalRgb * outAlpha, outAlpha);
}
