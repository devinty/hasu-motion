#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    float uTime;
    vec2 uPointer;
    vec4 uBase;
    vec4 uPrimary;
    vec4 uSecondary;
    float uIntensity;
    float uRadius;
    vec2 uSize;
};

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

void main() {
    vec2 size = max(vec2(1.0), uSize);
    float aspect = clamp(size.x / size.y, 0.25, 4.0);
    vec2 aspectScale = vec2(sqrt(aspect), 1.0 / sqrt(aspect));

    vec2 uv = qt_TexCoord0;
    vec2 ptr = clamp(uPointer, vec2(0.0), vec2(1.0));
    vec2 p1 = vec2(0.32 + 0.14 * sin(uTime * 0.65), 0.36 + 0.12 * cos(uTime * 0.52)) + (ptr - 0.5) * 0.18;
    vec2 p2 = vec2(0.70 + 0.15 * cos(uTime * 0.48), 0.64 + 0.13 * sin(uTime * 0.61)) - (ptr - 0.5) * 0.14;
    vec2 p3 = vec2(0.50 + 0.18 * sin(uTime * 0.37 + 1.4), 0.24 + 0.12 * sin(uTime * 0.43));

    vec2 d1 = (uv - p1) * aspectScale;
    vec2 d2 = (uv - p2) * aspectScale;
    vec2 d3 = (uv - p3) * aspectScale;

    float lobe1 = exp(-dot(d1, d1) * 4.8);
    float lobe2 = exp(-dot(d2, d2) * 4.2);
    float lobe3 = exp(-dot(d3, d3) * 5.6);

    float uInt = clamp(uIntensity, 0.0, 1.0);
    vec3 col = clamp(uBase.rgb, 0.0, 1.0);
    col = mix(col, clamp(uPrimary.rgb, 0.0, 1.0), clamp(lobe1 * 0.62 * uInt, 0.0, 0.85));
    col = mix(col, clamp(uSecondary.rgb, 0.0, 1.0), clamp(lobe2 * 0.52 * uInt, 0.0, 0.80));
    col += clamp(uPrimary.rgb, 0.0, 1.0) * (lobe3 * 0.14 * uInt);
    col = clamp(col, 0.0, 1.0);

    float r = clamp(uRadius, 0.0, min(size.x, size.y) * 0.5);
    float edgeDist = sdRoundedBox(uv * size - size * 0.5, size * 0.5, r);
    float cornerMask = (r > 0.0) ? (1.0 - smoothstep(-0.75, 0.75, edgeDist)) : 1.0;

    float alpha = clamp(uBase.a * qt_Opacity * cornerMask, 0.0, 1.0);
    fragColor = vec4(col * alpha, alpha);
}
