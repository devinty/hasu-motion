#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uStartColor;
    vec4 uEndColor;
    vec4 uParams0;  // x=time, y=count (1..96), z=seed, w=lifeSeconds
    vec4 uParams1;  // x=emitter (0=ambient,1=fountain,2=burst,3=vortex), y=shape (0=glow,1=dot,2=spark,3=diamond), z=sizePx, w=intensity
    vec4 uParams2;  // x=gravity, y=spread, z=turbulence, w=cornerRadius
    vec4 uSize;     // xy=size in px, zw=pointer xy (0..1)
    vec4 uPtr;      // x=pointerActive (0..1), y=blendAdditive (0/1), z=0, w=0
};

float sdRoundedBox(vec2 p, vec2 b, float r) {
    vec2 q = abs(p) - b + vec2(r);
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

float hash12(float n, float seed) {
    vec2 p = fract(vec2(n * 0.1031, seed * 0.0973) * vec2(0.1030, 0.0973));
    p += dot(p, p.yx + 33.33);
    return fract((p.x + p.y) * p.x);
}

float particleShape(vec2 d, vec2 vel, float radius, float shapeMode) {
    float r = max(0.5, radius);
    if (shapeMode > 2.5) {
        // 3: crisp faceted diamond glint
        float md = abs(d.x) + abs(d.y);
        return (1.0 - smoothstep(r * 0.72, r * 1.15, md)) * 1.05;
    }
    if (shapeMode > 1.5) {
        // 2: velocity-aligned motion streak spark
        float vLen = length(vel);
        vec2 dir = vLen > 0.001 ? (vel / vLen) : vec2(0.0, -1.0);
        vec2 perp = vec2(-dir.y, dir.x);
        float along = dot(d, dir) / max(1.0, 1.0 + vLen * 0.014);
        float across = dot(d, perp);
        float dist = length(vec2(along, across * 2.2));
        return exp(-dist * dist / max(0.5, r * r * 0.55));
    }
    if (shapeMode > 0.5) {
        // 1: crisp anti-aliased dot
        return 1.0 - smoothstep(r * 0.68, r * 1.05, length(d));
    }
    // 0: soft Gaussian bokeh/spark glow
    float distSq = dot(d, d);
    return exp(-distSq / max(0.5, r * r * 0.42));
}

void main() {
    vec2 size = max(vec2(1.0), uSize.xy);
    vec2 uv = qt_TexCoord0;
    vec2 px = uv * size;
    vec2 centered = px - size * 0.5;
    float cornerR = clamp(uParams2.w, 0.0, min(size.x, size.y) * 0.5);
    float mask = (cornerR > 0.0) ? (1.0 - smoothstep(-0.75, 0.75, sdRoundedBox(centered, size * 0.5, cornerR))) : 1.0;

    float t = uParams0.x;
    int count = int(clamp(uParams0.y, 0.0, 96.0));
    float seed = uParams0.z;
    float life = max(0.4, uParams0.w);

    float emitter = uParams1.x;
    float shapeMode = uParams1.y;
    float baseSize = clamp(uParams1.z, 2.0, 48.0);
    float intensity = clamp(uParams1.w, 0.0, 1.0);

    float gravity = clamp(uParams2.x, -400.0, 400.0);
    float spread = clamp(uParams2.y, 0.05, 1.0);
    float turb = clamp(uParams2.z, 0.0, 1.0);

    vec2 ptrPx = clamp(uSize.zw, vec2(0.0), vec2(1.0)) * size;
    float ptrAct = clamp(uPtr.x, 0.0, 1.0);
    bool additive = uPtr.y > 0.5;

    vec3 startCol = clamp(uStartColor.rgb, 0.0, 1.0);
    vec3 endCol = clamp(uEndColor.rgb, 0.0, 1.0);

    vec2 origin = mix(size * 0.5, ptrPx, ptrAct * 0.85);
    float minDim = min(size.x, size.y);

    vec3 accCol = vec3(0.0);
    float accAlpha = 0.0;

    for (int i = 0; i < 96; ++i) {
        if (i >= count)
            break;
        float fi = float(i) + 1.0;
        float r0 = hash12(fi * 1.13, seed);
        float r1 = hash12(fi * 2.37, seed + 17.0);
        float r2 = hash12(fi * 3.71, seed + 31.0);
        float r3 = hash12(fi * 5.09, seed + 53.0);

        float pLife = life * (0.65 + 0.70 * r2);
        float age = fract((t / pLife) + r0); // 0..1
        float ageSec = age * pLife;

        vec2 pos = vec2(0.0);
        vec2 vel = vec2(0.0);

        if (emitter > 2.5) {
            // 3: vortex swirl
            float baseAngle = r1 * 6.28318;
            float maxRad = minDim * (0.28 + 0.42 * spread);
            float rad = maxRad * (1.0 - age * 0.88) * (0.45 + 0.55 * r3);
            float ang = baseAngle + ageSec * (1.8 + 1.6 * r2) + (1.0 - rad / max(1.0, maxRad)) * 2.2;
            pos = origin + vec2(cos(ang), sin(ang)) * rad;
            vel = vec2(-sin(ang), cos(ang)) * (60.0 + 90.0 * r3);
        } else if (emitter > 1.5) {
            // 2: radial burst
            float ang = r1 * 6.28318;
            float spd = (minDim * (0.18 + 0.48 * spread)) * (0.4 + 0.9 * r3) / max(0.5, life * 0.55);
            vec2 v0 = vec2(cos(ang), sin(ang)) * spd;
            pos = origin + v0 * ageSec + vec2(0.0, 0.5 * gravity * ageSec * ageSec * 0.55);
            vel = v0 + vec2(0.0, gravity * ageSec * 0.55);
        } else if (emitter > 0.5) {
            // 1: upward fountain with gravity
            float xOff = (r1 - 0.5) * size.x * 0.16 * spread;
            vec2 startPt = vec2(mix(size.x * 0.5, ptrPx.x, ptrAct * 0.75) + xOff, size.y * 0.92);
            float vx = (r1 - 0.5) * size.x * (0.45 + 0.75 * spread);
            float vy = -(minDim * (0.58 + 0.55 * r3)) / max(0.5, life * 0.52);
            pos = startPt + vec2(vx * ageSec, vy * ageSec + 0.5 * gravity * ageSec * ageSec);
            vel = vec2(vx, vy + gravity * ageSec);
        } else {
            // 0: ambient floating motes
            float bx = r0 * size.x;
            float by = r1 * size.y;
            float driftX = sin(t * (0.45 + 0.65 * r2) + r3 * 6.28318) * (18.0 + 36.0 * spread);
            float driftY = -mod(t * (12.0 + 28.0 * r3) + r2 * size.y, size.y + 40.0) + 20.0 + by;
            driftY = mod(driftY, size.y + 24.0) - 12.0;
            pos = vec2(bx + driftX, driftY);
            if (ptrAct > 0.001) {
                vec2 dp = pos - ptrPx;
                float dist = length(dp);
                if (dist < 110.0 && dist > 0.001) {
                    pos += (dp / dist) * (1.0 - dist / 110.0) * 28.0 * ptrAct;
                }
            }
            vel = vec2(cos(t * 0.7 + r3 * 6.28318) * 18.0, -24.0);
        }

        // Gentle curl-like turbulence offset
        if (turb > 0.001) {
            pos.x += sin(ageSec * 2.7 + r2 * 6.28318) * 16.0 * turb;
            pos.y += cos(ageSec * 2.2 + r1 * 6.28318) * 12.0 * turb;
        }

        float pRadius = baseSize * (0.45 + 0.90 * r3) * (emitter < 0.5 ? 1.0 : (1.15 - 0.55 * age));
        vec2 delta = px - pos;
        float bound = pRadius * (shapeMode > 1.5 ? 3.2 : 2.3);
        if (abs(delta.x) > bound || abs(delta.y) > bound)
            continue;

        // Smooth fade-in and fade-out envelope across particle lifetime
        float env = (emitter < 0.5)
            ? (0.55 + 0.45 * sin(t * (1.1 + r2) + r0 * 6.28318))
            : (smoothstep(0.0, 0.14, age) * (1.0 - smoothstep(0.55, 1.0, age)));

        float w = particleShape(delta, vel, pRadius, shapeMode) * env * intensity;
        if (w <= 0.002)
            continue;

        vec3 pCol = mix(startCol, endCol, emitter < 0.5 ? r2 : age);
        if (additive) {
            accCol += pCol * w;
            accAlpha += w * 0.72;
        } else {
            accCol = mix(accCol, pCol, clamp(w, 0.0, 1.0));
            accAlpha = max(accAlpha, w);
        }
    }

    vec3 outRgb = additive ? clamp(accCol, 0.0, 1.0) : clamp(accCol, 0.0, 1.0);
    float outAlpha = clamp(accAlpha * uStartColor.a * mask * qt_Opacity, 0.0, 1.0);
    fragColor = vec4(outRgb * (additive ? clamp(mask * qt_Opacity, 0.0, 1.0) : outAlpha), outAlpha);
}
