"""The universe outside the capsule's window: three skies of six faces each, and three planets. Run `flare bake vfx/SpaceSky`.

Every pixel is worked out from the direction it is seen in, so the six faces meet without a seam and there is no edge to look past.
"""
from flare.bake import output_dir
from flare.synth import shader

out = output_dir()

# How Studio hangs the faces, tried out with labelled pictures: Ft is -Z, Lf is +X, Up has +X at the top of the picture.
FACES = dict(Ft="vec3f(a, b, -1.0)", Lf="vec3f(1.0, b, a)", Bk="vec3f(-a, b, 1.0)", Rt="vec3f(-1.0, b, -a)", Up="vec3f(b, 1.0, -a)", Dn="vec3f(-b, -1.0, -a)")

SKY = """
fn cell(c: vec3f, k: f32) -> f32 { return hash31(c * 1.731 + vec3f(k * 17.3, k * 5.1, k * 9.7 + u_seed)); }

// Stars live in little boxes on a shell, so none is ever cut by the edge of a face.
fn stars(d: vec3f, n: f32, size: f32, share: f32, k: f32) -> vec3f {
    let base = floor(d * n);
    var light = vec3f(0.0);
    for (var i = -1; i <= 1; i++) { for (var j = -1; j <= 1; j++) { for (var l = -1; l <= 1; l++) {
        let c = base + vec3f(f32(i), f32(j), f32(l));
        if (cell(c, k) > share) { continue; }
        let at = c + vec3f(cell(c, k + 1.0), cell(c, k + 2.0), cell(c, k + 3.0));
        if (abs(length(at) - n) > 0.5) { continue; }
        let far = distance(d, normalize(at));
        let b = 0.12 + pow(cell(c, k + 4.0), 5.0);
        let warm = cell(c, k + 5.0);
        let tint = mix(vec3f(0.62, 0.78, 1.0), vec3f(1.0, 0.82, 0.6), smoothstep(0.45, 0.95, warm));
        light += mix(tint, vec3f(1.0), 0.35) * b * exp(-far * far / (size * size));
    }}}
    return light;
}

// A few near stars with a glow and four points.
fn beacons(d: vec3f) -> vec3f {
    var light = vec3f(0.0);
    for (var i = 0; i < 26; i++) {
        let f = f32(i);
        let z = hash21(vec2f(f, u_seed + 3.0)) * 2.0 - 1.0;
        let t = hash21(vec2f(f, u_seed + 4.0)) * TAU;
        let s = vec3f(sqrt(1.0 - z * z) * cos(t), z, sqrt(1.0 - z * z) * sin(t));
        let side = normalize(cross(s, vec3f(0.0, 1.0, 0.02)));
        let up = cross(side, s);
        if (dot(d, s) < 0.9) { continue; }
        let p = vec2f(dot(d, side), dot(d, up));
        let r = length(p);
        let b = 0.35 + 0.65 * hash21(vec2f(f, u_seed + 5.0));
        let ray = exp(-abs(p.x) / 0.0011) * exp(-abs(p.y) / (0.018 * b)) + exp(-abs(p.y) / 0.0011) * exp(-abs(p.x) / (0.018 * b));
        let tint = mix(vec3f(0.6, 0.8, 1.0), vec3f(1.0, 0.75, 0.55), step(0.6, hash21(vec2f(f, u_seed + 6.0))));
        light += (vec3f(1.0) * exp(-r * r / 0.0000085) + tint * (0.65 * ray + 0.16 * exp(-r / 0.012))) * b;
    }
    return light;
}

struct Gas { thick: f32, core: f32, dust: f32, hue: f32 }
fn gas(d: vec3f, scale: f32) -> Gas {
    let q = d * scale + vec3f(u_seed * 3.1, 7.0, 2.0);
    let w = vec3f(fbm3(q, 5), fbm3(q + 5.2, 5), fbm3(q + 9.7, 5)) - 0.5;
    let f = fbm3(q + 2.6 * w, 8);
    let g = 1.0 - abs(2.0 * fbm3(q * 1.7 + 3.4 * w.yzx + 4.0, 8) - 1.0);
    let lanes = fbm3(q * 1.3 + 2.0 * w.zxy + 11.0, 8);
    return Gas(smoothstep(0.36, 0.78, f), pow(g, 7.0) * smoothstep(0.42, 0.72, f), smoothstep(0.52, 0.7, lanes), fbm3(q * 0.7 + 20.0, 4));
}

fn band(d: vec3f, normal: vec3f, wide: f32) -> f32 { let h = dot(d, normalize(normal)); return exp(-h * h / (wide * wide)); }

fn finishing(c: vec3f, uv: vec2f) -> vec4f {
    let soft = vec3f(1.0) - exp(-c * 1.35);
    return vec4f(clamp(soft + (hash21(uv * 4096.0) - 0.5) / 160.0, vec3f(0.0), vec3f(1.0)), 1.0);
}
"""

