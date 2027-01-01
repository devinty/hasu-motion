#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uParams0; // x=mode (0=directional,1=radial,2=spin), y=strength (0..1), z=maxBlurPx, w=samples (3..25)
    vec4 uParams1; // x=velXpx, y=velYpx, z=centerX (0..1), w=centerY (0..1)
    vec4 uParams2; // x=centered (0/1), y=enabled (0/1), z=cornerRadius, w=0
    vec4 uSize;    // xy=size in px
};

layout(binding = 1) uniform sampler2D uSource;

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

void main() {
    vec2 size = max(vec2(1.0), uSize.xy);
    vec2 uv = qt_TexCoord0;
    float cornerR = clamp(uParams2.z, 0.0, min(size.x, size.y) * 0.5);
    float mask = (cornerR > 0.0) ? (1.0 - smoothstep(-0.75, 0.75, sdRoundedBox(uv * size - size * 0.5, size * 0.5, cornerR))) : 1.0;

    bool enabled = uParams2.y > 0.5;
    float strength = clamp(uParams0.y, 0.0, 1.0);
    float maxBlurPx = clamp(uParams0.z, 0.0, 96.0);

    if (!enabled || strength <= 0.001 || maxBlurPx <= 0.05) {
        vec4 s0 = texture(uSource, clamp(uv, vec2(0.0), vec2(1.0)));
        fragColor = vec4(s0.rgb * (mask * qt_Opacity), s0.a * mask * qt_Opacity);
        return;
    }

    float mode = uParams0.x;
    int samples = int(clamp(uParams0.w, 3.0, 25.0));
    vec2 velPx = uParams1.xy;
    vec2 center = clamp(uParams1.zw, vec2(0.0), vec2(1.0));
    bool centered = uParams2.x > 0.5;

    // Compute per-pixel blur vector in pixels
    vec2 blurPx = vec2(0.0);
    if (mode > 1.5) {
        // 2: rotational spin blur around center
        vec2 dp = uv - center;
        float dist = length(dp);
        vec2 tangent = vec2(-dp.y, dp.x);
        float mag = min(maxBlurPx, maxBlurPx * strength * dist * 2.4);
        blurPx = dist > 0.0001 ? normalize(tangent) * mag : vec2(0.0);
    } else if (mode > 0.5) {
        // 1: radial zoom blur from center
        vec2 dp = uv - center;
        float dist = length(dp);
        float mag = min(maxBlurPx, maxBlurPx * strength * dist * 2.2);
        blurPx = dist > 0.0001 ? normalize(dp) * mag : vec2(0.0);
    } else {
        // 0: linear directional blur
        vec2 scaled = velPx * strength;
        float vLen = length(scaled);
        blurPx = vLen > maxBlurPx ? (scaled / vLen) * maxBlurPx : scaled;
    }

    float blurLen = length(blurPx);
    if (blurLen <= 0.25) {
        vec4 s0 = texture(uSource, clamp(uv, vec2(0.0), vec2(1.0)));
        fragColor = vec4(s0.rgb * (mask * qt_Opacity), s0.a * mask * qt_Opacity);
        return;
    }

    vec2 blurUv = blurPx / size;
    vec4 acc = vec4(0.0);
    float wSum = 0.0;
    float denom = float(max(1, samples - 1));

    for (int i = 0; i < 25; ++i) {
        if (i >= samples)
            break;
        float f = float(i) / denom;
        float t = centered ? (f - 0.5) : (-f);
        // Smooth tent/Gaussian-like weighting
        float w = centered ? (1.0 - abs(t) * 1.65) : (1.0 - f * 0.72);
        w = max(0.15, w);
        vec2 sampleUv = clamp(uv + blurUv * t, vec2(0.0), vec2(1.0));
        acc += texture(uSource, sampleUv) * w;
        wSum += w;
    }

    vec4 outTex = acc / max(wSum, 0.0001);
    float outAlpha = clamp(outTex.a * mask * qt_Opacity, 0.0, 1.0);
    vec3 straight = outTex.a > 0.001 ? clamp(outTex.rgb / outTex.a, 0.0, 1.0) : vec3(0.0);
    fragColor = vec4(straight * outAlpha, outAlpha);
}
