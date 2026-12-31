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
    # A street front: bricks with sash windows above, a shop with a shutter and a door below.
    CityWall=f"""
    let b = brick(p * vec2f(18.0, 40.0), 0.13); let own = hash21(vec2f(b.y, b.z) + 3.0); let soot = tile_fbm2(p, vec2f(5.0), 5, 4.0);
    s.color = mix(mix({rgb('8A4B45')}, {rgb('6A3A48')}, own), {rgb('4B3040')}, b.x) * (1.1 - 0.5 * (soot - 0.35)); s.high = 0.35 * (1.0 - b.x);
    let w = vec2f(fract(p.x * 3.0) - 0.5, p.y - 0.235); let id = floor(p.x * 3.0); let frame = box(w, vec2f(0.3, 0.15), 0.02); let glass = box(w, vec2f(0.25, 0.128), 0.01); let sill = box(vec2f(w.x, p.y - 0.4), vec2f(0.34, 0.016), 0.006);
    let lit = step(1.5, id); let bars = step(abs(w.x), 0.012) + step(abs(w.y), 0.006); let blind = step(p.y, 0.235) * step(0.5, fract(p.y * 46.0));
    s.color = mix(s.color, {rgb('D8CDBB')}, max(1.0 - step(0.0, frame), 1.0 - step(0.0, sill))); s.color = mix(s.color, mix({rgb('22304E')} * (1.0 + 0.8 * p.y), mix({rgb('F2BE6A')}, {rgb('C98F48')}, blind), lit), (1.0 - step(0.0, glass)) * (1.0 - min(1.0, bars)));
    s.high = mix(s.high, 0.9, max(1.0 - smoothstep(-0.01, 0.0, frame), 1.0 - smoothstep(-0.01, 0.0, sill))); s.high = mix(s.high, 0.2, 1.0 - smoothstep(-0.004, 0.0, glass));
    let low = step(0.47, p.y); let sign = step(p.y, 0.55); let col = abs(fract(p.x * 2.0) - 0.5); let post = step(0.455, col); let left = step(p.x, 0.5);
    let slat = abs(fract(p.y * 38.0) - 0.5) * 2.0; let shutter = mix({rgb('6F7C92')}, {rgb('9AA8BC')}, slat); let q = vec2f(p.x - 0.75, p.y - 0.8); let door = box(q, vec2f(0.075, 0.2), 0.004); let pane = box(vec2f(abs(q.x), q.y), vec2f(0.055, 0.14), 0.004);
    let show = mix({rgb('1C2742')}, {rgb('35507A')}, step(0.5, fract((p.x * 1.4 + p.y) * 3.0))); var shop = mix(show, shutter, left); shop = mix(shop, {rgb('17A398')} * 0.75, 1.0 - step(0.0, door)); shop = mix(shop, {rgb('EDB863')}, 1.0 - step(0.0, pane));
    let base = mix({rgb('2F4F63')}, {rgb('1F3448')}, step(0.95, p.y)); shop = mix(shop, base, max(post, step(0.95, p.y))); shop = mix(shop, mix({rgb('B5382F')}, {rgb('1E7A66')}, 1.0 - left), sign); shop = mix(shop, {rgb('F0D9A0')}, sign * step(abs(p.y - 0.51), 0.011) * step(0.35, fract(p.x * 23.0)) * step(col, 0.36));
    s.color = mix(s.color, shop * (1.08 - 0.45 * (soot - 0.35)), low); s.high = mix(s.high, 0.5 * slat * left * (1.0 - sign) + 0.9 * max(post, sign) + 0.5 * (1.0 - smoothstep(-0.004, 0.0, door)), low); s.high = s.high - 1.2 * step(abs(p.y - 0.468), 0.004);""",
    # Paving slabs, some cracked, chewing gum that head office knows about.
    CityFloor=f"""
    let b = brick(p * vec2f(8.0, 8.0), 0.035); let own = hash21(vec2f(b.y, b.z) + 7.0); let worn = tile_fbm2(p, vec2f(4.0), 6, 3.0); let fine = tile_noise2(p, vec2f(150.0), 6.0);
    let crack = (1.0 - smoothstep(0.0, 0.035, abs(tile_fbm2(p, vec2f(9.0), 4, 21.0) - 0.5))) * step(0.72, own); let g = p * 14.0; let h = hash21(floor(g) + 2.0); let gum = (1.0 - smoothstep(0.1, 0.13, length(fract(g) - 0.5))) * step(0.86, h);
    s.color = mix({rgb('6E7688')}, {rgb('8B92A2')}, own) * (0.9 + 0.12 * fine) * (1.12 - 0.5 * (worn - 0.3)); s.color *= 1.0 - 0.5 * b.x - 0.35 * crack; s.color = mix(s.color, {rgb('565D70')}, gum); s.high = -0.5 * b.x - 0.3 * crack + 0.05 * fine;""",
    # One lane of road. x runs across it, y along it: kerb lines, a dashed middle and tyre marks.
    CityRoad=f"""
    let fine = tile_noise2(p, vec2f(170.0), 6.0); let big = tile_fbm2(p, vec2f(3.0), 5, 5.0); let x = abs(p.x - 0.5); let chip = smoothstep(0.35, 0.5, tile_fbm2(p, vec2f(40.0), 4, 9.0));
    let edge = step(0.45, x) * step(x, 0.475); let dash = step(x, 0.022) * step(fract(p.y * 2.0), 0.55); let tyre = (1.0 - smoothstep(0.02, 0.07, abs(x - 0.2))) * 0.35; let kerb = step(0.485, x);
    s.color = mix({rgb('343A4A')}, {rgb('4A5162')}, fine * 0.7 + big * 0.5) * (1.0 - tyre); s.color = mix(s.color, {rgb('E9E2CF')}, edge * chip); s.color = mix(s.color, {rgb('FFC933')}, dash * chip); s.color = mix(s.color, {rgb('9AA2B2')}, kerb); s.high = 0.25 * fine + 0.8 * kerb;""",
    # Bleached boards in holiday colours, with sand blown up against them.
    BeachWall=f"""
    let g = p.x * 10.0; let id = floor(g); let f = abs(fract(g) - 0.5); let own = hash21(vec2f(id, 5.0)); let grain = tile_fbm2(p, vec2f(110.0, 5.0), 5, 3.0); let old = tile_fbm2(p, vec2f(7.0, 5.0), 5, 9.0);
    let pick = floor(own * 4.0); var paint = {rgb('E9DDC4')}; paint = select(paint, {rgb('3FA9A2')}, pick == 1.0); paint = select(paint, {rgb('E98A66')}, pick == 2.0); paint = select(paint, {rgb('5FA7C9')}, pick == 3.0);
    let bare = smoothstep(0.5, 0.6, old + 0.25 * (grain - 0.5)); let gap = smoothstep(0.455, 0.475, f); let rail = max(step(abs(p.y - 0.2), 0.035), step(abs(p.y - 0.72), 0.035));
    let nail = 1.0 - smoothstep(0.012, 0.017, length(vec2f((fract(g) - 0.5) / 10.0, min(abs(p.y - 0.2), abs(p.y - 0.72)))));
    s.color = mix(paint, {rgb('A98A6B')}, bare) * (0.82 + 0.34 * grain) * (1.0 - 0.75 * gap); s.color = mix(s.color, s.color * 0.86, rail); s.color *= 1.0 - 0.5 * nail; s.high = -0.7 * gap + 0.12 * grain - 0.12 * bare + 0.2 * rail;
    let dune = smoothstep(0.0, 0.015, p.y - 0.965 + 0.14 * tile_fbm2(vec2f(p.x, 0.5), vec2f(5.0, 1.0), 4, 6.0)); let fine = tile_noise2(p, vec2f(160.0), 4.0);
    s.color = mix(s.color, {rgb('DDBB7E')} * (0.86 + 0.2 * fine), dune); s.high = mix(s.high, 0.5 + 0.06 * fine, dune);""",
    # Wind ripples in the sand, shells and somebody's footprints.
    BeachFloor=f"""
    let warp = tile_fbm2(p, vec2f(4.0), 5, 3.0); let fine = tile_noise2(p, vec2f(200.0), 6.0); let wave = 0.5 + 0.5 * sin((p.y * 26.0 + 0.0 * p.x) * 6.2832 + warp * 15.0 + 2.0 * sin(p.x * 6.2832 * 2.0)); let calm = smoothstep(0.42, 0.56, tile_fbm2(p, vec2f(5.0), 4, 14.0));
    s.high = 0.5 * wave * calm + 0.1 * fine; s.color = mix({rgb('C99F62')}, {rgb('EBCB8E')}, 0.35 + 0.45 * wave * calm + 0.3 * (warp - 0.4)) * (0.88 + 0.2 * fine);
    let g = p * 11.0; let id = floor(g); let h = hash21(id + 4.0); let q = fract(g) - 0.5 - (vec2f(hash21(id + 9.0), hash21(id + 13.0)) - 0.5) * 0.4; let a = h * 6.28; let r = vec2f(q.x * cos(a) - q.y * sin(a), q.x * sin(a) + q.y * cos(a));
    let shell = (1.0 - smoothstep(0.9, 1.0, length(vec2f(r.x / (0.16 + 0.3 * (r.y + 0.12)), r.y / 0.13)))) * step(0.84, h); s.color = mix(s.color, mix({rgb('F4E7D3')}, {rgb('E8957F')}, step(0.5, fract(r.x * 22.0))), shell); s.high += 0.5 * shell;
    let k = p.y * 9.0; let step_ = floor(k); let side = (step_ - 2.0 * floor(step_ * 0.5)) * 2.0 - 1.0; let foot = vec2f(p.x - 0.52 - 0.05 * side - 0.05 * sin(p.y * 6.2832), (fract(k) - 0.5) / 9.0);
    let print_ = max(1.0 - smoothstep(0.75, 1.0, length((foot - vec2f(0.0, -0.008)) / vec2f(0.012, 0.014))), 1.0 - smoothstep(0.75, 1.0, length((foot - vec2f(0.0, 0.016)) / vec2f(0.009, 0.01)))); s.color *= 1.0 - 0.3 * print_; s.high -= 0.9 * print_;""",
    # What the tide looks like from above: deep water with a net of light and foam.
    TideWater=f"""
    let bend = vec2f(tile_fbm2(p, vec2f(5.0), 4, 3.0), tile_fbm2(p, vec2f(5.0), 4, 9.0)) * 0.09; let a = cells(p + bend, 7.0, 2.0); let b = cells(p + bend.yx, 13.0, 8.0); let net = 1.0 - smoothstep(0.0, 0.13, a.y); let thin = 1.0 - smoothstep(0.0, 0.1, b.y);
    let foam = net * smoothstep(0.38, 0.6, tile_fbm2(p, vec2f(4.0), 5, 21.0)); s.color = mix({rgb('0F6C82')}, {rgb('2FB4B8')}, tile_fbm2(p, vec2f(3.0), 5, 5.0) + 0.25 * thin); s.color = mix(s.color, {rgb('8FE6DF')}, 0.55 * net); s.color = mix(s.color, {rgb('F2FFFD')}, clamp(foam + 0.35 * net * thin, 0.0, 1.0));
    s.high = 0.25 * foam;""",
    # Dark green damask above a gilded rail, marble below.
    MuseumWall=f"""
    let g = p * vec2f(5.0, 5.0); let row = floor(g.y); let odd = row - 2.0 * floor(row * 0.5); let c = vec2f(fract(g.x + 0.5 * odd) - 0.5, fract(g.y) - 0.5); let r = length(c); let t = atan2(c.y, c.x);
    let petal = 1.0 - smoothstep(0.0, 0.02, r - 0.16 - 0.13 * abs(cos(t * 2.0)) * cos(t * 2.0)); let core = 1.0 - smoothstep(0.045, 0.06, r); let ring = 1.0 - smoothstep(0.006, 0.016, abs(r - 0.4 + 0.03 * cos(t * 8.0)));
    let ink = clamp(petal - core + 0.6 * ring, 0.0, 1.0); let old = tile_fbm2(p, vec2f(3.0), 5, 9.0); let low = step(0.7, p.y); let rail = step(0.675, p.y) * (1.0 - low) + step(0.975, p.y);
    let vein = 1.0 - smoothstep(0.0, 0.045, abs(tile_fbm2(p, vec2f(5.0, 7.0), 6, 4.0) - 0.48)); let slab = abs(fract(p.x * 4.0) - 0.5); let joint = smoothstep(0.488, 0.494, slab);
    s.color = mix({rgb('24504A')}, {rgb('3B6F62')}, ink) * (1.1 - 0.4 * (old - 0.3)); s.color = mix(s.color, mix({rgb('D9D0C0')}, {rgb('9A9188')}, 0.6 * vein) * (1.0 - 0.45 * joint), low); s.color = mix(s.color, {rgb('C79A45')}, rail);
    s.high = 0.06 * ink; s.high = mix(s.high, -0.5 * joint, low); s.high = mix(s.high, 0.55, rail);""",
    # Polished stone in two tones with brass diamonds where four tiles meet.
    MuseumFloor=f"""
    let g = p * 4.0; let id = floor(g); let odd = fract((id.x + id.y) * 0.5) * 2.0; let f = abs(fract(g) - 0.5); let vein = 1.0 - smoothstep(0.0, 0.03, abs(tile_fbm2(p + hash21(id) * 0.0, vec2f(6.0), 6, 3.0 + odd * 9.0) - 0.5)); let cloud = tile_fbm2(p, vec2f(8.0), 5, 17.0);
    s.color = mix(mix({rgb('CFC5B4')}, {rgb('8F8577')}, 0.45 * vein + 0.25 * (cloud - 0.4)), mix({rgb('4E5A5C')}, {rgb('8FA09C')}, 0.4 * vein + 0.3 * (cloud - 0.4)), odd); let joint = smoothstep(0.487, 0.493, max(f.x, f.y));
    let gem = 1.0 - smoothstep(0.1, 0.108, (0.5 - f.x) + (0.5 - f.y)); s.color *= 1.0 - 0.35 * joint; s.color = mix(s.color, {rgb('B98F45')}, gem); s.high = -0.25 * joint * (1.0 - gem) + 0.12 * gem;""",
    # Canvas in stripes that hang in folds, a scalloped edge above and mud below.
    CircusWall=f"""
    let g = p.x * 6.0; let id = floor(g); let odd = id - 2.0 * floor(id * 0.5); let f = fract(g) - 0.5; let fold = 0.5 + 0.5 * cos(f * 6.2832) + 0.22 * sin(f * 18.85 + 3.0 * p.y); let weave = tile_noise2(p, vec2f(210.0), 6.0); let dirt = tile_fbm2(p, vec2f(4.0, 5.0), 5, 4.0);
    s.color = mix({rgb('C03A34')}, {rgb('EFDDBB')}, odd) * (0.7 + 0.34 * fold) * (0.94 + 0.1 * weave) * (1.1 - 0.35 * (dirt - 0.3)); s.high = 1.6 * fold / 2.0; let mud = smoothstep(0.0, 0.05, p.y - 0.95 + 0.12 * tile_fbm2(p, vec2f(9.0, 3.0), 4, 8.0)); s.color = mix(s.color, {rgb('6B4C38')}, 0.75 * mud);
    let h = p.x * 12.0; let hid = floor(h); let hodd = hid - 2.0 * floor(hid * 0.5); let c = fract(h) - 0.5; let edge = 0.12 + 0.05 * sqrt(max(0.0, 1.0 - 4.0 * c * c)); let flap = 1.0 - step(edge, p.y); let trim = flap * step(edge - 0.014, p.y);
    s.color = mix(s.color * (1.0 - 0.45 * (1.0 - smoothstep(edge, edge + 0.05, p.y))), mix({rgb('2C3F86')}, {rgb('F1C24A')}, hodd) * (0.86 + 0.14 * cos(c * 6.2832)), flap); s.color = mix(s.color, {rgb('F7E7C2')}, trim); s.high = mix(s.high, 1.2 + 0.4 * cos(c * 6.2832), flap);
    let patch_ = box(vec2f(p.x - 0.29, p.y - 0.62), vec2f(0.05, 0.055), 0.006); let on = 1.0 - step(0.0, patch_); let stitch = step(abs(patch_ + 0.008), 0.003) * step(0.5, fract((p.x + p.y) * 60.0)); s.color = mix(s.color, {rgb('6E58B8')} * (0.8 + 0.3 * fold), on); s.color = mix(s.color, {rgb('F7E7C2')}, stitch);""",
    # Sawdust, trodden paths and confetti nobody will sweep up.
    CircusFloor=f"""
    let big = tile_fbm2(p, vec2f(4.0), 6, 3.0); let fine = tile_noise2(p, vec2f(170.0), 6.0); let chips = tile_noise2(p, vec2f(90.0, 40.0), 11.0); let path = smoothstep(0.5, 0.6, big + 0.1 * (fine - 0.5)); s.color = mix(mix({rgb('B98C55')}, {rgb('DDB67A')}, chips), {rgb('7C5B42')}, 0.75 * path) * (0.86 + 0.24 * fine); s.high = 0.2 * chips * (1.0 - path) + 0.1 * fine - 0.35 * path;
    let g = p * 22.0; let id = floor(g); let h = hash21(id + 5.0); let q = fract(g) - 0.5 - (vec2f(hash21(id + 9.0), hash21(id + 13.0)) - 0.5) * 0.6; let a = h * 40.0; let r = vec2f(q.x * cos(a) - q.y * sin(a), q.x * sin(a) + q.y * cos(a)); let bit = (1.0 - step(0.0, box(r, vec2f(0.13, 0.07), 0.01))) * step(0.72, h);
    let tone = floor(fract(h * 31.0) * 4.0); var c = {rgb('E0463C')}; c = select(c, {rgb('F5C83C')}, tone == 1.0); c = select(c, {rgb('35A79B')}, tone == 2.0); c = select(c, {rgb('7C63D0')}, tone == 3.0); s.color = mix(s.color, c * (0.75 + 0.3 * fine), bit); s.high += 0.2 * bit;""",
    # Big blocks of blue stone, moss in the joints, darker towards the ground.
    CastleWall=f"""
    let bend = vec2f(tile_fbm2(p, vec2f(8.0), 4, 5.0), tile_fbm2(p, vec2f(8.0), 4, 15.0)) * 0.012; let b = brick((p + bend) * vec2f(4.0, 8.0), 0.05); let own = hash21(vec2f(b.y, b.z) + 3.0); let rough = tile_fbm2(p, vec2f(22.0), 6, 7.0); let damp = tile_fbm2(p, vec2f(4.0), 5, 12.0);
    let crack = (1.0 - smoothstep(0.0, 0.02, abs(tile_fbm2(p, vec2f(11.0), 5, 31.0) - 0.5))) * step(0.74, own); s.color = mix({rgb('626C80')}, {rgb('8F97A6')}, own) * (0.72 + 0.6 * rough); s.color *= (1.0 - 0.6 * b.x) * (1.0 - 0.4 * crack) * (1.08 - 0.28 * p.y);
    let moss = smoothstep(0.5, 0.62, damp + 0.35 * b.x + 0.28 * (p.y - 0.55)); s.color = mix(s.color, mix({rgb('3E5E3C')}, {rgb('6C8C4A')}, rough), 0.85 * moss * smoothstep(0.35, 0.6, rough + 0.4 * b.x)); s.high = 0.9 * (1.0 - b.x) + 0.6 * rough - 0.5 * crack;""",
    # Cobbles, worn round, with grass and puddles of mud between them.
    CastleFloor=f"""
    let c = cells(p, 13.0, 3.0); let d = smoothstep(0.03, 0.2, c.y); let own = fract(c.z * 7.31); let rough = tile_fbm2(p, vec2f(40.0), 5, 9.0); let mud = smoothstep(0.52, 0.62, tile_fbm2(p, vec2f(4.0), 5, 23.0)); let grass = tile_fbm2(p, vec2f(6.0), 5, 41.0);
    s.color = mix({rgb('6A7283')}, {rgb('9A9FA8')}, own) * (0.74 + 0.5 * rough); s.color = mix(mix({rgb('4A3D36')}, {rgb('54713E')}, smoothstep(0.42, 0.55, grass)) * (0.8 + 0.4 * rough), s.color, d); s.color = mix(s.color, {rgb('5A4A3E')} * (0.8 + 0.4 * rough), 0.8 * mud); s.high = 1.3 * d * (1.0 - 0.75 * mud) + 0.25 * rough;""",
    # The frozen lake: dark water under the ice, long white cracks with finer ones between them, trapped air and a little blown snow.
    ArcticIce=f"""
    let bend = vec2f(tile_fbm2(p, vec2f(5.0), 5, 5.0), tile_fbm2(p, vec2f(5.0), 5, 15.0)) - 0.5; let q = fract(p + bend * 0.10 + 1.0); let deep = tile_fbm2(p, vec2f(3.0), 6, 3.0); let fine = tile_fbm2(p, vec2f(36.0), 5, 9.0);
    let big = cells(q, 4.0, 3.0); let small = cells(fract(p - bend * 0.07 + 1.0), 11.0, 8.0); let wide = 0.010 + 0.026 * tile_fbm2(p, vec2f(9.0), 4, 21.0);
    let line = 1.0 - smoothstep(0.35 * wide, wide, big.y); let halo = 1.0 - smoothstep(0.0, 0.20, big.y); let hair = (1.0 - smoothstep(0.0, 0.028, small.y)) * smoothstep(0.46, 0.60, tile_fbm2(p, vec2f(4.0), 5, 33.0));
    let air = smoothstep(0.74, 0.80, tile_noise2(p, vec2f(64.0), 6.0)) * smoothstep(0.50, 0.62, tile_fbm2(p, vec2f(5.0), 4, 51.0)); let snow = smoothstep(0.56, 0.72, tile_fbm2(p, vec2f(4.0, 6.0), 6, 71.0) + 0.16 * (fine - 0.5));
    s.color = mix({rgb('0F3459')}, {rgb('2B6E9C')}, smoothstep(0.28, 0.72, deep)); s.color = mix(s.color, {rgb('5FA6C8')}, 0.42 * halo * (0.5 + 0.8 * fine)); s.color = mix(s.color, {rgb('D8EEF7')}, max(0.92 * line, max(0.55 * hair, 0.5 * air)));
    s.color = mix(s.color, {rgb('C9DDEC')}, 0.55 * snow); s.high = 0.25 * line + 0.12 * hair + 0.10 * snow;""",
)
SIZE = 1024

