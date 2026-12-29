"""Painted art for the living desk. Run with: flare bake vfx/DeskLife"""
import math

import numpy as np
from flare.bake import output_dir
from flare.synth import shader
from PIL import Image, ImageDraw, ImageFilter

out = output_dir()

# Falling coffee: long torn strands that run down the image, bright where the lamp catches them.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let strand = tile_fbm2(vec2f(uv.x, uv.y), vec2f(7.0, 2.0), 5, u.seed);
    let fine = tile_ridged_fbm2(uv, vec2f(12.0, 3.0), 4, u.seed + 5.0);
    let bend = (tile_noise2(vec2f(0.0, uv.y), vec2f(1.0, 4.0), u.seed + 3.0) - 0.5) * 0.12;
    let x = abs(uv.x - 0.5 + bend) * 2.0; let edge = 0.74 + (strand - 0.5) * 0.7;
    let body = 1.0 - smoothstep(edge - 0.10, edge, x);
    let round = sqrt(clamp(1.0 - x * x, 0.0, 1.0));
    let shine = smoothstep(0.55, 0.80, fine) * round + smoothstep(0.10, 0.0, abs(uv.x - 0.36 + bend)) * 0.55 * smoothstep(0.35, 0.6, strand);
    let c = mix(mix(vec3f(0.34, 0.15, 0.06), vec3f(0.86, 0.47, 0.17), round * (0.35 + strand)), vec3f(1.0, 0.90, 0.66), clamp(shine, 0.0, 1.0));
    return vec4f(c, body * (0.80 + 0.20 * fine));
}""", out / "pour.png", size=(256, 1024), seed=6.0, tile_y=True)

# One broken ripple, thicker on the lamp side.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = uv - 0.5; let r = length(p) * 2.0; let a = atan2(p.y, p.x);
    let n = fbm2(vec2f(cos(a), sin(a)) * 1.7 + u.seed, 4) - 0.5; let w = 0.055 + 0.05 * sin(a - 0.6) + n * 0.05;
    let ring = 1.0 - smoothstep(0.0, max(w, 0.012), abs(r - 0.80 + n * 0.10));
    let inner = (1.0 - smoothstep(0.0, 0.03, abs(r - 0.60 + n * 0.16))) * 0.45 * smoothstep(-0.2, 0.5, sin(a * 2.0 + 1.0));
    let k = clamp(ring * smoothstep(-0.30, -0.05, n + 0.16 * sin(a * 3.0)) + inner, 0.0, 1.0);
    return vec4f(1.0, 1.0, 1.0, k);
}""", out / "ripple.png", size=(256, 256), seed=2.0)

# Steam: a soft folded wisp that thins into threads.
shader.bake_flipbook("""
fn shade(uv: vec2f, t: f32, frame: f32, u: U) -> vec4f {
    var p = uv - vec2f(0.5, 0.52); let rise = 1.0 - uv.y;
    p.x += 0.13 * sin(rise * 6.0 - t * 3.2 + u.seed) * (0.35 + rise) + (fbm2(uv * 3.0 + vec2f(u.seed, t * 1.2), 4) - 0.5) * (0.16 + 0.22 * t);
    let wide = 0.10 + 0.15 * rise + 0.10 * t;
    let body = exp(-pow(abs(p.x) / wide, 2.0) * 1.8) * smoothstep(0.02, 0.26, uv.y) * smoothstep(0.0, 0.22, 1.0 - uv.y);
    let fold = fbm2(vec2f(p.x * 7.0, uv.y * 3.4 + t * 1.6) + u.seed * 3.0, 5);
    let thread = smoothstep(0.30 + 0.24 * t, 0.70, fold);
    let a = body * mix(0.55, 1.0, thread) * thread * smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.55, 1.0, t));
    return vec4f(mix(vec3f(0.86, 0.82, 0.96), vec3f(1.0, 0.97, 0.92), thread), a * 0.9);
}""", out / "steam.png", size=1024, grid=4, seed=4.0)

# A heart that gathers from steam, holds and is blown apart from one side.
shader.bake_flipbook("""
fn heart(q: vec2f) -> f32 {
    let x = q.x * 2.75; let y = -q.y * 2.75 + 0.10; let a = x * x + y * y - 1.0;
    return a * a * a - x * x * y * y * y;
}
fn shade(uv: vec2f, t: f32, frame: f32, u: U) -> vec4f {
    let gone = smoothstep(0.62, 1.0, t); let loose = (1.0 - smoothstep(0.0, 0.24, t)) + gone;
    let n = vec2f(fbm2(uv * 5.0 + u.seed + t, 4), fbm2(uv * 5.0 + 8.0 - t, 4)) - 0.5;
    let q = (uv - 0.5) * (1.22 + 0.25 * gone) + n * (0.05 + 0.50 * loose) + vec2f(0.12, -0.06) * gone;
    let h = heart(q); let inside = 1.0 - smoothstep(-0.03, 0.05, h);
    let rim = smoothstep(-0.30, -0.02, h) * inside; let puff = fbm2(uv * 7.0 + u.seed * 2.0, 4);
    let tear = smoothstep(gone * 1.1 - 0.12, gone * 1.1 + 0.05, puff + (uv.x - 0.5) * 0.5 - (uv.y - 0.5) * 0.4 + 0.1);
    let a = inside * (0.50 + 0.35 * rim + 0.30 * puff) * smoothstep(0.0, 0.16, t) * tear;
    return vec4f(mix(vec3f(1.0, 0.72, 0.76), vec3f(1.0, 0.96, 0.92), clamp(puff + rim * 0.4, 0.0, 1.0)), clamp(a, 0.0, 1.0));
}""", out / "heart.png", size=1024, grid=4, seed=3.0)

