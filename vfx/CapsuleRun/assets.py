"""Textures of the capsule run's effects, baked with Flare. Run `flare bake vfx/CapsuleRun`.

DustBurst, DustPuff and Steam are filmed gas in 8 by 8 frames. The rest are small painted sprites.
"""
import math
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from flare.bake import output_dir
from flare.synth import gasfire as gf

out = output_dir()
gf.bake("fireball", out / "DustBurst.png", seed=5, soot_colors=((0.22, 0.19, 0.17), (0.72, 0.64, 0.54)), ramp=gf.heat("#4a4038", "#8f7f6c", "#c9b79c", "#f1e4cc"))
gf.bake("roll", out / "DustPuff.png", seed=3, soot_colors=((0.22, 0.19, 0.17), (0.72, 0.64, 0.54)), ramp=gf.heat("#5a5148", "#94887a", "#c4b8a6", "#e6dccb"))
gf.bake("gush", out / "Steam.png", seed=9, soot_colors=((0.5, 0.56, 0.6), (0.92, 0.96, 1.0)), ramp=gf.heat("#8fa3b0", "#c6d4dc", "#eef6fa", "#ffffff"))


def save(name, mask, colour=(255, 255, 255)):
    rgb = np.empty((*mask.shape, 4), np.uint8)
    rgb[..., :3], rgb[..., 3] = colour, np.clip(mask * 255, 0, 255)
    Image.fromarray(rgb, "RGBA").save(out / f"{name}.png")


S = 256
y, x = np.mgrid[0:S, 0:S] / (S - 1) * 2 - 1
r, a = np.hypot(x, y), np.arctan2(y, x)

# Spark: a hot thin needle, wider at its head.
w = .02 + .07 * np.clip((y + 1) / 2, 0, 1) ** 2
save("Spark", np.clip(np.exp(-(x / w) ** 2) * np.clip(1 - np.abs(y) ** 3, 0, 1) * 1.3, 0, 1))
# Flash: a torn star with uneven arms.
rng = np.random.default_rng(4)
arms = sum(g * np.exp(-((np.angle(np.exp(1j * (a - t)))) / s) ** 2) for t, g, s in zip(rng.uniform(-3.1, 3.1, 13), rng.uniform(.35, 1, 13), rng.uniform(.03, .13, 13)))
save("Flash", np.clip(np.exp(-(r / .2) ** 2) * 1.4 + arms * np.clip(1 - r / (.45 + .5 * np.clip(arms, 0, 1)), 0, 1) ** 1.6, 0, 1) * np.clip((1 - r) * 8, 0, 1))


def draw(paint, size=1024):
    img = Image.new("L", (size, size))
    paint(ImageDraw.Draw(img), size)
    return np.asarray(img.filter(ImageFilter.GaussianBlur(1.2)).resize((S * 2, S * 2), Image.LANCZOS)) / 255


