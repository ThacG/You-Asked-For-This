"""A clear polar night with northern lights for the arctic. Six faces, worked out from the direction they are seen in, so they meet without a seam.

Run `flare bake vfx/PolarSky`. MOON is where Lighting has its moon, see Arctic in src/run/client/Weather.luau.
"""
from flare.bake import output_dir
from flare.synth import shader

out = output_dir()

# How Studio hangs the faces, see vfx/DesertSky/assets.py.
FACES = dict(Ft="vec3f(a, b, -1.0)", Lf="vec3f(1.0, b, a)", Bk="vec3f(-a, b, 1.0)", Rt="vec3f(-1.0, b, -a)", Up="vec3f(b, 1.0, -a)", Dn="vec3f(-b, -1.0, -a)")

SKY = """
const MOON: vec3f = vec3f(-0.66, 0.46, 0.594);

fn around(way: vec2f, scale: f32, k: f32, n: i32) -> f32 { return fbm3(vec3f(way * scale, k), n); }

// Bright where a folded curtain hangs, seen from below. p: on a flat ceiling.
fn curtain(p: vec2f) -> f32 {
    let bend = vec2f(fbm3(vec3f(p * 0.55, 2.0), 3), fbm3(vec3f(p * 0.55, 8.0), 3)) - 0.5;
    let q = p + bend * 1.9;
    let line = abs(fbm3(vec3f(q * vec2f(0.42, 1.15), 5.0), 3) - 0.5);
    let fold = pow(max(0.0, 1.0 - line * 9.0), 3.0);
    let ray = 0.55 + 0.9 * fbm3(vec3f(q.x * 9.0, q.y * 2.0, 1.0), 2);
    return fold * ray * smoothstep(0.36, 0.60, fbm3(vec3f(p * 0.30, 14.0), 2));
}

fn space(d: vec3f) -> vec3f {
    let flat2 = normalize(d.xz + vec2f(1e-5, 0.0));
    let h = d.y / max(length(d.xz), 0.001); // height over the horizon, 1 is 45 degrees
    var c = mix(vec3f(0.115, 0.215, 0.40), vec3f(0.038, 0.085, 0.205), smoothstep(0.0, 0.42, h));
    c = mix(c, vec3f(0.016, 0.036, 0.105), smoothstep(0.30, 1.6, h));

    // Stars in two sizes, and a faint band of many.
    let band = smoothstep(0.42, 0.0, abs(dot(d, normalize(vec3f(0.5, 0.35, 0.79))))) * fbm3(d * 5.0, 4);
    c += vec3f(0.05, 0.07, 0.13) * band;
    for (var k = 0; k < 2; k++) {
        let size = select(230.0, 120.0, k == 0);
        let cell = floor(d * size);
        let spark = hash31(cell + f32(k) * 71.0);
        let star = step(select(0.9955 - 0.004 * band, 0.9985, k == 0), spark) * smoothstep(0.5, 0.08, length(fract(d * size) - 0.5));
        c += mix(vec3f(0.75, 0.86, 1.0), vec3f(1.0, 0.95, 0.85), hash31(cell + 5.0)) * star * smoothstep(0.05, 0.4, h);
    }

    // The northern lights: the same curtains cut at many heights and laid over each other, so they stand upright.
    if (d.y > 0.015) {
        var glow = vec3f(0.0);
        for (var i = 0; i < 46; i++) {
            let t = f32(i) / 45.0;
            let p = d.xz * (0.95 + 0.75 * pow(t, 1.25)) / (d.y * 1.3 + 0.12);
            let tone = mix(mix(vec3f(0.16, 1.0, 0.55), vec3f(0.10, 0.80, 0.72), smoothstep(0.05, 0.42, t)), vec3f(0.55, 0.26, 0.95), smoothstep(0.34, 0.95, t));
            glow += tone * curtain(p) * exp(-t * 2.3) * smoothstep(0.0, 0.05, t);
        }
        let side = 0.35 + 0.65 * smoothstep(-0.9, 0.5, flat2.y); // more of it on the far side
        c += glow * 0.105 * side * smoothstep(0.03, 0.24, h) * (1.0 - 0.45 * smoothstep(1.2, 4.0, h));
        c += vec3f(0.02, 0.13, 0.09) * side * exp(-pow((h - 0.34) * 2.6, 2.0)); // the air shines with it
    }

    // The moon and its pale ring.
    let moon = normalize(MOON);
    let off = acos(clamp(dot(d, moon), -1.0, 1.0));
    let R = 0.052;
    let face = 1.0 - smoothstep(R - 0.0015, R + 0.0015, off);
    let seas = smoothstep(0.44, 0.62, fbm3(d * 24.0 + vec3f(3.0, 1.0, 7.0), 5));
    let ball = sqrt(max(0.0, 1.0 - (off / R) * (off / R)));
    c += vec3f(0.42, 0.56, 0.85) * (0.34 * exp(-off / 0.05) + 0.12 * exp(-off / 0.2));
    c = mix(c, mix(vec3f(0.95, 0.97, 1.0), vec3f(0.66, 0.74, 0.88), seas * 0.8) * (0.84 + 0.2 * ball), face);

    // Two rows of far white mountains, lit from the moon's side.
    let lit = 0.5 + 0.5 * dot(flat2, normalize(moon.xz));
    for (var k = 0; k < 2; k++) {
        let f = f32(k);
        let shape = abs(around(flat2, 3.1 + 1.6 * f, 21.0 + 9.0 * f, 5) - 0.5) * 2.0;
        let row = 0.012 + (0.150 - 0.055 * f) * (1.0 - smoothstep(0.0, 0.62, shape)) * smoothstep(0.30, 0.62, around(flat2, 1.4, 3.0 + f, 3) + 0.12);
        let slope = around(flat2, 26.0, 40.0 + h * 34.0, 4);
        let snow = mix(vec3f(0.135, 0.215, 0.38), vec3f(0.42, 0.55, 0.80), smoothstep(0.42, 0.64, slope) * (0.35 + 0.65 * lit)) * (0.80 + 0.25 * f);
        c = mix(c, snow, smoothstep(row + 0.0013, row - 0.0013, h));
    }
    c = mix(c, vec3f(0.27, 0.38, 0.60), smoothstep(0.0, -0.10, h));
    c = mix(c, vec3f(0.22, 0.33, 0.55), 0.60 * smoothstep(0.055, 0.0, h)); // cold haze at their feet
    return c;
}
"""

for face, ray in FACES.items():
    code = SKY + f"""
fn shade(uv: vec2f, u: U) -> vec4f {{
    var c = vec3f(0.0);
    for (var i = 0; i < 4; i++) {{
        let o = (vec2f(f32(i % 2), f32(i / 2)) - 0.5) * 0.5 / u.res;
        let a = (uv.x + o.x) * 2.0 - 1.0;
        let b = 1.0 - (uv.y + o.y) * 2.0;
        c += space(normalize({ray}));
    }}
    return vec4f(clamp(c * 0.25 + (hash21(uv * 4096.0) - 0.5) / 160.0, vec3f(0.0), vec3f(1.0)), 1.0);
}}"""
    shader.bake_shader(code, out / f"Aurora{face}.png", size=1024, dilate_alpha=False)
