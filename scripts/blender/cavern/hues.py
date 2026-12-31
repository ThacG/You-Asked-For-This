"""Colours and surfaces only the cavern uses. They are added to the shared tables while it is built or baked, the shared files stay as they are.

Dripstone, crystal and the glowing caps are painted into the baked picture: streaks that run down, amber tips, wet glints, light edges, moss on
what looks upwards. Tips and cracks come from the model itself, which writes them to Cavern/marks/<name>.json when it is built."""
import looks
import palette

VERSION = 13          # goes up when the painting below changes, so that everything is baked again
WANTED = {           # name: what it should look like, and the field of the plain palette it borrows
    "cdrip": ("BE7A4A", "tan"), "cdripD": ("94634A", "tan"), "cdripL": ("C9966A", "tan"), "crock": ("866750", "stone"), "crockD": ("6C5344", "stone"), "crockL": ("9C7A62", "tan"), "cpale": ("C4A184", "tan"), "cpaleD": ("9C826F", "tan"),
    "cgrit": ("7E7B80", "stoneD"), "cgritD": ("605E66", "stoneD"), "cdust": ("C4A07A", "tan"), "cwood": ("965630", "woodM"), "cwoodD": ("7C4224", "woodD"), "cwoodL": ("C98346", "woodL"), "cwoodR": ("8C402C", "brick"), "cwoodN": ("4C2818", "woodD"), "cboard": ("E6AE6C", "crust"),
    "ciron": ("4A4342", "charcoal"), "cironL": ("80685C", "gunmetal"), "csteel": ("9A9A9E", "steel"), "cbrass": ("AE6C34", "brass"), "cbrassD": ("84502A", "copper"), "cgold": ("DDA63E", "yellow"), "cgalv": ("9AA6AC", "steel"), "cgalvD": ("77848B", "gunmetal"),
    "cred": ("A8352C", "red"), "ccream": ("F0D3A4", "cream"), "cyellow": ("FFB60E", "yellow"), "cyellowD": ("D08A14", "orange"), "crope": ("E0AE68", "tan"), "cblack": ("29262A", "ink"), "cwhite": ("F6EFE2", "ceramic"), "cstraw": ("E0B250", "yellow"),
    "cpurple": ("7E4A86", "violet"), "cviolet": ("8E5AD6", "violet"), "cvioletL": ("B98AF0", "lilac"), "cmint": ("35C9A0", "teal"), "cmintL": ("A8F2D6", "mint"), "cmintD": ("178F78", "darkgreen"), "cmoss": ("7C7D28", "moss"),
    "clake": ("008C86", "teal"), "clakeL": ("14B09A", "mint"), "cbat": ("6A4660", "leather"), "cbatD": ("4C3248", "leather"), "cfur": ("8C7672", "furD"), "cpink": ("E59A9C", "pink"), "cgrey": ("8E858E", "stone"), "croot": ("8A6040", "bark"), "crootD": ("66452F", "bark"),
    "cmap": ("EBCF9A", "paper"), "cmapD": ("A9764A", "leatherL"), "cmapB": ("4FA6A8", "teal"), "csky": ("F0A25E", "orange")}
