"""Painted art for the five capsule launches. Run with: flare bake vfx/CapsuleLaunch"""
import math
import pathlib
import runpy

import numpy as np
from flare.bake import output_dir
from flare.synth import shader
from PIL import Image, ImageDraw, ImageFilter, ImageFont

# fire, smoke, torn flame, glint, papers and the burnt patch are shared with the first launch effect
runpy.run_path(str(pathlib.Path(__file__).resolve().parents[1] / "PodLaunch/assets.py"))
out = output_dir()
S, K = 256, 4                                  # cell size and supersampling
INK = (38, 28, 52, 255)


def cell(draw):
    im = Image.new("RGBA", (S * K, S * K), (0, 0, 0, 0))
    draw(ImageDraw.Draw(im), S * K / 2)
    return im.resize((S, S), Image.LANCZOS)


def sheet(name, cells):
    im = Image.new("RGBA", (S * 2, S * 2), (0, 0, 0, 0))
    for i, c in enumerate(cells):
        im.paste(c, (S * (i % 2), S * (i // 2)))
    a = np.asarray(im).copy()                  # keep edge colour in the empty pixels, so there is no dark halo
    soft = np.asarray(im.filter(ImageFilter.GaussianBlur(5))).astype(float)
    rgb = np.where(a[..., 3:] > 8, a[..., :3], np.clip(soft[..., :3] * 255 / np.maximum(soft[..., 3:], 1), 0, 255))
    a[..., :3] = rgb
    Image.fromarray(a).save(out / f"{name}.png")


def spin(pts, a, s, c):
    a = math.radians(a)
    return [(c + (x * math.cos(a) - y * math.sin(a)) * s, c + (x * math.sin(a) + y * math.cos(a)) * s) for x, y in pts]


def blob(n, r, wob, phase=0, sx=1, sy=1):
    return [((r + wob * math.sin(3 * t + phase) + wob * .6 * math.sin(5 * t - phase)) * math.cos(t) * sx, (r + wob * math.sin(3 * t + phase) + wob * .6 * math.sin(5 * t - phase)) * math.sin(t) * sy) for t in [2 * math.pi * i / n for i in range(n)]]


def shape(pts, fill, edge=INK, w=.05, a=0):
    def draw(d, c):
        q = spin(pts, a, c * .86, c)
        d.polygon(q, fill=fill), d.line(q + q[:2], fill=edge, width=int(c * w * 2), joint="curve")
    return draw


def layers(*fns):
    def draw(d, c):
        for f in fns:
            f(d, c)
    return cell(draw)


def staple(a, bend):
    def draw(d, c):
        pts = spin([(-.62, .5), (-.6, -.34), (.6, -.34 + bend), (.62 + bend, .52)], a, c * .86, c)
        d.line(pts, fill=INK, width=int(c * .34), joint="curve"), d.line(pts, fill=(196, 206, 224, 255), width=int(c * .2), joint="curve")
        hi = spin([(-.5, -.38), (.42, -.38 + bend)], a, c * .86, c)
        d.line(hi, fill=(255, 255, 255, 255), width=int(c * .06))
    return cell(draw)


def number(t, a, fill):
    font = ImageFont.truetype("ariblk.ttf", int(S * K * (.62 if len(t) < 2 else .46)))
    im = Image.new("RGBA", (S * K, S * K), (0, 0, 0, 0))
    ImageDraw.Draw(im).text((S * K / 2, S * K / 2), t, font=font, fill=fill, anchor="mm", stroke_width=int(S * K * .045), stroke_fill=INK)
    return im.rotate(a, Image.BICUBIC).resize((S, S), Image.LANCZOS)


def flake(arms, side, a):
    def draw(d, c):
        for w, col in ((.15, (120, 176, 235, 255)), (.08, (255, 255, 255, 255))):
            for k in range(arms):
                t = a + 360 / arms * k
                d.line(spin([(0, 0), (.86, 0)], t, c * .9, c), fill=col, width=int(c * w))
                for x, L in side:
                    for s in (-1, 1):
                        d.line(spin([(x, 0), (x + L * .7, s * L)], t, c * .9, c), fill=col, width=int(c * w))
    return cell(draw)


def curl(a, turns, width):
    """A strip of clear tape seen from the side, bright along the edges."""
    def draw(d, c):
        n = 60
        line = [((.72 - .52 * i / n) * math.cos(turns * 2 * math.pi * i / n), (.72 - .52 * i / n) * math.sin(turns * 2 * math.pi * i / n) * .8) for i in range(n + 1)]
        q = spin(line, a, c * .9, c)
        d.line(q, fill=(214, 186, 132, 255), width=int(c * width * 1.35), joint="curve"), d.line(q, fill=(255, 246, 220, 255), width=int(c * width), joint="curve")
        d.line(q[4:26], fill=(255, 255, 255, 255), width=int(c * width * .3), joint="curve")
    return cell(draw)


sheet("staples", [staple(12, 0), staple(-38, .1), staple(100, -.06), staple(64, .16)])
sheet("numbers", [number("12", 10, (255, 248, 226, 255)), number("3", -16, (255, 214, 92, 255)), number("6", 22, (255, 112, 92, 255)), number("9", -8, (126, 226, 255, 255))])
sheet("food", [
    layers(shape(blob(40, .74, .09, 1), (122, 205, 84, 255)), shape([(-.5, .02), (.5, -.04), (.5, .05), (-.5, .1)], (196, 240, 142, 255), (196, 240, 142, 255), .01, 24)),
    layers(shape(blob(40, .74, .015), (232, 66, 54, 255)), shape(blob(30, .55, .02), (255, 128, 104, 255), (255, 128, 104, 255), .01), *[shape([(x + .32 * math.cos(t) , y + .32 * math.sin(t)) for x, y in blob(14, .1, .01, 0, 1.5, 1)], (255, 224, 150, 255), (255, 224, 150, 255), .005) for t in (0.4, 2.5, 4.6)]),
    layers(shape(blob(24, .5, .1, 2, 1.2, .9), (224, 160, 86, 255)), shape(blob(24, .3, .06, 1, 1.2, .8), (246, 200, 132, 255), (246, 200, 132, 255), .01)),
    layers(shape([(-.8, .4), (.8, .5), (.55, -.55), (-.1, -.3)], (255, 206, 72, 255)), *[shape([(x + a, y + b) for x, y in blob(14, .1, .01)], (232, 160, 40, 255), (232, 160, 40, 255), .005) for a, b in ((-.25, .2), (.3, .1), (.36, -.25))]),
])
sheet("flakes", [flake(6, ((.4, .24), (.62, .18)), 8), flake(6, ((.34, .34),), 20), flake(6, ((.3, .14), (.5, .2), (.7, .12)), 0), flake(5, ((.45, .28),), 14)])
sheet("curls", [curl(10, 1.5, .24), curl(80, .8, .3), curl(200, 1.1, .2), curl(300, .55, .34)])



def splinter(a, w, bite):
    def draw(d, c):
        pts = [(-.86, .04), (-.5, -w), (.1, -w * .8), (.5, -w * .5 - bite), (.92, -.02), (.42, w * .5), (.2, w * .3), (-.1, w), (-.6, w * .7)]
        d.polygon(spin(pts, a, c * .92, c), fill=(186, 112, 58, 255)), d.polygon(spin([(x, y * .55 - w * .30) for x, y in pts], a, c * .92, c), fill=(238, 178, 108, 255))
        d.line(spin([(-.6, w * .25), (.5, w * .05)], a, c * .92, c), fill=(140, 76, 40, 255), width=int(c * .025))
    return cell(draw)


sheet("splinters", [splinter(20, .16, .1), splinter(-55, .10, .04), splinter(95, .22, .02), splinter(-15, .13, .16)])

# A torn sound arc: three broken strokes of different weight, open at the ends.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = (uv - vec2f(0.12, 0.5)) * vec2f(1.0, 1.0); let r = length(p); let a = atan2(p.y, p.x);
    let rough = (fbm2(vec2f(a * 3.0, r * 5.0) + u.seed, 4) - 0.5);
    var k = 0.0;
    for (var i = 0; i < 3; i++) {
        let f = f32(i); let R = 0.34 + 0.22 * f; let w = 0.045 - 0.010 * f;
        let reach = 0.95 - 0.16 * f + rough * 0.5; let gap = smoothstep(0.02, 0.07, abs(a - 0.35 + 0.5 * f));
        k = max(k, (1.0 - smoothstep(w * 0.55, w, abs(r - R + rough * 0.05))) * (1.0 - smoothstep(reach - 0.22, reach, abs(a))) * gap * (1.0 - 0.2 * f));
    }
    return vec4f(mix(vec3f(1.0, 0.80, 0.34), vec3f(1.0, 0.98, 0.88), k), k);
}""", out / "ring.png", size=(256, 256), seed=3.0)

# Clear tape: milky body, two bright cut edges, soft bubbles and diagonal gloss. Length runs down the image.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let edge = abs(uv.x - 0.5) * 2.0; let lip = smoothstep(0.86, 0.95, edge) * (1.0 - smoothstep(0.97, 1.0, edge));
    let gloss = smoothstep(0.62, 0.78, tile_fbm2(vec2f(uv.x * 0.6 + uv.y, uv.y), vec2f(3.0, 4.0), 4, u.seed));
    let bubble = smoothstep(0.80, 0.86, 1.0 - tile_voronoi2(uv, vec2f(4.0, 9.0), u.seed).x) * 0.35;
    let body = 1.0 - smoothstep(0.96, 1.0, edge);
    let c = mix(vec3f(0.93, 0.84, 0.64), vec3f(1.0, 0.99, 0.94), clamp(lip + gloss * 0.8 + bubble, 0.0, 1.0));
    return vec4f(c, body * clamp(0.50 + 0.45 * lip + 0.35 * gloss + bubble, 0.0, 1.0));
}""", out / "ribbon.png", size=(256, 1024), seed=2.0, tile_y=True)
