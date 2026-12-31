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
# The indoor walls and floors again, sculpted: every edge has a bevel, what stands out throws a shadow, corners collect dirt and glaze shines.
# s.shine is how much a surface mirrors the lamps.
DEEP = dict(
    # Painted blocks, a rounded mustard rail, glazed navy tiles with a chipped one here and there.
    SchoolWall=f"""
    let k = slab(p, vec2f(7.0, 14.0), 0.5); let t = slab(vec2f(p.x, p.y - 0.618), vec2f(15.0, 15.0), 0.0); let rail = 1.0 - smoothstep(0.016, 0.03, abs(p.y - 0.594)); let foot = smoothstep(0.945, 0.95, p.y);
    let low = step(0.61, p.y) * (1.0 - foot); let own = hash21(k.yz + 3.0); let tone = hash21(t.yz + 9.0); let grime = tile_fbm2(p, vec2f(3.0), 5, 7.0); let pores = tile_noise2(p, vec2f(120.0), 6.0);
    let kh = smoothstep(0.0025, 0.010, k.x); let th = smoothstep(0.0025, 0.009, t.x); let chip = smoothstep(0.60, 0.63, tile_fbm2(p, vec2f(17.0), 4, 31.0)) * step(0.80, tone);
    s.color = mix({rgb('A89C82')}, {rgb('EDE2C6')} * (0.90 + 0.13 * own), kh) * (0.97 + 0.06 * pores); s.color = mix(s.color, mix({rgb('8C8FA0')}, {rgb('2C3F7A')} * (0.80 + 0.42 * tone), th), low); s.color = mix(s.color, {rgb('C9C2B4')}, chip * low * th);
    s.color = mix(s.color, {rgb('E3A02C')}, step(0.5, rail)); s.color = mix(s.color, {rgb('6B4632')}, foot); s.color *= 1.0 - 0.22 * (grime - 0.4) - 0.24 * smoothstep(0.80, 0.95, p.y) * (0.5 + grime) * low;
    s.high = mix(1.0 * kh + 0.10 * pores, 1.0 * th - 0.35 * chip, low); s.high = mix(s.high, 2.6, rail); s.high = mix(s.high, 2.2, foot); s.shine = low * th * (1.0 - chip) + 0.4 * rail + 0.2 * foot;""",
    # Lino tiles in two tones, laid with a bevel, polished where nobody walks.
    SchoolFloor=f"""
    let k = slab(p, vec2f(4.0), 0.0); let odd = fract((k.y + k.z) * 0.5) * 2.0; let pick = hash21(k.yz + 11.0); let worn = tile_fbm2(p, vec2f(4.0), 6, 9.0); let marble = tile_fbm2(p, vec2f(14.0), 6, 2.0); let h = smoothstep(0.0015, 0.0065, k.x);
    let scuff = smoothstep(0.66, 0.78, tile_fbm2(p, vec2f(7.0, 44.0), 4, 12.0)) + smoothstep(0.68, 0.8, tile_fbm2(p, vec2f(48.0, 8.0), 4, 22.0)); let chip = smoothstep(0.66, 0.69, tile_fbm2(p, vec2f(15.0), 5, 41.0)) * (1.0 - smoothstep(0.004, 0.022, k.x));
    s.color = mix({rgb('CDBD9F')}, {rgb('98A0B0')}, odd); s.color = mix(s.color, {rgb('D69A30')}, step(0.86, pick)); s.color *= (0.90 + 0.14 * hash21(k.yz)) * (0.86 + 0.30 * marble);
    s.color = mix({rgb('5E554B')}, s.color, h); s.color = mix(s.color, {rgb('6E655A')}, 0.8 * chip); s.color *= 1.0 - 0.34 * (worn - 0.42) - 0.16 * scuff; s.high = 0.8 * h - 0.5 * chip; s.shine = 0.55 * h * (1.0 - chip) * (1.2 - worn);""",
    # Wall panels with a groove between them, a bumper rail that beds have hit, a coved skirting.
    HospitalWall=f"""
    let f = 0.5 - abs(fract(p.x * 2.0) - 0.5); let seam = 1.0 - smoothstep(0.004, 0.014, f); let grime = tile_fbm2(p, vec2f(3.0, 4.0), 5, 5.0); let peel = tile_noise2(p, vec2f(140.0), 6.0);
    let rail = 1.0 - smoothstep(0.024, 0.040, abs(p.y - 0.552)); let grip = 1.0 - smoothstep(0.004, 0.009, abs(p.y - 0.552)); let thin = 1.0 - smoothstep(0.004, 0.009, abs(p.y - 0.632)); let foot = smoothstep(0.895, 0.91, p.y);
    let screw = 1.0 - smoothstep(0.004, 0.0055, length(vec2f(f / 2.0 - 0.018, min(abs(p.y - 0.06), min(abs(p.y - 0.46), abs(p.y - 0.84)))))); let scuff = smoothstep(0.60, 0.78, tile_fbm2(p, vec2f(6.0, 70.0), 4, 12.0)) * smoothstep(0.66, 0.72, p.y) * (1.0 - foot); let hit = smoothstep(0.62, 0.68, tile_fbm2(p, vec2f(22.0, 40.0), 4, 19.0)) * rail;
    let own = hash21(vec2f(floor(p.x * 2.0), 3.0)); s.color = mix({rgb('E8E8DD')}, {rgb('CFDCD5')}, step(0.6, p.y)) * (0.95 + 0.06 * own); s.color = mix(s.color, {rgb('2A8C85')}, max(step(0.5, rail), foot)); s.color = mix(s.color, {rgb('BFD8D2')}, 0.75 * hit); s.color = mix(s.color, {rgb('E2722C')}, step(0.5, thin)); s.color = mix(s.color, {rgb('8FA3A3')}, screw);
    s.color *= (1.0 - 0.16 * (grime - 0.4) - 0.55 * seam * (1.0 - rail)) * (1.0 - 0.28 * scuff) * (1.0 - 0.22 * smoothstep(0.80, 0.90, p.y) * grime * (1.0 - foot));
    s.high = 1.0 - 1.0 * seam + 0.05 * peel; s.high = mix(s.high, 3.0 - 0.9 * grip - 0.3 * hit, rail); s.high += 0.5 * thin + 0.4 * screw; s.high = mix(s.high, 2.0, foot); s.shine = 0.35 + 0.35 * rail + 0.2 * foot - 0.3 * scuff;""",
    # Speckled lino, welded in sheets, a teal guide line let into it and wheel marks along it.
    HospitalFloor=f"""
    let speck = tile_noise2(p, vec2f(170.0), 4.0); let fleck = tile_noise2(p, vec2f(96.0), 14.0); let worn = tile_fbm2(p, vec2f(4.0), 6, 3.0); let f = 0.5 - abs(p - 0.5); let e = min(f.x, f.y); let q = slab(p, vec2f(2.0), 0.0);
    let weld = 1.0 - smoothstep(0.0012, 0.0035, q.x); let line = 1.0 - smoothstep(0.010, 0.012, abs(e - 0.045)); let cut = 1.0 - smoothstep(0.0, 0.0022, abs(abs(e - 0.045) - 0.0125)); let wheel = smoothstep(0.62, 0.74, tile_fbm2(p, vec2f(3.0, 58.0), 4, 12.0)) + smoothstep(0.64, 0.76, tile_fbm2(p, vec2f(56.0, 3.0), 4, 32.0));
    s.color = mix({rgb('B4C2BF')}, {rgb('8DA5A5')}, smoothstep(0.55, 0.75, speck)); s.color = mix(s.color, {rgb('F2F2E9')}, 0.75 * smoothstep(0.78, 0.86, fleck)); s.color = mix(s.color, {rgb('5F7C80')}, 0.6 * smoothstep(0.20, 0.13, fleck)); s.color *= 0.95 + 0.07 * hash21(q.yz + 5.0);
    s.color = mix(s.color, {rgb('2F9189')} * (0.92 + 0.12 * speck), line); s.color *= 1.0 - 0.38 * (worn - 0.42) - 0.4 * weld - 0.35 * cut - 0.13 * wheel; s.high = 0.45 - 0.45 * weld - 0.35 * cut; s.shine = 0.7 * (1.25 - worn) - 0.2 * wheel;""",
    # Heavy concrete blocks with chipped corners, an orange band that flakes, rust running from the wall bolts.
    PrisonWall=f"""
    let k = slab(p, vec2f(5.0, 10.0), 0.5); let own = hash21(k.yz + 1.0); let pores = tile_noise2(p, vec2f(150.0), 6.0); let rough = tile_fbm2(p, vec2f(30.0), 5, 9.0); let pit = smoothstep(0.80, 0.90, tile_noise2(p, vec2f(84.0), 23.0)); let grime = tile_fbm2(p, vec2f(3.0), 6, 7.0);
    let bite = 0.010 * smoothstep(0.56, 0.74, tile_fbm2(p, vec2f(12.0), 4, 13.0)); let h = smoothstep(0.003 + bite, 0.013 + 1.4 * bite, k.x); let flake = smoothstep(0.54, 0.57, tile_fbm2(p, vec2f(12.0), 5, 21.0)); let band = step(0.5, p.y) * step(p.y, 0.6) * (1.0 - flake) * h;
    let crack = (1.0 - smoothstep(0.0, 0.016, abs(tile_fbm2(p, vec2f(7.0), 5, 51.0) - 0.5))) * step(0.72, own); let b = vec2f(fract(p.x * 2.5) - 0.5, p.y - 0.25) / vec2f(2.5, 1.0); let bolt = 1.0 - smoothstep(0.011, 0.014, length(b)); let rust = smoothstep(0.012, 0.0, abs(b.x + 0.006 * (rough - 0.5))) * smoothstep(0.0, 0.02, b.y) * (1.0 - smoothstep(0.03, 0.17, b.y)) * smoothstep(0.35, 0.6, tile_fbm2(p, vec2f(60.0, 6.0), 4, 3.0) + 0.1);
    s.color = mix({rgb('5F6462')}, {rgb('979B98')} * (0.80 + 0.28 * own), h) * (0.90 + 0.20 * rough); s.color = mix(s.color, {rgb('D2662A')} * (0.86 + 0.2 * rough), band); s.color = mix(s.color, {rgb('8A4A2C')}, 0.75 * rust); s.color = mix(s.color, {rgb('6A625C')}, bolt);
    s.color *= (1.0 - 0.38 * (grime - 0.42)) * (1.0 - 0.45 * crack) * (1.0 - 0.22 * pit) * (1.0 - 0.34 * smoothstep(0.80, 1.0, p.y) * (0.5 + grime)); s.high = 1.7 * h + 0.35 * rough + 0.12 * pores - 0.35 * pit * h - 0.6 * crack + 0.18 * band + 1.0 * bolt; s.shine = 0.12 * band + 0.3 * bolt;""",
    # Plum wallpaper with raised velvet keys, a gilded rail, carved wood panels below.
    MansionWall=f"""
    let g = p * vec2f(6.0, 6.0); let row = floor(g.y); let odd = row - 2.0 * floor(row * 0.5); let c = vec2f(fract(g.x + odd * 0.5) - 0.5, fract(g.y) - 0.5); let ring = abs(length(c - vec2f(0.0, -0.17)) - 0.105); let stem = pill(c, vec2f(0.0, 0.08), 0.14, 0.012); let bit = max(abs(c.x - 0.055) - 0.05, min(abs(c.y - 0.14), abs(c.y - 0.21)) - 0.016);
    let frame = abs(abs(c.x) + abs(c.y) * 0.9 - 0.47); let key = 1.0 - smoothstep(0.020, 0.040, min(ring, min(stem, bit))); let lace = 1.0 - smoothstep(0.006, 0.020, frame); let dot_ = 1.0 - smoothstep(0.02, 0.035, abs(frame - 0.045) + 0.02 * step(0.35, fract((c.x + c.y * 3.0) * 9.0)));
    let up = p.y - 0.640; let rail = 1.0 - smoothstep(0.016, 0.022, abs(up)); let bead = 1.0 - smoothstep(0.004, 0.010, abs(abs(up) - 0.010)); let low = step(0.655, p.y); let foot = smoothstep(0.958, 0.964, p.y); let old = tile_fbm2(p, vec2f(3.0), 5, 9.0); let thread = tile_noise2(p, vec2f(240.0, 60.0), 5.0);
    let q = vec2f(fract(p.x * 4.0) - 0.5, (p.y - 0.808) * 4.0); let d = box(q, vec2f(0.385, 0.46), 0.03) / 4.0; let grain = tile_fbm2(p, vec2f(90.0, 4.0), 5, 3.0); let sink = smoothstep(0.0, -0.012, d); let lift = smoothstep(-0.026, -0.044, d); let bevel = smoothstep(0.010, 0.0, abs(d + 0.004));
    s.color = mix({rgb('43245C')}, {rgb('8A62AE')}, max(0.85 * key, 0.45 * lace)) * (0.93 + 0.12 * thread) * (1.12 - 0.42 * (old - 0.25)); let wood = mix({rgb('4A2418')}, {rgb('7E4630')}, grain) * (1.0 - 0.10 * sink + 0.14 * lift); s.color = mix(s.color, wood, low); s.color = mix(s.color, {rgb('4A2418')} * (0.8 + 0.4 * grain), foot);
    s.color = mix(s.color, {rgb('C98F36')} * (1.0 - 0.18 * bead), rail); s.color = mix(s.color, {rgb('B9822F')}, 0.75 * bevel * low * (1.0 - foot)); s.high = 0.30 * key + 0.12 * lace + 0.05 * thread; s.high = mix(s.high, 1.6 - 1.4 * sink + 1.2 * lift + 0.45 * bevel + 0.12 * grain, low); s.high = mix(s.high, 2.6, foot); s.high = mix(s.high, 3.0 - 0.9 * bead, rail); s.shine = 0.45 * low + 0.7 * rail + 0.25 * key;""",
    # Parquet in blocks of three with a bevel round every board, waxed, some boards a little lower.
    MansionFloor=f"""
    let g = p * 12.0; let block = floor(g / 3.0); let turn = fract((block.x + block.y) * 0.5) * 2.0; let l = fract(g / 3.0) * 3.0; let across = select(l.x, l.y, turn > 0.5); let along = select(l.y, l.x, turn > 0.5); let board = floor(across); let f = 0.5 - abs(fract(across) - 0.5); let ends = 1.5 - abs(along - 1.5);
    let h = smoothstep(0.018, 0.085, min(f, ends)); let own = hash21(block * 3.0 + vec2f(board, turn * 7.0)); let other = hash21(block * 5.0 + vec2f(board, turn * 3.0) + 40.0); let grain = select(tile_fbm2(p, vec2f(150.0, 9.0), 5, 5.0), tile_fbm2(p, vec2f(9.0, 150.0), 5, 5.0), turn > 0.5); let wear = tile_fbm2(p, vec2f(4.0), 6, 27.0);
    s.color = mix({rgb('54291F')}, {rgb('9A5E3C')}, 0.75 * own + 0.35 * (grain - 0.3)) * (0.70 + 0.62 * grain); s.color = mix(s.color, s.color * vec3f(0.92, 0.80, 0.98), step(0.7, other)); s.color = mix({rgb('241110')}, s.color, h); s.color *= 1.1 - 0.42 * (wear - 0.25); s.high = 0.9 * h + 0.16 * grain + 0.35 * other; s.shine = 0.75 * h * (1.2 - wear);""",
    # Deep coffers: heavy beams, a gilded moulding, plum cloth with a rosette in the middle.
    MansionCeiling=f"""
    let q = fract(p * 2.0) - 0.5; let c = abs(q); let e = max(c.x, c.y); let beam = smoothstep(0.405, 0.425, e); let gold = 1.0 - smoothstep(0.012, 0.022, abs(e - 0.385)); let cove = smoothstep(0.31, 0.37, e); let grain = select(tile_fbm2(p, vec2f(8.0, 90.0), 5, 3.0), tile_fbm2(p, vec2f(90.0, 8.0), 5, 3.0), c.x > c.y);
    let r = length(q); let t = atan2(q.y, q.x); let petal = 1.0 - smoothstep(0.0, 0.025, r - 0.115 - 0.035 * cos(t * 8.0)); let core = 1.0 - smoothstep(0.030, 0.045, r); let cloth = tile_noise2(p, vec2f(200.0), 5.0); let old = tile_fbm2(p, vec2f(3.0), 5, 19.0); let miter = 1.0 - smoothstep(0.0, 0.006, abs(c.x - c.y)); let nail = 1.0 - smoothstep(0.014, 0.022, length(c - vec2f(0.46)));
    s.color = {rgb('3F2358')} * (0.90 + 0.16 * cloth); s.color = mix(s.color, {rgb('4E2A1C')} * (0.72 + 0.62 * grain), max(beam, step(0.31, e))); s.color = mix(s.color, {rgb('C48C34')}, max(gold, max(0.9 * petal, nail * beam))); s.color *= (1.12 - 0.4 * (old - 0.25)) * (1.0 - 0.35 * miter * step(0.31, e) * (1.0 - beam)); s.high = 0.6 * cove + 2.6 * beam + 0.9 * gold + 0.12 * grain * beam + 0.7 * petal * (0.6 + 0.4 * cos(t * 8.0)) + 0.7 * core + 0.8 * nail * beam; s.shine = 0.7 * max(gold, petal) + 0.3 * beam;""",
    # Padded wall panels with rounded edges and hex bolts, a vent with real slats, a service line, kick plates that have been kicked.
    StationWall=f"""
    let q = vec2f(fract(p.x * 2.0) - 0.5, p.y); let w = vec2f(q.x / 2.0, q.y); let up = box(w - vec2f(0.0, 0.285), vec2f(0.236, 0.262), 0.03); let mid = box(w - vec2f(0.0, 0.705), vec2f(0.236, 0.092), 0.022); let low = box(w - vec2f(0.0, 0.912), vec2f(0.236, 0.072), 0.018); let d = min(up, min(mid, low)); let puff = smoothstep(0.0, -0.022, d);
    let inset = box(w - vec2f(0.0, 0.29), vec2f(0.17, 0.165), 0.02); let press = smoothstep(0.004, -0.006, inset); let mouth = 1.0 - smoothstep(-0.003, 0.002, box(w - vec2f(0.0, 0.705), vec2f(0.155, 0.055), 0.01)); let slat = 0.5 + 0.5 * cos(p.y * 45.0 * 6.2832); let line = 1.0 - smoothstep(0.009, 0.013, abs(p.y - 0.580)); let grime = tile_fbm2(p, vec2f(4.0), 5, 5.0);
    let a = vec2f(abs(w.x) - 0.205, abs(w.y - 0.285) - 0.23); let bolt = 1.0 - smoothstep(0.009, 0.012, length(a)); let sock = 1.0 - smoothstep(0.0035, 0.0055, length(a)); let scuff = smoothstep(0.58, 0.72, tile_fbm2(p, vec2f(9.0, 80.0), 4, 12.0)) * step(0.84, p.y); let own = hash21(vec2f(floor(p.x * 2.0), 7.0));
    s.color = {rgb('DCE3EA')} * (0.95 + 0.05 * own); s.color = mix(s.color, {rgb('C3CDDA')}, press); s.color = mix(s.color, {rgb('46536C')}, step(0.835, p.y)); s.color = mix(s.color, mix({rgb('1E2636')}, {rgb('A9B6C8')}, slat), mouth); s.color = mix({rgb('232B3C')}, s.color, smoothstep(0.002, -0.004, d)); s.color = mix(s.color, {rgb('EE8A2C')}, line); s.color = mix(s.color, {rgb('8995A8')}, bolt); s.color *= (1.0 - 0.22 * (grime - 0.4)) * (1.0 - 0.6 * sock) * (1.0 + 0.35 * scuff);
    s.high = 2.6 * puff - 0.8 * press; s.high = mix(s.high, 1.0 + 1.3 * slat, mouth); s.high += 0.8 * bolt - 0.7 * sock; s.high = mix(s.high, 1.6, line); s.shine = 0.6 * puff + 0.3 * line;""",
    # Deck plates with round studs, a screwed frame and shiny tracks where boots go.
    StationFloor=f"""
    let g = p * 2.0; let c = 0.5 - abs(fract(g) - 0.5); let e = min(c.x, c.y); let plate = smoothstep(0.008, 0.026, e); let own = hash21(floor(g)); let h = fract(p * 20.0) - 0.5; let r = length(h); let inner = smoothstep(0.075, 0.080, e); let studs = sqrt(max(0.0, 1.0 - (r * r) / 0.085)) * inner; let rim = 1.0 - smoothstep(0.0, 0.004, abs(e - 0.066));
    let bolt = 1.0 - smoothstep(0.015, 0.020, length(c - vec2f(0.045))); let slot = bolt * (1.0 - smoothstep(0.003, 0.005, abs(c.x - c.y))); let worn = tile_fbm2(p, vec2f(4.0), 6, 13.0); let brushed = tile_noise2(p, vec2f(20.0, 260.0), 3.0); let scratch = smoothstep(0.66, 0.74, tile_fbm2(p, vec2f(7.0, 66.0), 4, 9.0));
    s.color = {rgb('748196')} * (0.90 + 0.16 * own) * (0.93 + 0.12 * brushed); s.color = mix(s.color, {rgb('B4C0D0')}, 0.65 * smoothstep(0.45, 0.95, studs)); s.color = mix({rgb('1D2432')}, s.color, plate); s.color = mix(s.color, {rgb('98A4B6')}, bolt); s.color *= (1.0 - 0.40 * (worn - 0.42)) * (1.0 - 0.6 * slot) * (1.0 - 0.3 * rim) + 0.16 * scratch * plate; s.high = 2.0 * plate + 1.1 * studs - 0.4 * rim + 0.8 * bolt - 0.7 * slot; s.shine = 0.6 * plate;""",
    # Green damask in raised velvet, a gilded rail with beads, marble slabs with polished edges.
    MuseumWall=f"""
    let g = p * vec2f(5.0, 5.0); let row = floor(g.y); let odd = row - 2.0 * floor(row * 0.5); let c = vec2f(fract(g.x + 0.5 * odd) - 0.5, fract(g.y) - 0.5); let r = length(c); let t = atan2(c.y, c.x);
    let petal = 1.0 - smoothstep(0.0, 0.03, r - 0.15 - 0.09 * abs(cos(t * 2.0))); let vein_ = smoothstep(0.03, 0.0, abs(sin(t * 2.0)) * r) * petal; let core = 1.0 - smoothstep(0.040, 0.060, r); let ring = 1.0 - smoothstep(0.008, 0.024, abs(r - 0.38 + 0.035 * cos(t * 8.0))); let bud = 1.0 - smoothstep(0.03, 0.05, abs(abs(c.x) - 0.5) + abs(abs(c.y) - 0.0) * 0.6); let ink = clamp(max(petal - 0.6 * vein_, max(0.75 * ring, bud)), 0.0, 1.0);
    let thread = tile_noise2(p, vec2f(60.0, 240.0), 5.0); let old = tile_fbm2(p, vec2f(3.0), 5, 9.0); let low = step(0.70, p.y); let y = p.y - 0.685; let rail = 1.0 - smoothstep(0.017, 0.023, abs(y)); let bead = sqrt(max(0.0, 1.0 - pow(length(vec2f(fract(p.x * 44.0) - 0.5, y * 44.0)) / 0.42, 2.0))); let foot = smoothstep(0.955, 0.962, p.y);
    let slab_ = 0.5 - abs(fract(p.x * 4.0) - 0.5); let id = floor(p.x * 4.0); let edge = smoothstep(0.006, 0.030, min(slab_, (0.955 - p.y) * 4.0)); let vein = 1.0 - smoothstep(0.0, 0.05, abs(tile_fbm2(p, vec2f(5.0, 7.0), 6, 4.0) - 0.48)); let cloud = tile_fbm2(p, vec2f(8.0), 5, 24.0);
    s.color = mix({rgb('1D4640')}, {rgb('4E8A78')}, ink) * (0.92 + 0.14 * thread) * (1.14 - 0.42 * (old - 0.25)); s.color = mix(s.color, {rgb('C79A45')}, 0.8 * core * (1.0 - low)); let stone = mix({rgb('E2D8C6')}, {rgb('8F857A')}, 0.55 * vein + 0.35 * (cloud - 0.35)) * (0.94 + 0.08 * hash21(vec2f(id, 2.0))); s.color = mix(s.color, mix({rgb('6A6158')}, stone, edge), low);
    s.color = mix(s.color, {rgb('3C4A46')} * (0.9 + 0.3 * cloud), foot); s.color = mix(s.color, {rgb('CB9A3E')}, rail); s.high = 0.32 * ink + 0.3 * core + 0.05 * thread; s.high = mix(s.high, 1.5 * edge, low); s.high = mix(s.high, 2.4, foot); s.high = mix(s.high, 2.2 + 1.0 * bead, rail); s.shine = 0.2 * ink + 0.8 * low + 0.7 * rail;""",
    # Polished stone in two tones, cut with a bevel, brass let in where four tiles meet.
    MuseumFloor=f"""
    let k = slab(p, vec2f(4.0), 0.0); let odd = fract((k.y + k.z) * 0.5) * 2.0; let f = 0.5 - abs(fract(p * 4.0) - 0.5); let vein = 1.0 - smoothstep(0.0, 0.035, abs(tile_fbm2(p, vec2f(6.0), 6, 3.0 + odd * 9.0) - 0.5)); let fine = 1.0 - smoothstep(0.0, 0.03, abs(tile_fbm2(p, vec2f(13.0), 5, 33.0) - 0.5)); let cloud = tile_fbm2(p, vec2f(8.0), 6, 17.0); let worn = tile_fbm2(p, vec2f(3.0), 5, 27.0);
    let gd = f.x + f.y; let gem = 1.0 - smoothstep(0.112, 0.118, gd); let gem2 = 1.0 - smoothstep(0.060, 0.075, gd); let h = smoothstep(0.0012, 0.0055, k.x) * smoothstep(0.122, 0.142, gd); let light = mix({rgb('DDD3C0')}, {rgb('9A8E7E')}, 0.55 * vein + 0.2 * fine + 0.4 * (cloud - 0.35)); let dark = mix({rgb('38474A')}, {rgb('93A8A2')}, 0.55 * vein + 0.18 * fine + 0.3 * (cloud - 0.35));
    s.color = mix(light, dark, odd) * (0.93 + 0.10 * hash21(k.yz + 3.0)); s.color = mix({rgb('4B443B')}, s.color, h); s.color = mix(s.color, {rgb('C99C42')} * (1.0 - 0.22 * gem2), gem); s.color *= 1.0 - 0.22 * (worn - 0.42); s.high = 0.7 * h; s.high = mix(s.high, 0.9 - 0.3 * gem2, gem); s.shine = (0.9 * h + 0.6 * gem) * (1.25 - worn);""",
)
SIZE = 1024