F = looks.Finish
FINISHES = {
    #              photo               tile tint rough       metal wear under    relief
    "drip": (F("white_plaster_02", 6, .97, (.12, .34), 0, .35, "F0C493", .2), (0, 0, 9, -1, None)),
    "cavestone": (F("rock_face_03", 4.4, .93, (.45, .85), 0, .75, "D8BFA8", .5), (.42, .05, 4.6, .16, None)),
    "chalk": (F("rock_face_03", 5, .95, (.55, .9), 0, .8, "EAD6C2", .34), (.4, .05, 3.6, .2, None)),
    "grit": (F("rock_face_03", 3, .95, (.5, .85), 0, .6, "BDB8B8", .3), (.3, 0, 9, -1, None)),
    "crystal": (F("white_plaster_02", 5, .99, (.38, .52), 0, 1.0, "F4E2FF", .05), (0, 0, 9, -1, None)),
    "fungus": (F("white_plaster_02", 4, .99, (.12, .3), 0, .2, "C8FFE8", .1), (0, 0, 9, -1, None)),
    "timbers": (F("rough_wood", 4.4, .93, (.5, .85), 0, .8, "D99A62", .66, True), (.3, 0, 9, -1, None)),
    "ironwork": (F("metal_plate_02", 4, .96, (.34, .62), .25, .55, "9C8F88", .35), (.35, .1, 6, -1, None)),
    "brasswork": (F("metal_plate_02", 4, .96, (.3, .5), .1, .8, "F2B868", .25), (.2, .05, 6, -1, None)),
    "chipped": (F("metal_plate_02", 5, .97, (.3, .6), .08, .7, "7A4A2C", .3), (.3, .1, 6, -1, None)),
    "roped": (F("hessian_230", 1.7, .94, (.7, .95), 0, .4, "F0CE96", .5), (0, 0, 9, -1, None)),
    "gravel": (F("rock_face_03", 3, .95, (.5, .85), 0, 0, "BDB8B8", .3), (.0, 0, 9, -1, None)),
    "pool": (F("white_plaster_02", 8, .99, (.05, .14), 0, 0, "7CEBD2", .04), (0, 0, 9, -1, None)),
    "rooted": (F("bark_brown_02", 3, .86, (.6, .92), 0, .4, "B98A62", .9, True), (.3, 0, 9, -1, None))}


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
        looks.WEAR[name] = (*wear, VERSION)
    if kit:
        kit.FAMILIES += tuple(k for k in FINISHES if k not in kit.FAMILIES)


