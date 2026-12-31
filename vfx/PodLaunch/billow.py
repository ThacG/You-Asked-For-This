"""One painted cloud of many round heaps that swells, rolls and thins out from the edge. White at the top, violet in the folds, so an
emitter can tint it. Shared by the launches and the capsule run: runpy.run_path(".../PodLaunch/billow.py")["billow"](path, ...)."""
from flare.synth import shader

CODE = """
fn heaps(p0: vec2f, t: f32, seed: f32) -> vec2f {              // height, and how far inside the outline
    var h = -1.0; var cover = 0.0; var soft = 0.0; var sum = 0.0;
    let grain = fbm2(p0 * 9.0 + seed * 1.7 + vec2f(0.0, t * 0.9), 2) - 0.5;
    for (var i = 0; i < COUNT; i++) {
        let k = f32(i); let r = hash22(vec2f(k * 3.1 + seed, k * 1.7 + 2.0)); let s = hash22(vec2f(k * 5.3 + seed, 7.0 + k));
        let up = 1.0 - (k + 0.5) / f32(COUNT) * 1.15;           // spread over the front of a ball, the last ones a little behind
        let ang = k * 2.39996 + r.x * 1.1 + (t - 0.4) * (s.x - 0.5) * 1.1;
        let flat_ = sqrt(max(0.0, 1.0 - up * up));
        let size = 0.215 * (0.62 + SPREAD * sqrt(t)) * (0.82 + 0.36 * r.y);
        let c = vec3f(cos(ang) * flat_ * 1.12, sin(ang) * flat_ * 0.88, up * 0.62) * size + vec3f(0.0, -0.035 * t, 0.0);
        let born = smoothstep(-0.10, 0.20, t + 0.13 - 0.16 * s.y);
        let rad = (0.062 + 0.070 * s.x * s.x + 0.022 * up) * (0.78 + 0.42 * t) * born * (1.0 + grain * 0.30);
        let d = length(p0 - c.xy) / max(rad, 0.001);
        if (d < 1.0) {
            let z = c.z + sqrt(1.0 - d * d) * rad;
            let w = exp(z * MELT) * mix(1.0, smoothstep(0.0, 0.45, 1.0 - d), SEAMLESS); soft += w * z; sum += w;      // neighbours melt a little where they meet
            cover = max(cover, (1.0 - d) * rad);
        }
    }
    if (sum > 0.0) { h = soft / sum; }
    return vec2f(h, cover);
}
fn shade(uv: vec2f, t: f32, frame: f32, u: U) -> vec4f {
    let warp = vec2f(fbm2(uv * 6.0 + u.seed + t * 0.5, 4), fbm2(uv * 6.0 + 9.0 - t * 0.4, 4)) - 0.5;
    let p = uv - vec2f(0.5, 0.52) + warp * 0.06; let e = 0.005;
    let m = heaps(p, t, u.seed);
    let x1 = heaps(p + vec2f(e, 0.0), t, u.seed).x; let x0 = heaps(p - vec2f(e, 0.0), t, u.seed).x;
    let y1 = heaps(p + vec2f(0.0, e), t, u.seed).x; let y0 = heaps(p - vec2f(0.0, e), t, u.seed).x;
    let n = normalize(vec3f(-clamp(x1 - x0, -0.03, 0.03) / (2.0 * e), -clamp(y1 - y0, -0.03, 0.03) / (2.0 * e), 1.1));
    let key = clamp(dot(n, normalize(vec3f(0.40, -0.78, 0.52))) * 0.5 + 0.5, 0.0, 1.0);
    let hollow = clamp((x1 + x0 + y1 + y0 - 4.0 * m.x) * 34.0, 0.0, 1.0); // creases are darker
    let lit = clamp(smoothstep(0.46, 1.0, key) * 0.88 - hollow * CREASE - p.y * 0.62 + 0.04, 0.0, 1.0);
    var c = mix(DARK, MIDDLE, smoothstep(0.02, 0.42, lit));
    c = mix(c, LIGHT, smoothstep(0.38, 0.86, lit));
    let old = smoothstep(0.50, 1.0, t);
    let veil = fbm2(uv * 7.0 + u.seed * 2.0 + t * 0.4, 5) + m.y * 3.2;
    let a = smoothstep(0.0, EDGE + 0.05 * old, m.y) * smoothstep(old * 0.95 - 0.30, old * 0.95 + 0.06, veil) * (1.0 - 0.75 * old);
    return vec4f(c, clamp(a, 0.0, 1.0) * cell_edge_mask(uv, 0.02));
}"""


def vec(c):
    return f"vec3f({c[0]}, {c[1]}, {c[2]})"


def billow(path, seed=4.0, grid=4, count=34, spread=0.55, dark=(0.50, 0.40, 0.56), middle=(0.82, 0.72, 0.76), light=(1.0, 1.0, 1.0), melt=95.0, edge=0.012, crease=0.46, seamless=0.0):
    code = CODE.replace("COUNT", str(count)).replace("SPREAD", str(spread)).replace("DARK", vec(dark)).replace("MIDDLE", vec(middle)).replace("LIGHT", vec(light)).replace("MELT", str(melt)).replace("EDGE", str(edge)).replace("CREASE", str(crease)).replace("SEAMLESS", str(float(seamless)))
    shader.bake_flipbook(code, path, size=1024, grid=grid, seed=seed)
