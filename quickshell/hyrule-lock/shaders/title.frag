#version 440
// Hallownest lock screen backdrop, after the blue title screen: navy depths
// with a broad column of blue light rising from below the centre, slow clouds
// moving through it and dark corners. Opaque.
// Compile: qsb --glsl "100es,120,150" --hlsl 50 --msl 12 -o title.frag.qsb title.frag

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float time;
    vec2 resolution;
};

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
               mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p = p * 2.03 + vec2(1.7, 9.2);
        a *= 0.5;
    }
    return v;
}

void main() {
    vec2 uv = qt_TexCoord0;
    float aspect = resolution.x / resolution.y;
    vec2 p = vec2((uv.x - 0.5) * aspect, uv.y);

    // Darkest at the top, deep blue lower down
    vec3 deep = vec3(0.016, 0.035, 0.075);
    vec3 mid = vec3(0.060, 0.175, 0.300);
    vec3 light = vec3(0.300, 0.600, 0.860);
    vec3 col = mix(deep, mid, smoothstep(-0.15, 1.0, uv.y));

    // The column of light, widening as it falls toward the floor, with faint
    // streaks drifting through it
    float width = 0.16 + 0.26 * uv.y;
    float beam = exp(-pow(p.x / width, 2.0)) * smoothstep(0.0, 1.05, uv.y);
    float streak = fbm(vec2(p.x * 7.0, uv.y * 0.8 - time * 0.04));
    beam *= 0.7 + 0.6 * streak;
    col = mix(col, light, clamp(beam * 0.8, 0.0, 1.0));

    // A soft bloom behind the title
    vec2 t = p - vec2(0.0, 0.24);
    col += vec3(0.035, 0.085, 0.140) * exp(-dot(t, t) * 5.0);

    // Clouds of slightly brighter blue
    float n = fbm(p * 1.7 + vec2(time * 0.012, -time * 0.009));
    col *= 0.8 + 0.4 * n;

    // Dark sides and corners
    col *= mix(1.0, 0.5, smoothstep(0.15, 1.0, abs(uv.x - 0.5) * 2.0));
    float v = length(vec2(p.x * 0.85, (uv.y - 0.55) * 1.15));
    col *= mix(1.0, 0.35, smoothstep(0.4, 1.2, v));

    // Dither, so the gradients don't band
    col += (hash(uv * resolution + fract(time)) - 0.5) / 255.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