TEAL = """
fn space(d: vec3f) -> vec3f {
    let g = gas(d, 1.55);
    let b = band(d, vec3f(0.35, 0.8, 0.28), 0.5);
    var c = mix(vec3f(0.004, 0.010, 0.028), vec3f(0.010, 0.030, 0.062), b);
    let cool = mix(vec3f(0.02, 0.22, 0.42), vec3f(0.05, 0.55, 0.52), smoothstep(0.35, 0.65, g.hue));
    let warm = vec3f(1.0, 0.52, 0.22);
    c += cool * g.thick * (0.10 + 0.95 * b);
    c += mix(vec3f(0.35, 0.95, 0.95), warm, smoothstep(0.42, 0.6, g.hue)) * g.core * (0.10 + 1.3 * b);
    c += warm * 0.34 * pow(max(0.0, dot(d, normalize(vec3f(0.42, 0.30, -1.0)))), 40.0) * (0.35 + g.thick);
    c *= 1.0 - 0.72 * g.dust * b;
    let clear = 1.0 - 0.55 * g.dust * b;
    return c + (stars(d, 60.0, 0.00125, 0.5, 0.0) * 0.8 + stars(d, 26.0, 0.0017, 0.35, 9.0) * 1.3) * clear + stars(d, 110.0, 0.001, 0.75, 20.0) * (0.12 + 0.6 * b) * clear + beacons(d);
}
"""

VIOLET = """
fn galaxy(d: vec3f) -> vec3f {
    let s = normalize(vec3f(-0.34, 0.26, -1.0));
    if (dot(d, s) < 0.8) { return vec3f(0.0); }
    let side = normalize(cross(s, vec3f(0.35, 1.0, 0.0)));
    let p = vec2f(dot(d, side), dot(d, cross(side, s)) / 0.42) / 1.7;
    let r = length(p) + 0.0001;
    let turn = atan2(p.y, p.x) - 2.7 * log(r + 0.01);
    let rough = fbm3(vec3f(p * 26.0, 3.0), 6);
    let arm = pow(0.5 + 0.5 * cos(2.0 * turn + 2.2 * (rough - 0.5)), 2.2);
    let fall = exp(-r / 0.085);
    let knots = pow(rough, 3.0) * 3.2;
    return mix(vec3f(0.45, 0.6, 1.0), vec3f(1.0, 0.62, 0.8), smoothstep(0.35, 0.7, rough)) * arm * fall * (0.35 + knots) * 1.5
        + vec3f(1.0, 0.85, 0.66) * (1.5 * exp(-r / 0.018) + 0.35 * exp(-r / 0.05));
}
fn space(d: vec3f) -> vec3f {
    let g = gas(d, 1.35);
    let b = band(d, vec3f(-0.3, 0.8, 0.12), 0.55);
    var c = mix(vec3f(0.010, 0.006, 0.028), vec3f(0.032, 0.014, 0.070), b);
    c += mix(vec3f(0.24, 0.08, 0.55), vec3f(0.72, 0.10, 0.45), smoothstep(0.38, 0.62, g.hue)) * g.thick * (0.10 + 0.85 * b);
    c += mix(vec3f(0.55, 0.55, 1.0), vec3f(1.0, 0.45, 0.62), smoothstep(0.4, 0.62, g.hue)) * g.core * (0.08 + 1.15 * b);
    c *= 1.0 - 0.75 * g.dust * b;
    let clear = 1.0 - 0.55 * g.dust * b;
    return c + galaxy(d) + (stars(d, 60.0, 0.00125, 0.5, 0.0) * 0.8 + stars(d, 26.0, 0.0017, 0.3, 9.0) * 1.2) * clear + stars(d, 110.0, 0.001, 0.75, 20.0) * (0.12 + 0.55 * b) * clear + beacons(d);
}
"""

