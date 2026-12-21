#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    float uProgress;
    float uWidth;
    float uIntensity;
    vec4 uColor;
    vec2 uSize;
    float uRadius;
};

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

void main() {
    vec2 uv = qt_TexCoord0;
    float diag = uv.x * 0.78 + uv.y * 0.22;
    float dist = abs(diag - uProgress);
    float band = 1.0 - smoothstep(0.0, max(0.02, uWidth), dist);

    vec2 size = max(vec2(1.0), uSize);
    float r = clamp(uRadius, 0.0, min(size.x, size.y) * 0.5);
    float edgeDist = sdRoundedBox(uv * size - size * 0.5, size * 0.5, r);
    float cornerMask = (r > 0.0) ? (1.0 - smoothstep(-0.75, 0.75, edgeDist)) : 1.0;

    float alpha = clamp(band * band * clamp(uIntensity, 0.0, 1.0) * uColor.a * qt_Opacity * cornerMask, 0.0, 1.0);
    fragColor = vec4(clamp(uColor.rgb, 0.0, 1.0) * alpha, alpha);
}
