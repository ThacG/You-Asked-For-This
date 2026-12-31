"""Colours and surfaces only the graveyard uses. They are added to the shared tables while it is built or baked, the shared files stay as they are.

Moss, lichen and the joints between stones are painted into the baked picture, not modelled. Where they grow follows the way a surface
looks (upwards), its height above the ground and a noise that runs on across every edge. The front of a gravestone stays clean, because the game
writes there."""
import looks
import palette

VERSION = 14          # goes up when the painting below changes, so that everything is baked again
WANTED = {           # name: what it should look like, and the field of the plain palette it borrows
    "gstone": ("9D8174", "tan"), "gstoneD": ("826E68", "stone"), "gstoneL": ("B59D8E", "tan"), "gangel": ("B79C8D", "tan"), "gslate": ("6A656B", "stoneD"), "gslateD": ("504C54", "charcoal"), "gslateB": ("83786F", "stone"),
    "gwood": ("7E4B2C", "woodM"), "gwoodD": ("55331F", "woodD"), "gwoodL": ("A4693C", "woodL"), "giron": ("3D3231", "charcoal"), "gironL": ("7A5C4C", "gunmetal"), "gbronze": ("8E6231", "crust"), "gbronzeG": ("5E7A56", "leafA"),
    "gbark": ("6E4A38", "woodM"), "gbarkL": ("85604A", "woodM"), "gcyp": ("3B4B2C", "leafC"), "gcypL": ("566636", "leafA"), "gcypD": ("26331F", "darkgreen"), "gheath": ("D070BC", "violet"), "gheathL": ("EBA0D8", "lilac"), "gheathD": ("A3529C", "leather"),
    "ggrass": ("E8AC4A", "crust"), "ggrassD": ("A8752F", "copper"), "ggreen": ("7A7F2C", "moss"), "gleaf": ("D9692A", "orange"), "gleafD": ("A8431F", "brick"), "gleafY": ("E39A35", "yellow"), "gearth": ("6A4632", "bark"), "gearthD": ("442C20", "soil"), "gturf": ("8E7A38", "crust"), "gturfD": ("6E6230", "moss"),
    "gred": ("C03F2A", "red"), "gzinc": ("9BA0A3", "steel"), "gpot": ("B96A42", "brick"), "gwax": ("8FE0B4", "mint"), "gmoss": ("7E7F28", "moss"), "gwhite": ("F1E8DA", "ceramic"), "gflowerY": ("F0C04A", "yellow"),
    "gviolet": ("8660AE", "violet"), "gvioletD": ("6A4690", "leather"), "gpetal": ("EFE4CC", "ceramic"), "gribbon": ("93709A", "lilac"), "golive": ("69752F", "moss"), "golived": ("505E2A", "darkgreen"), "gsere": ("B28E42", "crust"), "gleafG": ("8C9A3E", "moss"), "gurn": ("9C9282", "stone"), "gurnL": ("B7AC98", "tan")}
F = looks.Finish
FINISHES = {
    #              photo              tile  tint  rough       metal wear under    relief
    "tomb": (F("rock_face_03", 3.4, .95, (.62, .95), 0, .75, "E3CDBE", .34), (.42, .03, 4.4, -.45, None)),        # a cut stone that has stood outside
    "carving": (F("sandstone_cracks", 6, .95, (.6, .92), 0, .55, "E2D0BE", .3), (.3, .05, 6, .02, None)),     # the angel, softer
    "ashlar": (F("rock_face_03", 6, .93, (.62, .95), 0, .5, "D8C6B2", .42), (.36, .06, 9, -1, None)),         # a wall of cut blocks
    "roofstone": (F("sandstone_cracks", 7, .94, (.6, .9), 0, .5, "A9A6AA", .42), (.3, .04, 6, .2, None)),
    "boards": (F("rough_wood", 5.1, .88, (.55, .9), 0, .5, "C08A5A", .7, True), (.25, 0, 9, -1, None)),
    "oldiron": (F("metal_plate_02", 4, .96, (.36, .66), .2, .5, "8F7163", .3), (.3, .1, 6, -1, None)),
    "bronzework": (F("metal_plate_02", 4, .95, (.36, .66), .3, .7, "D9A45A", .35), (.3, .1, 6, -1, "54785C")),
    "mossbark": (F("bark_brown_02", 3.4, .86, (.6, .92), 0, .4, "B98A62", .95, True), (.35, 0, 9, -1, None)),
    "turf": (F("curly_teddy_natural", 3.4, .85, (.72, .97), 0, .2, "C2AE62", .9), (.3, 0, 9, .15, None)),              # dry grass on the hills
    "clod": (F("brown_mud", 4, .8, (.7, .97), 0, .2, "9A6E50", .8), (.3, .1, 5, .1, None))}
