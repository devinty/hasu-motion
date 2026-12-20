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
};

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 p1 = vec2(0.32 + 0.14 * sin(uTime * 0.65), 0.36 + 0.12 * cos(uTime * 0.52)) + (uPointer - 0.5) * 0.18;
    vec2 p2 = vec2(0.70 + 0.15 * cos(uTime * 0.48), 0.64 + 0.13 * sin(uTime * 0.61)) - (uPointer - 0.5) * 0.14;
    vec2 p3 = vec2(0.50 + 0.18 * sin(uTime * 0.37 + 1.4), 0.24 + 0.12 * sin(uTime * 0.43));

    float lobe1 = exp(-dot(uv - p1, uv - p1) * 4.8);
    float lobe2 = exp(-dot(uv - p2, uv - p2) * 4.2);
    float lobe3 = exp(-dot(uv - p3, uv - p3) * 5.6);

    float uInt = clamp(uIntensity, 0.0, 1.0);
    vec3 col = uBase.rgb;
    col = mix(col, uPrimary.rgb, clamp(lobe1 * 0.62 * uInt, 0.0, 0.85));
    col = mix(col, uSecondary.rgb, clamp(lobe2 * 0.52 * uInt, 0.0, 0.80));
    col += uPrimary.rgb * (lobe3 * 0.14 * uInt);
    col = clamp(col, 0.0, 1.0);

    float alpha = clamp(uBase.a * qt_Opacity, 0.0, 1.0);
    fragColor = vec4(col * alpha, alpha);
}
