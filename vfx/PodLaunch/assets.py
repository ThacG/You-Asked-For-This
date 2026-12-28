"""Painted fire, smoke and light for the pod launch. Run with: flare bake vfx/PodLaunch"""
from flare.bake import output_dir
from flare.synth import gasfire as gf
from flare.synth import shader

out = output_dir()
FIRE = gf.heat("#7A1E12", "#F2541B", "#FFB52E", "#FFF3B8")
gf.bake("gush", out / "jet.png", seed=4, ramp=FIRE)
gf.bake("fireball", out / "ignite.png", seed=9, ramp=FIRE)

# Thick painted puff: uneven lobes swell, then holes open from the edge inwards. White, so emitters can tint it.
shader.bake_flipbook("""
fn puff(p: vec2f, t: f32, seed: f32) -> vec2f {
    var h = 0.0; var a = 0.0;
    for (var i = 0; i < 9; i++) {
        let k = f32(i); let r = hash22(vec2f(k * 3.1 + seed, k * 1.7 + 2.0));
        let ang = k * 2.4 + r.x * 1.3; let far = select(0.10 + 0.17 * r.y, 0.0, i == 0) * (0.55 + 0.6 * t);
        let rad = select(0.085 + 0.075 * r.x, 0.19, i == 0) * (0.72 + 0.42 * sqrt(t + 0.02));
        let c = vec2f(cos(ang), sin(ang) * 0.86) * far; let d = length(p - c) / rad;
        if (d < 1.0) { let z = sqrt(1.0 - d * d) * rad + 0.05 * r.y; if (z > h) { h = z; a = 1.0; } }
    }
    return vec2f(h, a);
}
fn shade(uv: vec2f, t: f32, frame: f32, u: U) -> vec4f {
    let warp = vec2f(fbm2(uv * 5.0 + u.seed + t * 0.5, 4), fbm2(uv * 5.0 + 9.0 - t * 0.4, 4)) - 0.5;
    let p = uv - 0.5 + warp * (0.05 + 0.10 * t); let e = 0.006;
    let m = puff(p, t, u.seed); let dx = puff(p + vec2f(e, 0.0), t, u.seed).x - m.x; let dy = puff(p + vec2f(0.0, e), t, u.seed).x - m.x;
    let n = normalize(vec3f(-dx / e, -dy / e, 1.15)); let l = clamp(dot(n, normalize(vec3f(0.45, -0.75, 0.55))), 0.0, 1.0);
    let tone = 0.60 + 0.22 * smoothstep(0.18, 0.30, l) + 0.18 * smoothstep(0.58, 0.72, l);
    let holes = fbm2(uv * 6.5 + u.seed * 2.0, 4) + m.x * 0.9; let gone = smoothstep(0.35, 1.0, t) * 0.95;
    let alpha = smoothstep(0.0, 0.035, m.x) * smoothstep(gone - 0.10, gone + 0.03, holes);
    return vec4f(mix(vec3f(0.80, 0.70, 0.78), vec3f(1.0), smoothstep(0.55, 0.9, tone)) * (0.35 + 0.65 * tone), alpha);
}""", out / "smoke.png", size=1024, grid=4, seed=4.0)

# A torn flame body. Flow runs down the image, which a Beam lays along its length.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let flow = tile_fbm2(vec2f(uv.x * 1.0, uv.y), vec2f(3.0, 4.0), 5, u.seed);
    let fine = tile_ridged_fbm2(uv, vec2f(6.0, 6.0), 4, u.seed + 7.0);
    let bend = (tile_noise2(vec2f(0.0, uv.y), vec2f(1.0, 3.0), u.seed + 3.0) - 0.5) * 0.22;
    let x = abs(uv.x - 0.5 + bend) * 2.0;
    let edge = 0.62 + (flow - 0.5) * 0.85 + (fine - 0.5) * 0.28;
    let body = 1.0 - smoothstep(edge - 0.16, edge, x);
    let core = 1.0 - smoothstep(edge * 0.25, edge * 0.62, x + (fine - 0.5) * 0.2);
    let c = mix(vec3f(0.93, 0.27, 0.07), vec3f(1.0, 0.66, 0.14), smoothstep(0.0, 0.7, body * (0.4 + flow)));
    return vec4f(mix(c, vec3f(1.0, 0.96, 0.74), core), body * (0.72 + 0.28 * fine));
}""", out / "torn.png", size=(256, 1024), seed=5.0, tile_y=True)

# Uneven four-point glint, one long arm and one bent.
shader.bake_shader("""
fn arm(p: vec2f, a: f32, len: f32, w: f32) -> f32 {
    let q = rot2(a) * p; let t = clamp(q.x / len, 0.0, 1.0);
    return step(0.0, q.x) * step(q.x, len) * (1.0 - smoothstep(0.0, 1.0, abs(q.y) / max(w * pow(1.0 - t, 1.6), 0.0006)));
}
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = uv - vec2f(0.47, 0.53);
    let a = max(max(arm(p, 0.12, 0.45, 0.05), arm(p, 1.72, 0.30, 0.042)), max(arm(p, 3.30, 0.24, 0.046), arm(p, 4.60, 0.40, 0.036)));
    let g = exp(-dot(p, p) * 95.0);
    let k = clamp(a + g, 0.0, 1.0);
    return vec4f(mix(vec3f(1.0, 0.72, 0.28), vec3f(1.0, 0.98, 0.86), k), k);
}""", out / "glint.png", size=(256, 256), seed=1.0)
