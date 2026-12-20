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
};

void main() {
    float diag = qt_TexCoord0.x * 0.78 + qt_TexCoord0.y * 0.22;
    float dist = abs(diag - uProgress);
    float band = 1.0 - smoothstep(0.0, max(0.02, uWidth), dist);
    float alpha = clamp(band * band * clamp(uIntensity, 0.0, 1.0) * uColor.a * qt_Opacity, 0.0, 1.0);
    fragColor = vec4(clamp(uColor.rgb, 0.0, 1.0) * alpha, alpha);
}
