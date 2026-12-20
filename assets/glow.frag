#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 tint;
};
void main() {
    float strength = clamp(1.0 - smoothstep(0.0, 0.72, distance(qt_TexCoord0, vec2(0.5))), 0.0, 1.0);
    float alpha = clamp(strength * tint.a * qt_Opacity, 0.0, 1.0);
    fragColor = vec4(clamp(tint.rgb, 0.0, 1.0) * alpha, alpha);
}
