"""Sand for the storm and the spade, after Concept_DesertStorm_A. Run `flare bake vfx/DesertStorm`, then the capsule stage script.

All of it blows to the right, Left is the other way round. White to grey, so that the particles give it its colour.
"""
from PIL import Image, ImageOps

from flare.bake import output_dir
from flare.synth import shader

out = output_dir()

# A thick bank of dust with a lit upper edge, torn off at its back.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = uv * 2.0 - 1.0;
    let w = vec2f(fbm2(uv * 3.0 + 4.0, 5), fbm2(uv * 3.0 + 9.0, 5)) - 0.5;
    let q = p + w * 0.75;
    let thick = fbm2(q * 2.1 + 20.0, 7);
    let lower = fbm2(q * 2.1 + 20.0 + vec2f(-0.05, 0.13), 7);
    let shape = 1.0 - smoothstep(0.35, 0.98, length(q * vec2f(0.82, 1.18)));
    let edge = 1.0 - smoothstep(0.62, 0.96, length(p));
    let a = shape * edge * smoothstep(0.24, 0.62, thick + shape * 0.28);
    let light = clamp(0.62 + (thick - lower) * 3.2 - p.y * 0.16, 0.0, 1.0);
    return vec4f(vec3f(mix(0.45, 1.0, light)), clamp(a, 0.0, 1.0));
}
""", out / "Bank.png", size=512)

# The front of a gust: a wave that curls over to the right, with frayed threads.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = vec2f(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0);
    let w = vec2f(fbm2(uv * 4.0, 5), fbm2(uv * 4.0 + 7.0, 5)) - 0.5;
    let q = p + w * 0.22 - vec2f(-0.12, -0.18);
    let r = length(q);
    let turn = atan2(q.y, q.x);                       // 0 to the right, up is positive
    let spiral = r - 0.60 - 0.10 * turn;              // tightens towards the tip of the curl
    let threads = fbm2(vec2f(turn * 2.2, r * 17.0 - turn * 2.0) + 3.0, 6);
    let body = exp(-pow(spiral / 0.20, 2.0)) * smoothstep(-2.6, -1.5, turn) * smoothstep(2.75, 1.3, turn);
    let foot = exp(-pow((p.y + 0.72 + w.y * 0.3) / 0.16, 2.0)) * (1.0 - smoothstep(0.3, 0.95, abs(p.x)));
    let a = clamp((body * 1.25 + foot * 0.8) * smoothstep(0.26, 0.66, threads + body * 0.2), 0.0, 1.0) * (1.0 - smoothstep(0.80, 0.99, max(abs(p.x), abs(p.y))));
    let light = clamp(0.55 + 0.7 * (threads - 0.42) * 2.0 + spiral * 1.6, 0.0, 1.0);
    return vec4f(vec3f(mix(0.62, 1.0, light)), a);
}
""", out / "Gust.png", size=512)

# A thin snake of sand on the ground: a head, a body of threads and a long torn tail.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = vec2f(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0);
    let bend = 0.16 * sin(p.x * 4.2 + 0.6) + 0.07 * sin(p.x * 9.0);
    let along = smoothstep(-0.98, -0.1, p.x) * (1.0 - smoothstep(0.72, 0.96, p.x));
    let wide = 0.05 + 0.17 * along;
    let d = (p.y - bend) / wide;
    let threads = fbm2(vec2f(p.x * 3.0, (p.y - bend) * 34.0) + 5.0, 6);
    let grains = step(0.78, hash21(floor(uv * vec2f(190.0, 190.0)))) * exp(-d * d * 0.35);
    let a = along * (exp(-d * d) * smoothstep(0.30, 0.62, threads) + 0.35 * grains);
    return vec4f(vec3f(0.8 + 0.4 * (threads - 0.4)), clamp(a, 0.0, 1.0));
}
""", out / "Snake.png", size=512)

# What a spade throws: grains that fly in a fan, dense at the front.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = vec2f(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0);
    let q = p - vec2f(-0.75, -0.55);
    let r = length(q) / 1.75;
    let turn = atan2(q.y, q.x) - 0.62 - 0.25 * (r - 0.5);
    let fan = exp(-pow(turn / (0.10 + 0.20 * r), 2.0)) * smoothstep(0.06, 0.35, r) * (1.0 - smoothstep(0.80, 0.99, r));
    var grain = 0.0;
    for (var i = 0; i < 3; i++) {
        let n = 34.0 + f32(i) * 27.0;
        let c = floor(uv * n);
        let at = (c + 0.25 + 0.5 * vec2f(hash21(c), hash21(c + 31.0))) / n;
        grain = max(grain, (1.0 - smoothstep(0.16, 0.42, distance(uv, at) * n)) * step(0.70 - 0.45 * fan, hash21(c + 77.0)));
    }
    let mist = fbm2(uv * vec2f(9.0, 9.0) + 2.0, 6);
    let a = fan * (grain + 0.55 * smoothstep(0.35, 0.75, mist)) * (1.0 - smoothstep(0.86, 0.99, max(abs(p.x), abs(p.y))));
    return vec4f(vec3f(0.72 + 0.28 * mist + 0.12 * grain), clamp(a, 0.0, 1.0));
}
""", out / "Throw.png", size=512)

# A damp clod with a lit side.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = vec2f(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0);
    let r = length(p) + (fbm2(p * 2.4 + 6.0, 4) - 0.5) * 0.62;
    let light = clamp(0.55 + dot(p, vec2f(0.45, 0.55)) + (fbm2(p * 5.0, 5) - 0.5) * 0.9, 0.0, 1.0);
    return vec4f(vec3f(mix(0.38, 1.0, light)), 1.0 - smoothstep(0.62, 0.70, r));
}
""", out / "Clod.png", size=128)

# A form that nobody will hand in now. It leans, so that it is never a plain square.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = uv * 2.0 - 1.0;
    let q = vec2f(p.x + p.y * 0.38, p.y * 1.18 + 0.16 * sin(p.x * 3.4));
    let inside = 1.0 - smoothstep(0.60, 0.63, max(abs(q.x) * 1.25, abs(q.y)));
    let line = step(0.55, fract(q.y * 6.5)) * step(abs(q.x), 0.34) * step(abs(q.y), 0.46) * step(q.x, 0.2 + 0.2 * hash21(vec2f(floor(q.y * 6.5), 3.0)));
    let light = 0.88 + 0.12 * sin(p.x * 3.4 + 0.8);
    return vec4f(vec3f(light - 0.42 * line), inside);
}
""", out / "Paper.png", size=128)

# Particles cannot be mirrored, so what has a direction comes twice.
for name in ("Gust", "Throw"):
    ImageOps.mirror(Image.open(out / f"{name}.png")).save(out / f"{name}Left.png")
