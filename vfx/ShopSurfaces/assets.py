"""Floor, wall and roof surfaces of the supermarket. Run `flare bake vfx/ShopSurfaces`.

Every surface is one picture that repeats without a seam, with its relief painted in. The colours are close to white, because the
shop tints each room. Where a floor is wet the picture is see-through, and the mirror world under the floor shines up.
Studio does not load local pictures into MaterialVariants, so these are plain Textures.
"""
from flare.bake import output_dir
from flare.synth import shader

out = output_dir()

# A surface says how high, how light and how rough it is at a point. Smooth places reflect.
SURFACES = dict(
    # Big square tiles that were mopped and never dried: sixteen to a picture.
    Tile="""
    let g = p * 4.0; let id = floor(g); let f = abs(fract(g) - 0.5);
    let joint = smoothstep(0.462, 0.49, max(f.x, f.y));
    let own = hash21(id + 3.0);
    let grime = tile_fbm2(p, vec2f(6.0), 5, 2.0);
    let wet = smoothstep(0.5, 0.56, tile_fbm2(p, vec2f(3.0), 5, 9.0));
    let scuff = smoothstep(0.62, 0.8, tile_ridged_fbm2(p, vec2f(9.0, 5.0), 4, 5.0));
    let chip = smoothstep(0.7, 0.74, tile_noise2(p, vec2f(37.0), 4.0)) * joint;
    s.high = (1.0 - joint) * (0.9 + 0.1 * own) - 0.5 * chip + 0.05 * grime * (1.0 - wet);
    s.light = mix(0.74 + 0.12 * own - 0.3 * (grime - 0.4) - 0.1 * scuff, 0.3, max(joint * 0.9, 0.0)) * mix(1.0, 0.62, wet);
    s.rough = mix(mix(0.3 + 0.3 * grime + 0.2 * scuff, 0.85, joint), 0.05, wet);""",
    # Poured floor with joints, stains and hairline cracks.
    Concrete="""
    let f = abs(fract(p * 2.0) - 0.5);
    let joint = smoothstep(0.488, 0.496, max(f.x, f.y));
    let big = tile_fbm2(p, vec2f(4.0), 6, 1.0); let fine = tile_fbm2(p, vec2f(40.0), 3, 6.0);
    let crack = smoothstep(0.94, 0.985, tile_ridged_fbm2(p, vec2f(3.0), 5, 12.0));
    let oil = smoothstep(0.6, 0.72, tile_fbm2(p, vec2f(5.0), 4, 31.0));
    s.high = 0.6 * big + 0.12 * fine - joint - 0.8 * crack;
    s.light = (0.62 + 0.5 * (big - 0.45) + 0.12 * (fine - 0.5)) * (1.0 - 0.55 * joint) * (1.0 - 0.5 * crack) * (1.0 - 0.45 * oil);
    s.rough = 0.75 + 0.2 * fine - 0.5 * oil;""",
    # Small tiles, every other one darker: bakery, butcher, toilets.
    Check="""
    let g = p * 8.0; let id = floor(g); let f = abs(fract(g) - 0.5);
    let joint = smoothstep(0.45, 0.485, max(f.x, f.y));
    let odd = abs((id.x + id.y) - 2.0 * floor((id.x + id.y) * 0.5));
    let grime = tile_fbm2(p, vec2f(5.0), 5, 4.0);
    s.high = (1.0 - joint);
    s.light = mix(mix(0.92, 0.42, odd) - 0.35 * (grime - 0.35), 0.25, joint);
    s.rough = mix(0.16 + 0.35 * grime, 0.8, joint);""",
    # Painted sheet metal panels with folded edges, rivets and drips.
    Panel="""
    let g = p * vec2f(2.0, 1.0); let f = fract(g); let d = min(f, 1.0 - f) * vec2f(8.0, 16.0);
    let seam = 1.0 - smoothstep(0.05, 0.22, min(d.x, d.y));
    let r = vec2f(abs(fract(p.x * 2.0 + 0.5) - 0.5) * 8.0 - 0.55, (abs(fract(p.y * 8.0) - 0.5)) * 2.0);
    let rivet = 1.0 - smoothstep(0.1, 0.16, length(r));
    let grime = tile_fbm2(p, vec2f(5.0), 5, 7.0);
    let drip = smoothstep(0.55, 0.8, tile_fbm2(p, vec2f(26.0, 2.0), 4, 3.0));
    let dent = tile_noise2(p, vec2f(3.0), 8.0);
    s.high = 0.9 * (1.0 - seam) + 0.5 * rivet + 0.35 * dent;
    s.light = (0.88 - 0.3 * (grime - 0.35) - 0.2 * drip) * (1.0 - 0.6 * seam) + 0.05 * rivet;
    s.rough = 0.42 + 0.3 * grime + 0.2 * drip;""",
    # Corrugated roof.
    Roof="""
    let w = abs(fract(p.x * 12.0) - 0.5) * 2.0; let ridge = smoothstep(0.3, 0.62, w);
    let grime = tile_fbm2(p, vec2f(4.0), 5, 5.0);
    let lap = 1.0 - smoothstep(0.004, 0.012, abs(fract(p.y) - 0.5));
    s.high = ridge * 1.6 - 0.6 * lap;
    s.light = (0.6 + 0.25 * ridge - 0.4 * (grime - 0.3)) * (1.0 - 0.5 * lap);
    s.rough = 0.55 + 0.3 * grime;""",
)
SIZE, STEEP, THIN = 1024, dict(Tile=9.0, Concrete=6.0, Check=7.0, Panel=9.0, Roof=14.0), dict(Tile=1.0, Concrete=0.6, Check=0.55)

for name, body in SURFACES.items():
    shader.bake_shader(f"""
struct Surf {{ high: f32, light: f32, rough: f32 }}
fn surf(q: vec2f) -> Surf {{ let p = fract(q); var s: Surf; {body} return s; }}
fn shade(uv: vec2f, u: U) -> vec4f {{
    let s = surf(uv); let e = 1.5 / {SIZE}.0;
    let x = surf(uv + vec2f(e, 0.0)).high - surf(uv - vec2f(e, 0.0)).high;
    let y = surf(uv + vec2f(0.0, e)).high - surf(uv - vec2f(0.0, e)).high;
    let n = normalize(vec3f(-x, -y, 1.0 / {STEEP[name]}));
    let v = clamp(s.light * (0.55 + 0.45 * dot(n, normalize(vec3f(-0.35, -0.55, 0.9))) / 0.8), 0.02, 1.0);
    let gloss = 1.0 - smoothstep(0.05, 0.75, s.rough);
    return vec4f(v * 0.985, v, min(1.0, v * 1.015), 1.0 - {THIN.get(name, 0.0)} * mix(0.0, 0.78, gloss));
}}""", out / f"{name}.png", size=SIZE, dilate_alpha=False)