# The hole bends everything behind it: the sky is looked up in a direction pushed away from its middle.
HOLE = """
fn far_sky(d: vec3f) -> vec3f {
    let g = gas(d, 1.7);
    let b = band(d, vec3f(0.2, 0.9, 0.3), 0.6);
    var c = mix(vec3f(0.012, 0.004, 0.006), vec3f(0.034, 0.010, 0.010), b);
    c += mix(vec3f(0.42, 0.05, 0.04), vec3f(0.55, 0.22, 0.05), smoothstep(0.4, 0.62, g.hue)) * g.thick * (0.08 + 0.55 * b);
    c += vec3f(1.0, 0.45, 0.2) * g.core * (0.05 + 0.7 * b);
    c *= 1.0 - 0.8 * g.dust;
    return c + (stars(d, 60.0, 0.00125, 0.42, 0.0) * 0.7 + stars(d, 26.0, 0.0017, 0.28, 9.0) * 1.1) * (1.0 - 0.6 * g.dust * b) + beacons(d) * 0.8;
}
fn space(d: vec3f) -> vec3f {
    let s = normalize(vec3f(0.24, 0.30, -1.0));
    if (dot(d, s) < 0.2) { return far_sky(d); }
    let side = normalize(cross(s, vec3f(-0.24, 1.0, 0.0)));
    let up = cross(side, s);
    let p = vec2f(dot(d, side), dot(d, up));
    let th = max(0.0005, acos(clamp(dot(d, s), -1.0, 1.0)));
    let R = 0.125;
    let bent = th - 0.021 / th;
    let dir = normalize(p);
    var c = far_sky(normalize(s * cos(bent) + (side * dir.x + up * dir.y) * sin(bent))) * smoothstep(R, R * 1.25, th);
    let hot = vec3f(1.0, 0.86, 0.66);
    let ember = vec3f(1.0, 0.34, 0.07);
    let beam = 1.0 + 0.75 * clamp(-p.x / 0.3, -1.0, 1.0); // the side that turns towards us is brighter
    let grain = fbm3(vec3f(th * 90.0, atan2(p.y, p.x) * 1.2, 2.0), 5);
    let halo = smoothstep(R * 0.98, R * 1.08, th) * exp(-(th - R * 1.05) / 0.03) * (0.45 + 0.9 * grain);
    c += mix(ember, hot, exp(-(th - R) / 0.02)) * halo * 1.9 * beam;
    c += hot * 1.6 * exp(-pow((th - R * 1.02) / 0.0026, 2.0));
    let flat_ = length(vec2f(p.x, p.y * 7.5));
    let streak = fbm3(vec3f(flat_ * 60.0, atan2(p.y * 7.5, p.x) * 1.4, 8.0), 6);
    let disc = smoothstep(R * 1.12, R * 1.35, flat_) * exp(-(flat_ - R * 1.2) / 0.13) * (0.25 + 1.5 * streak * streak * 1.6);
    let front = select(smoothstep(R * 0.98, R * 1.06, th), 1.0, p.y < 0.0);
    c += mix(ember, hot, exp(-(flat_ - R * 1.2) / 0.07)) * disc * front * 2.6 * beam;
    return c + ember * 0.16 * exp(-th / 0.22);
}
"""

for name, body, seed in (("Teal", TEAL, 2.0), ("Violet", VIOLET, 6.0), ("Hole", HOLE, 11.0)):
    for face, ray in FACES.items():
        code = SKY.replace("u_seed", f"{seed}") + body + f"""
fn shade(uv: vec2f, u: U) -> vec4f {{
    var c = vec3f(0.0);
    for (var i = 0; i < 4; i++) {{ // four looks per pixel, or the small stars break up
        let o = (vec2f(f32(i % 2), f32(i / 2)) - 0.5) * 0.5 / u.res;
        let a = (uv.x + o.x) * 2.0 - 1.0;
        let b = 1.0 - (uv.y + o.y) * 2.0;
        c += space(normalize({ray}));
    }}
    return finishing(c * 0.25, uv + {len(ray)}.0);
}}"""
        shader.bake_shader(code, out / f"{name}{face}.png", size=1024, dilate_alpha=False)

