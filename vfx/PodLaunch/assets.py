"""Painted fire, smoke and light for the pod launch. Run with: flare bake vfx/PodLaunch"""
import math
import pathlib
import runpy

from flare.bake import output_dir
from flare.synth import gasfire as gf
from flare.synth import shader
from PIL import Image, ImageDraw

billow = runpy.run_path(str(pathlib.Path(__file__).with_name("billow.py")))["billow"]

out = output_dir()
FIRE = gf.heat("#7A1E12", "#F2541B", "#FFB52E", "#FFF3B8")
gf.bake("gush", out / "jet.png", seed=4, ramp=FIRE)
gf.bake("fireball", out / "ignite.png", seed=9, ramp=FIRE)

# Thick smoke: many round heaps that swell and thin out. White, so emitters can tint it.
billow(out / "smoke.png", seed=4.0)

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


def sheet(name, cells, S=256, K=4):
    """Four drawings on one sheet. The empty pixels carry the colour of the nearest edge, so there is no dark halo."""
    im = Image.new("RGBA", (S * 2, S * 2))
    for i, draw in enumerate(cells):
        c = Image.new("RGBA", (S * K, S * K), (232, 214, 184, 0))
        draw(ImageDraw.Draw(c), S * K)
        im.paste(c.resize((S, S), Image.LANCZOS), (S * (i % 2), S * (i // 2)))
    im.save(out / f"{name}.png")


def turned(pts, a, n):
    a = math.radians(a)
    return [(n / 2 + (x * math.cos(a) - y * math.sin(a)) * n * .46, n / 2 + (x * math.sin(a) + y * math.cos(a)) * n * .46) for x, y in pts]


def paper(bend, a, lines):
    """A sheet caught by the wind, its lower half in shadow."""
    def draw(d, n):
        u = [i / 20 for i in range(21)]
        top = [(-.80 + 1.5 * k, -.50 + bend * math.sin(k * 3.1)) for k in u]
        low = [(x + .16, y + .92 - bend * .7 * math.sin(k * 3.1 + .6)) for (x, y), k in zip(top, u)]
        mix = lambda v: [(p[0] + (q[0] - p[0]) * v, p[1] + (q[1] - p[1]) * v) for p, q in zip(top, low)]
        d.polygon(turned(top + low[::-1], a, n), fill=(255, 250, 236, 255))
        d.polygon(turned(mix(.66) + low[::-1], a, n), fill=(226, 206, 200, 255))
        for v in lines:
            d.line(turned(mix(v)[3:17], a, n), fill=(120, 150, 190, 255), width=n // 46)
    return draw


def pencil(d, n):
    for pts, c in (([(-.82, -.12), (.52, -.12), (.52, .12), (-.82, .12)], (250, 184, 48, 255)), ([(-.82, .02), (.52, .02), (.52, .12), (-.82, .12)], (222, 138, 34, 255)), ([(-.98, -.12), (-.82, -.12), (-.82, .12), (-.98, .12)], (240, 116, 124, 255)),
                   ([(.52, -.12), (.94, 0), (.52, .12)], (248, 214, 168, 255)), ([(.80, -.04), (.94, 0), (.80, .04)], (44, 36, 52, 255))):
        d.polygon(turned(pts, -28, n), fill=c)


sheet("papers", [paper(.16, -14, (.2, .34, .48)), paper(-.22, 24, (.24, .4)), paper(.30, 62, (.2, .36, .52)), pencil])

# Where the flame stood: a burnt patch with a pale middle and licks of soot that all reach a different distance.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = (uv - 0.5) * 2.0; let r = length(p); let a = atan2(p.y, p.x); let d = vec2f(cos(a), sin(a));
    let reach = 0.40 + 0.42 * fbm2(d * 2.6 + u.seed, 4) + 0.30 * pow(ridged_fbm2(d * 6.0 + u.seed, 3), 3.0);
    let soot = 1.0 - smoothstep(reach * 0.45, reach, r + 0.12 * (fbm2(p * 6.0, 4) - 0.5));
    let bare = (1.0 - smoothstep(0.04, 0.26, r)) * 0.45;
    return vec4f(mix(vec3f(0.09, 0.05, 0.07), vec3f(0.30, 0.16, 0.10), smoothstep(0.35, 0.8, r / reach)), clamp(soot * (0.90 - bare), 0.0, 1.0) * smoothstep(1.0, 0.9, r));
}""", out / "scorch.png", size=(256, 256), seed=3.0)

# Three short dashes over something that is about to burst.
im = Image.new("RGBA", (1024, 1024), (255, 240, 176, 0))
d = ImageDraw.Draw(im)
for a, near, far, w in ((-34, .40, .74, .062), (-3, .44, .92, .072), (29, .40, .68, .056)):
    t = math.radians(a)
    p = lambda r, s: (512 + 512 * (r * math.sin(t) + s * math.cos(t)), 1000 - 900 * (r * math.cos(t) - s * math.sin(t)))
    d.polygon([p(near, -w * .22), p(far, -w), p(far + .03, 0), p(far, w), p(near, w * .22)], fill=(255, 240, 176, 255))
im.resize((256, 256), Image.LANCZOS).save(out / "strain.png")
