"""Walls and floors of the themed places. Run `flare bake vfx/PlaceSurfaces`.

Every picture repeats without a seam. A wall runs once from the ceiling (p.y = 0) to the floor (p.y = 1). s.color is the paint, s.high the
relief that catches the light.
"""
from flare.bake import output_dir
from flare.synth import shader

out = output_dir()


def rgb(code):
    return "vec3f({:.3f}, {:.3f}, {:.3f})".format(*(int(code[i:i + 2], 16) / 255 for i in (0, 2, 4)))


SURFACES = dict(
    # Cream blocks, a mustard stripe, navy tiles below.
    SchoolWall=f"""
    let low = step(0.62, p.y); let band = step(0.57, p.y) * (1.0 - low);
    let b = brick(p * vec2f(7.0, 14.0), 0.03); let t = brick2(p * vec2f(14.0, 14.0), 0.045);
    let own = hash21(vec2f(b.y, b.z) + 3.0); let grime = tile_fbm2(p, vec2f(3.0), 5, 7.0);
    let joint = mix(b.x, t, low) * (1.0 - band);
    s.color = mix({rgb('EADFC4')} * (0.96 + 0.06 * own), {rgb('E3A62F')}, band); s.color = mix(s.color, {rgb('2E3F73')} * (0.9 + 0.16 * hash21(floor(p * 14.0))), low);
    s.color *= 1.0 - 0.3 * joint - 0.16 * (grime - 0.4) - 0.12 * smoothstep(0.93, 1.0, p.y);
    s.high = -0.5 * joint + 0.25 * band;""",
    # Four by four tiles, beige and blue grey, now and then a mustard one.
    SchoolFloor=f"""
    let g = p * 4.0; let id = floor(g); let f = abs(fract(g) - 0.5); let joint = smoothstep(0.482, 0.49, max(f.x, f.y));
    let odd = fract((id.x + id.y) * 0.5) * 2.0; let pick = hash21(id + 11.0); let worn = tile_fbm2(p, vec2f(4.0), 5, 9.0);
    s.color = mix({rgb('CDBFA6')}, {rgb('A9ACB4')}, odd); s.color = mix(s.color, {rgb('D9A238')}, step(0.86, pick)); s.color *= 0.94 + 0.1 * hash21(id);
    s.color *= 1.0 - 0.4 * joint - 0.22 * (worn - 0.42); s.high = -0.4 * joint;""",
    # Clean panels, a teal stripe at shoulder height, a teal skirting, scuffed by beds.
    HospitalWall=f"""
    let seam = 1.0 - smoothstep(0.0015, 0.004, abs(fract(p.x * 2.0) - 0.5) / 2.0); let stripe = step(0.5, p.y) * step(p.y, 0.575);
    let rail = step(0.6, p.y) * step(p.y, 0.615); let low = step(0.88, p.y); let grime = tile_fbm2(p, vec2f(3.0, 4.0), 5, 5.0);
    let scuff = smoothstep(0.66, 0.8, tile_fbm2(p, vec2f(5.0, 60.0), 4, 12.0)) * smoothstep(0.62, 0.72, p.y) * (1.0 - low);
    s.color = mix({rgb('E6E6DC')}, {rgb('D3DDD6')}, step(0.575, p.y)); s.color = mix(s.color, {rgb('2F8E88')}, max(stripe, low)); s.color = mix(s.color, {rgb('E57A34')}, rail);
    s.color *= 1.0 - 0.14 * (grime - 0.4) - 0.22 * seam * (1.0 - stripe) - 0.2 * scuff;
    s.high = 0.3 * stripe + 0.3 * low - 0.3 * seam;""",
    # Speckled lino in big sheets with a teal line.
    HospitalFloor=f"""
    let speck = tile_noise2(p, vec2f(190.0), 4.0); let worn = tile_fbm2(p, vec2f(4.0), 5, 3.0); let f = abs(p - 0.5);
    let line = step(0.455, max(f.x, f.y)) * step(max(f.x, f.y), 0.475); let joint = smoothstep(0.496, 0.499, max(f.x, f.y));
    s.color = mix({rgb('AFBDBB')}, {rgb('8FA5A6')}, smoothstep(0.55, 0.75, speck)); s.color = mix(s.color, {rgb('F0EFE6')}, 0.6 * smoothstep(0.82, 0.9, speck));
    s.color = mix(s.color, {rgb('3E9890')}, 0.8 * line); s.color *= 1.0 - 0.24 * (worn - 0.42) - 0.35 * joint; s.high = -0.3 * joint;""",
    # Raw concrete blocks with an orange band and drips under it.
    PrisonWall=f"""
    let b = brick(p * vec2f(5.0, 10.0), 0.028); let own = hash21(vec2f(b.y, b.z) + 1.0); let pores = tile_noise2(p, vec2f(150.0), 6.0);
    let band = step(0.48, p.y) * step(p.y, 0.58); let grime = tile_fbm2(p, vec2f(3.0, 3.0), 6, 7.0);
    let drip = smoothstep(0.55, 0.8, tile_fbm2(p, vec2f(26.0, 2.0), 4, 2.0)) * smoothstep(0.58, 0.6, p.y) * (1.0 - smoothstep(0.62, 0.95, p.y));
    let chip = smoothstep(0.56, 0.6, tile_fbm2(p, vec2f(12.0), 5, 21.0));
    s.color = {rgb('8D918F')} * (0.92 + 0.14 * own) * (1.0 - 0.1 * step(0.6, pores)); s.color = mix(s.color, {rgb('D9722B')}, band * (1.0 - chip));
    s.color *= 1.0 - 0.34 * b.x - 0.3 * (grime - 0.42) - 0.25 * drip - 0.2 * smoothstep(0.9, 1.0, p.y); s.high = -0.6 * b.x + 0.06 * pores;""",
    # Plum wallpaper with a pattern of keys and keyholes, a gilded rail, dark wood below.
    MansionWall=f"""
    let g = p * vec2f(6.0, 6.0); let row = floor(g.y); let odd = row - 2.0 * floor(row * 0.5); let c = vec2f(fract(g.x + odd * 0.5) - 0.5, fract(g.y) - 0.5);
    let ring = abs(length(c - vec2f(0.0, -0.16)) - 0.11); let stem = pill(c, vec2f(0.0, 0.08), 0.13, 0.012); let bit = max(abs(c.x - 0.05) - 0.05, min(abs(c.y - 0.14), abs(c.y - 0.2)) - 0.014);
    let frame = abs(abs(c.x) + abs(c.y) * 0.9 - 0.47); let ink = max(1.0 - smoothstep(0.018, 0.03, min(ring, min(stem, bit))), 0.55 * (1.0 - smoothstep(0.008, 0.02, frame)));
    let low = step(0.66, p.y); let rail = step(0.635, p.y) * (1.0 - low) + step(0.975, p.y); let q = vec2f(fract(p.x * 4.0) - 0.5, (p.y - 0.82) / 0.25); let edge = max(abs(q.x) / 0.38, abs(q.y) / 0.46);
    let groove = smoothstep(0.9, 0.94, edge) * (1.0 - smoothstep(1.02, 1.06, edge)); let grain = tile_fbm2(p, vec2f(90.0, 4.0), 5, 3.0); let old = tile_fbm2(p, vec2f(3.0), 5, 9.0);
    s.color = mix({rgb('4B2B63')}, {rgb('77509A')}, ink); s.color *= 1.0 - 0.35 * (old - 0.4); s.color = mix(s.color, {rgb('5C3022')} * (0.8 + 0.5 * grain), low); s.color = mix(s.color, {rgb('C48A35')}, rail);
    s.color *= 1.0 - 0.45 * groove * low; s.high = -0.6 * groove * low + 0.4 * rail + 0.05 * ink;""",
    # Herringbone boards in three plum browns.
    MansionFloor=f"""
    let g = p * 12.0; let block = floor(g / 3.0); let turn = fract((block.x + block.y) * 0.5) * 2.0; let l = fract(g / 3.0) * 3.0;
    let across = select(l.x, l.y, turn > 0.5); let board = floor(across); let f = abs(fract(across) - 0.5); let ends = abs(fract(select(g.y, g.x, turn > 0.5) / 3.0) - 0.5) * 3.0;
    let joint = max(smoothstep(0.455, 0.48, f), smoothstep(1.47, 1.485, ends)); let own = hash21(block * 3.0 + vec2f(board, turn * 7.0));
    let grain = select(tile_fbm2(p, vec2f(130.0, 9.0), 4, 5.0), tile_fbm2(p, vec2f(9.0, 130.0), 4, 5.0), turn > 0.5);
    s.color = mix({rgb('4A2A33')}, {rgb('7A4636')}, own) * (0.75 + 0.55 * grain); s.color *= 1.0 - 0.55 * joint; s.high = -0.5 * joint + 0.08 * grain;""",
    # Dark coffers with a thin gilded line.
    MansionCeiling=f"""
    let c = abs(fract(p * 2.0) - 0.5); let e = max(c.x, c.y); let beam = smoothstep(0.4, 0.41, e); let line = step(0.375, e) * step(e, 0.39); let grain = tile_fbm2(p, vec2f(60.0, 8.0), 5, 3.0);
    s.color = mix({rgb('3A2350')}, {rgb('5C3022')} * (0.75 + 0.5 * grain), beam); s.color = mix(s.color, {rgb('B8822F')}, line); s.color *= 1.0 - 0.25 * smoothstep(0.3, 0.375, e) * (1.0 - beam); s.high = 0.8 * beam;""",
    # White panels with rounded corners and bolts, an orange service line, dark kick plates.
    StationWall=f"""
    let q = vec2f(fract(p.x * 2.0) - 0.5, p.y); let up = box(vec2f(q.x, q.y - 0.3), vec2f(0.46, 0.255), 0.05); let mid = box(vec2f(q.x, q.y - 0.7), vec2f(0.46, 0.1), 0.04); let low = box(vec2f(q.x, q.y - 0.905), vec2f(0.46, 0.075), 0.03);
    let d = min(up, min(mid, low)); let panel = 1.0 - smoothstep(0.0, 0.006, d); let rim = smoothstep(-0.03, -0.012, d) * panel;
    let bolt = 1.0 - smoothstep(0.012, 0.016, length(vec2f(abs(q.x) - 0.4, (abs(q.y - 0.3) - 0.2) * 1.0))); let grime = tile_fbm2(p, vec2f(4.0), 5, 5.0);
    let slats = step(0.5, fract(p.y * 60.0)) * (1.0 - smoothstep(-0.03, -0.02, mid)) * step(abs(q.x), 0.3);
    s.color = {rgb('D5DCE4')}; s.color = mix(s.color, {rgb('4B5870')}, 1.0 - smoothstep(-0.002, 0.002, low)); s.color = mix(s.color, {rgb('E58A34')}, step(0.565, p.y) * step(p.y, 0.585)); s.color = mix(s.color, {rgb('8794A8')}, slats);
    s.color = mix({rgb('2C3446')}, s.color, max(panel, step(0.565, p.y) * step(p.y, 0.585))); s.color *= (1.0 - 0.18 * (grime - 0.4)) * (1.0 - 0.4 * bolt); s.high = 0.7 * panel + 0.2 * bolt - 0.15 * slats;""",
    # Dark deck plates with raised studs.
    StationFloor=f"""
    let g = p * 2.0; let f = abs(fract(g) - 0.5); let joint = smoothstep(0.478, 0.488, max(f.x, f.y)); let h = fract(p * 20.0) - 0.5; let studs = 1.0 - smoothstep(0.17, 0.24, length(h)); let inner = 1.0 - step(0.42, max(f.x, f.y));
    let worn = tile_fbm2(p, vec2f(4.0), 5, 13.0); let own = hash21(floor(g));
    s.color = {rgb('7B889B')} * (0.93 + 0.12 * own); s.color = mix(s.color, {rgb('98A5B8')}, studs * inner); s.color *= 1.0 - 0.6 * joint - 0.3 * (worn - 0.42); s.high = 0.35 * studs * inner - 0.7 * joint;""",
    # A wall of trees: trunks before the dark, leaves above and ferns below.
    ForestWall=f"""
    let bend = 0.05 * sin(p.y * 6.2832 + 2.0) ; let g = p.x * 7.0; let id = floor(g); let own = hash21(vec2f(id, 3.0)); let c = (fract(g) - 0.5 - (own - 0.5) * 0.24 + bend * (own - 0.5)) / (0.3 + 0.12 * own);
    let trunk = 1.0 - smoothstep(0.94, 1.0, abs(c)); let round = sqrt(max(0.0, 1.0 - c * c)); let bark = tile_fbm2(p, vec2f(84.0, 8.0), 5, 3.0);
    let deep = tile_fbm2(p, vec2f(9.0, 7.0), 5, 17.0); let far = smoothstep(0.42, 0.62, tile_fbm2(p, vec2f(21.0, 2.0), 3, 31.0));
    let la = tile_noise2(p, vec2f(44.0), 5.0); let lb = tile_noise2(p, vec2f(26.0), 8.0); let edge = tile_fbm2(p, vec2f(7.0, 4.0), 5, 12.0);
    let top = smoothstep(0.0, 0.03, 0.12 + 0.34 * edge - p.y + 0.06 * (la - 0.5)); let low = smoothstep(0.0, 0.03, p.y - 0.94 + 0.36 * edge * 0.9 + 0.08 * (lb - 0.5));
    let leaf = max(top, low); let tone = floor((la * 0.6 + lb * 0.6) * 4.0) / 4.0;
    s.color = mix({rgb('0F2430')}, {rgb('1D3A40')}, far + 0.4 * (deep - 0.4)); s.color = mix(s.color, mix({rgb('4A3040')}, {rgb('8A5C42')}, round) * (0.72 + 0.6 * bark), trunk);
    s.color = mix(s.color, mix({rgb('1B4A3C')}, {rgb('5E9A4C')}, tone) * (0.7 + 0.5 * la), leaf);
    s.high = 0.9 * trunk * round + 0.35 * trunk * bark + leaf * (0.7 + 0.8 * la);""",
    # Moss and old leaves with bare earth where everybody walks.
    ForestFloor=f"""
    let big = tile_fbm2(p, vec2f(4.0), 6, 3.0); let fine = tile_noise2(p, vec2f(90.0), 6.0); let mid = tile_fbm2(p, vec2f(18.0), 4, 9.0); let earth = smoothstep(0.5, 0.58, big + 0.12 * (fine - 0.5));
    let g = p * 26.0; let id = floor(g); let h = hash21(id + 5.0); let q = fract(g) - 0.5 - (vec2f(hash21(id + 9.0), hash21(id + 13.0)) - 0.5) * 0.5; let a = h * 6.28; let r = vec2f(q.x * cos(a) - q.y * sin(a), q.x * sin(a) + q.y * cos(a));
    let fallen = (1.0 - smoothstep(0.8, 1.0, length(r / vec2f(0.26, 0.12)))) * step(0.72, h); let tone = floor(mid * 7.0) / 7.0;
    s.color = mix({rgb('3E6B3B')}, {rgb('6E9C4B')}, tone) * (0.8 + 0.35 * fine); s.color = mix(s.color, mix({rgb('5A4234')}, {rgb('7E6047')}, mid) * (0.85 + 0.25 * fine), earth);
    s.color = mix(s.color, mix({rgb('C8772E')}, {rgb('8E3F2A')}, fract(h * 7.0)), fallen); s.high = 0.3 * mid + 0.12 * fine * (1.0 - earth) - 0.3 * earth + 0.25 * fallen;""",
)
SIZE = 1024