PLAIN = """fn shade(uv: vec2f, u: U) -> vec4f {
    let s = surf(uv); let e = 1.5 / SIZE_PX;
    let x = surf(uv + vec2f(e, 0.0)).high - surf(uv - vec2f(e, 0.0)).high;
    let y = surf(uv + vec2f(0.0, e)).high - surf(uv - vec2f(0.0, e)).high;
    let n = normalize(vec3f(-x, -y, 1.0 / 1.5));
    return vec4f(clamp(s.color * (0.55 + 0.45 * dot(n, normalize(vec3f(-0.35, -0.55, 0.9))) / 0.8), vec3f(0.01), vec3f(1.0)), 1.0);
}"""
SCULPTED = """fn shade(uv: vec2f, u: U) -> vec4f {
    let s = surf(uv); let px = 1.0 / SIZE_PX;
    let near = vec2f(surf(uv + vec2f(1.5 * px, 0.0)).high - surf(uv - vec2f(1.5 * px, 0.0)).high, surf(uv + vec2f(0.0, 1.5 * px)).high - surf(uv - vec2f(0.0, 1.5 * px)).high);
    var dark = 0.0; var edge = 0.0;                      // corners collect dirt, edges get polished
    for (var i = 0; i < 8; i++) { let a = f32(i) * 0.7854 + 0.3; let way = vec2f(cos(a), sin(a)) * px;
        dark += clamp(surf(uv + way * 5.0).high - s.high, 0.0, 1.2) * 0.6 + clamp(surf(uv + way * 13.0).high - s.high, 0.0, 1.2) * 0.4; edge += clamp(s.high - surf(uv + way * 4.0).high, 0.0, 0.8); }
    var shadow = 0.0;                                    // the lamp hangs above and to the left
    for (var i = 1; i <= 7; i++) { let far = f32(i) * 2.5; shadow = max(shadow, surf(uv + vec2f(-0.5, -0.86) * far * px).high - s.high - far * 0.055); }
    let n = normalize(vec3f(-near * 0.8, 1.0)); let lit = dot(n, normalize(vec3f(-0.35, -0.6, 0.9))) / 0.79; let gleam = pow(clamp(dot(n, normalize(vec3f(-0.22, -0.42, 0.95))), 0.0, 1.0), 40.0);
    var c = s.color * (0.42 + 0.58 * clamp(lit, 0.0, 1.5)) * (1.0 - 0.55 * clamp(dark / 5.0, 0.0, 1.0)) * (1.0 - 0.42 * clamp(shadow * 1.6, 0.0, 1.0));
    c = c * (1.0 + 0.22 * clamp(edge / 3.0, 0.0, 1.0)) + vec3f(1.0, 0.97, 0.9) * 0.10 * s.shine * gleam * smoothstep(0.01, 0.12, length(near));
    return vec4f(clamp(c, vec3f(0.01), vec3f(1.0)), 1.0);
}"""

