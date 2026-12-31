"""A clear night with a big moon over dark woods, for the circus. Six faces, worked out from the direction they are seen in, so they meet without a seam.

Run `flare bake vfx/MoonSky`.
"""
from flare.bake import output_dir
from flare.synth import shader

out = output_dir()

# How Studio hangs the faces, see vfx/DesertSky/assets.py.
FACES = dict(Ft="vec3f(a, b, -1.0)", Lf="vec3f(1.0, b, a)", Bk="vec3f(-a, b, 1.0)", Rt="vec3f(-1.0, b, -a)", Up="vec3f(b, 1.0, -a)", Dn="vec3f(-b, -1.0, -a)")

SKY = """
const MOON: vec3f = vec3f(-0.66, 0.46, 0.594);

fn space(d: vec3f) -> vec3f {
    let flat2 = normalize(d.xz + vec2f(1e-5, 0.0));
    let h = d.y / max(length(d.xz), 0.001); // height over the horizon, 1 is 45 degrees
    let moon = normalize(MOON);
    let off = acos(clamp(dot(d, moon), -1.0, 1.0));
    var c = mix(vec3f(0.150, 0.215, 0.430), vec3f(0.062, 0.100, 0.265), smoothstep(0.0, 0.55, h));
    c = mix(c, vec3f(0.022, 0.036, 0.120), smoothstep(0.35, 1.7, h));
    c += vec3f(0.10, 0.14, 0.24) * exp(-off / 0.45);

    // Stars in two sizes, fewer beside the moon.
    for (var k = 0; k < 2; k++) {
        let size = select(230.0, 115.0, k == 0);
        let cell = floor(d * size);
        let spark = hash31(cell + f32(k) * 71.0);
        let star = step(select(0.9958, 0.9984, k == 0), spark) * smoothstep(0.5, 0.08, length(fract(d * size) - 0.5));
        c += mix(vec3f(0.75, 0.86, 1.0), vec3f(1.0, 0.92, 0.78), hash31(cell + 5.0)) * star * smoothstep(0.08, 0.4, h) * smoothstep(0.08, 0.5, off);
    }

    // The moon with its seas and a ring of light.
    let R = 0.062;
    let face = 1.0 - smoothstep(R - 0.0015, R + 0.0015, off);
    let seas = smoothstep(0.44, 0.62, fbm3(d * 21.0 + vec3f(3.0, 1.0, 7.0), 5));
    let ball = sqrt(max(0.0, 1.0 - (off / R) * (off / R)));
    c += vec3f(0.50, 0.60, 0.85) * (0.42 * exp(-off / 0.05) + 0.14 * exp(-off / 0.2));
    c = mix(c, mix(vec3f(1.0, 0.985, 0.93), vec3f(0.74, 0.77, 0.84), seas * 0.8) * (0.86 + 0.18 * ball), face);

    // Long thin clouds. Their edges turn silver the closer they are to the moon.
    if (d.y > 0.02) {
        let p = d.xz / (d.y + 0.16);
        let bend = vec2f(fbm3(vec3f(p * 0.8, 3.0), 4), fbm3(vec3f(p * 0.8, 9.0), 4)) - 0.5;
        let q = p * vec2f(0.75, 1.5) + bend * 1.1;
        let body = fbm3(vec3f(q, 20.0), 6);
        let toMoon = normalize(moon.xz / (moon.y + 0.16) - p + vec2f(1e-4, 0.0));
        let lit = fbm3(vec3f(q + toMoon * vec2f(0.75, 1.5) * 0.10, 20.0), 6);
        let thick = smoothstep(0.50, 0.68, body) * smoothstep(0.05, 0.22, h) * (1.0 - 0.5 * smoothstep(1.4, 3.5, h));
        let rim = clamp((body - lit) * 7.0 + 0.32, 0.0, 1.0);
        let near = 0.22 + 0.95 * exp(-off / 0.42);
        let cloud = mix(vec3f(0.105, 0.145, 0.300), vec3f(0.62, 0.70, 0.90), rim * near);
        c = mix(c, cloud, thick * mix(0.80, 0.45, face));
    }

    // Low hills and two rows of fir tops, the far one bluer.
    let turn = atan2(flat2.y, flat2.x);
    let hill = 0.028 + 0.085 * smoothstep(0.35, 0.70, fbm3(vec3f(flat2 * 2.2, 5.0), 4));
    c = mix(c, vec3f(0.085, 0.125, 0.265), smoothstep(hill + 0.002, hill - 0.002, h));
    for (var k = 0; k < 2; k++) {
        let f = f32(k);
        let count = select(180.0, 120.0, k == 1);
        let at = (turn / 6.2831853 + 0.5) * count;
        var top = 0.0;
        for (var i = -1; i <= 1; i++) {
            let id = floor(at) + f32(i);
            let own = id - count * floor(id / count);
            let r = hash21(vec2f(own, 3.0 + f));
            let x = abs(at - (id + 0.5 + 0.4 * (r - 0.5)));
            let tall = 0.040 + 0.045 * hash21(vec2f(own, 9.0 + f)) - 0.012 * f;
            let step_ = 0.012 * abs(fract((tall - x * 0.075) * 110.0) - 0.5); // branches
            top = max(top, tall - x * 0.075 - step_);
        }
        let ink = mix(vec3f(0.055, 0.085, 0.175), vec3f(0.026, 0.044, 0.092), f);
        c = mix(c, ink, smoothstep(top + 0.0012, top - 0.0012, h));
    }
    return mix(c, vec3f(0.045, 0.070, 0.140), smoothstep(0.0, -0.10, h));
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
    shader.bake_shader(code, out / f"Moon{face}.png", size=1024, dilate_alpha=False)