#            how much moss grows on top, how much at the foot, how much below an upper edge, lichen
GROW = {"tomb": (1.1, 1.25, 1.5, 1), "carving": (.55, .3, 0, .35), "ashlar": (1.1, .6, 0, .5), "roofstone": (.98, 0, 0, .08), "boards": (0, .35, 0, 0), "mossbark": (1.7, .7, .5, 0), "clod": (0, 0, 0, 0), "turf": (.45, 0, 0, 0)}
MOSS, MOSSL, MOSSD = "7A7420", "A39A36", "44400F"


def add(kit=None):
    for name, (hexa, like) in WANTED.items():                      # the bake mixes a fifth of grey into every colour
        c = [int(hexa[i:i+2], 16) for i in (0, 2, 4)]
        mean = sum(c)/3
        strong = "".join(f"{round(max(0, min(255, (v-.2*mean)/.8))):02X}" for v in c)
        palette.MORE[name] = (strong, like)
        palette.SWATCHES[name] = (strong, *palette.SWATCHES[like][1:])
        looks.DEFAULT[name] = "plastic"
    for name, (finish, wear) in FINISHES.items():
        looks.FINISH[name] = finish
        looks.WEAR[name] = (*wear, VERSION, GROW.get(name))
    if kit:
        kit.FAMILIES += tuple(FINISHES)


