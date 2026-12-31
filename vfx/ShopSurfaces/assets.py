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
    # Poured slabs with sawn joints, broken corners, trowel marks, cracks and old oil.
    Concrete="""
    let g = p * 2.0; let c = 0.5 - abs(fract(g) - 0.5); let own = hash21(floor(g) + 4.0); let big = tile_fbm2(p, vec2f(4.0), 6, 1.0); let fine = tile_fbm2(p, vec2f(56.0), 4, 6.0); let grit = tile_noise2(p, vec2f(200.0), 8.0);
    let e = min(c.x, c.y) - 0.012 * smoothstep(0.56, 0.76, tile_fbm2(p, vec2f(11.0), 5, 41.0)); let slab = smoothstep(0.004, 0.016, e);
    let crack = (1.0 - smoothstep(0.0, 0.006, abs(tile_fbm2(p, vec2f(3.0), 6, 12.0) - 0.5))) * smoothstep(0.52, 0.66, tile_fbm2(p, vec2f(3.0), 4, 71.0));
    let dots = p * 46.0; let k = hash21(floor(dots) + 15.0); let pit = (1.0 - smoothstep(0.06, 0.18, length(fract(dots) - 0.5 - (k - 0.5) * 0.5))) * step(0.90, k); let sweep_ = tile_fbm2(p + 0.03 * vec2f(sin(p.y * 12.566), 0.0), vec2f(6.0, 90.0), 4, 9.0);
    let oil = smoothstep(0.60, 0.68, tile_fbm2(p, vec2f(5.0), 5, 31.0)); let ring = 1.0 - smoothstep(0.0, 0.025, abs(tile_fbm2(p, vec2f(5.0), 5, 31.0) - 0.575));
    s.high = 1.1 * slab + 0.35 * big + 0.20 * fine + 0.10 * sweep_ - 0.45 * crack - 0.3 * pit;
    s.light = (0.60 + 0.10 * own + 0.55 * (big - 0.45) + 0.22 * (fine - 0.5) + 0.10 * (sweep_ - 0.45) + 0.06 * (grit - 0.5)) * mix(0.42, 1.0, slab) * (1.0 - 0.45 * crack) * (1.0 - 0.28 * pit) * (1.0 - 0.42 * oil) * (1.0 - 0.10 * ring);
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
