#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uTint;     // rgb = glass tint, a = tint opacity
    vec4 uEdge;     // rgb = specular/edge glow color, a = base edge strength
    vec4 uParams0;  // x=frostIntensity, y=refraction, z=chromaticAberration, w=grainStrength
    vec4 uParams1;  // x=cornerRadius, y=pointerX, z=pointerY, w=pointerActive
    vec4 uSize;     // xy = size in px
};

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float hash21(vec2 p) {
    p = fract(p * vec2(234.34, 435.345));
    p += dot(p, p + 34.23);
    return fract(p.x * p.y);
}

void main() {
    vec2 size = max(vec2(1.0), uSize.xy);
    vec2 uv = qt_TexCoord0;
    vec2 px = uv * size;
    vec2 centered = px - size * 0.5;
    float r = clamp(uParams1.x, 0.0, min(size.x, size.y) * 0.5);

    float edgeDist = sdRoundedBox(centered, size * 0.5, r);
    float mask = (r > 0.0) ? (1.0 - smoothstep(-0.75, 0.75, edgeDist)) : 1.0;

    float frost = clamp(uParams0.x, 0.0, 1.0);
    float refractAmt = clamp(uParams0.y, 0.0, 1.0);
    float chroma = clamp(uParams0.z, 0.0, 1.0);
    float grainAmt = clamp(uParams0.w, 0.0, 0.25);

    // Optical edge bevel thickness & Fresnel rim
    float bevelW = clamp(min(size.x, size.y) * 0.16, 8.0, 36.0);
    float rim = 1.0 - smoothstep(-bevelW, 0.0, edgeDist);
    float crispRim = 1.0 - smoothstep(-2.2, 0.0, edgeDist);

    // Subtle directional highlight driven by top-left key light or active hover pointer
    vec2 ptr = clamp(uParams1.yz, vec2(0.0), vec2(1.0));
    float ptrActive = clamp(uParams1.w, 0.0, 1.0);
    vec2 lightPos = mix(vec2(0.22, 0.18), ptr, ptrActive);
    vec2 dLight = uv - lightPos;
    float sheen = exp(-dot(dLight, dLight) * mix(2.2, 4.8, ptrActive));

    // Chromatic dispersion fringe around the beveled edge
    vec3 prism = vec3(
        smoothstep(-bevelW * 1.05, -bevelW * 0.12, edgeDist),
        smoothstep(-bevelW * 0.85, -bevelW * 0.08, edgeDist),
        smoothstep(-bevelW * 0.65, -bevelW * 0.04, edgeDist)
    );
    vec3 dispersion = (prism - vec3(prism.g)) * chroma * refractAmt * 0.42;

    // Anti-banding frosted glass micro-grain
    float grain = (hash21(floor(px)) - 0.5) * grainAmt;

    // Subtle diagonal glass specular streak
    float diag = uv.x * 0.65 + uv.y * 0.35;
    float band = exp(-pow((diag - 0.32) * 3.8, 2.0)) * (0.14 + 0.10 * refractAmt);

    vec3 baseCol = clamp(uTint.rgb, 0.0, 1.0);
    vec3 edgeCol = clamp(uEdge.rgb, 0.0, 1.0);

    vec3 col = baseCol;
    col = mix(col, edgeCol, clamp((sheen * 0.34 + band) * (0.55 + 0.45 * frost), 0.0, 0.72));
    col += edgeCol * (rim * rim * 0.18 * (0.4 + 0.6 * refractAmt) + crispRim * clamp(uEdge.a, 0.0, 1.0) * 0.55);
    col += dispersion;
    col += vec3(grain);
    col = clamp(col, 0.0, 1.0);

    float baseAlpha = clamp(uTint.a * (0.55 + 0.45 * frost), 0.0, 1.0);
    float edgeAlpha = clamp(crispRim * clamp(uEdge.a, 0.0, 1.0) * 0.65 + rim * 0.14 * refractAmt, 0.0, 1.0);
    float alpha = clamp(max(baseAlpha, edgeAlpha) * mask * qt_Opacity, 0.0, 1.0);
    fragColor = vec4(col * alpha, alpha);
}
