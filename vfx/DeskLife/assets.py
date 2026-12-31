"""Painted art for the living desk. Run with: flare bake vfx/DeskLife"""
import math

import numpy as np
from flare.bake import output_dir
from flare.synth import shader
from PIL import Image, ImageDraw, ImageFilter

out = output_dir()

# Falling coffee: a thick, dark, glossy string of glugs. The fat drops are in the outline, so they travel down when the texture runs.
shader.bake_shader("""
fn fatness(y: f32) -> f32 {
    let k = fract(y * 3.0); let i = floor(fract(y) * 3.0);
    let drop = pow(0.5 - 0.5 * cos(TAU * pow(k, 0.72)), 1.3);
    return 0.36 + (0.40 + 0.16 * hash22(vec2f(i, 3.0)).x) * drop;
}
fn shade(uv: vec2f, u: U) -> vec4f {
    let bend = 0.055 * sin(TAU * uv.y) + 0.03 * sin(TAU * 2.0 * uv.y + 1.0);
    let fat = fatness(uv.y);
    let x = (uv.x - 0.5 + bend) * 2.0 / fat;
    let body = 1.0 - smoothstep(0.92, 1.0, abs(x));
    let slope = (fatness(uv.y + 0.01) - fatness(uv.y - 0.01)) * 3.0;
    let n = normalize(vec3f(x, -slope * 0.6, sqrt(clamp(1.0 - x * x, 0.0, 1.0)) + 0.12));
    let l = clamp(dot(n, normalize(vec3f(-0.55, -0.55, 0.62))), 0.0, 1.0);
    var c = mix(vec3f(0.10, 0.035, 0.016), vec3f(0.34, 0.145, 0.055), smoothstep(0.15, 0.85, l));
    c = mix(c, vec3f(0.62, 0.30, 0.11), smoothstep(0.55, 0.92, x) * 0.7);
    let spot = 1.0 - smoothstep(0.07, 0.13, abs(x + 0.46));
    c = mix(c, vec3f(1.0, 0.86, 0.66), spot * smoothstep(0.52, 0.66, fat));
    return vec4f(c, body);
}""", out / "pour.png", size=(256, 1024), seed=6.0, tile_y=True)

