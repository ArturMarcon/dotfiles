#version 440
// Breath of the Wild transition: like a Sheikah Slate travel, the screen
// breaks into glowing blue cells from the bottom up behind a bright scanline.
// `progress` 0..1 is how far the line has climbed; run it backwards and the
// world materialises from the top down.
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

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 px = uv * resolution;
    float cellSize = 14.0;
    vec2 cell = floor((origin + px) / cellSize);
    vec2 inCell = fract((origin + px) / cellSize);
    float r = hash(cell);

    float y = 1.0 - (floor(px.y / cellSize) * cellSize) / resolution.y;   // 0 at the bottom
    float front = mix(-0.2, 1.2, progress);
    float d = front - (y + (r - 0.5) * 0.14);                             // > 0: already taken

    vec3 sheikah = vec3(0.31, 0.82, 1.0);
    vec3 deep = vec3(0.01, 0.05, 0.08);

    // Taken cells: deep blue with a faint lattice, lit up just after the line passes
    float lattice = step(0.92, max(inCell.x, inCell.y)) * 0.12;
    float afterglow = exp(-max(d, 0.0) * 9.0);
    vec3 taken = deep + sheikah * (lattice + afterglow * (0.35 + 0.5 * r));

    // Just ahead of the line, loose cells already glowing and drifting up
    float ahead = clamp(-d / 0.14, 0.0, 1.0);
    float spark = step(ahead, r * 0.9) * step(d, 0.0);
    vec2 c = abs(inCell - 0.5);
    float square = step(max(c.x, c.y), 0.32 - 0.25 * ahead);
    float sparkA = spark * square * (1.0 - ahead) * 0.9;

    // The scanline itself
    float line = exp(-abs(1.0 - uv.y - front) * 260.0) * step(-0.15, front) * step(front, 1.15);

    float takenA = step(0.0, d);
    vec3 col = taken * takenA + sheikah * sparkA + vec3(0.75, 0.95, 1.0) * line;
    float a = clamp(takenA + sparkA + line, 0.0, 1.0);
    fragColor = vec4(col, a) * qt_Opacity;
}