def star(d, n):
    p = [(n / 2 + n * .46 * (1 if k % 2 == 0 else .46) * math.sin(k * math.pi / 5 + .12), n / 2 - n * .46 * (1 if k % 2 == 0 else .46) * math.cos(k * math.pi / 5 + .12)) for k in range(10)]
    d.polygon(p, fill=255), d.line(p + p[:2], fill=255, width=n // 16, joint="curve")


m = draw(star)
yy = np.linspace(1, 0, S * 2)[:, None, None]
rgb = np.uint8(np.array([255, 170, 40]) * (1 - yy) + np.array([255, 236, 120]) * yy) * np.ones((1, S * 2, 1), np.uint8)
Image.fromarray(np.dstack([rgb, np.uint8(m * 255)]), "RGBA").save(out / "Star.png")


def feather(d, n):
    pts = []
    for k in range(41):
        t = k / 40
        pts.append((n * (.5 + .16 * math.sin(t * 2.4) - .17 * math.sin(math.pi * min(1, t * 1.08)) ** .7 * (1 if k % 7 else .72)), n * (.06 + .8 * t)))
    for k in range(40, -1, -1):
        t = k / 40
        pts.append((n * (.5 + .16 * math.sin(t * 2.4) + .15 * math.sin(math.pi * min(1, t * 1.05)) ** .7 * (1 if k % 9 else .7)), n * (.06 + .8 * t)))
    d.polygon(pts, fill=235)
    d.line([(n * (.5 + .16 * math.sin(t * 2.4)), n * (.1 + .86 * t)) for t in np.linspace(0, 1, 20)], fill=255, width=n // 60)


save("Feather", draw(feather))


def cracks(d, n):
    random.seed(12)

    def go(px, py, ang, size, left):
        while left > 0 and size > 1:
            step = n * random.uniform(.03, .07)
            qx, qy = px + step * math.cos(ang), py + step * math.sin(ang)
            d.line([(px, py), (qx, qy)], fill=255, width=int(size))
            if random.random() < .33:
                go(qx, qy, ang + random.choice((-1, 1)) * random.uniform(.5, 1.0), size * .6, left * .5)
            px, py, ang, size, left = qx, qy, ang + random.uniform(-.42, .42), size * .84, left - step
    for t in (0.1, .9, 1.5, 2.6, 3.3, 4.4, 5.4):
        go(n / 2, n / 2, t + random.uniform(-.2, .2), n * random.uniform(.016, .034), n * random.uniform(.24, .46))
    d.ellipse([n * .47, n * .475, n * .54, n * .53], fill=255)


save("Cracks", draw(cracks), (18, 16, 20))

# The rift between the office and space: a ragged slit. Through it you still see the violet office, its edges are bare light.
from flare.synth import shader

shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = vec2f(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0);
    let y = p.y / 0.92;
    let lean = 0.10 * (fbm2(vec2f(p.y * 2.2, 3.0), 4) - 0.5) * 4.0;
    let rag = fbm2(vec2f(p.y * 5.0 + 9.0, sign(p.x - lean) * 4.0), 6) - 0.5;
    let tooth = ridged_fbm2(vec2f(p.y * 9.0, sign(p.x - lean) * 7.0 + 2.0), 4) - 0.5;
    let wide = 0.34 * pow(max(0.0, 1.0 - y * y), 1.25) * (1.0 + 1.1 * rag) + 0.10 * tooth * max(0.0, 1.0 - y * y);
    let d = abs(p.x - lean) - wide;
    let swirl = warp_fbm2(p * vec2f(3.0, 2.0) + 5.0, 6, 2.2);
    var inner = mix(vec3f(0.10, 0.05, 0.24), vec3f(0.46, 0.22, 0.62), smoothstep(0.35, 0.65, swirl));
    let pane = step(0.62, hash21(floor(p * vec2f(26.0, 22.0)))) * smoothstep(0.12, 0.2, fract(p.x * 26.0)) * smoothstep(0.2, 0.3, fract(p.y * 22.0));
    inner += vec3f(1.0, 0.72, 0.3) * pane * 0.75 * smoothstep(0.0, -0.2, d);
    let tips = 1.0 - smoothstep(0.86, 1.0, abs(y));
    let hot = exp(-abs(d) / 0.012) + 0.55 * exp(-abs(d) / 0.045);
    let halo = exp(-max(d, 0.0) / 0.11) * 0.55;
    let threads = pow(ridged_fbm2(p * vec2f(5.0, 3.0) + 2.0, 6), 6.0) * exp(-max(d, 0.0) / 0.22) * step(0.0, d) * 1.6;
    let light = mix(vec3f(0.22, 0.85, 0.95), vec3f(1.0), clamp(hot * 0.7, 0.0, 1.0));
    let inside = smoothstep(0.006, -0.006, d);
    let a = clamp(max(inside, hot + halo + threads), 0.0, 1.0) * tips * (1.0 - smoothstep(0.8, 1.0, abs(p.x)));
    let c = mix(light, inner, inside * (1.0 - clamp(hot, 0.0, 1.0)));
    return vec4f(clamp(c + light * hot * 0.4, vec3f(0.0), vec3f(1.0)), a);
}
""", out / "Tear.png", size=1024)

# A light seen in a wet floor: a soft patch torn up by ripples. The beam stretches it into a streak.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = uv * 2.0 - 1.0;
    let soft = pow(max(0.0, 1.0 - p.x * p.x), 1.4) * pow(max(0.0, 1.0 - p.y * p.y), 1.2);
    let rips = 0.3 + 1.5 * (fbm2(uv * vec2f(22.0, 2.5) + 3.0, 4) - 0.2); // long flat ripples
    return vec4f(vec3f(1.0), clamp(soft * rips, 0.0, 1.0));
}
""", out / "Streak.png", size=256)

# A torch beam in dusty air. A Roblox beam lays v across its width, so the soft edges are at the top and the bottom.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let q = uv.y * 2.0 - 1.0;
    let core = pow(max(0.0, 1.0 - q * q), 2.2);
    let dust = 0.8 + 0.5 * (fbm2(vec2f(uv.x * 3.0, uv.y * 9.0) + 7.0, 4) - 0.4);
    return vec4f(vec3f(1.0), clamp(core * dust, 0.0, 1.0));
}
""", out / "Cone.png", size=256)

# A whole campfire flame, 4 by 4 frames that loop: fat tongues in three flat colours, white hot at the bottom.
shader.bake_shader("""
fn rise(p: vec2f, t: f32) -> f32 { // the noise climbs, and frame 16 runs into frame 1
    let a = fbm2(vec2f(p.x * 2.3 + 4.0, p.y * 1.7 - t * 2.4), 4);
    let b = fbm2(vec2f(p.x * 2.3 + 4.0, p.y * 1.7 - (t - 1.0) * 2.4), 4);
    return mix(a, b, t);
}
fn shade(uv: vec2f, u: U) -> vec4f {
    let cell = floor(uv * 4.0);
    let f = fract(uv * 4.0);
    let t = (cell.y * 4.0 + cell.x) / 16.0;
    let p = vec2f(f.x * 2.0 - 1.0, 1.0 - f.y); // y 0 at the wood, 1 at the top
    let n = rise(p, t) - 0.5;
    let m = rise(p + vec2f(7.0, 2.0), t) - 0.5;
    let x = p.x + m * 1.5 * p.y;
    let y = (p.y - 0.06) / 0.86;
    let body = 0.62 * pow(max(0.0, y + 0.04), 0.35) * pow(max(0.0, 1.0 - y), 0.85) + n * (0.25 + 0.75 * y) * step(0.0, y);
    let d = body - abs(x);
    let a = smoothstep(0.0, 0.05, d) * smoothstep(0.0, 0.05, p.y - 0.03) * smoothstep(1.0, 0.92, p.y) * smoothstep(1.0, 0.9, abs(p.x));
    let heat = d * 1.9 + (0.5 - y) * 0.42;
    var c = mix(vec3f(0.86, 0.20, 0.08), vec3f(1.0, 0.50, 0.10), smoothstep(0.10, 0.17, heat));
    c = mix(c, vec3f(1.0, 0.80, 0.26), smoothstep(0.38, 0.46, heat));
    c = mix(c, vec3f(1.0, 0.97, 0.78), smoothstep(0.72, 0.82, heat));
    return vec4f(c, a);
}
""", out / "Flame.png", size=1024)
