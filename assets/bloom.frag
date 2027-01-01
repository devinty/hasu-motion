#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uTint;    // rgb = bloom tint color, a = tintStrength (0..1)
    vec4 uParams0; // x=threshold, y=softKnee, z=intensity, w=radiusPx
    vec4 uParams1; // x=exposure, y=toneMap (0/1), z=showSource (0/1), w=cornerRadius
    vec4 uSize;    // xy=size in px, z=enabled (0/1), w=0
};

layout(binding = 1) uniform sampler2D uSource;

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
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

// Quadratic soft-knee bright-pass filter (Karis / Unity curve)
vec3 extractBright(vec3 linearRgb, float threshold, float knee) {
    float luma = dot(linearRgb, vec3(0.2126, 0.7152, 0.0722));
    float soft = clamp(luma - threshold + knee, 0.0, 2.0 * knee);
    soft = (soft * soft) / max(4.0 * knee, 0.0001);
    float contrib = max(soft, luma - threshold) / max(luma, 0.0001);
    return linearRgb * max(0.0, contrib);
}

vec3 sampleBrightLinear(vec2 uv, float threshold, float knee) {
    vec4 s = texture(uSource, clamp(uv, vec2(0.0), vec2(1.0)));
    vec3 straight = s.a > 0.001 ? clamp(s.rgb / s.a, 0.0, 1.0) : vec3(0.0);
    return extractBright(srgbToLinear(straight) * s.a, threshold, knee);
}

void main() {
    vec2 size = max(vec2(1.0), uSize.xy);
    vec2 uv = qt_TexCoord0;
    float cornerR = clamp(uParams1.w, 0.0, min(size.x, size.y) * 0.5);
    float mask = (cornerR > 0.0) ? (1.0 - smoothstep(-0.75, 0.75, sdRoundedBox(uv * size - size * 0.5, size * 0.5, cornerR))) : 1.0;

    bool enabled = uSize.z > 0.5;
    bool showSource = uParams1.z > 0.5;
    bool toneMap = uParams1.y > 0.5;
    float exposure = clamp(uParams1.x, 0.25, 3.0);

    vec4 srcTex = texture(uSource, clamp(uv, vec2(0.0), vec2(1.0)));
    vec3 srcStraight = srcTex.a > 0.001 ? clamp(srcTex.rgb / srcTex.a, 0.0, 1.0) : vec3(0.0);
    vec3 srcLinear = srgbToLinear(srcStraight) * srcTex.a;

    if (!enabled) {
        vec3 bypassed = clamp(srcStraight, 0.0, 1.0);
        float a = showSource ? clamp(srcTex.a * mask * qt_Opacity, 0.0, 1.0) : 0.0;
        fragColor = vec4(bypassed * a, a);
        return;
    }

    float threshold = clamp(uParams0.x, 0.0, 2.0);
    float knee = clamp(uParams0.y, 0.0, 1.0) * max(0.05, threshold);
    float intensity = clamp(uParams0.z, 0.0, 3.0);
    float radiusPx = clamp(uParams0.w, 1.0, 64.0);

    // 2-ring concentric Gaussian-weighted bloom gather (17 samples total)
    vec2 texel = vec2(radiusPx) / size;
    vec3 bloom = sampleBrightLinear(uv, threshold, knee) * 0.16;

    float ring1Weight = 0.075;
    float ring2Weight = 0.030;
    const float TWO_PI = 6.2831853;
    for (int i = 0; i < 8; ++i) {
        float ang1 = (float(i) / 8.0) * TWO_PI;
        float ang2 = ang1 + (TWO_PI / 16.0);
        vec2 o1 = vec2(cos(ang1), sin(ang1)) * texel * 0.45;
        vec2 o2 = vec2(cos(ang2), sin(ang2)) * texel * 1.00;
        bloom += sampleBrightLinear(uv + o1, threshold, knee) * ring1Weight;
        bloom += sampleBrightLinear(uv + o2, threshold, knee) * ring2Weight;
    }

    vec3 tintLin = srgbToLinear(clamp(uTint.rgb, 0.0, 1.0));
    bloom = mix(bloom, bloom * tintLin, clamp(uTint.a, 0.0, 1.0)) * intensity;

    vec3 combined = (showSource ? srcLinear : vec3(0.0)) + bloom;
    combined *= exposure;
    vec3 outLinear = toneMap ? acesToneMap(combined) : clamp(combined, 0.0, 1.0);
    vec3 outSrgb = clamp(linearToSrgb(outLinear), 0.0, 1.0);

    float bloomLuma = clamp(dot(bloom, vec3(0.2126, 0.7152, 0.0722)) * 1.8, 0.0, 1.0);
    float outAlpha = clamp((showSource ? max(srcTex.a, bloomLuma) : bloomLuma) * mask * qt_Opacity, 0.0, 1.0);
    fragColor = vec4(outSrgb * outAlpha, outAlpha);
}