def paint_on(surface, folder, book):
    """Teaches the bake to paint dripstone, crystal, caps and moss. folder: where the marks are. book: the rows of sheet.json."""
    import json
    import numpy as np
    plain, weather, whole, rgb = surface.sample, surface.weather, surface.paint, surface.rgb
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

    def mix(colour, hexa, a):
        colour += (rgb(hexa)-colour)*np.clip(a, 0, 1)[:, None]

    def growth(p, flat):
        n = noise(p, 1.5, 1)*.5+noise(p, .62, 2)*.32+noise(p, .24, 3)*.18
        return np.clip((n-.98+now["moss_top"]*.5*np.clip((flat[:, 1]-.25)*2, 0, 1))*8, 0, 1).astype("f")

    def sample(finish, pos, frame, flat, offset, density):
        family = next((k for k, v in looks.FINISH.items() if v is finish), None)
        out = plain(finish, pos, frame, flat, offset, density)
        now.update(flat=flat, moss=None)
        if family in ("cavestone", "chalk") and now["moss_top"]:
            mean, detail, relief, rough, height = out
            m = growth(pos+now["mid"], flat)
            _, soft, bump, r2, h2 = plain(looks.FINISH["moss"], pos, frame, flat, offset, density)
            keep = m[:, None]
            now.update(moss=m, fluff=h2)
            out = mean, detail*(1-keep)+soft*1.2*keep, relief*(1-keep)+bump*1.5*keep, rough*(1-m)+m, height*(1-m)-.5*m
        return out

    def grow(colour, pos, family):
        if family not in FINISHES:
            return weather(colour, pos, family)
        held, flat = looks.WEAR[family], now["flat"]
        looks.WEAR[family] = held[:5]
        try:
            weather(colour, pos, family)
        finally:
            looks.WEAR[family] = held
        up = flat[:, 1]
        if family == "drip":
            wide = noise(pos*np.array([1, .13, 1], "f"), .8, 1)
            thin = noise(pos*np.array([1, .1, 1], "f"), .26, 2)
            run = wide*.6+thin*.4
            mix(colour, "744732", (.5-run)*2.6)
            mix(colour, "E3AE7C", (run-.52)*2.4)
            mix(colour, "9C6A72", (noise(pos, 2.4, 6)-.6)*1.2)
            for x, y, z, long in now["tips"]:                       # light shines through where it is thin
                far = np.hypot(pos[:, 0]-x, pos[:, 2]-z)
                a = np.clip(1-(pos[:, 1]-y)/max(long*.75, .3), 0, 1)*np.clip(1.7-far/max(.17, long*.1), 0, 1)*np.clip((pos[:, 1]-y)*3+1, 0, 1)
                mix(colour, "F0A043", a*.9)
                mix(colour, "FFD58A", (a-.72)*2.2)
            low = np.clip(1-(pos[:, 1]-now["low"])/(now["high"]*.45), 0, 1)*now["earthy"]
            mix(colour, "85655C", low*.62)
            part = (pos[:, 1]-now["low"])/now["high"]
            mix(colour, "E2934A", (part-.3)*.75*now["earthy"]*(.5+run)), mix(colour, "F0983A", (.62-part)*1.5*now["hangs"])
            glint = np.clip((noise(pos*np.array([1, .3, 1], "f"), .3, 4)-.66)*9, 0, 1)
            mix(colour, "FFF0DC", glint*(.16+.5*np.clip(up, 0, 1)))
        elif family == "crystal":
            light = flat @ np.array([-.45, .62, .64], "f")
            colour *= (.66+.66*np.maximum(light, -.05))[:, None]
            veil = noise(pos*np.array([1, .35, 1], "f")+pos[:, 1:2]*.4, .8, 1)
            mix(colour, "D9B2FF", (veil-.52)*1.7), mix(colour, "5A34B4", (.42-veil)*1.8)
            low = np.clip(1-(pos[:, 1]-now["low"])/(now["high"]*.42), 0, 1)
            mix(colour, "F3B8FF", low**1.1*.9)
            one, two, who = surface.cells(pos*np.array([1, .5, 1], "f")+pos[:, 1:2]*np.array([.3, 0, .2], "f"), 1.5, 8)
            mix(colour, "E9CFFF", np.clip(1-(two-one)/.07, 0, 1)*.62*(noise(pos, 1.1, 9) > .42))
            one, _, who = surface.cells(pos, .55, 3)
            mix(colour, "FFFFFF", np.clip((.03+.06*who**3-one)/.02, 0, 1)*(who > .45))
        elif family == "fungus":
            for x, y, z, r, thick, foot_ in now["caps"]:               # rim of each cap, how wide and how high it is, and where its stem starts
                far = np.hypot(pos[:, 0]-x, pos[:, 2]-z)/r
                on = (far < 1.12) & (pos[:, 1] > y-r*.16) & (pos[:, 1] < y+thick*1.2)
                for X, _, Z, R, _, _ in now["caps"]:                    # a small cap leaves the stem of a large one alone
                    if R > r*1.5:
                        on &= np.hypot(pos[:, 0]-X, pos[:, 2]-Z) > R*.36
                if not on.any():
                    continue
                t = (pos[on, 1]-y)/thick
                c = colour[on]
                mix(c, "5FF2C0", 1-t*2.4), mix(c, "0F8390", (t-.32)*1.5)
                q = pos[on]
                mix(c, "7FF5D0", (noise(q*np.array([1, .3, 1], "f"), max(.3, r*.3), 1)-.55)*1.5)
                for sx, sz, big in ((-.42, .3, .2), (.3, .45, .11), (.1, -.5, .16), (-.12, .62, .06)):          # the light of the lamps on the wet skin
                    d = np.hypot((q[:, 0]-x)/r-sx, ((q[:, 2]-z)/r-sz)*1.5)/big+(noise(q, max(.2, r*.12), 5)-.5)
                    mix(c, "EFFFF9", np.clip((1-d)*3, 0, 1)*(t > .15)*.85)
                one, _, who = surface.cells(q, r*.26, 3)
                mix(c, "E6FFF6", np.clip((r*(.012+.03*who**3)-one)/(r*.012), 0, 1)*(t > .1)*.9)
                colour[on] = c
                stem = (far < .5) & (pos[:, 1] <= y-r*.02) & (pos[:, 1] > foot_-.3)
                h = np.clip((pos[stem, 1]-foot_)/max(.1, y-foot_), 0, 1)
                c = colour[stem]
                mix(c, "C9D79A", 1-h*1.7), mix(c, "4FE9B4", h*1.5-.6), mix(c, "F2FFF0", (noise(pos[stem]*np.array([1, .12, 1], "f"), r*.13, 2)-.62)*1.6)
                colour[stem] = c
        elif family == "pool":
            q = pos+np.column_stack([noise(pos, 1.6, 1), pos[:, 1]*0, noise(pos, 1.6, 2)])*1.3
            one, two, _ = surface.cells(q*np.array([1, 0, 1], "f"), 2.1, 5)
            mix(colour, "00525E", (noise(pos, 4, 3)-.3)*1.5)
            mix(colour, "8CF5D8", np.clip(1-(two-one)/.16, 0, 1)*.5*np.clip(noise(pos, 3, 7)*2-.4, 0, 1)), mix(colour, "2FD0B0", (noise(pos, 2.6, 8)-.6)*2)
        elif family == "gravel":
            one, two, who = surface.cells(pos*np.array([1, .6, 1], "f"), .46, 5)
            colour *= (.72+.62*who)[:, None]
            mix(colour, "2C292C", 1-(two-one)/.1), mix(colour, "C9C4C4", np.clip(1-one/.13, 0, 1)*.35)
        elif family == "chipped":
            m = np.clip((noise(pos, .9, 61)*.55+noise(pos, .2, 62)*.45-.67)*12, 0, 1)
            mix(colour, "8A4A28", m*.85)
        elif family == "ironwork":
            mix(colour, "9A5A34", np.clip((noise(pos, .8, 61)*.5+noise(pos, .16, 62)*.5-.55)*8, 0, 1)*.5)
        elif family == "timbers":
            colour *= (.88+.24*noise(pos, 1.9, 21))[:, None]
        elif family in ("cavestone", "chalk", "grit"):                 # chipped sides, each a little lighter or darker, with a pale edge
            q = pos*np.array([1, 1.25, 1], "f")+(np.column_stack([noise(pos, .7, 81+i) for i in range(3)])-.5)*.3
            one, two, who = surface.cells(q, 1.05 if family != "grit" else .75, 6)
            colour *= ((.74+.46*who)*(.9+.2*noise(pos, 2.2, 21)))[:, None]
            mix(colour, "E2C6A8" if family != "grit" else "B4B0B4", np.clip(1-np.abs(two-one-.05)/.05, 0, 1)*.2*np.clip((noise(pos, .7, 24)-.5)*5, 0, 1))
            mix(colour, "3A2A20", np.clip(1-(two-one)/.03, 0, 1)*.13)
            fine = noise(pos, .16, 25)*.6+noise(pos, .07, 26)*.4          # grain, rust and dust
            k = .45 if family == "chalk" else 1
            mix(colour, "3E2C24", (.4-fine)*1.7*k), mix(colour, "E8CDB0", (fine-.6)*1.8*k), mix(colour, "9A6A48", (noise(pos, .6, 27)-.58)*.9*k)
        else:
            colour *= (.86+.28*noise(pos, 2.2, 21))[:, None]
        for *line, r in now["ropes"] if family == "roped" else ():       # three strands, wound around each other
            line = np.array(line, "f")
            if (np.abs(pos-line.mean(0)).max(1) > np.ptp(line, 0).max()+1).all():
                continue
            best, run, turn, s0 = np.full(len(pos), 9., "f"), np.zeros(len(pos), "f"), np.zeros(len(pos), "f"), 0.
            for a, b in zip(line, line[1:]):
                ab = b-a
                l = float(np.linalg.norm(ab))
                way = ab/max(l, 1e-6)
                t = np.clip((pos-a) @ ab/max(l*l, 1e-9), 0, 1)
                off = pos-a-t[:, None]*ab
                d = np.linalg.norm(off, axis=1)
                here = d < best
                side = np.cross(way, (0, 1, 0) if abs(way[1]) < .9 else (1, 0, 0))
                side = side/np.linalg.norm(side)
                best, run = np.where(here, d, best), np.where(here, s0+t*l, run)
                turn = np.where(here, np.arctan2(off @ np.cross(way, side).astype("f"), off @ side.astype("f")), turn)
                s0 += l
            on = best < r*1.7
            wave = np.abs(np.sin(turn*1.5+run/r*1.4))
            mix(colour, "6E4522", np.where(on, np.clip(1-wave/.34, 0, 1)*.8, 0)), mix(colour, "FFE0A6", np.where(on, np.clip((wave-.72)*3, 0, 1)*.5, 0))
        for x, y, z, r in now["glows"] if family != "drip" else ():      # what a lantern shines on
            a = np.clip(1-np.linalg.norm(pos-np.array([x, y, z], "f"), axis=1)/r, 0, 1)**1.5
            colour *= (1+(.15 if family == "brasswork" else .75)*a)[:, None]
            mix(colour, "FFA338", a*(.08 if family == "brasswork" else .45))
        for line in now["cracks"]:
            far = np.full(len(pos), 9., "f")
            bent = pos+(np.column_stack([noise(pos, .3, 71+i) for i in range(3)])-.5)*.14
            for a, b in zip(line, line[1:]):
                a, b = np.array(a, "f"), np.array(b, "f")
                ab = b[:3]-a[:3]
                t = np.clip((bent-a[:3]) @ ab/max(ab @ ab, 1e-6), 0, 1)
                far = np.minimum(far, np.linalg.norm(bent-a[:3]-t[:, None]*ab, axis=1)-(a[3]+(b[3]-a[3])*t))
            thin = .04 if family in ("drip", "timbers") else .018
            mix(colour, "2B1812", np.clip(1-(far+(.04-thin)*.8)/thin, 0, 1)*.94), mix(colour, "F2D2AC", np.clip(1-np.abs(far-thin*2)/thin, 0, 1)*(.12 if family == "timbers" else .3))
        m = now["moss"]
        if m is not None:
            colour *= (1-.34*np.clip(1-np.abs(m-.12)/.12, 0, 1)*(m > 0))[:, None]
            tone = np.clip(noise(pos, .5, 41)*.7+.3*now["fluff"]+.15*up, 0, 1)[:, None]
            green = np.where(tone < .45, rgb("4C4A1C")+(rgb("7D7F24")-rgb("4C4A1C"))*(tone/.45), rgb("7D7F24")+(rgb("84862E")-rgb("7D7F24"))*((tone-.45)/.55))
            colour += (green+now["fluff"][:, None]*9-colour)*(np.clip(m*1.5-.2, 0, 1)*.94)[:, None]

    def paint(model, bake, out):
        body = model.meta["parts"]["Body"]
        f = folder/f"{model.name}.json"
        marks = json.loads(f.read_text()) if f.exists() else {}
        now.update(mid=np.array(body["centre"], "f"), low=body["centre"][1]-body["size"][1]/2, high=body["size"][1], tips=marks.get("tips", ()), cracks=marks.get("cracks", ()), ropes=marks.get("ropes", ()), glows=marks.get("glows", ()), caps=marks.get("caps", ()), hangs=book.get(model.name, {}).get("way") == "ceiling", earthy=0 if book.get(model.name, {}).get("way") else 1, moss_top=book.get(model.name, {}).get("moss", 0))
        y, x = whole(model, bake, out)
        ao = bake[y, x, 2].clip(0, 1)
        c = out[y, x, :3].astype("f")
        c = c.mean(1, keepdims=True)*(1-1.1)+c*1.1                  # the picture is stronger in colour than the shared bake makes it
        out[y, x, :3] = (c*1.05*(1-.5*(1-ao)**1.1)[:, None]).clip(0, 255).astype("uint8")          # deeper hollows, the picture has them
        return y, x

    surface.sample, surface.weather, surface.paint = sample, grow, paint