def paint_on(surface):
    """Teaches the bake to paint what grows on the stones."""
    import numpy as np
    plain, weather, whole = surface.sample, surface.weather, surface.paint
    now = {}

    def number(c, k):
        h = (c[:, 0]*73856093) ^ (c[:, 1]*19349663) ^ (c[:, 2]*83492791) ^ (k*961748927)
        h = (h ^ (h >> 13))*1274126177 & 0x7fffffff
        return ((h ^ (h >> 16)) & 0xffff).astype("f")/65535

    def noise(p, step, k):
        q = p/step
        at = np.floor(q).astype(np.int64)
        t = q-at
        t = t*t*(3-2*t)
        out = np.zeros(len(p), "f")
        for i in range(8):
            d = np.array([i & 1, i >> 1 & 1, i >> 2])
            out += number(at+d, k)*np.prod(np.where(d, t, 1-t), 1)
        return out

    def blocks(pos, flat):
        """Cut blocks in level rows: distance to the joint, which side of it, and a number for each block."""
        side = np.column_stack([flat[:, 2], 0*flat[:, 0], -flat[:, 0]])
        long = np.linalg.norm(side, axis=1, keepdims=True)
        side = np.where(long > .1, side/np.maximum(long, 1e-6), np.array([1, 0, 0], "f")).astype("f")
        rise = np.cross(flat, side)
        run, up = (pos*side).sum(1), np.where(long[:, 0] > .1, pos[:, 1], pos[:, 2])
        high, wide = 1.85, 3.3
        row = np.floor(up/high)
        cell = np.column_stack([row, row*0+np.round(side[:, 0]*3), row*0]).astype(np.int64)
        run = run+number(cell, 3)*wide+.05*np.sin(up*2.1)
        col = np.floor(run/wide)
        cut = .3+.4*number(np.column_stack([row, col, cell[:, 1]]).astype(np.int64), 5)      # every field holds a long and a short block
        t = run/wide-col
        left = t < cut
        x = np.where(left, t, t-cut)*wide
        w = np.where(left, cut, 1-cut)*wide
        y = up-row*high
        who = number(np.column_stack([row, col*2+left, cell[:, 1]]).astype(np.int64), 7)
        wave = (noise(pos, .5, 11)-.5)*.13
        dx, dy = w/2-np.abs(x-w/2), high/2-np.abs(y-high/2)
        r = .32
        cx, cy = np.maximum(r-dx, 0), np.maximum(r-dy, 0)
        far = r-np.hypot(cx, cy)
        near = np.where((cx > 0) & (cy > 0), far, np.minimum(dx, dy))+wave
        sx, sy = np.sign(x-w/2)*(dx < dy), np.sign(y-high/2)*(dy <= dx)
        return near.astype("f"), side*sx[:, None]+rise*sy[:, None], who

    def growth(pos, flat, family):
        """0 to 1: how much moss covers a point."""
        top, foot, hang, _ = np.array(GROW[family])*now["grow"]
        n = noise(pos, 1.5, 1)*.5+noise(pos, .62, 2)*.32+noise(pos, .24, 3)*.18
        up = flat[:, 1].clip(0, 1)
        big = min(1.6, .2*now["high"])
        m = n-.94+top*.5*np.clip((up-.3)*2, 0, 1)+foot*.62*np.clip(1-pos[:, 1]/(big*1.1), 0, 1)
        if hang:                                                    # runs down from the upper edge
            m += hang*.5*np.clip(1-(now["top"]-pos[:, 1])/(big*1.3), 0, 1)*np.clip(1-up*3, 0, 1)*(.5+noise(pos*np.array([1, .22, 1], "f"), .3, 4))
        if now["front"]:
            m -= .5*face(pos, flat)
        if now["walk"]:                                             # where people walk
            m -= .42*(flat[:, 1] > .9)*(pos[:, 1] < now["walk"])
        return np.clip((m+.02)*7, 0, 1).astype("f")

    def face(pos, flat):
        """Where the words go."""
        a, b, w = now["front"]
        inside = np.clip((w-np.abs(pos[:, 0]))*3, 0, 1)*np.clip((pos[:, 1]-a)*3, 0, 1)*np.clip((b-pos[:, 1])*3, 0, 1)
        return inside*(flat[:, 2] > .7)

    def sample(finish, pos, frame, flat, offset, density):
        family = next((k for k, v in looks.FINISH.items() if v is finish), None)
        now["family"] = None
        out = plain(finish, pos, frame, flat, offset, density)
        if family not in FINISHES:
            return out
        mean, detail, relief, rough, height = out
        p = pos+now["mid"]
        now.update(family=family, flat=flat)
        if family == "ashlar":
            near, way, who = blocks(p, flat)
            slope = np.clip(1-near/.2, 0, 1)
            relief = relief*.8+way*(slope*1.5)[:, None]
            now.update(joint=np.clip(1-(near-.02)/.07, 0, 1), rim=np.clip(1-np.abs(near-.17)/.08, 0, 1), who=who)
        if family in GROW and any(GROW[family][:3]):
            m = growth(p, flat, family)
            _, soft, bump, r2, h2 = plain(looks.FINISH["moss"], pos, frame, flat, offset, density)
            keep = m[:, None]
            detail, relief, rough, height = detail*(1-keep)+soft*1.2*keep, relief*(1-keep)+bump*1.5*keep, rough*(1-m)+m, height*(1-m)-.5*m
            now["moss"], now["fluff"] = m, h2
        else:
            now["moss"] = None
        return mean, detail, relief, rough, height

    def grow(colour, pos, family):
        if family not in FINISHES:
            return weather(colour, pos, family)
        held = looks.WEAR[family]
        looks.WEAR[family] = held[:5]
        try:
            weather(colour, pos, family)
        finally:
            looks.WEAR[family] = held
        flat = now["flat"]
        colour *= (.9+.2*noise(pos, 2.7, 21))[:, None]*np.array([1, .985, .97])**(noise(pos, 3.9, 22)*6-3)[:, None]      # big soft stains
        if family == "ashlar":
            who = now["who"]
            colour *= (.84+.3*who)[:, None]*np.column_stack([1+.05*(who*7 % 1-.5), who*0+1, 1-.09*(who*13 % 1-.5)])
            colour += (rgb("E4D2BC")-colour)*(now["rim"]*.26)[:, None]
            colour += (rgb("3E322C")-colour)*(now["joint"]*.8)[:, None]
        if family in ("tomb", "ashlar", "carving"):                       # small pits, dark with a light lower lip
            one, _, who = surface.cells(pos+(noise(pos, .1, 51)[:, None]-.5)*.05, .36, 4)
            size = (.03+.07*who**2)*(who > (.62 if family != "carving" else .97))
            pit, lip = np.clip((size-one)/.02, 0, 1), np.clip(1-np.abs(one-size-.025)/.025, 0, 1)*(size > 0)
            colour *= (1-.5*pit)[:, None]
            colour += (rgb("E8D6C6")-colour)*(.2*lip)[:, None]
            colour *= (.95+.1*noise(pos, .11, 52))[:, None]
        if family == "oldiron":                                             # rust in flecks
            m = np.clip((noise(pos, .5, 61)*.5+noise(pos, .13, 62)*.5-.6)*11, 0, 1)[:, None]
            colour += (rgb("9A4E26")-colour)*m*.75
        for line in now["cracks"] if family == "tomb" else ():               # a crack goes through the whole stone
            x, y = pos[:, 0]+(noise(pos, .3, 71)-.5)*.16, pos[:, 1]+(noise(pos, .3, 72)-.5)*.16
            far = np.full(len(pos), 9., "f")
            for (ax, ay, aw), (bx, by, bw) in zip(line, line[1:]):
                t = np.clip(((x-ax)*(bx-ax)+(y-ay)*(by-ay))/((bx-ax)**2+(by-ay)**2), 0, 1)
                far = np.minimum(far, np.hypot(x-ax-(bx-ax)*t, y-ay-(by-ay)*t)-(aw+(bw-aw)*t))
            colour += (rgb("2E221D")-colour)*(np.clip(1-far/.025, 0, 1)*.88)[:, None]
            colour += (rgb("E6D2C2")-colour)*(np.clip(1-np.abs(far-.05)/.03, 0, 1)*.42)[:, None]
        lichen = GROW.get(family, (0, 0, 0, 0))[3]
        if lichen:
            spread = noise(pos, 2.3, 31)*.7+noise(pos, .9, 32)*.3
            bend = np.column_stack([noise(pos, .16, 33+i) for i in range(3)])*.1
            one, two, who = surface.cells(pos+bend, .46, 9)
            here = np.clip((spread-.63+.05*lichen)*14, 0, 1)*(who > .3)
            for x, y, r in now["spots"]:                                    # clusters where the picture has them
                near = np.hypot(pos[:, 0]-x, pos[:, 1]-y)+(noise(pos, .3, 39)-.5)*.3
                here = np.maximum(here, np.clip((r-near)*9, 0, 1)*(who > .08))
            if now["front"]:
                here = here*(1-face(pos, flat))
            size = .15+.13*who
            disc = np.clip((size-one)/.03, 0, 1)*here
            ring = np.clip(1-np.abs(one-size*.62)/.035, 0, 1)*here
            shade = np.clip(1-np.abs(one-size-.03)/.05, 0, 1)*here
            colour *= (1-.3*shade)[:, None]
            colour += (rgb("DDD2C0")-colour)*(disc*.82)[:, None]
            colour *= (1-.13*ring)[:, None]
        m = now["moss"]
        if m is not None:
            edge = np.clip(1-np.abs(m-.12)/.12, 0, 1)*(m > 0)
            colour *= (1-.34*edge)[:, None]
            tone = np.clip(noise(pos, .5, 41)*.7+.3*now["fluff"]+.15*flat[:, 1], 0, 1)[:, None]
            green = np.where(tone < .45, rgb(MOSSD)+(rgb(MOSS)-rgb(MOSSD))*(tone/.45), rgb(MOSS)+(rgb(MOSSL)-rgb(MOSS))*((tone-.45)/.55))
            colour += (green+colour*0+(now["fluff"][:, None]*9)-colour)*(np.clip(m*1.5-.2, 0, 1)*.94)[:, None]

    def paint(model, bake, out):
        import json
        import pathlib
        body = model.meta["parts"]["Body"]
        book = json.loads((pathlib.Path(__file__).parent/"sheet.json").read_text())["models"].get(model.name, {})
        now.update(mid=np.array(body["centre"], "f"), top=body["centre"][1]+body["size"][1]/2, high=body["size"][1], front=book.get("front"), walk=book.get("walk"), spots=book.get("lichen", ()), cracks=book.get("cracks", ()), grow=np.array([*book.get("grow", [1, 1, 1]), 1]))
        return whole(model, bake, out)

    rgb = surface.rgb
    surface.sample, surface.weather, surface.paint = sample, grow, paint