# The coffee that has not mixed with the pool yet: an uneven dark patch with a lighter, foamy edge.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = uv - 0.5; let a = atan2(p.y, p.x); let q = vec2f(cos(a), sin(a));
    let edge = 0.36 + 0.10 * (fbm2(q * 1.6 + u.seed, 3) - 0.5) + 0.05 * (fbm2(q * 5.0 + u.seed + 4.0, 3) - 0.5);
    let r = length(p);
    let swirl = fbm2(p * 7.0 + vec2f(sin(r * 16.0), cos(r * 16.0)) * 0.6 + u.seed, 4);
    var c = mix(vec3f(0.15, 0.055, 0.025), vec3f(0.36, 0.17, 0.07), smoothstep(0.35, 0.7, swirl));
    let foam = smoothstep(edge - 0.055, edge - 0.02, r) * smoothstep(0.35, 0.55, swirl + 0.1);
    c = mix(c, vec3f(0.86, 0.62, 0.38), foam * 0.85);
    return vec4f(c, (1.0 - smoothstep(edge - 0.015, edge + 0.01, r)) * 0.94);
}""", out / "stain.png", size=512, seed=9.0)

# Where it lands: a crown of coffee that jumps up, bends outwards and falls apart into drops. Seen from the side.
shader.bake_flipbook("""
fn melt(a: f32, b: f32, k: f32) -> f32 { let h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }
fn limb(p: vec2f, a: vec2f, b: vec2f, ra: f32, rb: f32) -> f32 { let v = b - a; let k = clamp(dot(p - a, v) / max(dot(v, v), 0.0001), 0.0, 1.0); return length(p - a - v * k) - mix(ra, rb, k); }
fn crown(p: vec2f, t: f32, seed: f32, front: f32) -> f32 {
    let up = 4.0 * t * (1.0 - t); let wide = 0.16 + 0.17 * sqrt(t);
    var d = 1.0;
    for (var i = 0; i < 9; i++) {
        let k = f32(i); let r = hash22(vec2f(k * 2.7 + seed, k + 4.0)); let a = (k + 0.7 * (r.x - 0.5)) / 9.0 * TAU;
        if (sin(a) * front < -0.05) { continue; }
        let foot = vec2f(cos(a) * wide, 0.30 + sin(a) * wide * 0.30);
        let tall = up * (0.16 + 0.26 * r.y);
        let tip = foot + vec2f(cos(a) * (0.05 + 0.13 * t), -tall);
        let next = (k + 1.0 + 0.7 * (hash22(vec2f((k + 1.0) * 2.7 + seed, k + 5.0)).x - 0.5)) / 9.0 * TAU;
        d = melt(d, limb(p, foot, tip, 0.036 * (1.1 - t), 0.011), 0.05);
        d = melt(d, length(p - tip) - 0.024 * (0.6 + r.x) * smoothstep(0.1, 0.4, t), 0.02);
        d = melt(d, limb(p, foot + vec2f(0.0, -0.05 * up), vec2f(cos(next) * wide, 0.30 + sin(next) * wide * 0.30 - 0.05 * up), 0.040 * (1.05 - t), 0.040 * (1.05 - t)), 0.05);
        let loose = tip + vec2f(cos(a) * 0.10, -0.07 + 0.30 * t * t) * smoothstep(0.35, 0.9, t);
        d = min(d, length(p - loose) - 0.021 * r.y * smoothstep(0.35, 0.5, t));
    }
    return d;
}
fn paint(d: f32, e: vec2f, back: f32) -> vec4f {
    let n = normalize(vec3f(e, 0.55 + clamp(-d * 14.0, 0.0, 0.8)));
    let l = clamp(dot(n, normalize(vec3f(-0.45, -0.70, 0.55))), 0.0, 1.0);
    var c = mix(vec3f(0.20, 0.08, 0.035), vec3f(0.60, 0.30, 0.11), l) * (1.0 - 0.40 * back);
    c = mix(c, vec3f(1.0, 0.86, 0.62), smoothstep(0.86, 0.96, l) * (1.0 - back));
    return vec4f(c, 1.0 - smoothstep(-0.004, 0.004, d));
}
fn shade(uv: vec2f, t: f32, frame: f32, u: U) -> vec4f {
    let p = vec2f(uv.x - 0.5, uv.y - 0.5 + 0.02); let e = 0.006;
    let b = crown(p, t, u.seed, -1.0); let f = crown(p, t, u.seed + 20.0, 1.0);
    let gb = vec2f(crown(p + vec2f(e, 0.0), t, u.seed, -1.0) - b, crown(p + vec2f(0.0, e), t, u.seed, -1.0) - b) / e;
    let gf = vec2f(crown(p + vec2f(e, 0.0), t, u.seed + 20.0, 1.0) - f, crown(p + vec2f(0.0, e), t, u.seed + 20.0, 1.0) - f) / e;
    let A = paint(b, gb, 1.0); let B = paint(f, gf, 0.0);
    let a = max(A.w, B.w) * (1.0 - smoothstep(0.80, 1.0, t));
    return vec4f(mix(A.xyz, B.xyz, B.w), a * cell_edge_mask(uv, 0.02));
}""", out / "crown.png", size=1024, grid=4, seed=5.0)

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

# A heart drawn by the steam itself: one ribbon climbs from the rim, splits, meets again in the notch, holds and frays away.
shader.bake_flipbook("""
fn at(k: f32) -> vec2f { let s = k * PI; return vec2f(0.0205 * 16.0 * pow(sin(s), 3.0), -0.0205 * (13.0 * cos(s) - 5.0 * cos(2.0 * s) - 2.0 * cos(3.0 * s) - cos(4.0 * s))); }
fn shade(uv: vec2f, t: f32, frame: f32, u: U) -> vec4f {
    let gone = smoothstep(0.60, 1.0, t); let grown = smoothstep(0.0, 0.34, t) * 1.12;
    let n = vec2f(fbm2(uv * 4.0 + u.seed + t * 0.8, 4), fbm2(uv * 4.0 + 8.0 - t * 0.7, 4)) - 0.5;
    var p = uv - vec2f(0.5, 0.46) + n * (0.05 + 0.26 * gone) + vec2f(0.05, 0.03) * gone; p /= 0.96 + 0.12 * t;
    let q = vec2f(abs(p.x), p.y);
    var best = 9.0; var along = 0.0;
    for (var i = 0; i <= 110; i++) {                             // 1 is the foot of the heart, 0 the notch
        let k = f32(i) / 110.0; let d = length(q - at(k));
        if (d < best) { best = d; along = 1.0 - k; }
    }
    let tail = vec2f(0.035 * sin(p.y * 22.0 + t * 3.0), 0.0); let low = p.y - 0.33;   // the wisp it hangs from
    let stem = length(vec2f(p.x - tail.x, max(-low, max(low - 0.17, 0.0))));
    let wide = 0.034 + 0.030 * sin(along * 7.0 + 1.0 + u.seed) * 0.6 + 0.020 * fbm2(uv * 6.0, 3) + 0.03 * gone;
    let threads = 0.06 + 1.25 * fbm2(vec2f(along * 6.0 + t, best * 60.0 + along * 5.0) + u.seed, 4);
    let line = (1.0 - smoothstep(wide * 0.35, wide * 1.35, best)) * (1.0 - smoothstep(grown - 0.10, grown, along));
    let haze = exp(-best * best * 260.0) * 0.30 * smoothstep(0.1, 0.4, t);
    let root = (1.0 - smoothstep(0.010, 0.050, stem)) * 0.75 * (1.0 - gone);
    let tear = smoothstep(gone * 1.05 - 0.15, gone * 1.05 + 0.06, fbm2(uv * 7.0 + 3.0, 4) + 0.16);
    let a = clamp((max(line, root) * threads + haze) * tear, 0.0, 1.0) * smoothstep(0.0, 0.05, t);
    return vec4f(mix(vec3f(1.0, 0.80, 0.84), vec3f(1.0, 0.98, 0.96), clamp(line * threads, 0.0, 1.0)), a * cell_edge_mask(uv, 0.03));
}""", out / "heart.png", size=1024, grid=4, seed=3.0)

# Light curtain: dense at the floor, thin bright threads above, sharp lower lip.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let h = uv.x;
    let thread = smoothstep(0.52, 0.86, tile_noise2(vec2f(0.0, uv.y), vec2f(1.0, 34.0), u.seed));
    let reach = 0.62 + 0.38 * tile_noise2(vec2f(0.3, uv.y), vec2f(1.0, 7.0), u.seed + 4.0);
    let fall = pow(clamp(1.0 - h / reach, 0.0, 1.0), 0.9); let lip = 1.0 - smoothstep(0.0, 0.05, h);
    let scan = 0.85 + 0.15 * sin(h * 90.0);
    let a = clamp(fall * (0.42 + 0.58 * thread) * scan + lip * 0.9, 0.0, 1.0);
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
rgb = np.stack([np.clip(v + (s - v) * shine, 0, 255) for v, s in ((122, 255), (60, 226), (26, 176))], -1)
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


def flake(d, n):
    for w, c in ((.13, (150, 190, 240, 255)), (.075, W)):
        for k in range(6):
            a = math.pi / 3 * k + .2
            ray = lambda x, y: (n / 2 + n * .44 * (x * math.cos(a) - y * math.sin(a)), n / 2 + n * .44 * (x * math.sin(a) + y * math.cos(a)))
            d.line([ray(0, 0), ray(.9, 0)], fill=c, width=int(n * w))
            for x, long in ((.36, .30), (.62, .20)):
                for s in (-1, 1):
                    d.line([ray(x, 0), ray(x + long * .7, s * long)], fill=c, width=int(n * w * .8))


picture("flake", flake)


def gear(name, teeth, light, body, shade):
    """A flat cog of light: clear teeth, a real hole, open windows between the spokes and a dark line around it. One tooth points right."""
    n, mid = 1536, 768
    pitch = n * .40                                                             # where the teeth of two cogs meet. effect.luau counts on .40
    deep = 2 * math.pi * pitch / teeth * .25
    def cog(grow):
        pts = []
        for i in range(teeth):
            for at, r in ((-.31, -1.15), (-.16, 1), (.16, 1), (.31, -1.15)):     # root, tip, tip, root
                a = 2 * math.pi * (i + at) / teeth
                side = grow / pitch * (1 if at > 0 else -1)
                pts.append((mid + (pitch + r * deep + grow) * math.cos(a + side), mid + (pitch + r * deep + grow) * math.sin(a + side)))
        return pts
    ring = lambda r: (mid - r, mid - r, mid + r, mid + r)
    im = Image.new("RGBA", (n, n), shade + (0,))
    d = ImageDraw.Draw(im)
    root = pitch - 1.15 * deep
    d.polygon(cog(16), fill=shade + (235,))
    d.polygon(cog(0), fill=light + (255,))
    d.polygon(cog(-20), fill=body + (255,))
    d.ellipse(ring(root * .86), fill=light + (255,)), d.ellipse(ring(root * .81), fill=shade + (235,)), d.ellipse(ring(root * .76), fill=shade + (70,))
    for i in range(4):                                                          # spokes
        a = math.pi / 2 * i + math.pi / 4
        end = (mid + root * .87 * math.cos(a), mid + root * .87 * math.sin(a))
        d.line([(mid, mid), end], fill=shade + (235,), width=int(root * .30)), d.line([(mid, mid), end], fill=body + (255,), width=int(root * .22))
    d.ellipse(ring(root * .42), fill=light + (255,)), d.ellipse(ring(root * .37), fill=body + (255,)), d.ellipse(ring(root * .22), fill=shade + (235,)), d.ellipse(ring(root * .17), fill=shade + (0,))
    im.resize((512, 512), Image.LANCZOS).save(out / f"{name}.png")


gear("cogbig", 12, (222, 250, 255), (52, 178, 232), (12, 24, 58))
gear("cogsmall", 8, (255, 240, 196), (255, 164, 44), (58, 24, 12))
