#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uPrimary;    // primary / foreground field color
    vec4 uSecondary;  // secondary / background field color
    vec4 uParams0;    // x=time, y=scale, z=intensity, w=contrast
    vec4 uParams1;    // x=mode (0=fbm,1=contours,2=cells), y=octaves (1..5), z=cornerRadius, w=pointerActive
    vec4 uSize;       // xy = size in px, zw = pointer xy (0..1)
};

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

vec2 hash22(vec2 p) {
    return vec2(hash21(p), hash21(p + vec2(17.13, 9.71)));
}

float valueNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash21(i);
    float b = hash21(i + vec2(1.0, 0.0));
    float c = hash21(i + vec2(0.0, 1.0));
    float d = hash21(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p, float octaves, float t) {
    float sum = 0.0;
    float amp = 0.5;
    float norm = 0.0;
    mat2 rot = mat2(0.80, -0.60, 0.60, 0.80);
    for (int i = 0; i < 5; ++i) {
        if (float(i) >= octaves)
            break;
        sum += valueNoise(p + vec2(t * 0.14 * float(i + 1), -t * 0.09 * float(i + 1))) * amp;
        norm += amp;
        p = rot * p * 2.02 + vec2(11.3, 7.1);
        amp *= 0.5;
    }
    return sum / max(norm, 0.0001);
}

float voronoiCaustic(vec2 p, float t) {
    vec2 n = floor(p);
    vec2 f = fract(p);
    float minDist = 8.0;
    for (int j = -1; j <= 1; ++j) {
        for (int i = -1; i <= 1; ++i) {
            vec2 g = vec2(float(i), float(j));
            vec2 o = hash22(n + g);
            o = 0.5 + 0.42 * sin(t * 0.85 + 6.28318 * o);
            vec2 d = g + o - f;
            minDist = min(minDist, dot(d, d));
        }
    }
    return clamp(sqrt(minDist), 0.0, 1.0);
}

void main() {
    vec2 size = max(vec2(1.0), uSize.xy);
    float aspect = clamp(size.x / size.y, 0.25, 4.0);
    vec2 uv = qt_TexCoord0;
    vec2 px = uv * size;
    vec2 scaled = vec2((uv.x - 0.5) * aspect, uv.y - 0.5) * clamp(uParams0.y, 0.5, 12.0);

    float t = uParams0.x;
    float intensity = clamp(uParams0.z, 0.0, 1.0);
    float contrast = clamp(uParams0.w, 0.5, 3.0);
    float mode = uParams1.x;
    float octaves = clamp(uParams1.y, 1.0, 5.0);
    float r = clamp(uParams1.z, 0.0, min(size.x, size.y) * 0.5);
    float ptrAct = clamp(uParams1.w, 0.0, 1.0);

    // Subtle pointer lens swirl distortion
    if (ptrAct > 0.001) {
        vec2 ptr = clamp(uSize.zw, vec2(0.0), vec2(1.0));
        vec2 dp = uv - ptr;
        float dist = length(dp);
        float lens = exp(-dist * dist * 16.0) * 0.45 * ptrAct;
        scaled += vec2(-dp.y, dp.x) * lens;
    }

    float field = 0.0;
    if (mode > 1.5) {
        // 2: Voronoi cellular caustics
        float c = voronoiCaustic(scaled * 1.45, t);
        field = pow(clamp(c, 0.0, 1.0), contrast * 1.35);
    } else if (mode > 0.5) {
        // 1: Topographic isoline contours
        float n = fbm(scaled, octaves, t);
        float lines = fract(n * (4.0 + contrast * 2.0));
        float ridge = min(lines, 1.0 - lines);
        field = 1.0 - smoothstep(0.025, 0.085, ridge);
    } else {
        // 0: Smooth fBM clouds
        float n = fbm(scaled, octaves, t);
        field = clamp((n - 0.5) * contrast + 0.5, 0.0, 1.0);
    }

    vec3 col = mix(clamp(uSecondary.rgb, 0.0, 1.0), clamp(uPrimary.rgb, 0.0, 1.0), clamp(field * intensity, 0.0, 1.0));

    float edgeDist = sdRoundedBox(px - size * 0.5, size * 0.5, r);
    float mask = (r > 0.0) ? (1.0 - smoothstep(-0.75, 0.75, edgeDist)) : 1.0;

    float alpha = clamp(mix(uSecondary.a, uPrimary.a, field * intensity) * qt_Opacity * mask, 0.0, 1.0);
    fragColor = vec4(col * alpha, alpha);
}
