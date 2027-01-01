"""Black sky with still stars and the blue planet, for the moon. Six faces, worked out from the direction they are seen in, so they meet without a seam.

Run `flare bake vfx/LunarSky`.
"""
from flare.bake import output_dir
from flare.synth import shader

out = output_dir()

# How Studio hangs the faces, see vfx/DesertSky/assets.py.
FACES = dict(Ft="vec3f(a, b, -1.0)", Lf="vec3f(1.0, b, a)", Bk="vec3f(-a, b, 1.0)", Rt="vec3f(-1.0, b, -a)", Up="vec3f(b, 1.0, -a)", Dn="vec3f(-b, -1.0, -a)")

SKY = """
const HOME: vec3f = vec3f(-0.42, 0.36, 0.83); // over the hills, straight ahead and a little to the right when the capsule opens

fn space(d: vec3f) -> vec3f {
    let home = normalize(HOME);
    let off = acos(clamp(dot(d, home), -1.0, 1.0));
    let R = 0.20;
    // Black, with a faint blue band of far stars.
    let band = exp(-pow(abs(dot(d, normalize(vec3f(0.55, 0.62, -0.56)))) / 0.24, 2.0));
    let dust = fbm3(d * 4.0 + vec3f(2.0, 8.0, 5.0), 5);
    var c = vec3f(0.010, 0.011, 0.022) + vec3f(0.050, 0.055, 0.095) * band * smoothstep(0.35, 0.75, dust);

    for (var k = 0; k < 2; k++) {
        let size = select(210.0, 95.0, k == 0);
        let cell = floor(d * size);
        let spark = hash31(cell + f32(k) * 71.0);
        let star = step(select(0.9890, 0.9962, k == 0), spark) * smoothstep(0.42, 0.05, length(fract(d * size) - 0.5));
        let tone = mix(vec3f(0.72, 0.84, 1.0), vec3f(1.0, 0.93, 0.80), hash31(cell + 5.0));
        c += tone * star * select(0.75, 1.0, k == 0) * smoothstep(R, R + 0.03, off);
    }

    // The planet: seas, land, ice, clouds and a thin blue edge of air.
    let side = normalize(cross(vec3f(0.0, 1.0, 0.0), home));
    let top = cross(home, side);
    let p = vec2f(dot(d, side), dot(d, top)) / sin(R);
    let r = select(length(p), 9.0, dot(d, home) < 0.0);
    c += vec3f(0.16, 0.42, 0.95) * (0.85 * exp(-max(off - R, 0.0) / 0.013) + 0.20 * exp(-max(off - R, 0.0) / 0.07)) * step(1.0, r);
    let deep = sqrt(max(0.0, 1.0 - min(r, 1.0) * min(r, 1.0)));
    let n = vec3f(p, deep);
    let q = vec3f(n.x * 0.94 + n.z * 0.34, n.y * 0.96 + n.x * 0.1, n.z * 0.94 - n.x * 0.34); // tilted
    let rough = fbm3(q * 1.7 + vec3f(4.3, 1.7, 9.2), 7);
    let land = smoothstep(0.510, 0.535, rough);
    let dry = smoothstep(0.42, 0.62, fbm3(q * 3.1 + vec3f(1.0, 7.0, 3.0), 4)) * smoothstep(0.75, 0.15, abs(q.y));
    var ground = mix(vec3f(0.17, 0.38, 0.20), vec3f(0.62, 0.52, 0.33), dry);
    var ball = mix(mix(vec3f(0.030, 0.170, 0.520), vec3f(0.070, 0.360, 0.780), smoothstep(0.44, 0.51, rough)), ground, land);
    ball = mix(ball, vec3f(0.92, 0.96, 1.0), smoothstep(0.80, 0.88, abs(q.y) + 0.10 * (rough - 0.5)));
    let bend = vec3f(fbm3(q * 2.2 + 11.0, 4), fbm3(q * 2.2 + 17.0, 4), 0.0) - 0.5;
    let cloud = smoothstep(0.50, 0.68, fbm3(q * vec3f(2.3, 4.2, 2.3) + bend * 2.2 + 31.0, 7));
    ball = mix(ball, vec3f(0.98, 0.99, 1.0), cloud * 0.92);
    let sun = clamp(dot(n, normalize(vec3f(-0.50, 0.45, 0.74))), 0.0, 1.0);
    ball *= 0.16 + 1.05 * smoothstep(0.0, 0.75, sun);
    ball += vec3f(0.18, 0.46, 0.95) * pow(1.0 - deep, 3.0) * (0.25 + 0.75 * sun);
    return mix(c, ball, 1.0 - smoothstep(0.994, 1.004, r));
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
    return vec4f(clamp(c * 0.25 + (hash21(uv * 4096.0) - 0.5) / 200.0, vec3f(0.0), vec3f(1.0)), 1.0);
}}"""
    shader.bake_shader(code, out / f"Lunar{face}.png", size=1024, dilate_alpha=False)