# Planets: a ball lit from the upper left, a thin air rim, and rings for the first.
PLANET = """
fn ball(p: vec2f, R: f32) -> vec4f { let q = p / R; let r2 = dot(q, q); return vec4f(q, sqrt(max(0.0, 1.0 - r2)), r2); }
fn shade(uv: vec2f, u: U) -> vec4f {
    let p = vec2f(uv.x * 2.0 - 1.0, 1.0 - uv.y * 2.0);
    let R = RADIUS;
    let b = ball(p, R);
    let n = b.xyz;
    let sun = normalize(vec3f(-0.62, 0.48, 0.42));
    let lit = smoothstep(-0.12, 0.75, dot(n, sun));
    let edge = 1.0 - smoothstep(1.0 - 0.012 / R, 1.0 + 0.004 / R, sqrt(b.w));
    SURFACE
    let rim = pow(1.0 - n.z, 3.0) * lit;
    var c = land * (0.02 + 1.05 * lit) + AIR * rim * 0.9 + shine;
    var a = edge;
    let far = sqrt(b.w) - 1.0;
    let halo = exp(-max(0.0, far) / 0.045) * smoothstep(-0.35, 0.8, dot(normalize(vec3f(p, 0.001)), sun)) * 0.55 * (1.0 - edge);
    c = mix(AIR * smoothstep(-0.4, 0.5, dot(normalize(vec3f(p, 0.001)), sun)), c, edge);
    a = max(a, halo);
    RINGS
    return vec4f(clamp(c, vec3f(0.0), vec3f(1.0)), clamp(a, 0.0, 1.0) * (1.0 - smoothstep(0.96, 1.0, max(abs(p.x), abs(p.y)))));
}
"""
GIANT = """
    let tilt = rot2(0.34) * n.xy;
    let bend = fbm3(vec3f(tilt.x * 2.2, tilt.y * 5.0, n.z * 2.0), 6) - 0.5;
    let y = tilt.y + 0.10 * bend;
    let bands = fbm3(vec3f(3.0, y * 9.0, 1.0), 4);
    let fine = fbm3(vec3f(tilt.x * 3.0 + bend * 4.0, y * 34.0, n.z), 5);
    var land = mix(vec3f(0.42, 0.20, 0.10), vec3f(0.95, 0.70, 0.42), smoothstep(0.25, 0.75, bands * 0.75 + fine * 0.3));
    land = mix(land, vec3f(0.98, 0.90, 0.74), smoothstep(0.6, 0.82, fine) * 0.6);
    let eye = length((tilt - vec2f(0.22, -0.30)) * vec2f(1.0, 1.9));
    land = mix(land, vec3f(0.72, 0.24, 0.12), exp(-eye * eye / 0.016));
    let shine = vec3f(0.0);
"""
RINGS = """
    let q = rot2(0.34) * p;
    let rr = length(vec2f(q.x, q.y / 0.20)) / R;
    let groove = fbm3(vec3f(rr * 26.0, 0.5, 0.5), 5);
    var ring = smoothstep(1.28, 1.34, rr) * (1.0 - smoothstep(2.18, 2.26, rr)) * (0.30 + 0.9 * groove) * (1.0 - 0.85 * exp(-pow((rr - 1.86) / 0.035, 2.0)));
    let shadow = 1.0 - 0.85 * smoothstep(0.35, 0.0, abs(q.y / R - 0.0) ) * step(0.0, q.x) * (1.0 - smoothstep(1.2, 1.9, rr));
    ring *= select(1.0 - edge, 1.0, q.y < 0.0);
    let dust = mix(vec3f(0.55, 0.40, 0.28), vec3f(1.0, 0.90, 0.74), groove) * shadow;
    c = mix(c, dust, clamp(ring, 0.0, 1.0) * 0.92);
    a = max(a, ring * 0.92);
"""
ICE = """
    let q3 = n * 1.7 + vec3f(4.0, 1.0, 0.0);
    let w = fbm3(q3 * 1.4, 5) - 0.5;
    let shore = fbm3(q3 + 1.4 * w, 8);
    let land0 = mix(vec3f(0.05, 0.16, 0.36), vec3f(0.62, 0.74, 0.86), smoothstep(0.49, 0.56, shore));
    let cloud = smoothstep(0.50, 0.72, fbm3(vec3f(n.x * 2.0 + w * 3.0, n.y * 5.0, n.z * 2.0) + 9.0, 7));
    let land = mix(land0, vec3f(0.95, 0.97, 1.0), cloud * 0.85);
    let shine = vec3f(0.5, 0.65, 0.9) * pow(max(0.0, dot(n, normalize(sun + vec3f(0.0, 0.0, 1.0)))), 40.0) * (1.0 - cloud) * (1.0 - smoothstep(0.49, 0.56, shore)) * 0.7;
"""
LAVA = """
    let q3 = n * 2.1 + vec3f(1.0, 6.0, 2.0);
    let w = vec3f(fbm3(q3, 5), fbm3(q3 + 4.0, 5), fbm3(q3 + 8.0, 5)) - 0.5;
    let crack = 1.0 - abs(2.0 * fbm3(q3 * 1.5 + 1.3 * w, 8) - 1.0);
    let rock = fbm3(q3 * 4.0, 7);
    let land = mix(vec3f(0.10, 0.07, 0.07), vec3f(0.36, 0.25, 0.22), rock);
    let shine = (vec3f(1.0, 0.30, 0.05) * smoothstep(0.86, 0.985, crack) + vec3f(1.0, 0.75, 0.35) * smoothstep(0.955, 1.0, crack)) * (0.35 + 0.65 * smoothstep(0.3, 0.6, rock));
"""
for name, surface, rings, air, radius in (("Giant", GIANT, RINGS, "vec3f(1.0, 0.72, 0.45)", 0.42), ("Ice", ICE, "", "vec3f(0.45, 0.72, 1.0)", 0.86), ("Lava", LAVA, "", "vec3f(1.0, 0.35, 0.16)", 0.86)):
    code = PLANET.replace("SURFACE", surface).replace("RINGS", rings).replace("AIR", air).replace("RADIUS", str(radius))
    shader.bake_shader(code, out / f"Planet{name}.png", size=1024)

