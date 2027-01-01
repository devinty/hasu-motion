#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uTint;     // rgb = reflection floor tint, a = tintStrength
    vec4 uParams0;  // x=reflectivity, y=roughness, z=fadeExponent, w=fadeLength
    vec4 uParams1;  // x=direction (0=bottom,1=top,2=left,3=right), y=cornerRadius, z=seamOpacity, w=time
    vec4 uParams2;  // x=rippleAmplitude, y=rippleFrequency, z=sizeW, w=sizeH
};

layout(binding = 1) uniform sampler2D uSource;

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 size = max(vec2(1.0), uParams2.zw);
    float r = clamp(uParams1.y, 0.0, min(size.x, size.y) * 0.5);
    float dir = uParams1.x;

    // Distance fraction from mirror seam (0 = at seam, 1 = far edge)
    float seamDist = 0.0;
    vec2 reflUv = uv;
    if (dir > 2.5) {
        // 3: right mirror (seam at left edge of reflection plane)
        seamDist = uv.x;
        reflUv = vec2(1.0 - uv.x, uv.y);
    } else if (dir > 1.5) {
        // 2: left mirror (seam at right edge of reflection plane)
        seamDist = 1.0 - uv.x;
        reflUv = vec2(1.0 - uv.x, uv.y);
    } else if (dir > 0.5) {
        // 1: top mirror (seam at bottom edge of reflection plane)
        seamDist = 1.0 - uv.y;
        reflUv = vec2(uv.x, 1.0 - uv.y);
    } else {
        // 0: bottom floor mirror (seam at top edge of reflection plane)
        seamDist = uv.y;
        reflUv = vec2(uv.x, 1.0 - uv.y);
    }

    float reflectivity = clamp(uParams0.x, 0.0, 1.0);
    float roughness = clamp(uParams0.y, 0.0, 1.0);
    float fadeExp = clamp(uParams0.z, 0.2, 6.0);
    float fadeLen = clamp(uParams0.w, 0.05, 1.0);
    float seamOpacity = clamp(uParams1.z, 0.0, 1.0);
    float t = uParams1.w;
    float rippleAmp = clamp(uParams2.x, 0.0, 1.0);
    float rippleFreq = clamp(uParams2.y, 1.0, 24.0);

    // Optional animated water/glass ripple distortion weighted away from seam
    if (rippleAmp > 0.001) {
        float waveEnv = smoothstep(0.0, 0.25, seamDist);
        float wave = sin(seamDist * rippleFreq * 3.14159 - t * 2.4) * 0.016 * rippleAmp * waveEnv;
        float crossWave = cos(((dir > 1.5 ? uv.y : uv.x) * rippleFreq * 2.2) + t * 1.6) * 0.008 * rippleAmp * waveEnv;
        if (dir > 1.5) {
            reflUv.y += wave + crossWave;
        } else {
            reflUv.x += wave + crossWave;
        }
    }

    // Distance-scaled anisotropic roughness blur (5-tap box/tent filter)
    float blurPx = roughness * (0.25 + seamDist * 0.95) * 14.0;
    vec2 blurUv = vec2(blurPx) / size;
    vec4 tex = vec4(0.0);
    if (blurPx < 0.35) {
        tex = texture(uSource, clamp(reflUv, vec2(0.0), vec2(1.0)));
    } else {
        vec2 dx = vec2(blurUv.x, 0.0);
        vec2 dy = vec2(0.0, blurUv.y * 0.65);
        tex += texture(uSource, clamp(reflUv, vec2(0.0), vec2(1.0))) * 0.36;
        tex += texture(uSource, clamp(reflUv + dx, vec2(0.0), vec2(1.0))) * 0.16;
        tex += texture(uSource, clamp(reflUv - dx, vec2(0.0), vec2(1.0))) * 0.16;
        tex += texture(uSource, clamp(reflUv + dy, vec2(0.0), vec2(1.0))) * 0.16;
        tex += texture(uSource, clamp(reflUv - dy, vec2(0.0), vec2(1.0))) * 0.16;
    }

    // Physically inspired fade + grazing Fresnel attenuation
    float fadeT = clamp(seamDist / fadeLen, 0.0, 1.0);
    float fade = pow(max(0.0, 1.0 - fadeT), fadeExp);
    float fresnelBoost = mix(1.0, 0.72, roughness);
    float reflAlpha = reflectivity * fade * fresnelBoost;

    // Blend surface tint over reflected RGB
    vec3 srcRgb = tex.a > 0.001 ? clamp(tex.rgb / tex.a, 0.0, 1.0) : vec3(0.0);
    vec3 tintedRgb = mix(srcRgb, clamp(uTint.rgb, 0.0, 1.0), clamp(uTint.a, 0.0, 1.0));

    // Crisp contact line right along the mirror seam
    float seamLine = (1.0 - smoothstep(0.0, 0.035, seamDist)) * seamOpacity;

    float edgeDist = sdRoundedBox(uv * size - size * 0.5, size * 0.5, r);
    float mask = (r > 0.0) ? (1.0 - smoothstep(-0.75, 0.75, edgeDist)) : 1.0;

    float outReflAlpha = clamp(tex.a * reflAlpha, 0.0, 1.0);
    float outAlpha = clamp(max(outReflAlpha, seamLine) * mask * qt_Opacity, 0.0, 1.0);
    vec3 seamCol = mix(tintedRgb, vec3(1.0), 0.35);
    vec3 outRgb = (outReflAlpha > seamLine) ? tintedRgb : mix(tintedRgb, seamCol, seamLine);
    fragColor = vec4(outRgb * outAlpha, outAlpha);
}
