#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uColorA;
    vec4 uColorB;
    vec4 uColorC;
    vec4 uColorD;
    vec4 uParams0;  // x=time, y=warp, z=contrast, w=grainStrength
    vec4 uParams1;  // x=cornerRadius, y=pointerX, z=pointerY, w=pointerActive
    vec4 uSize;     // xy = size in px
};

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float hash21(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 19.19);
    return fract(p.x * p.y);
}

void main() {
    vec2 size = max(vec2(1.0), uSize.xy);
    vec2 uv = qt_TexCoord0;
    vec2 px = uv * size;
    float t = uParams0.x;
    float warp = clamp(uParams0.y, 0.0, 1.0);
    float contrast = clamp(uParams0.z, 0.5, 2.0);
    float grainAmt = clamp(uParams0.w, 0.0, 0.15);
    float r = clamp(uParams1.x, 0.0, min(size.x, size.y) * 0.5);

    vec2 ptr = clamp(uParams1.yz, vec2(0.0), vec2(1.0));
    float ptrAct = clamp(uParams1.w, 0.0, 1.0);

    // Smooth periodic domain warp
    vec2 wuv = uv;
    wuv.x += sin(uv.y * 4.2 + t * 0.72) * 0.09 * warp + cos(uv.x * 3.1 - t * 0.48) * 0.04 * warp;
    wuv.y += cos(uv.x * 3.9 - t * 0.64) * 0.09 * warp + sin(uv.y * 3.4 + t * 0.52) * 0.04 * warp;

    // 4 gently orbiting mesh control points
    vec2 pA = vec2(0.18 + 0.10 * sin(t * 0.45), 0.22 + 0.10 * cos(t * 0.52));
    vec2 pB = vec2(0.82 + 0.10 * cos(t * 0.40), 0.20 + 0.10 * sin(t * 0.56));
    vec2 pC = vec2(0.20 + 0.11 * cos(t * 0.50), 0.80 + 0.10 * sin(t * 0.44));
    vec2 pD = vec2(0.80 + 0.10 * sin(t * 0.55), 0.78 + 0.11 * cos(t * 0.42));

    // Subtle pointer attraction pull on nearby mesh nodes
    pA += (ptr - pA) * (0.14 * ptrAct);
    pD += (ptr - pD) * (0.12 * ptrAct);

    float sharpness = 2.6 * contrast;
    float wA = exp(-dot(wuv - pA, wuv - pA) * sharpness);
    float wB = exp(-dot(wuv - pB, wuv - pB) * sharpness);
    float wC = exp(-dot(wuv - pC, wuv - pC) * sharpness);
    float wD = exp(-dot(wuv - pD, wuv - pD) * sharpness);
    float wSum = max(wA + wB + wC + wD, 0.0001);

    vec3 col = (clamp(uColorA.rgb, 0.0, 1.0) * wA
              + clamp(uColorB.rgb, 0.0, 1.0) * wB
              + clamp(uColorC.rgb, 0.0, 1.0) * wC
              + clamp(uColorD.rgb, 0.0, 1.0) * wD) / wSum;

    float dither = (hash21(floor(px)) - 0.5) * grainAmt;
    col = clamp(col + vec3(dither), 0.0, 1.0);

    float edgeDist = sdRoundedBox(px - size * 0.5, size * 0.5, r);
    float mask = (r > 0.0) ? (1.0 - smoothstep(-0.75, 0.75, edgeDist)) : 1.0;

    float alpha = clamp(uColorA.a * qt_Opacity * mask, 0.0, 1.0);
    fragColor = vec4(col * alpha, alpha);
}