# While the crew is parked the planet hangs over the car park. It is painted into the front face, because the shop's fog
# would swallow anything that hangs in the air.
import numpy as np
from PIL import Image

a, b = np.meshgrid(np.linspace(-1, 1, 1024), np.linspace(1, -1, 1024))
ray = np.dstack([a, b, -np.ones_like(a)])
ray /= np.linalg.norm(ray, axis=2, keepdims=True)
for sky, planet, at, wide in (("Teal", "Giant", (-0.16, 0.36), 0.62), ("Violet", "Ice", (0.34, 0.30), 0.34), ("Hole", "Lava", (-0.42, 0.20), 0.30)):
    c = np.array([at[0], at[1], -1.0]) / np.linalg.norm([*at, 1.0])
    side = np.cross(c, [0, 1, 0]) / np.linalg.norm(np.cross(c, [0, 1, 0]))
    up, depth = np.cross(side, c), ray @ c
    x, y = (ray @ side) / depth / wide, (ray @ up) / depth / wide
    art = np.asarray(Image.open(out / f"Planet{planet}.png").convert("RGBA"), np.float32)
    u, v = np.clip((x + 1) / 2 * 1023, 0, 1022.99), np.clip((1 - y) / 2 * 1023, 0, 1022.99)
    i, j = u.astype(int), v.astype(int)
    fu, fv = (u - i)[..., None], (v - j)[..., None]
    look = (art[j, i] * (1 - fu) + art[j, i + 1] * fu) * (1 - fv) + (art[j + 1, i] * (1 - fu) + art[j + 1, i + 1] * fu) * fv
    alpha = look[..., 3:] / 255 * ((np.abs(x) < 1) & (np.abs(y) < 1) & (depth > 0))[..., None]
    base = np.asarray(Image.open(out / f"{sky}Ft.png").convert("RGB"), np.float32)
    Image.fromarray(np.uint8(np.clip(base * (1 - alpha) + look[..., :3] * alpha, 0, 255))).save(out / f"{sky}FtParked.png")