for name, body in {**SURFACES, **DEEP}.items():
    shader.bake_shader(f"""
struct Surf {{ high: f32, color: vec3f, shine: f32 }}
fn pill(q: vec2f, at: vec2f, half: f32, r: f32) -> f32 {{ let d = q - at; return length(vec2f(d.x, d.y - clamp(d.y, -half, half))) - r; }}
fn box(q: vec2f, half: vec2f, r: f32) -> f32 {{ let d = abs(q) - half + r; return length(max(d, vec2f(0.0))) + min(max(d.x, d.y), 0.0) - r; }}
fn brick(g: vec2f, w: f32) -> vec3f {{ let row = floor(g.y); let x = g.x + 0.5 * (row - 2.0 * floor(row * 0.5)); let cols = floor(x); let f = vec2f(0.5 - abs(fract(x) - 0.5), 0.5 - abs(fract(g.y) - 0.5)); return vec3f(1.0 - smoothstep(w * 0.6, w, min(f.x, f.y)), cols - 5.0 * floor(cols / 5.0) * step(4.5, 0.0), row); }}
fn brick2(g: vec2f, w: f32) -> f32 {{ let f = 0.5 - abs(fract(g) - 0.5); return 1.0 - smoothstep(w * 0.6, w, min(f.x, f.y)); }}
// How far to the edge of a tile, in pictures, then its column and row. Every second row is moved by `shift`.
fn slab(p: vec2f, n: vec2f, shift: f32) -> vec3f {{ let row = floor(p.y * n.y); let x = p.x * n.x + shift * (row - 2.0 * floor(row * 0.5)); let col = floor(x); let f = vec2f(0.5 - abs(fract(x) - 0.5), 0.5 - abs(fract(p.y * n.y) - 0.5)) / n; return vec3f(min(f.x, f.y), col - n.x * floor(col / n.x), row); }}
fn cells(p: vec2f, n: f32, seed: f32) -> vec3f {{ let g = p * n; let i = floor(g); let f = fract(g); var a = 9.0; var b = 9.0; var id = 0.0;
    for (var y = -1; y <= 1; y++) {{ for (var x = -1; x <= 1; x++) {{ let o = vec2f(f32(x), f32(y)); let c = i + o; let k = c - n * floor(c / n); let at = o + 0.12 + 0.76 * vec2f(hash21(k + seed), hash21(k + seed + 17.0)) - f; let d = length(at); if (d < a) {{ b = a; a = d; id = hash21(k + seed + 31.0); }} else if (d < b) {{ b = d; }} }} }} return vec3f(a, b - a, id); }}
fn surf(at: vec2f) -> Surf {{ let p = fract(at); var s: Surf; {body} return s; }}
{(SCULPTED if name in DEEP else PLAIN).replace('SIZE_PX', f'{SIZE}.0')}
""", out / f"{name}.png", size=SIZE, dilate_alpha=False)
