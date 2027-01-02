"""A night at sea: a low moon between heavy clouds and its road of light on the water, for the cruise ship. After Concept_Cruise_A.png. Six faces, worked out from the direction they are seen in, so they meet without a seam.

Run `flare bake vfx/ShipSky`.
"""
from flare.bake import output_dir
from flare.synth import shader

out = output_dir()

# How Studio hangs the faces, see vfx/DesertSky/assets.py.
FACES = dict(Ft="vec3f(a, b, -1.0)", Lf="vec3f(1.0, b, a)", Bk="vec3f(-a, b, 1.0)", Rt="vec3f(-1.0, b, -a)", Up="vec3f(b, 1.0, -a)", Dn="vec3f(-b, -1.0, -a)")

SKY = """
const MOON: vec3f = vec3f(-0.66, 0.30, 0.594);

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

    // Heavy clouds in heaps, darker underneath, with a silver edge towards the moon.
    if (d.y > 0.0) {
        let p = flat2 * (1.9 + 0.5 * h) + vec2f(0.0, 0.0);
        let q = vec3f(p.x * 1.15, h * 3.1, p.y * 1.15);
        let bend = vec3f(fbm3(q * 0.8 + 3.0, 4), fbm3(q * 0.8 + 11.0, 4), fbm3(q * 0.8 + 17.0, 4)) - 0.5;
        let body = fbm3(q + bend * 1.3, 6);
        let way = normalize(vec3f(moon.x, moon.y, moon.z) - d + 1e-4);
        let lit = fbm3(q + bend * 1.3 + vec3f(way.x, way.y * 1.6, way.z) * 0.13, 6);
        let open = 0.50 + 0.10 * smoothstep(0.25, 0.9, h) + 0.10 * exp(-off / 0.16); // a gap around the moon
        let thick = smoothstep(open, open + 0.11, body) * (1.0 - 0.75 * smoothstep(0.9, 2.4, h));
        let rim = clamp((body - lit) * 6.5 + 0.20, 0.0, 1.0);
        let near = 0.20 + 1.05 * exp(-off / 0.40);
        let deep = mix(vec3f(0.070, 0.092, 0.185), vec3f(0.135, 0.165, 0.290), smoothstep(open + 0.16, open, body));
        c = mix(c, mix(deep, vec3f(0.72, 0.78, 0.94), rim * near), thick * mix(0.95, 0.30, face));
    }
    c = mix(c, vec3f(0.150, 0.190, 0.330), 0.75 * exp(-max(h, 0.0) / 0.045)); // haze over the edge of the sea

    // The sea far out: dark, with the road of the moon in broken strokes.
    if (h < 0.0) {
        let far = 1.0 / max(-h, 0.004);
        let w = flat2 * far;
        let swell = fbm3(vec3f(w * vec2f(1.4, 1.4), 4.0), 5);
        var sea = mix(vec3f(0.030, 0.058, 0.120), vec3f(0.062, 0.105, 0.190), smoothstep(0.40, 0.66, swell));
        let side = acos(clamp(dot(flat2, normalize(moon.xz)), -1.0, 1.0));
        let road = exp(-pow(side / (0.05 + 0.25 * -h), 2.0));
        sea += vec3f(0.62, 0.70, 0.86) * road * smoothstep(0.50, 0.60, fbm3(vec3f(w.x * 3.0, w.y * 3.0, 8.0), 4)) * 0.9;
        c = mix(vec3f(0.110, 0.145, 0.260), sea, smoothstep(0.0, -0.025, h));
    }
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
    shader.bake_shader(code, out / f"Ship{face}.png", size=1024, dilate_alpha=False)
