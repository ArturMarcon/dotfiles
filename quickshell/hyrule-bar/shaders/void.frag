#version 440
// Hollow Knight transition: void creeps in from the edges of every screen in
// ink-like tendrils until it swallows everything. `progress` 0..1 is how much
// is covered; `origin` is the screen's place in the desktop, so the tendrils
// run on across monitors.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float time;
    vec2 resolution;
    vec2 origin;
};

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 5; i++) { v += a * noise(p); p = p * 2.03 + vec2(1.7, 9.2); a *= 0.5; }
    return v;
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 g = (origin + uv * resolution) / 700.0;

    // Distance to the nearest edge of this screen, in screen heights
    vec2 px = uv * resolution;
    float edge = min(min(px.x, resolution.x - px.x), min(px.y, resolution.y - px.y)) / resolution.y;

    // Slowly writhing noise, and thin ridges in it that reach out as tendrils
    float n = fbm(g * 2.2 + vec2(time * 0.07, -time * 0.05));
    float ridge = 1.0 - abs(fbm(g * 3.1 - vec2(time * 0.05, time * 0.09)) * 2.0 - 1.0);
    float field = edge - 0.32 * n - 0.22 * pow(ridge, 3.0);

    float front = mix(-0.55, 0.5, progress);
    float cover = smoothstep(front + 0.012, front - 0.012, field);

    // Inside: near-black with a faint slow swirl; at the front, a cold rim light
    float swirl = fbm(g * 1.4 + vec2(-time * 0.04, time * 0.03));
    vec3 inside = vec3(0.008, 0.008, 0.016) + vec3(0.02, 0.022, 0.045) * swirl;
    float rim = exp(-abs(field - front) * 70.0) * (1.0 - smoothstep(0.85, 1.0, progress));
    vec3 col = inside + vec3(0.42, 0.45, 0.62) * rim * 0.55;
    float a = max(cover, rim * 0.35);

    fragColor = vec4(col * a, a) * qt_Opacity;
}