for name, body in SURFACES.items():
    shader.bake_shader(f"""
struct Surf {{ high: f32, color: vec3f }}
fn pill(q: vec2f, at: vec2f, half: f32, r: f32) -> f32 {{ let d = q - at; return length(vec2f(d.x, d.y - clamp(d.y, -half, half))) - r; }}
fn box(q: vec2f, half: vec2f, r: f32) -> f32 {{ let d = abs(q) - half + r; return length(max(d, vec2f(0.0))) + min(max(d.x, d.y), 0.0) - r; }}
fn brick(g: vec2f, w: f32) -> vec3f {{ let row = floor(g.y); let x = g.x + 0.5 * (row - 2.0 * floor(row * 0.5)); let cols = floor(x); let f = vec2f(0.5 - abs(fract(x) - 0.5), 0.5 - abs(fract(g.y) - 0.5)); return vec3f(1.0 - smoothstep(w * 0.6, w, min(f.x, f.y)), cols - 5.0 * floor(cols / 5.0) * step(4.5, 0.0), row); }}
fn brick2(g: vec2f, w: f32) -> f32 {{ let f = 0.5 - abs(fract(g) - 0.5); return 1.0 - smoothstep(w * 0.6, w, min(f.x, f.y)); }}
fn cells(p: vec2f, n: f32, seed: f32) -> vec3f {{ let g = p * n; let i = floor(g); let f = fract(g); var a = 9.0; var b = 9.0; var id = 0.0;
    for (var y = -1; y <= 1; y++) {{ for (var x = -1; x <= 1; x++) {{ let o = vec2f(f32(x), f32(y)); let c = i + o; let k = c - n * floor(c / n); let at = o + 0.12 + 0.76 * vec2f(hash21(k + seed), hash21(k + seed + 17.0)) - f; let d = length(at); if (d < a) {{ b = a; a = d; id = hash21(k + seed + 31.0); }} else if (d < b) {{ b = d; }} }} }} return vec3f(a, b - a, id); }}
fn surf(at: vec2f) -> Surf {{ let p = fract(at); var s: Surf; {body} return s; }}
fn shade(uv: vec2f, u: U) -> vec4f {{
    let s = surf(uv); let e = 1.5 / {SIZE}.0;
    let x = surf(uv + vec2f(e, 0.0)).high - surf(uv - vec2f(e, 0.0)).high;
    let y = surf(uv + vec2f(0.0, e)).high - surf(uv - vec2f(0.0, e)).high;
    let n = normalize(vec3f(-x, -y, 1.0 / 1.5));
    return vec4f(clamp(s.color * (0.55 + 0.45 * dot(n, normalize(vec3f(-0.35, -0.55, 0.9))) / 0.8), vec3f(0.01), vec3f(1.0)), 1.0);
}}""", out / f"{name}.png", size=SIZE, dilate_alpha=False)
