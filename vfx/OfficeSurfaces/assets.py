"""Wallpaper, carpet and ceiling of the back office. Run `flare bake vfx/OfficeSurfaces`.

Built like vfx/ShopSurfaces: every surface is one picture that repeats without a seam, close to white, and the map tints it.
"""
from flare.bake import output_dir
from flare.synth import shader

out = output_dir()

SURFACES = dict(
    # 12 studs square, so it runs exactly once from the floor to the ceiling. p.y = 1 is the floor.
    Paper="""
    let g = p * vec2f(9.0, 7.0); let row = floor(g.y); let odd = row - 2.0 * floor(row * 0.5);
    let id = vec2f(floor(g.x + odd * 0.5), row); var c = fract(vec2f(g.x + odd * 0.5, g.y)) - 0.5;
    let lean = 0.5 * (odd * 2.0 - 1.0); c = vec2f(c.x * cos(lean) - c.y * sin(lean), c.x * sin(lean) + c.y * cos(lean));
    let clip = min(abs(pill(c, vec2f(0.0, 0.0), 0.11, 0.08)), abs(pill(c, vec2f(0.0, 0.035), 0.085, 0.042)));
    let rubbed = smoothstep(0.35, 0.65, tile_fbm2(p, vec2f(6.0), 4, 40.0));
    let ink = (1.0 - smoothstep(0.012, 0.035, clip)) * (0.35 + 0.65 * rubbed);
    let grime = tile_fbm2(p, vec2f(3.0), 5, 7.0); let weave = tile_fbm2(p, vec2f(110.0, 80.0), 2, 3.0);
    let low = smoothstep(0.72, 1.0, p.y);
    s.high = 0.1 * weave + 0.06 * ink;
    s.light = (0.93 - 0.13 * ink - 0.14 * (grime - 0.4) + 0.05 * (weave - 0.5)) * (1.0 - 0.1 * low * grime);""",
    # 40 studs square: short pile, trodden grey, with soft wet patches.
    Carpet="""
    let loops = tile_fbm2(p, vec2f(260.0, 220.0), 2, 2.0);
    let worn = tile_fbm2(p, vec2f(5.0), 5, 8.0);
    let damp = smoothstep(0.5, 0.76, tile_fbm2(p, vec2f(6.0), 5, 30.0));
    s.high = 0.25 * loops;
    s.light = (0.84 + 0.1 * (loops - 0.5) - 0.2 * (worn - 0.42)) * (1.0 - 0.34 * damp);""",
    # 16 studs square: four by four mineral tiles lying in a metal grid, with punched holes, sagging corners and one old water stain.
    Tiles="""
    let g = p * 4.0; let id = floor(g); let c = 0.5 - abs(fract(g) - 0.5); let e = min(c.x, c.y);
    let bar = 1.0 - smoothstep(0.018, 0.026, e); let step_ = smoothstep(0.030, 0.052, e); let own = hash21(id + 5.0);
    let h = p * 88.0; let k = hash21(floor(h) + 2.0); let hole = (1.0 - smoothstep(0.16, 0.30, length(fract(h) - 0.5 - (k - 0.5) * 0.4))) * step(0.42, k) * step_;
    let worm = smoothstep(0.72, 0.80, tile_noise2(p, vec2f(120.0, 90.0), 6.0)) * step_; let grime = tile_fbm2(p, vec2f(4.0), 5, 4.0);
    let blot = tile_fbm2(p, vec2f(5.0), 5, 61.0) * step(0.80, own) * step_; let rim = 1.0 - smoothstep(0.0, 0.03, abs(blot - 0.50)); let inside = smoothstep(0.50, 0.56, blot);
    let shade_ = 1.0 - 0.40 * smoothstep(0.085, 0.024, e) * (1.0 - bar);
    s.high = 1.5 * bar + 0.55 * step_ - 0.35 * hole - 0.12 * worm;
    s.light = mix((0.84 + 0.10 * own - 0.18 * (grime - 0.4)) * (1.0 - 0.45 * hole) * (1.0 - 0.10 * worm) * (1.0 - 0.30 * rim - 0.16 * inside), 0.97, bar) * shade_;""",
)
SIZE, STEEP = 1024, dict(Paper=1.5, Carpet=1.0, Tiles=2.6)

for name, body in SURFACES.items():
    shader.bake_shader(f"""
struct Surf {{ high: f32, light: f32 }}
fn pill(q: vec2f, at: vec2f, half: f32, r: f32) -> f32 {{ let d = q - at; return length(vec2f(d.x, d.y - clamp(d.y, -half, half))) - r; }}
fn surf(q: vec2f) -> Surf {{ let p = fract(q); var s: Surf; {body} return s; }}
fn shade(uv: vec2f, u: U) -> vec4f {{
    let s = surf(uv); let e = 1.5 / {SIZE}.0;
    let x = surf(uv + vec2f(e, 0.0)).high - surf(uv - vec2f(e, 0.0)).high;
    let y = surf(uv + vec2f(0.0, e)).high - surf(uv - vec2f(0.0, e)).high;
    let n = normalize(vec3f(-x, -y, 1.0 / {STEEP[name]}));
    let v = clamp(s.light * (0.55 + 0.45 * dot(n, normalize(vec3f(-0.35, -0.55, 0.9))) / 0.8), 0.02, 1.0);
    return vec4f(v, v * 0.995, v * 0.975, 1.0);
}}""", out / f"{name}.png", size=SIZE, dilate_alpha=False)

# Water nobody mopped up: dark, with a thin bright rim. Lies on the carpet as a decal.
shader.bake_shader("""
fn shade(uv: vec2f, u: U) -> vec4f {
    let q = (uv - 0.5) * 2.7;
    let edge = 1.0 - length(q) - 0.75 * (fbm2(uv * 4.0 + 3.0, 5) - 0.32);
    let wet = smoothstep(0.0, 0.05, edge); let rim = wet * (1.0 - smoothstep(0.03, 0.1, edge));
    let shine = smoothstep(0.6, 0.72, fbm2(vec2f(uv.x * 9.0, uv.y * 26.0), 4)) * smoothstep(0.1, 0.3, edge);
    let v = 0.05 + 0.18 * rim + 0.22 * shine;
    return vec4f(v, v, v * 0.7, wet * (0.6 + 0.1 * shine));
}""", out / "Puddle.png", size=512)