for name, body in SURFACES.items():
    shader.bake_shader(f"""
struct Surf {{ high: f32, color: vec3f }}
fn pill(q: vec2f, at: vec2f, half: f32, r: f32) -> f32 {{ let d = q - at; return length(vec2f(d.x, d.y - clamp(d.y, -half, half))) - r; }}
fn box(q: vec2f, half: vec2f, r: f32) -> f32 {{ let d = abs(q) - half + r; return length(max(d, vec2f(0.0))) + min(max(d.x, d.y), 0.0) - r; }}
fn brick(g: vec2f, w: f32) -> vec3f {{ let row = floor(g.y); let x = g.x + 0.5 * (row - 2.0 * floor(row * 0.5)); let cols = floor(x); let f = vec2f(0.5 - abs(fract(x) - 0.5), 0.5 - abs(fract(g.y) - 0.5)); return vec3f(1.0 - smoothstep(w * 0.6, w, min(f.x, f.y)), cols - 5.0 * floor(cols / 5.0) * step(4.5, 0.0), row); }}
fn brick2(g: vec2f, w: f32) -> f32 {{ let f = 0.5 - abs(fract(g) - 0.5); return 1.0 - smoothstep(w * 0.6, w, min(f.x, f.y)); }}
fn surf(at: vec2f) -> Surf {{ let p = fract(at); var s: Surf; {body} return s; }}
fn shade(uv: vec2f, u: U) -> vec4f {{
    let s = surf(uv); let e = 1.5 / {SIZE}.0;
    let x = surf(uv + vec2f(e, 0.0)).high - surf(uv - vec2f(e, 0.0)).high;
    let y = surf(uv + vec2f(0.0, e)).high - surf(uv - vec2f(0.0, e)).high;
    let n = normalize(vec3f(-x, -y, 1.0 / 1.5));
    return vec4f(clamp(s.color * (0.55 + 0.45 * dot(n, normalize(vec3f(-0.35, -0.55, 0.9))) / 0.8), vec3f(0.01), vec3f(1.0)), 1.0);
}}""", out / f"{name}.png", size=SIZE, dilate_alpha=False)
