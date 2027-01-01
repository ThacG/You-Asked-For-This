"""The surface of the sea from below, for Underwater. Six faces, worked out from the direction they are seen in, so they meet without a seam.

Run `flare bake vfx/SeaSky`.
"""
from flare.bake import output_dir
from flare.synth import shader

out = output_dir()

# How Studio hangs the faces, see vfx/DesertSky/assets.py.
FACES = dict(Ft="vec3f(a, b, -1.0)", Lf="vec3f(1.0, b, a)", Bk="vec3f(-a, b, 1.0)", Rt="vec3f(-1.0, b, -a)", Up="vec3f(b, 1.0, -a)", Dn="vec3f(-b, -1.0, -a)")

SKY = """
const SUN: vec3f = vec3f(-0.20, 0.80, 0.56); // high, ahead of the capsule door

// A net of light, as ripples throw it: bright thin lines between round cells.
fn net(p: vec2f) -> f32 {
    var q = p + 0.55 * vec2f(fbm3(vec3f(p * 0.7, 3.0), 4), fbm3(vec3f(p * 0.7, 9.0), 4));
    let cell = floor(q);
    var one = 9.0;
    var two = 9.0;
    for (var x = -1; x <= 1; x++) {
        for (var y = -1; y <= 1; y++) {
            let c = cell + vec2f(f32(x), f32(y));
            let at = c + vec2f(hash31(vec3f(c, 1.0)), hash31(vec3f(c, 2.0)));
            let far = length(q - at);
            if (far < one) { two = one; one = far; } else if (far < two) { two = far; }
        }
    }
    return pow(1.0 - smoothstep(0.0, 0.34, two - one), 2.2);
}

fn sea(d: vec3f) -> vec3f {
    let sun = normalize(SUN);
    let high = d.y;
    let off = acos(clamp(dot(d, sun), -1.0, 1.0));
    // The water itself: dark below, teal at the height of the eyes, light above.
    var c = mix(vec3f(0.020, 0.170, 0.215), vec3f(0.065, 0.450, 0.515), smoothstep(-0.45, -0.02, high));
    c = mix(c, vec3f(0.090, 0.560, 0.610), smoothstep(0.02, 0.42, high));
    c = mix(c, vec3f(0.180, 0.700, 0.730), smoothstep(0.38, 0.95, high));
    c *= 0.93 + 0.14 * fbm3(d * 2.1 + 5.0, 4);

    // Rays fan out from the sun and get weaker on their way down.
    let side = normalize(cross(vec3f(0.0, 0.0, 1.0), sun));
    let top = cross(sun, side);
    let turn = vec2f(dot(d, side), dot(d, top));
    let way = normalize(turn + vec2f(1e-5, 0.0));
    let wide = fbm3(vec3f(way * 3.1, 1.0), 3);
    let thin = fbm3(vec3f(way * 9.0, 4.0), 3);
    let ray = smoothstep(0.48, 0.74, wide) * 0.75 + smoothstep(0.50, 0.78, thin) * 0.45;
    c += vec3f(0.30, 0.66, 0.60) * ray * smoothstep(0.10, 0.45, off) * exp(-off * 0.95) * smoothstep(-0.10, 0.25, high);

    // The surface overhead, flat like a ceiling and brightest under the sun.
    if (high > 0.05) {
        let p = d.xz / high;
        let near = smoothstep(0.24, 0.72, high);
        let lit = net(p * 3.4) * 0.60 + net(p * 7.1 + 20.0) * 0.32;
        c += vec3f(0.55, 0.92, 0.84) * lit * near * (0.24 + 1.0 * exp(-off * 2.1));
        c += vec3f(0.10, 0.20, 0.19) * (fbm3(vec3f(p * 1.3, 7.0), 5) - 0.5) * near;
    }
    c += vec3f(1.00, 1.00, 0.88) * (0.95 * exp(-pow(off / 0.13, 2.0)) + 0.42 * exp(-off / 0.24));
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
        c += sea(normalize({ray}));
    }}
    return vec4f(clamp(c * 0.25 + (hash21(uv * 4096.0) - 0.5) / 200.0, vec3f(0.0), vec3f(1.0)), 1.0);
}}"""
    shader.bake_shader(code, out / f"Sea{face}.png", size=1024, dilate_alpha=False)