# Light curtain: dense at the floor, thin bright threads above, sharp lower lip.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let h = uv.x;
    let thread = smoothstep(0.52, 0.86, tile_noise2(vec2f(0.0, uv.y), vec2f(1.0, 34.0), u.seed));
    let reach = 0.42 + 0.50 * tile_noise2(vec2f(0.3, uv.y), vec2f(1.0, 7.0), u.seed + 4.0);
    let fall = pow(clamp(1.0 - h / reach, 0.0, 1.0), 1.5); let lip = 1.0 - smoothstep(0.0, 0.05, h);
    let scan = 0.85 + 0.15 * sin(h * 90.0);
    let a = clamp(fall * (0.35 + 0.55 * thread) * scan + lip * 0.9, 0.0, 1.0);
    return vec4f(1.0, 1.0, 1.0, a);
}""", out / "curtain.png", size=(256, 1024), seed=9.0, tile_y=True)

S, K = 128, 6


def picture(name, draw, size=S):
    im = Image.new("RGBA", (size * K, size * K), (255, 255, 255, 0))
    draw(ImageDraw.Draw(im), size * K)
    im.resize((size, size), Image.LANCZOS).save(out / f"{name}.png")


W = (255, 255, 255, 255)
picture("plus", lambda d, n: (d.rounded_rectangle((n * .40, n * .12, n * .60, n * .88), n * .07, W), d.rounded_rectangle((n * .12, n * .40, n * .88, n * .60), n * .07, W)))
picture("up", lambda d, n: [d.line([(n * .16, n * (y + .28)), (n * .5, n * y), (n * .84, n * (y + .28))], fill=W[:3] + (a,), width=int(n * .13), joint="curve") for y, a in ((.16, 255), (.48, 170))])
picture("alert", lambda d, n: (d.polygon([(n * .38, n * .08), (n * .62, n * .08), (n * .57, n * .62), (n * .43, n * .62)], fill=W), d.ellipse((n * .39, n * .70, n * .61, n * .92), fill=W)))

y, x = np.mgrid[0:128, 0:128] / 127 * 2 - 1
r = np.sqrt(x * x + y * y)
speck = np.clip(np.exp(-(r / .30) ** 2) * .9 + np.exp(-(r / .10) ** 2), 0, 1) * np.clip((1 - r) * 4, 0, 1)
Image.fromarray(np.dstack([np.full((128, 128, 3), 255), speck * 255]).astype("uint8")).save(out / "speck.png")
drop = np.clip(1 - np.sqrt((x / .42) ** 2 + ((y - .15) / (.55 + .25 * (y < .15))) ** 2), 0, 1)
shine = np.exp(-(((x + .12) / .10) ** 2 + ((y + .05) / .22) ** 2))
rgb = np.stack([np.clip(v + (s - v) * shine, 0, 255) for v, s in ((222, 255), (134, 244), (60, 214))], -1)
Image.fromarray(np.dstack([rgb, np.clip(drop * 6, 0, 1) * 255]).astype("uint8")).save(out / "drop.png")
streak = np.exp(-(x / (.09 * np.clip(1 - np.abs(y), 0.02, 1) + .015)) ** 2) * np.clip((1 - np.abs(y)) * 3, 0, 1)
Image.fromarray(np.dstack([np.full((128, 128), 255), 200 + 55 * streak, 120 + 135 * streak ** 2, streak * 255]).astype("uint8")).save(out / "spark.png")


def leaf(d, c, a, w, fill, vein):
    pts = [(math.cos(t) * .84, math.sin(t) * w * (1 - .35 * math.cos(t))) for t in [2 * math.pi * i / 40 for i in range(40)]]
    q = [(c[0] + (px * math.cos(a) - py * math.sin(a)) * 120, c[1] + (px * math.sin(a) + py * math.cos(a)) * 120) for px, py in pts]
    d.polygon(q, fill=fill), d.line([q[0], q[20]], fill=vein, width=8)


im = Image.new("RGBA", (512, 512), (88, 160, 82, 0))
d = ImageDraw.Draw(im)
for i, (a, w, f, v) in enumerate(((.5, .34, (108, 178, 88, 255), (164, 214, 128, 255)), (2.2, .22, (74, 146, 78, 255), (132, 190, 112, 255)), (3.9, .40, (150, 190, 84, 255), (204, 224, 140, 255)), (5.3, .14, (96, 164, 84, 255), (150, 204, 120, 255)))):
    leaf(d, (128 + 256 * (i % 2), 128 + 256 * (i // 2)), a, w, f, v)
im.resize((256, 256), Image.LANCZOS).save(out / "leaves.png")
