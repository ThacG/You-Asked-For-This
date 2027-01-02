"""Colours and finishes of the gear, and what is painted on by hand after the bake: rubbed lacquer, wet ink, light on the bubbles, the print
of the time card. The game only shows the colour picture, so gloss has to be in it. Everything is painted in the space of the model."""
import numpy as np
import looks
import gluepool
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("glacq", "741E12", "brick"), ("glacqD", "6A311D", "woodD"), ("glacqL", "C98F58", "woodL"), ("gbrass", "B9822F", "brass"), ("gbrassD", "8A5F1E", "crust"),
    ("grub", "33313B", "charcoal"), ("grubD", "26242E", "ink"), ("ggrip", "3A3634", "ink"), ("gviolet", "6B3FD4", "violet"), ("gvioletL", "8A63EA", "violet"),
    ("gred", "9A251E", "red"), ("gredD", "7C1A16", "darkred"), ("gorange", "E0661C", "orange"), ("gorangeD", "A54612", "brick"), ("gorangeL", "F57A22", "orange"),
    ("gyel", "E9A21C", "orange"), ("gblk", "2C2A2E", "charcoal"), ("gwor", "F3D3A8", "cream"),
    ("givory", "F7DDBA", "cream"), ("givoryD", "D6B48F", "tan"), ("givoryL", "F6E2C6", "cream"), ("gsteel", "9A9087", "steel"), ("gsteelD", "605A57", "gunmetal"),
    ("gwire", "A89E95", "steel"), ("ghole", "1B1A1D", "ink"), ("gfoil", "B6D0E6", "glazeL"), ("gfoilD", "A0C0DB", "glazeL"), ("gbub", "B4D5EA", "glazeL"),
    ("gcard", "F1D5B2", "paper"), ("gcore", "B47A45", "tan"), ("gglue", "F4D596", "cream"), ("gglueD", "C48F45", "tan"), ("gink", "22222A", "ink"),
    ("gform", "FFF3DA", "paper"), ("gfold", "FFEFD0", "paper"), ("gcarbon", "2D3E88", "ink"), ("gsoot", "3B3941", "ink"),
    ("gshine", "FFF6E2", "cream"), ("gair", "F3DDAE", "cream"), ("gamber", "B8701F", "tan"), ("gdust", "D8BE93", "tan"),
    ("gswap", "8E42E6", "violet"), ("gswapV", "6E2EBE", "violet"), ("gswapD", "2B2634", "ink"), ("gswapL", "FFF0D2", "paper"), ("gswapC", "B79BD6", "violet"),
    ("gsuit", "3D3842", "ink"), ("gsuitI", "B9A98F", "tan"), ("gskin", "E9A47C", "tan"), ("ghair", "2E2124", "ink"), ("gtie", "E8701E", "orange"), ("gshirt", "EBDDC6", "cream"),
    ("ghilt", "6A2A18", "brick"), ("groyal", "5A2A78", "violet"), ("gtassel", "7A35B4", "violet"), ("gedge", "FFF3D2", "cream"), ("genvl", "EED9B4", "paper"), ("gviolin", "7A3CC0", "violet"),
    ("gtape", "E3C48C", "tan"), ("gtapeD", "D2AE74", "tan"), ("gmouth", "7A1D1A", "darkred"), ("gtongue", "D9473C", "red"),
    ("graft", "E8701E", "orange"), ("graftI", "E6D6BC", "cream"), ("graftG", "DE5A1C", "orange"), ("graftP", "EBD3A4", "tan"), ("glace", "CFA873", "tan"),
    ("gcase", "5A3226", "brick"), ("gcaseD", "7A4630", "brick"), ("gcaseI", "3A211C", "brick"), ("gshoe", "56332A", "brick"), ("gshoeD", "4A281D", "brick"), ("gsteelB", "9AA0A6", "steel"),
    ("gwal", "6E3220", "brick"), ("gwalD", "562519", "brick"), ("ginlay", "3E8FE0", "blue"), ("gfrost", "BFD3C6", "glazeL"), ("gplas", "D3BD9C", "tan"), ("gplasD", "A98F6C", "tan"),
    ("gglow", "FFF1CF", "cream"), ("gpane", "E9EBE0", "glazeL"), ("gnight", "1D3A66", "blue"), ("gbrassO", "8A5C24", "brass"), ("gbrassOD", "5E3D1A", "crust"), ("gslat", "3A3836", "charcoal"), ("gslatD", "2C2A2A", "ink"), ("gcrumb", "E9CFA0", "tan"), ("gcrust", "9A5527", "brick"), ("gleaf", "7FA82E", "green"), ("gtoma", "C23A22", "red"), ("gchees", "F2A71F", "orange"),
    ("grock", "D9D4CD", "cream"), ("grockD", "9C958E", "steel"), ("gpuff", "F1ECE4", "cream"), ("ggust", "F7F4EE", "cream"), ("ggustR", "F7F4EE", "cream"), ("grockT", "CFC9C1", "cream"), ("ggustD", "3A3D4A", "ink"), ("gsafe", "F4B62A", "orange"), ("gcloud", "E9E6E6", "cream"), ("gcloth", "EFE2C8", "cream"), ("gclothD", "BFA988", "tan"),
    ("gbas", "3B3744", "charcoal"), ("gbasD", "2A2732", "ink"), ("gmud", "6B4023", "brick"), ("gmudW", "5A341C", "brick"), ("gice", "9AD0EC", "glazeL"), ("gsnow", "E9F6FD", "cream"), ("gleaf", "4FA53A", "glazeL"),
    ("gnot", "FFD21C", "orange"), ("gnotD", "F2B60E", "orange"), ("gnotL", "FFF5D2", "paper"), ("gman", "F0E4CC", "paper"), ("gmanD", "DCCBAA", "paper"), ("gmanH", "5A5048", "ink"), ("gpen", "3A2C22", "ink"),
    ("gdrR", "D2221A", "red"), ("gdrQ", "C4241C", "red"), ("gdrS", "8A847E", "steel"), ("gdrB", "D69A35", "brass"), ("gdrD", "1C191D", "ink"), ("gdrU", "2A2A34", "ink"), ("gdrV", "3A3844", "ink"), ("gdrP", "F4E6C4", "paper"), ("gdrH", "7A3E20", "brick"), ("gdrW", "9CC9EE", "glazeL"), ("gdrX", "E4F3FF", "paper"),
    ("gstf", "BDB6AC", "steel"), ("gstd", "5E5C60", "steel"), ("gstg", "5CFF9A", "orange"), ("gscA", "EFD9A8", "paper"), ("gscB", "EFD9A8", "paper"), ("gscR", "EFD9A8", "paper"), ("gscF", "EFD9A8", "paper"), ("gscU", "C9A870", "paper"), ("gscS", "8C919C", "steel"), ("gscW", "7A4A26", "tan"), ("gscP", "B08A4A", "tan"), ("gscT", "0D0C13", "ink"), ("gscC", "16131A", "ink"), ("gscK", "5E6478", "steel"), ("gscH", "FF9A2E", "orange"), ("gscI", "FF7A1A", "orange"), ("gscL", "FFE2A8", "paper"),
    ("gmred", "D8261C", "red"), ("gmste", "A8A39C", "steel"), ("gmsteL", "C4C6CA", "steel"), ("gfil", "24232A", "ink"), ("gfilL", "9AA0AA", "steel"), ("gfilE", "E8501E", "orange"), ("gfilD", "15141A", "ink"), ("gkey", "F2ECDD", "paper"), ("gkeyD", "CFC7B4", "paper"), ("gnav", "1E2C55", "ink"), ("ghal", "B4D2F6", "paper"), ("ghalD", "6E9FE0", "paper"), ("ghalW", "F4F9FF", "paper"), ("gdash", "8FD2FF", "paper"), ("gcrum", "D5E6FA", "paper"), ("gplan", "B47A45", "tan"), ("gplanD", "E0B27C", "tan"),
    ("gcof", "3E1E0E", "brick"), ("gcofA", "C8741E", "orange"), ("gcofF", "F6DDB0", "cream"), ("gcup", "F6EAD4", "paper"), ("gcupD", "CDB896", "paper"), ("gstri", "E2572B", "orange"), ("gwarn", "F7B51E", "orange"), ("gblak", "231C1E", "ink"), ("gtrou", "C7AE88", "tan"),
    ("geye", "FFFDF6", "cream"), ("gsole", "8A6B4C", "tan"), ("gbean", "4A2412", "brick"), ("gbeanD", "2A130A", "brick"),
    ("gdlP", "F4E9CF", "paper"), ("gdlQ", "D9C2FF", "paper"), ("gdlS", "F4E9CF", "paper"), ("gdlK", "F4E9CF", "paper"), ("gdlI", "15131C", "ink"), ("gdlV", "A06BFF", "violet"), ("gdlC", "FFF6E0", "paper"), ("gdlA", "1C1612", "ink"), ("gdlE", "FF8A2A", "orange"), ("gdlF", "FFB03A", "orange"), ("gdlL", "3A3430", "charcoal"), ("gdlW", "DAD5CE", "paper"), ("gdlX", "8F8982", "charcoal"),
    ("gntB", "231F33", "ink"), ("gntF", "F6F0E6", "paper"), ("gntY", "F4CF5A", "paper"), ("gntP", "E88AA0", "paper"), ("gntM", "6FD0B8", "paper"), ("gntC", "8C8A96", "steel"), ("gntI", "7A2BE8", "violet"), ("gntK", "C68E58", "tan"), ("gntT", "E8D2A4", "paper"), ("gntL", "3E8E4A", "paper"), ("gntO", "C4592E", "orange"), ("gntE", "3A2418", "brick"), ("gntW", "F4ECDC", "cream"), ("gntS", "3E9C86", "paper"), ("gntR", "8A5630", "tan"), ("gntV", "7FC4E8", "paper"), ("gntG", "2E8A72", "paper"), ("gntU", "FFE9A0", "paper"), ("gntQ", "3A1E10", "brick"),
    ("gclP", "FBEBC6", "paper"), ("gclC", "FBEBC6", "paper"), ("gclB", "FBEBC6", "paper"), ("gclQ", "FBEBC6", "paper"), ("gclU", "C99A58", "paper"), ("gclE", "FF8A1E", "red"), ("gclS", "E4521A", "red"), ("gclR", "D8401E", "red"), ("gclG", "F2B63A", "brass"), ("gclN", "E8C25A", "brass"), ("gclK", "1E1B24", "ink"),
    ("gprG", "E8B23C", "brass"), ("gprD", "B07A22", "brass"), ("gprT", "28305A", "ink"), ("gprP", "F6ECD6", "paper"), ("gprQ", "E6D9C0", "paper"), ("gprR", "C8322E", "red"), ("gprW", "D8452E", "red"), ("gprL", "4A3410", "ink"),
    ("ghtI", "15131C", "ink"), ("ghtE", "A06BFF", "violet"), ("ghtP", "F2E6CB", "paper"), ("ghtL", "201D27", "ink"), ("ghtW", "FFF8E8", "paper"), ("ghtG", "D69A35", "brass"), ("ghtK", "1B1920", "ink"), ("ghtD", "0E0D12", "ink"), ("ghtR", "FBF3DF", "paper"),
    ("gpetY", "FFC928", "orange"), ("gpetP", "FF7FB2", "cream"), ("gheart", "E8871A", "orange"), ("gdrop", "2FB4BE", "glazeL")]})
F = looks.Finish
FINISHES = {
    "lacquer": (F("dark_wood", 8, .9, (.12, .3), 0, .25, "B8743E", .45, True), None),
    "polished": (F("metal_plate_02", 6, .97, (.12, .3), .7, .25, "F2D890", .2), None),
    "brushed": (F("metal_plate_02", 5, .95, (.3, .55), .6, .45, "D9D6CE", .35), None),
    "pad": (F("scuba_suede", 3, .99, (.6, .85), 0, .12, "6E6A7C", .3), None),
    "hide": (F("brown_leather", 2.2, .97, (.5, .75), 0, .2, "6A6A6E", .7), None),
    "wet": (F("leather_white", 3, 1, (.04, .1), 0, 0, "", .05), None),
    "enamel": (F("blue_metal_plate", 6, .97, (.24, .5), .02, .55, "D8C6A8", .4), None),
    "chained": (F("metal_plate_02", 5, .95, (.3, .55), .6, .1, "D9D6CE", .2), None),
    "film": (F("leather_white", 3, .99, (.1, .25), 0, .25, "E6F3FB", .2), None),
    "layers": (F("leather_white", 3, .99, (.1, .25), 0, .1, "E6F3FB", .2), None),
    "bubble": (F("leather_white", 3, 1, (.04, .12), 0, 0, "", .05), None),
    "glue": (F("leather_white", 3, 1, (.04, .1), 0, 0, "", .05), None),
    "shine": (F("leather_white", 3, 1, (.04, .1), 0, 0, "", .05), None),
    "air": (F("leather_white", 3, 1, (.04, .1), 0, 0, "", .05), None),
    "dust": (F("white_plaster_02", 3, 1, (.8, .95), 0, 0, "", .05), None),
    "dried": (F("leather_white", 3, .98, (.3, .5), 0, 0, "", .05), None),
    "hilt": (F("dark_wood", 8, .9, (.12, .3), 0, .25, "B8743E", .45, True), None),
    "royal": (F("scuba_suede", 3, .99, (.6, .85), 0, .12, "B58AD0", .3), None),
    "letter": (F("white_plaster_02", 3, .98, (.7, .9), 0, .1, "C9AE7C", .2), None),
    "vinyl": (F("leather_white", 3, 1, (.2, .4), 0, 0, "", .05), None),
    "raft": (F("leather_white", 3, 1, (.2, .4), 0, 0, "", .05), None),
    "walnut": (F("dark_wood", 8, .9, (.12, .3), 0, .25, "B8743E", .45, True), None),
    "leather": (F("brown_leather", 2.2, .97, (.5, .75), 0, .2, "8A6A56", .4), None),
    "plaster": (F("white_plaster_02", 3, .96, (.8, .95), 0, .25, "F0E0C2", .4), None),
    "inlay": (F("leather_white", 3, 1, (.04, .1), 0, 0, "", .05), None),
    "panes": (F("white_plaster_02", 3, .98, (.08, .2), 0, .1, "6FB0DC", .2), None),
    "slate": (F("white_plaster_02", 3, .96, (.8, .95), 0, .25, "6E6A66", .4), None),
    "meet": (F("white_plaster_02", 3, .96, (.5, .8), 0, .25, "FFFFFF", .2), None),
    "rock": (F("white_plaster_02", 3, .96, (.8, .95), 0, .25, "FFFFFF", .4), None),
    **{k: (F("white_plaster_02", 3, 1, (.8, .95), 0, 0, "", .05), None) for k in ("puff", "gust", "cloud", "cloth")},
    "food": (F("white_plaster_02", 3, .97, (.7, .9), 0, .15, "C9AE7C", .2), None),
    "form": (F("white_plaster_02", 3, .97, (.7, .9), 0, .15, "C9AE7C", .2), None),
    "stroke": (F("white_plaster_02", 3, 1, (.8, .95), 0, 0, "", .05), None),
    "note": (F("white_plaster_02", 3, 1, (.8, .95), 0, 0, "", .05), None),
    "iron": (F("white_plaster_02", 3, 1, (.35, .6), 0, 0, "", .04), None),
    "drill": (F("white_plaster_02", 3, 1, (.35, .6), 0, 0, "", .04), None),
    "hits": (F("white_plaster_02", 3, 1, (.35, .6), 0, 0, "", .04), None),
    "scroll": (F("white_plaster_02", 3, 1, (.6, .85), 0, 0, "", .05), None),
    "promo": (F("white_plaster_02", 3, 1, (.35, .6), 0, 0, "", .04), None),
    "notice": (F("white_plaster_02", 3, 1, (.35, .6), 0, 0, "", .04), None),
    "clause": (F("white_plaster_02", 3, 1, (.35, .6), 0, 0, "", .04), None),
    "late": (F("white_plaster_02", 3, 1, (.6, .85), 0, 0, "", .05), None),
    "undo": (F("white_plaster_02", 3, 1, (.55, .8), 0, 0, "", .05), None),
    "coffee": (F("leather_white", 3, 1, (.04, .1), 0, 0, "", .05), None),
    "torn": (F("white_plaster_02", 3, 1, (.8, .95), 0, 0, "", .05), None),
    "carbon": (F("white_plaster_02", 3, .96, (.45, .7), 0, .15, "C9AE7C", .2), None),
    "stock": (F("white_plaster_02", 3, .96, (.7, .9), 0, .25, "C9AE7C", .2), None)}
tones.FINISHES.update(FINISHES)
tones.add()


def rgb(h):
    return np.array(list(bytes.fromhex(h)), 'f')


def _h(c, k):
    h = (c[:, 0] * 73856093) ^ (c[:, 1] * 19349663) ^ (c[:, 2] * 83492791) ^ (k * 2654435761 & 0x7fffffff)
    h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
    return ((h ^ (h >> 16)) & 0xffff).astype('f') / 65535


def noise(p, k=0):
    """Smooth noise from 0 to 1."""
    f = np.floor(p)
    c, t = f.astype(np.int64), (p - f).astype('f')
    t = t * t * (3 - 2 * t)
    out = 0
    for i in range(8):
        d = np.array([i & 1, i >> 1 & 1, i >> 2 & 1])
        out = out + np.prod(np.where(d, t, 1 - t), 1) * _h(c + d, k)
    return out


def fbm(p, k=0, n=4):
    return sum(noise(p * 2 ** i, k + i) * .5 ** i for i in range(n)) / sum(.5 ** i for i in range(n))


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mix(c, to, k):
    c += ((rgb(to) if isinstance(to, str) else to) - c) * np.clip(k, 0, 1)[:, None]


def spot(n, way, sharp):
    """Light from one direction, as a soft round spot."""
    w = np.array(way, 'f')
    return np.clip(n @ (w / np.linalg.norm(w)), 0, 1) ** sharp


def sheen(c, p, n, tone, much, k=1.):
    """Gloss from all around: a soft band where the surface tips upwards, broken by slow noise, so that it holds from every side."""
    band = np.exp(-((n[:, 2] - .55) / .2) ** 2) * (.55 + .45 * step(.35, .65, noise(p * .45 * k, 41)))
    mix(c, tone, band * much)


def lacquer(x, k=1., marks=()):
    """Turned, lacquered wood. marks: (angle from the front, z, half width in degrees, half height, how much) where hands rubbed it off."""
    c, p, n = x['c'], x['p'] * k, x['n']
    dark = x['key'] == 'glacqD'
    a, r = np.degrees(np.arctan2(p[:, 0], -p[:, 1])), np.hypot(p[:, 0], p[:, 1])
    if dark:                                                                       # boards that lie: the grain runs around the block
        fine, wide = fbm(np.column_stack([p[:, 0] * .5, p[:, 1] * .5, p[:, 2] * 5.0]), 3), fbm(np.column_stack([p[:, 0] * .22, p[:, 1] * .22, p[:, 2] * 1.5]), 5, 3)
    else:
        fine, wide = fbm(np.column_stack([p[:, 0] * 3.2, p[:, 1] * 3.2, p[:, 2] * .16]), 3), fbm(np.column_stack([p[:, 0] * .8, p[:, 1] * .8, p[:, 2] * .16]), 5, 3)
    c *= (.62 + .46 * fine + .34 * wide)[:, None]
    mix(c, '2B0A07' if not dark else '1F0D08', step(.52, .76, fine) * .42)
    mix(c, 'B23A20' if not dark else '8C4527', step(.5, .3, wide) * (.28 if not dark else .5))
    worn = np.zeros(len(c), 'f')
    scratch = .62 * fbm(np.column_stack([np.sin(np.radians(a)) * 2.9, np.cos(np.radians(a)) * 2.9, p[:, 2] * 5.5]), 9, 3) + .38 * fbm(p * 3.4, 12, 2)        # torn along the turning
    for at, z, w, h, much in marks:
        d = np.hypot(((a - at + 180) % 360 - 180) / w, (p[:, 2] - z) / h)
        worn = np.maximum(worn, step(.02, .24, (1 - d) * .5 + (scratch - .52) * 1.25) * (d < 1.3) * much)
    if dark:                                                                       # the block is rubbed at its four corners and along its upper rim
        high = p[:, 2].max()
        ax, ay = np.abs(p[:, 0]), np.abs(p[:, 1])
        near = np.minimum(ax / max(ax.max(), 1), ay / max(ay.max(), 1))
        side = step(.45, .2, np.abs(n[:, 2]))
        worn = np.maximum(worn, step(.1, .3, (near - .86) * 2.6 + (scratch - .5) * 1.5) * side * step(.38, .5, fbm(p * .3, 27, 2)))
        rim_ = np.exp(-((n[:, 2] - .62) / .24) ** 2)
        worn = np.maximum(worn, step(.28, .5, rim_ * .62 + (scratch - .52) * 1.7) * step(.42, .56, fbm(p * .33, 28, 2)))
    if x['edge'] is not None and dark:
        corner = step(.4, .56, fbm(p * .55, 15, 3))                                   # whole stretches stay untouched
        worn = np.maximum(worn, step(.3, .55, x['edge'] * 1.05 + (fbm(p * 1.9, 17, 3) - .62) * 1.3) * (.25 + .75 * corner))
    wood = rgb('D3A06A') * (.66 + .6 * fine)[:, None]
    rim = step(.04, .4, worn) * (1 - step(.5, .95, worn))
    c += (wood - c) * worn[:, None] * .95
    mix(c, '8A4420', rim * .5)
    sheen(c, p, n, 'E07A52' if not dark else 'C07A54', (.26 if not dark else .5) * (1 - worn * .8))
    lit = spot(n, (-.55, -.6, .62), 46) + .75 * spot(n, (.6, .55, .6), 50)          # a window in front and one behind
    streak = .6 + .4 * step(.35, .6, fbm(np.column_stack([a * .12, r * 0, p[:, 2] * .9]), 19, 2))
    mix(c, 'FFE3D2', lit * streak * .9 * (1 - .7 * worn) * (.35 if dark else 1))


def metal(x, k=1.):
    """Polished brass, or steel: light and dark bands that follow the way a side looks, as on everything that mirrors a room."""
    c, p, n = x['c'], x['p'] * k, x['n']
    brass, soft = 'brass' in x['key'], x['key'] == 'gsteelD'
    c *= (.84 + .3 * fbm(p * 1.4, 21))[:, None]
    az = np.degrees(np.arctan2(n[:, 0], -n[:, 1])) + (noise(p * .5, 43) - .5) * 10
    flat = np.clip(1 - np.abs(n[:, 2]), 0, 1)
    lobe = lambda at, w: np.exp(-(((az - at + 180) % 360 - 180) / w) ** 2)
    light = (lobe(-38, 15) + .7 * lobe(22, 7) + .9 * lobe(72, 13) + lobe(148, 16) + .6 * lobe(-96, 8)) * flat
    deep = (lobe(-5, 12) + lobe(48, 12) + lobe(112, 20) + lobe(-170, 14) + lobe(-68, 12) + lobe(-125, 14)) * flat
    across = np.sin(p[:, 0] * .9 + p[:, 1] * .8 + p[:, 2] * 1.25 + 1.5 * noise(p * .4, 45))      # so that a large flat side is not one colour
    light += .5 * step(.55, 1, across)
    deep += .4 * step(-.45, -1, across)
    low = np.exp(-((n[:, 2] + .45) / .28) ** 2)                                      # the floor, darker
    spots = step(.66, .8, fbm(p * 2.6, 23, 3))
    mix(c, '5A380E' if brass else '443D3A', np.clip(deep * (.62 if brass else .5) + low * .45 + spots * .35, 0, .75))
    mix(c, 'EDBF62' if brass else ('A39A92' if soft else 'D8CEC3'), np.clip(light * (.85 if brass else .6) + step(.45, .8, n[:, 2]) * .3, 0, .9))
    if brass:
        mix(c, 'FFF0BE', np.clip(light - .62, 0, 1) * 1.5)                       # the brightest lines of a polished side
    if x['edge'] is not None:
        mix(c, 'F6D58C' if brass else 'DDD3C7', step(.15, 1, x['edge']) * (.35 + .5 * fbm(p * 1.2, 25, 3)) * (.8 if not soft else .55))
    lit = spot(n, (-.5, -.7, .5), 30) + .8 * spot(n, (.55, .65, .5), 32)
    if 'brassO' in x['key']:                                                          # old bronze: browner, dull in its pits, bright only where hands rub it
        c *= np.array([.90, .78, .64] if x['key'] == 'gbrassO' else [.74, .62, .52], 'f')
        mix(c, '3A2412', step(.50, .72, fbm(p * 1.1, 47, 4)) * .28)
        mix(c, 'E0A85A', step(.35, 1.05, x['edge'] + (fbm(p * 1.7, 49, 3) - .5) * .7) * .6)
        lit *= .55
    mix(c, 'FFF8E0' if brass else 'FFFFFF', lit * .75)


def wire(x, k=1.):
    """Bent, polished wire: one light from above left and a darker core, without corners, because it has none."""
    c, p, n = x['c'], x['p'] * k, x['n']
    c[:] = rgb('9C9189')
    c *= (.9 + .2 * fbm(p * 1.1, 91, 3))[:, None]
    way = n @ np.array([-.42, -.62, .66], 'f')
    mix(c, '4E4541', step(.15, -.75, way) * .7)
    mix(c, '5C514B', np.exp(-((way - .28) / .16) ** 2) * .45)
    mix(c, 'D9CDC2', np.exp(-((way - .62) / .2) ** 2) * .7)
    mix(c, 'FFFBF4', step(.84, .98, way) * .85)
    mix(c, 'E3D6CA', spot(n, (.55, .7, .2), 10) * .6)


def chained(x, k=1.):
    """The chain on the reel: three turns of links around the axis x, which lies at y 2.75, z 3.55."""
    c, p = x['c'], x['p']
    a = np.arctan2(p[:, 2] - 3.55, p[:, 1] - 2.75) / (2 * np.pi)
    row = np.floor((p[:, 0] - 1.48) / .46)
    v = ((p[:, 0] - 1.48) / .46 - row - .5) * 2                                      # -1 to 1 across a turn
    u = (a * 11 + row * .37) % 1
    c[:] = rgb('3A393B')
    mix(c, '201F21', step(.7, 1, np.abs(v)) * .9)
    du = np.maximum(np.abs(u - .36) - .17, 0) / .16
    ring = np.hypot(du, v / .74)
    body_ = step(.34, .18, np.abs(ring - .8))
    mix(c, '8F8E8B', body_)
    mix(c, 'F0EEE8', body_ * step(.16, .03, np.abs(ring - .78 + .1 * v)) * .8)
    bar = step(.3, .16, np.abs(v)) * step(.3, .2, np.abs((u - .86 + .5) % 1 - .5))      # every second link is seen from its edge
    mix(c, '7C7B79', bar)
    mix(c, 'F2F0EA', bar * step(.16, .02, np.abs(v + .06)) * .8)


def wet(x, k=1., print_=False):
    c, p, n = x['c'], x['p'] * k, x['n']
    c[:] = rgb('6B3FD4')
    mix(c, '35168A', np.clip(-n[:, 2] * .6 + .1, 0, .7) * .8)
    mix(c, '8E68F0', np.exp(-((n[:, 2] - .35) / .3) ** 2) * .35)
    if print_:                                                                     # the raised letters and their frame: bright on top, dark at the sides
        top = step(.75, .95, -n[:, 2])
        mix(c, '2A1170', (1 - top) * (n[:, 2] < .2) * (np.abs(p[:, 2]) < .6) * .6)
        mix(c, 'B290FF', top)
        pool = fbm(p * 1.3, 75, 3)
        mix(c, '8C60F8', top * step(.5, .62, pool) * .7)
        mix(c, 'D9C8FF', top * step(.6, .7, fbm(p * 1.9, 79, 2)) * .7)
    lit = spot(n, (-.45, -.75, .45), 34) + spot(n, (.6, .55, .5), 34) + .8 * spot(n, (.5, -.8, .15), 60)
    mix(c, 'F4EEFF', lit * .85)


def glue(x, k=1., flat=False):
    """Wood glue, like honey: dark amber where it is thick or turns away, pale where it is thin. Nothing in it is as bright as the light on it,
    or a strong lamp makes yellow plastic of it. flat: the puddle, seen from above."""
    c, p, n = x['c'], x['p'] * k, x['n']
    flow = fbm(p * np.array([.55, .55, 1.]) + 1.6 * fbm(p * .35, 109, 2)[:, None], 101, 3)
    if flat:
        d = gluepool.inland(x['p'])
        c[:] = rgb('D69F4B')
        mix(c, 'E8BE78', step(.55, 1.5, d))                                         # paler the thinner it is
        mix(c, 'F0D29B', step(1.3, 2.9, d))
        mix(c, 'F8E6BD', step(.52, .60, flow) * step(.69, .60, flow) * step(.9, 1.5, d) * .6)      # slow folds in the middle
        mix(c, 'D39B4A', step(.45, .30, flow) * step(.9, 1.5, d) * .45)
        mix(c, 'EDC47A', np.exp(-((d - .50) / .15) ** 2) * step(.6, .95, n[:, 2]) * .6)          # light that comes through its crest
        mix(c, 'B8701C', step(.42, .16, d) * .8)
        mix(c, 'A45A10', step(.20, .04, d) * .85)                                    # and the dark amber at its foot
        mix(c, '74390A', step(.07, -.01, d) * .7)
        mix(c, 'F0A23C', np.exp(-((n[:, 2] - .30) / .13) ** 2) * step(.35, .12, d) * .5)          # with a warm glow just above
    else:
        c[:] = rgb('DCA857')
        mix(c, 'F0CC8C', step(.5, .72, flow) * .55)
        mix(c, 'B8741F', step(.45, -.35, n[:, 2]) * .6)
        mix(c, '8A4A10', step(-.35, -.95, n[:, 2]) * .6)
        mix(c, 'F2C97E', np.exp(-((n[:, 2] + .25) / .18) ** 2) * .45)                  # light that has gone through it comes out on the lower side
        mix(c, 'EFCB8A', np.exp(-((n[:, 2] - .5) / .22) ** 2) * .5)
        if x['key'] == 'gamber':
            mix(c, '9A5A16', np.full(len(c), .7, 'f'))
    lit = spot(n, (-.5, -.6, .62), 60) + .8 * spot(n, (.58, .5, .64), 64) + .55 * spot(n, (.1, -.9, .35), 70) + (0 if flat else spot(n, (-.85, .45, .3), 50) + spot(n, (.9, -.35, .3), 50))
    mix(c, 'FFF6E0', step(.3, .55, lit) * (.35 if flat else .9))
    mix(c, 'FFEBC2', step(.06, .32, lit) * (.35 if flat else .5))


def air(x, k=1.):
    """The skin of a clear bubble: nothing in the middle, a darker line where it stands in the glue."""
    c, p = x['c'], x['p']
    c[:] = rgb('F6E6C2')
    mix(c, 'C98B3C', step(.42, .02, p[:, 2]) * .8)
    mix(c, '8F5518', step(.12, .0, p[:, 2]) * .8)


def dust(x, k=1.):
    """Puffs as somebody would draw them: three steps of sand, darkest where two of them meet."""
    c, p, n = x['c'], x['p'], x['n']
    way = n @ np.array([-.35, -.40, .85], 'f') + (fbm(p * 1.2, 141, 3) - .5) * .3
    c[:] = rgb('CBAE80')
    mix(c, '9E8058', step(.16, .08, way))
    mix(c, '7C6242', step(-.18, -.28, way))
    mix(c, 'E6D0A2', step(.56, .64, way))
    mix(c, 'F6E8C6', step(.86, .92, way))
    mix(c, '8A6D48', step(.16, .03, p[:, 2]) * .6)


def form(x, k=1., folded=False):
    """A printed form: pale blue lines on ivory, browner towards its edge. q: where on its own sheet a pixel lies, -1 to 1 both ways, the long
    way second. size: half of the sheet in studs. plain: only the paper."""
    c, p, n, q, size = x['c'], x['p'] * k, x['n'], x['q'], x['half']
    c *= (.95 + .1 * fbm(p * 1.1, 111, 3))[:, None]
    far = np.minimum((1 - np.abs(q[:, 0])) * size[:, 0], (1 - np.abs(q[:, 1])) * size[:, 1])
    mix(c, 'B98B50', step(.13, .0, far + (fbm(p * 3, 113, 3) - .5) * .1) * .6)
    mix(c, 'D9BC88', step(.55, .8, fbm(p * .7, 115, 3)) * .22)
    u, v = q[:, 0] * size[:, 0], q[:, 1] * size[:, 1]                                # in studs from its middle
    line = lambda d, w=.006: step(w + .026, w, np.abs(d))                          # as thin as one pixel can show it
    if folded and k < 1:                                                             # every side of a fold has its own tone, or a bird is one white spot
        mix(c, 'B58E58', step(.35, -.25, n @ np.array([-.45, -.35, .82], 'f')) * .5)
        mix(c, '4A3524', step(.055, .02, far) * .8)
    if folded:                                                                       # a bird: lines run over every fold, each its own way
        gap = .27
        ink = np.maximum(line((v + .05) / gap - np.round((v + .05) / gap), .03), line(u - .04) * .9)
        ink = np.maximum(line(v - np.round(v / gap) * gap), ink * (np.abs(u - .04) < .05))
    else:
        w, h = size[:, 0] * .86, size[:, 1] * .88
        count = np.maximum(np.round(h * 2 / .24), 4)
        gap = h * 2 / count
        rows = (v + h) / gap
        head = h - 2 * gap
        inside = (np.abs(u) < w) & (np.abs(v) < h)
        ink = line((rows - np.round(rows)) * gap) * inside * .72
        ink = np.maximum(ink, np.maximum(line(u + w * .62), line(u - w * .48)) * inside * (v < head) * .8)
        ink = np.maximum(ink, np.maximum(line(np.abs(u) - w) * (np.abs(v) < h), line(np.abs(v) - h) * (np.abs(u) < w)))
        ink = np.maximum(ink, line(v - head, .016) * inside)
    mix(c, '6C9FC8', ink * (.56 + .34 * step(.3, .5, fbm(p * 2.4, 117, 2))))
    mix(c, 'C7A570', step(.25, -.5, n[:, 2]) * .25)                                   # it turns away from the lamps
    mix(c, 'FFF6DF', step(.3, .9, n[:, 2]) * .35)
    inked(x, k, far)


def inked(x, k, far):
    """The sheets of the column: some are older than others, each lies in the shade of the one above it, and ink runs round all of them."""
    if 'tone' not in x:
        return
    c, p, q, tone = x['c'], x['p'] * k, x['q'], x['tone']
    mix(c, 'D2AE74', step(.5, 1, tone) * .5)
    mix(c, 'FFF8E6', step(.35, 0, tone) * .5)
    mix(c, '5A4028', step(.3, 1., q[:, 1]) * .28)                                    # under the next one
    mix(c, '1E1719', step(.105, .06, far + (fbm(p * 2, 151, 2) - .5) * .05))


def stroke(x, k=1.):
    """A line of wind, as with a dry brush: ivory, a little warmer where the brush ran out."""
    c, p = x['c'], x['p'] * k
    c[:] = rgb('FFF6DF')
    mix(c, 'EBCF9C', step(.58, .7, fbm(p * np.array([2.2, .5, 2.2]), 131, 3)) * .55)


def carbon(x, k=1.):
    """Carbon paper: dark, a little greasy, rubbed pale along its edge and in the creases."""
    c, p, n, q, size = x['c'], x['p'] * k, x['n'], x['q'], x['half']
    c *= (.72 + .5 * fbm(p * .9, 121, 4))[:, None]
    far = np.minimum((1 - np.abs(q[:, 0])) * size[:, 0], (1 - np.abs(q[:, 1])) * size[:, 1])
    rub = '7F92D8' if x['key'] == 'gcarbon' else '827D88'
    mix(c, rub, step(.10, .02, far + (fbm(p * 3, 123, 3) - .5) * .09) * .85)
    crease = np.abs(fbm(p * .55, 125, 3) - .5)
    mix(c, rub, step(.022, .004, crease) * .5)
    mix(c, rub, step(.2, .95, n[:, 2]) * .25)
    mix(c, '15141B', step(.1, -.6, n[:, 2]) * .5)
    if 'tone' in x:
        if x['key'] == 'gcarbon':
            mix(c, '2F4FC4', np.full(len(c), .55, 'f'))
        inked(x, k, far)


def hilt(x):
    """A wooden handle that lies: the grain runs to the front, and hands have rubbed it pale in two places."""
    c, p, n = x['c'], x['p'], x['n']
    f = fbm(p * np.array([3.4, .5, 3.4]), 251, 3)
    c[:] = rgb('7A3018')
    mix(c, '431509', step(.48, .30, f) * .85)
    mix(c, 'B0562C', step(.56, .74, f) * .8)
    worn = step(.55, .66, fbm(p * np.array([1.5, .9, 1.5]), 253, 3) + .12 * np.cos(p[:, 1] * 2.2 - 2.9))
    mix(c, 'D39A62', worn * .6)
    mix(c, '2E0E07', step(-.1, -.95, n[:, 2]) * .5)
    sheen(c, p, n, 'E58F5E', .45)
    mix(c, 'FFE9D6', (spot(n, (-.5, -.1, .85), 60) + spot(n, (.6, .1, .75), 70)) * .8)


def royal(x):
    """Violet leather with a pattern pressed into it and two lines of stitches. The tassel is the same colour, in threads."""
    c, p, n = x['c'], x['p'], x['n']
    if x['key'] == 'gtassel':
        c[:] = rgb('7B34B8')
        mix(c, '3E1466', step(.3, -.6, n[:, 2]) * .6)
        a = np.arctan2(p[:, 1] - 2.5, p[:, 0])
        mix(c, '4A1A78', step(.5, .2, np.abs((a * 5.2) % 1 - .5) * 2) * .6)
        mix(c, 'B678E8', step(.55, .95, n @ np.array([-.45, -.3, .84], 'f')) * .6)
        return
    c[:] = rgb('5E2A80')
    c *= (.82 + .36 * fbm(p * 1.3, 231, 3))[:, None]
    u, v = p[:, 0] * 1.15, -p[:, 1] * 1.15
    w = np.abs(np.sin(u * 3.1 + .9 * np.sin(v * 3.1)) * np.sin(v * 3.1 + .9 * np.sin(u * 3.1)))      # leaves in rows
    mix(c, '8A4CB4', step(.58, .78, w) * .38)
    mix(c, '3A1456', step(.10, .03, np.abs(w - .5)) * .45)
    broad = np.interp(-p[:, 1], [1.55, 5.6, 7.2, 8.3, 9.0, 9.45], [1.24, 1.40, 1.40, 1.2, .86, .5])
    off = np.abs(p[:, 0]) - (broad - .26)
    mix(c, '2F0F48', step(.10, .05, np.abs(off)) * .7)
    mix(c, 'E8CFA0', step(.055, .03, np.abs(off)) * step(.40, .33, np.abs((-p[:, 1] * 1.9) % 1 - .5)))
    mix(c, 'B98AD6', step(.05, .5, (broad - .04 - np.abs(p[:, 0]) < .09) * fbm(p * 2., 233, 3)) * .5)
    sheen(c, p, n, 'B587DA', .45)
    mix(c, '2C0E44', step(-.1, -.9, n[:, 2]) * .55)


def letter(x):
    c, p, n = x['c'], x['p'], x['n']
    if x['key'] == 'gviolin':
        c[:] = rgb('8A45DA')
        mix(c, '4E1F92', step(1.2, .1, p[:, 2]) * .75)
        mix(c, 'B583F2', step(1.35, 2.0, p[:, 2]) * .4)
        return
    c[:] = rgb('F2DFBB')
    c *= (.95 + .1 * fbm(p * 1.3, 241, 3))[:, None]
    mix(c, 'C39A62', step(.62, .78, fbm(p * 1.1, 243, 3)) * .35)
    rim = np.maximum(np.abs(p[:, 0]) - 1.48, np.abs(p[:, 2]) - .98)
    mix(c, 'B88B52', step(-.02, .12, rim) * step(1.12, 1.06, p[:, 2]) * .45)
    mix(c, '8A6234', step(.3, .9, np.abs(n[:, 2])) * .5)
    lower = np.abs(p[:, 0]) * .62 - .02 + p[:, 2]                                        # the shade under the folds
    mix(c, '9C7444', step(.13, .0, np.abs(lower + .02)) * (p[:, 1] < -.03) * (p[:, 1] > -.105) * .6)
    mix(c, 'FFF6E2', step(.35, .8, n @ np.array([-.3, -.8, .5], 'f')) * .25)


def segment(x, z, a, b):
    """How far points are from a stroke, and where along it, 0 to 1."""
    ax, az = b[0] - a[0], b[1] - a[1]
    t = np.clip(((x - a[0]) * ax + (z - a[1]) * az) / (ax * ax + az * az), 0, 1)
    return np.hypot(x - a[0] - t * ax, z - a[1] - t * az), t


def crease(c, x, z, a, b, w=.075, light='8D8690', dark='221E27', much=1.):
    """A fold in rubber under tension: thick at its root, a light line and a dark one beside it."""
    d, t = segment(x, z, a, b)
    w = w * (1 - t) ** .8 + .008
    up, _ = segment(x, z + .085, a, b)
    mix(c, dark, step(w * 1.6, w * .5, up) * .6 * much)
    mix(c, light, step(w * 1.25, w * .5, d) * .85 * much)


SHIRTW = ([1.15, 1.9, 3.2, 4.8, 6.4, 8.2, 9.8, 11.0, 12], [0, .42, 1.12, 1.62, 1.82, 1.72, 1.5, 1.28, 1.2])
LAPEL = [(1.36, 11.15), (2.55, 10.75), (2.28, 10.2), (3.25, 9.65), (1.78, 7.3)]
# the strokes of his body, as they pull at what is tight: (from, to) in studs to the side and upwards
PULLS = [((1.9, 9.0), (3.1, 8.35)), ((1.95, 8.4), (3.3, 7.5)), ((-1.95, 8.3), (-3.4, 7.3)), ((-1.95, 7.5), (-3.1, 6.7)), ((-1.85, 5.2), (-3.4, 4.9)), ((-1.8, 4.6), (-3.2, 4.1)), ((-1.6, 3.9), (-2.8, 3.2)),
         ((1.9, 6.1), (2.6, 5.9)), ((1.75, 4.5), (2.7, 4.3)), ((1.5, 3.6), (2.6, 2.9)), ((1.2, 2.9), (2.1, 2.2)), ((-1.2, 2.8), (-2.2, 2.1))]


def vinyl(x, name):
    """Thick soft rubber of a blown up figure: a dark ground, a broad sheen, two windows that mirror in it, welded seams with stitches, and
    folds that run away from everything that pulls. All of it is painted, because the game only shows the colour."""
    c, p, n, key = x['c'], x['p'], x['n'], x['key']
    limp = name == 'GearBossLimp'
    flat = name in ('GearBossRag', 'GearBossMoustache', 'GearBossLimp', 'GearBossPack')
    f = fbm(p * .8, 201, 3)
    tones_ = {'gsuit': ('4B4147', '2A2329', '6E6067', 'E2C0A6'), 'gskin': ('EBA67D', 'B86C4C', 'F4BE97', 'FFE3CB'), 'ghair': ('352629', '1C1315', '55403F', '93766F'),
              'gtie': ('E9731F', 'AE4710', 'F58C38', 'FFC68F'), 'gshirt': ('F0E4D0', 'AD9879', 'F7EEDC', 'FFFBF2'), 'gsuitI': ('CDBFA6', '85765F', 'D2C5AE', 'E9DFCC'),
              'gtape': ('FFEBC4', 'E0BE86', 'FFF0D2', 'FFF6E2'), 'gtapeD': ('F6DCAE', 'D0AC72', 'FAE4BE', 'FFF0D2'), 'gmouth': ('6E1A18', '3A0C0E', '8A2A24', 'A04038'), 'gtongue': ('DB4B40', 'A8302B', 'EC6E5E', 'FFB0A0')}
    base, low, high, lamp = tones_[key]
    c[:] = rgb(base)
    c *= (.95 + .10 * f)[:, None]
    way = n @ np.array([-.25, -.35, .90], 'f')
    thin = .25 if key in ('gtape', 'gtapeD', 'gsuitI', 'gtie') else 1.
    mix(c, low, step(.05, -.85, way) * .8 * thin)
    mix(c, high, step(.35, .95, way) * .75)
    if key == 'gsuit' and name == 'GearBossBody':
        front = step(.02, .12, -n[:, 1]) * (p[:, 1] < 0) * (p[:, 2] > 1.05)
        X, Z = p[:, 0], p[:, 2]
        on = (np.abs(X) < 6) & (front > 0)
        w = np.interp(Z, *SHIRTW)
        d = np.abs(X) - w
        belly = Z > 1.3
        for a, b in PULLS:                                                          # folds of the jacket
            crease(c, X, Z, a, b, much=front * belly)
        shirt = step(.03, -.03, d) * front * belly * (np.hypot(X, p[:, 1]) > 1.4)
        tone = np.array(rgb('F0E4D0')) * (.93 + .12 * f)[:, None]
        tone += (rgb('B7A487') - tone) * (step(.55, .1, Z / 9) * .45 + step(-.45, 0, d) * .35)[:, None]
        c += (tone - c) * shirt[:, None]
        for i in range(7):                                                           # and of the shirt, towards the tie
            z0, s = 2.6 + i * 1.02, 1 if i % 2 else -1
            crease(c, X, Z, (s * float(np.interp(z0, *SHIRTW)) * .98, z0), (s * .25, z0 + .28), .055, 'FFF9EC', 'A8926F', shirt)
        mix(c, '19151C', step(.085, .045, np.abs(d)) * front * belly)
        mix(c, '8C8590', step(.05, .02, np.abs(d - .13)) * front * belly * .8)
        for s in (-1, 1):
            for a, b in zip(LAPEL, LAPEL[1:]):
                e, _ = segment(X * s, Z, a, b)
                mix(c, '1E1A22', step(.17, .10, e) * front * .7)
                mix(c, 'B8B0AE', step(.065, .035, e) * front)
        a = np.degrees(np.arctan2(p[:, 0], -p[:, 1]))
        r = np.maximum(np.hypot(p[:, 0], p[:, 1]), .3)
        for s in (-58, 74, -122, 122, 180):                                               # four welded seams
            e = np.radians((a - s + 180) % 360 - 180) * r
            for z0 in (2.6, 3.7, 5.3, 6.9, 8.3, 9.2):                                    # and folds that run away from them
                for k in (-1, 1):
                    z1 = z0 + .35 * k + .2 * np.sin(z0 * 5 + s)
                    crease(c, e, Z, (k * .2, z1), (k * (1.1 + .5 * np.sin(z0 * 3 + s)), z1 + .35 * np.sin(z0 + s)), .06, much=.75 * (Z > 1.6))
            here = (Z > 1.6) * (Z < 10.3) * (r > 1.5)
            mix(c, '1C1920', step(.075, .035, np.abs(e)) * here * .9)
            mix(c, '77707C', step(.05, .02, np.abs(e - .1)) * here * .6)
            dash = step(.42, .36, np.abs((Z * 1.6) % 1 - .5))
            mix(c, 'BDB3A6', step(.04, .018, np.abs(np.abs(e) - .24)) * dash * here * .8)
        q = np.array([5.95 * .83 * .96, -5.5 * .56, 3.95])                             # round the valve
        e = np.linalg.norm(p - q, axis=1)
        turn = np.degrees(np.arctan2(p[:, 2] - q[2], (p[:, 0] - q[0]) * .56 + (p[:, 1] - q[1]) * .83))
        ray = np.abs((turn / 32 + .3) % 1 - .5)
        mix(c, '918A95', step(.09, .03, ray * e) * step(1.9, .9, e) * step(.66, .76, e) * .8)
        low_ = np.abs((np.degrees(np.arctan2(p[:, 0] - np.sign(p[:, 0]) * 2.5, -p[:, 1])) / 24) % 1 - .5)      # ankles
        mix(c, '8D8690', step(.10, .03, low_) * step(.55, .2, np.abs(Z - 2.15)) * (np.abs(n[:, 2]) < .75) * .65)
        mix(c, '8F7059', step(.24, .12, Z) * .8)                                     # the worn rim of his soles
        mix(c, '211D25', step(.35, .29, np.abs(Z - .36)) * step(.05, .02, np.abs(Z - .36)))
    elif key == 'gsuit':
        u = p * np.array([1.7, .9, 1.7]) if name != 'GearBossPack' else p * np.array([.55, 1.7, 1.7])           # soft folds, as long as they are thin
        e = fbm(np.column_stack([u[:, 0] + .8 * u[:, 2], u[:, 1], .28 * (u[:, 2] - .8 * u[:, 0])]), 203, 2)
        much = .5 if flat else .3
        mix(c, '262129', step(.44, .30, e) * much * .8)
        mix(c, '8D8690', step(.58, .68, e) * much * .7)
        mix(c, 'E0CFC4', step(.69, .76, e) * much * .8)
        if name == 'GearBossRag':
            e = p[:, 0] - .45 - .12 * np.sin(p[:, 2])
            mix(c, '1C1920', step(.075, .035, np.abs(e)))
            mix(c, 'D8CAB6', step(.045, .02, np.abs(np.abs(e) - .22)) * step(.42, .34, np.abs((p[:, 2] * 1.9) % 1 - .5)) * .9)
        if name == 'GearBossArm':
            turn = np.degrees(np.arctan2(p[:, 1], p[:, 2]))
            for s in (0, 180):
                e = np.radians((turn - s + 180) % 360 - 180) * 1.8
                mix(c, '1C1920', step(.07, .03, np.abs(e)))
                mix(c, '77707C', step(.045, .02, np.abs(e - .09)) * .6)
            ray = np.abs((turn / 26 + .2 * noise(p * .6, 205)) % 1 - .5)
            mix(c, '8D8690', step(.13, .04, ray) * step(1.7, .1, p[:, 0]) * .6)
            mix(c, '8D8690', step(.10, .03, np.abs(ray - .25)) * step(2.1, 2.9, p[:, 0]) * .5)
    if key == 'gskin' and name in ('GearBossHead', 'GearBossLimp'):
        q = p * np.array([1, 1 / .34, 1]) - np.array([0, 0, .2]) if limp else p
        X, Z, front = np.abs(q[:, 0]), q[:, 2], n[:, 1] < -.25
        mix(c, 'D97A5A', step(.75, .1, np.hypot((X - 1.75) / 1.0, Z - 1.45)) * front * .7)        # red cheeks
        for a, b in (((.50, 2.18), (1.45, 2.30)), ((.66, 1.92), (1.35, 2.28))):       # eyes shut tight
            e, t = segment(X, Z, a, b)
            mix(c, '23181A', step(.095, .055, e) * front)
        for a, b in (((.16, 2.45), (.20, 2.85)),):
            e, t = segment(X, Z, a, b)
            mix(c, '9C5238', step(.055, .025, e) * front * .9)
        mouth = np.maximum(np.abs(q[:, 0]) - np.interp(Z, [.10, .22, .95], [.62, .86, .55]), np.maximum(.10 - Z, Z - 1.15))      # wide open
        mix(c, '4A1012', step(.07, .03, mouth) * front)
        mix(c, 'D8473B', step(.0, -.05, mouth) * step(.72, .58, Z + .10 * np.cos(q[:, 0] * 2.2)) * front)
        mix(c, 'F0796A', step(-.08, -.16, mouth) * np.exp(-((Z - .44) / .08) ** 2) * front * .7)
        mix(c, '8A4630', step(.25, -.15, Z) * .5)
    if key == 'ghair':
        own = name in ('GearBossHead', 'GearBossLimp')
        if own:                                                                      # combed back and to the side
            top = step(.35, .75, np.abs(n[:, 2]))
            lip = (p[:, 2] < 1.75) * (n[:, 1] < .2) * (np.abs(p[:, 0]) < 2.1) * (p[:, 1] < -1.75 if name == 'GearBossHead' else p[:, 1] < -.85)
            comb = top * (p[:, 1] - .45 * p[:, 0]) + (1 - top) * np.where(np.abs(n[:, 0]) > .6, p[:, 2] + .35 * p[:, 1], p[:, 0] * 1.0 + .2 * p[:, 2])
            comb = np.where(lip, p[:, 2] * .9 + np.abs(p[:, 0]) * .55, comb)
        else:
            comb = (p[:, 2] if name == 'GearBossMoustache' else p[:, 1]) * .9 + np.abs(p[:, 0]) * .35
            comb = (p[:, 1] * 1.5 + np.abs(p[:, 0]) * .9) if name == 'GearBossMoustache' else comb
        comb = comb + .10 * noise(p * 1.1, 219)
        line = np.abs((comb * 1.15 + .5 * noise(p * .8, 223)) % 1 - .5)
        mix(c, '150E10', step(.075, .0, line) * .6 * step(.25, .45, noise(p * np.array([1.5, 1.5, 1.5]), 225)))
        mix(c, '7A5C56', step(.07, .01, np.abs(line - .16)) * .22)
        mix(c, '8A675A', step(.28, .5, line) * step(.1, .8, n[:, 2]) * .45)
    if key == 'gtie':
        if name == 'GearBossPack':
            mix(c, 'B04A12', step(.12, .03, np.abs((p[:, 1] * 5) % 1 - .5)) * (np.abs(np.abs(p[:, 0] - 1.05) - .36) > .04) * (p[:, 2] < 2.3) * .5)
    if key in ('gtape', 'gtapeD'):
        mix(c, 'F6E3BC', step(.5, .7, fbm(p * 2.2, 209, 3)) * .5)
    if key == 'gsuitI':
        mix(c, '9A8A70', step(.5, .35, fbm(p * 1.1, 213, 3)) * .4)
    if key in ('gmouth',):
        return
    # a broad sheen, and the windows in which one reads that he is full of air
    gloss = {'gsuit': .62, 'gskin': .4, 'ghair': .55, 'gtie': .45, 'gshirt': .2, 'gsuitI': .1, 'gtape': .12, 'gtapeD': .12, 'gtongue': .8}[key]
    shape = .5 + .5 * step(.36, .58, noise(p * (.55 if not flat else 1.2), 217))
    band = np.exp(-((n[:, 2] - .62) / .17) ** 2)
    mix(c, lamp, band * shape * gloss * .55)
    if name in ('GearBossBody', 'GearBossArm', 'GearBossHead') and key != 'gshirt':       # a large glow with a brushed edge round each window
        brush = .55 + .9 * fbm(p * np.array([.5, .5, 2.6]), 221, 3)
        for way_ in ((-.60, -.62, .50), (.62, -.60, .50), (.62, .60, .50), (-.62, .60, .50)):
            mix(c, lamp, step(.25, .95, spot(n, way_, 11) * brush) * gloss * .75)
    hard = 0
    for way_, s, k in (((-.62, -.66, .42), 90, 1.), ((.66, -.60, .46), 90, 1.), ((.50, -.72, .48), 260, .8), ((.6, .68, .42), 90, 1.), ((-.66, .60, .46), 90, 1.), ((-.50, .72, .48), 260, .8)):
        lit = spot(n, way_, s if not flat else s * .35)
        hard = np.maximum(hard, step(.30, .52, lit) * k)
        mix(c, lamp, step(.02, .5, lit) * gloss * .5)
    mix(c, 'FFF6EA', hard * min(1, gloss * (1.45 if not flat else .8)) * (.9 if not flat else shape * .8))


def raft(x, name):
    """Thick glossy rubber of a rescue slide, scuffed by many shoes: seams with stitches along each tube, folds at the seams, two lights."""
    c, p, n, key = x['c'], x['p'], x['n'], x['key']
    limp, rolled = name == 'GearSlideFlat', name == 'GearSlideRoll'
    base, low, high, lamp = {'graft': ('E8641A', 'A23A0C', 'F27A28', 'FFC392'), 'graftI': ('E9DBC2', 'A3917A', 'F6ECDA', 'FFFBF2'), 'graftG': ('E0601A', '9C3A0C', 'F07E2C', 'FFBE84'),
                             'graftP': ('F7E0B2', 'D2B27C', 'FFF0CE', 'FFF8E6'), 'glace': ('D2AA74', '8A6438', 'EBCB98', 'FFE9C4')}[key]
    c[:] = rgb(base)
    c *= (.94 + .12 * fbm(p * .9, 301, 3))[:, None]
    way = n @ np.array([-.25, -.25, .93], 'f')
    mix(c, low, step(.10, -.85, way) * (.85 if key != 'graftP' else .3))
    mix(c, high, step(.35, .95, way) * .7)
    if key == 'graft':
        y = -p[:, 1]
        if rolled:
            a = np.arctan2(p[:, 2], p[:, 1])
            r = np.hypot(p[:, 1], p[:, 2])
            skin_ = (np.abs(p[:, 0]) < 3.78) & (r > 1.5)
            for s in (-3.2, 3.2):
                e = np.abs(p[:, 0] - s)
                mix(c, '8E3A10', step(.07, .03, e) * skin_ * .8)
                mix(c, 'FFD9AC', step(.05, .025, np.abs(e - .2)) * skin_ * step(.40, .32, np.abs((a * 7) % 1 - .5)))
            wave = fbm(np.column_stack([p[:, 0] * .5, a * 3.2, r * 0]), 303, 3)
            mix(c, 'B24A10', step(.46, .34, wave) * skin_ * .5)
            mix(c, 'FF9E4E', step(.56, .68, wave) * skin_ * .5)
            mix(c, 'A8420D', step(.25, .0, np.abs(np.abs(p[:, 0]) - 3.77)) * .5)
        else:
            if name == 'GearSlideEnd':                                                     # its angle round the bend stands for the length
                bend = np.maximum(0, y - 2.3)
                t = np.where(y < 2.3, y, 2.3 + np.arctan2(bend, np.abs(p[:, 0])) * 2.9)
                off = np.where(y < 2.3, np.abs(p[:, 0]) - 2.95, np.hypot(p[:, 0], bend * 1.15) - 2.95)
            else:
                t, off = y, np.abs(p[:, 0]) - 2.95
            turn = np.arctan2(p[:, 2] - .34, off)                                           # 0 outside, 90 on top
            for at_ in ((.32, 2.5) if name == 'GearSlideSegment' else (.32, 2.3, 6.85) if name == 'GearSlideEnd' else (2.5,)):
                e = t - at_
                mix(c, '8E3A10', step(.09, .04, np.abs(e)) * .85)
                mix(c, 'FFB778', step(.05, .02, np.abs(e - .11)) * .8)
                ray = np.abs((turn / .30 + .35 * noise(p * .9, 305)) % 1 - .5)                # folds that run away from the weld
                mix(c, 'A8420D', step(.16, .05, ray) * step(.75 + .5 * noise(p * .7, 306), .05, np.abs(e)) * .65)
                mix(c, 'FFC48C', step(.10, .02, np.abs(ray - .22)) * step(.65, .1, np.abs(e)) * .5)
            for a in (.25, 2.75):                                                          # the long seams
                e = (turn - a) * .95
                mix(c, '9C3F10', step(.06, .025, np.abs(e)) * .8)
                mix(c, 'FFE0B8', step(.045, .02, np.abs(e - .13)) * step(.40, .32, np.abs((t * 2.2) % 1 - .5)) * .95)
            if limp:
                fold = fbm(np.column_stack([p[:, 0] * .5, y * 1.5, p[:, 2] * 2]), 307, 3)
                mix(c, '96390C', step(.47, .32, fold) * .75)
                mix(c, 'FFB06C', step(.56, .72, fold) * .65)
        scuff = step(.62, .74, fbm(p * np.array([1.2, .8, 1.2]), 309, 4))
        mix(c, 'F7C495', scuff * .45)
        gash = np.abs(noise(np.column_stack([p[:, 0] * 1.1 + p[:, 2], p[:, 1] * .8, p[:, 2] * 2.4]), 311) - .5)
        mix(c, 'FFD3A2', step(.016, .004, gash) * step(.56, .7, noise(p * .7, 313)) * .8)
    if key == 'graftI':
        fold = fbm(np.column_stack([p[:, 0] * .55 + p[:, 1] * .35, p[:, 1] * .9 - p[:, 0] * .3, p[:, 2] * 1.]), 315, 4)
        much = 1. if not limp else 1.7
        mix(c, 'AE9C84', step(.47, .33, fold) * .45 * much)
        mix(c, 'FFFAEE', step(.55, .70, fold) * .55)
        rub = step(.60, .74, fbm(np.column_stack([p[:, 0] * 2.0, p[:, 1] * .45, p[:, 2]]), 317, 3)) * step(2.3, 1.2, np.abs(p[:, 0]))      # where everybody slid
        mix(c, 'A08D78', rub * .45)
        if name != 'GearSlideRoll':
            e = np.abs(np.abs(p[:, 0]) - 2.2)
            mix(c, '9C8A72', step(.05, .02, e) * .6 * (n[:, 2] > .5))
            mix(c, 'B58A58', step(.045, .02, np.abs(e - .1)) * step(.40, .32, np.abs((p[:, 1] * 2.2) % 1 - .5)) * .7 * (n[:, 2] > .5))
            mix(c, '9C6A44', step(.55, .05, 2.5 - np.abs(p[:, 0])) * .4 * (n[:, 2] > .4))         # the shade beside the tubes
    gloss = {'graft': .8, 'graftI': .28, 'graftG': .6, 'graftP': .1, 'glace': .25}[key]
    brush = .5 + .9 * fbm(p * np.array([1.6, .55, 1.6]), 319, 3)
    for way_ in ((-.55, -.15, .80), (.55, -.15, .80)):
        mix(c, lamp, step(.35, .95, spot(n, way_, 9) * brush) * gloss * .85)
    hard = 0
    for way_, s in (((-.50, -.05, .84), 110), ((.50, .05, .84), 110), ((-.80, -.1, .42), 200), ((.80, -.1, .42), 200)):
        hard = np.maximum(hard, step(.35, .55, spot(n * (1, .25, 1) / np.maximum(np.linalg.norm(n * (1, .25, 1), axis=1, keepdims=True), 1e-5) if not (limp or rolled) else n, way_, s if not (limp or rolled) else 60)))
    if key in ('graft', 'graftG'):
        pieces = step(.36, .42, noise(np.column_stack([p[:, 1] * 1.1, p[:, 0] * .5, p[:, 2] * .5]), 321)) if not rolled else step(.52, .6, noise(p * np.array([.6, 1.2, 1.2]), 321))
        mix(c, 'FFF3E2', hard * pieces * .85)


def walnut(x):
    """Dark, varnished wood of an old hotel, its edges rubbed down to the bright wood."""
    c, p, n = x['c'], x['p'], x['n']
    f = fbm(p * np.array([3.6, 3.6, .45]), 331, 4)
    lies = step(.55, .85, np.abs(n[:, 2]))
    f = f * (1 - lies) + fbm(p * np.array([.7, 3.0, 2.]), 333, 4) * lies
    dark = x['key'] == 'gwalD'
    c[:] = rgb('7A3A26' if not dark else '5E2A1C')
    mix(c, '43190F', step(.50, .34, f) * .8)
    mix(c, '9E5232' if not dark else '7C3B26', step(.54, .72, f) * .75)
    if x['edge'] is not None:
        rough = fbm(p * 2.4, 335, 4)
        mix(c, 'C4733E', step(.78, 1.05, x['edge'] + (rough - .5) * .7) * .8)
        mix(c, 'F0B070', step(.95, 1.15, x['edge'] + (rough - .5) * .9) * .6)
    gash = np.abs(noise(np.column_stack([p[:, 0] * 1.4 + p[:, 1], p[:, 1] * 1.2, p[:, 2] * 2.2]), 337) - .5)
    mix(c, 'D08A52', step(.016, .003, gash) * step(.58, .72, noise(p * .8, 339)) * .8)
    mix(c, '2C0F09', step(-.1, -.95, n[:, 2]) * .55)
    sheen(c, p, n, 'D98C66', .42)
    mix(c, 'FFE0C8', (spot(n, (-.5, -.5, .75), 26) + .7 * spot(n, (.6, .5, .7), 30)) * .45)


def leather(x, name):
    c, p, n, key = x['c'], x['p'], x['n'], x['key']
    base, low, high = {'gcase': ('6E4033', '4A2A20', '86523F'), 'gcaseD': ('8A4E36', '5A3022', 'B0704E'), 'gcaseI': ('3C231E', '20110E', '54332B'), 'gshoe': ('5C372E', '2E1813', '8C5A49'), 'gshoeD': ('6A3A28', '33190F', 'A8683F')}[key]
    c[:] = rgb(base)
    f = fbm(p * 1.7, 341, 4)
    mix(c, low, step(.48, .32, f) * .4)
    mix(c, high, step(.55, .74, f) * .4)
    grain = np.abs(fbm(p * 3.2, 343, 3) - .5)
    mix(c, low, step(.045, .01, grain) * .5)
    if key == 'gcase':
        lid = p[:, 2] > 2.33
        side_ = np.abs(n[:, 2]) < .5
        across = np.where(np.abs(n[:, 0]) > np.abs(n[:, 1]), p[:, 1], p[:, 0])
        wide = np.where(np.abs(n[:, 0]) > np.abs(n[:, 1]), 1.6, 2.5)
        for z in (.34, 2.06, 2.62, 3.30):
            mix(c, 'E2A765', step(.045, .025, np.abs(p[:, 2] - z)) * step(.36, .28, np.abs((across * 3.6) % 1 - .5)) * side_ * (np.abs(across) < wide - .3))
        zz = p[:, 2] * 3.6
        mix(c, 'E2A765', step(.045, .025, np.abs(np.abs(across) - wide + .32)) * step(.36, .28, np.abs(zz % 1 - .5)) * side_ * ((p[:, 2] < 2.06) & (p[:, 2] > .34) | (p[:, 2] > 2.62) & (p[:, 2] < 3.3)))
        top = (n[:, 2] > .7) & lid
        e = np.maximum(np.abs(p[:, 0]) - 2.15, np.abs(p[:, 1]) - 1.25)
        mix(c, 'E2A765', step(.045, .025, np.abs(e)) * step(.36, .28, np.abs(((p[:, 0] + p[:, 1]) * 3.6) % 1 - .5)) * top)
    if key == 'gshoe':                                                                 # a polished toe with scratches, and its seams
        e = p[:, 1] + 1.25 + .18 * np.cos(p[:, 0] * 1.5)
        mix(c, low, step(.07, .03, np.abs(e)) * (p[:, 2] > .3) * .8)
        mix(c, 'D8A070', step(.045, .02, np.abs(e + .12)) * step(.38, .3, np.abs((p[:, 0] * 3) % 1 - .5)) * (p[:, 2] > .3) * .8)
        mix(c, 'C98A68', step(.55, .72, fbm(p * 2.1, 345, 4)) * step(-1.2, -2.2, p[:, 1]) * .6)
    if x['edge'] is not None:
        mix(c, 'C58A5C', step(.5, .95, x['edge'] + (fbm(p * 2.4, 347, 3) - .55) * 1.1) * .6)
    sheen(c, p, n, 'C08E74', .4 if key != 'gshoe' else .6)
    mix(c, 'FFE6D4', (spot(n, (-.5, -.6, .65), 20 if key != 'gshoe' else 30) + .6 * spot(n, (.6, -.3, .7), 26)) * (.3 if key != 'gshoe' else .55))


def plaster(x):
    """An old wall where it has broken: pale paint in front, crumbling sand behind it, and fine cracks."""
    c, p, n = x['c'], x['p'], x['n']
    f = fbm(p * 1.1, 361, 4)
    if x['key'] == 'gplas':
        c[:] = rgb('D8C3A2')
        mix(c, 'BFA681', step(.52, .36, f) * .7)
        mix(c, 'EBDABB', step(.56, .70, f) * .6)
        gash = np.abs(noise(p * np.array([1.1, 1., 1.3]), 363) - .5)
        mix(c, '6E5840', step(.014, .003, gash) * step(.44, .58, noise(p * .7, 365)) * .85)
    else:
        c[:] = rgb('A58B68')
        mix(c, '7D6548', step(.55, .38, fbm(p * 2.6, 367, 4)) * .8)
        mix(c, 'C9B18A', step(.60, .74, fbm(p * 3.4, 369, 4)) * .7)
    if x['edge'] is not None:
        mix(c, 'F4E6CA', step(.80, 1.05, x['edge'] + (f - .5) * .5) * .8)
    mix(c, '54422F', step(-.2, -.95, n[:, 2]) * .5)


def inlay(x):
    """What is lit in the game: even, with no light of its own painted on."""
    c, p = x['c'], x['p']
    if x['key'] == 'gfrost':
        c[:] = rgb('C4D8CC')
        mix(c, 'F2FBF4', step(.52, .70, fbm(p * np.array([1.5, 1.5, 1.1]), 351, 4)) * .6)
        mix(c, '9DB8AC', step(.48, .34, fbm(p * 2.2, 353, 4)) * .5)
    elif x['key'] == 'gpane':
        c[:] = rgb('DDE3DC')
        mix(c, 'FBFCF3', step(.50, .70, fbm(p * .9, 351, 3)) * .7)
        mix(c, 'FFF0C4', step(.016, .004, np.abs(noise(p * .85 + 3, 359) - .5)) * .9)          # fine cracks that already glow
    elif x['key'] == 'gglow':
        c[:] = rgb('FFF1CF')
        mix(c, 'F3D596', step(.52, .36, fbm(p * 1.8, 357, 3)) * .5)
    else:
        c[:] = rgb('36B0FF')
        mix(c, '2484DE', step(.5, .35, fbm(p * 2, 355, 3)) * .4)


def glass(x):
    """Dark blue glass of an old window: streaks, small bubbles, and a pale rim where it was cut."""
    c, p = x['c'], x['p']
    f = fbm(p * .55, 411, 4)
    c[:] = rgb('17325E')
    mix(c, '0C1C3E', step(.52, .36, f) * .8)
    mix(c, '2F639C', step(.54, .72, f) * .8)
    mix(c, '6FB0DC', np.exp(-((np.abs(noise(p * np.array([.5, .5, 1.6]) + 1.2 * f[:, None], 413) - .5) - .02) / .02) ** 2) * .55)
    if x['edge'] is not None:
        mix(c, 'A8D6EE', step(.5, 1.0, x['edge']) * .8)


def slate(x):
    """Broken floor of dark stone: a worn top with cracks through it, and pale chipped rims."""
    c, p, n = x['c'], x['p'], x['n']
    f = fbm(p * 1.3, 401, 4)
    c[:] = rgb('3B3937' if x['key'] == 'gslat' else '2B2929')
    mix(c, '232122', step(.52, .36, f) * .7)
    mix(c, '57534E', step(.55, .72, f) * .6)
    flat = step(.6, .9, n[:, 2])
    crack = np.abs(noise(p * np.array([1.0, 1.0, .2]) + .35 * f[:, None], 403) - .5)
    mix(c, '0E0D0E', step(.022, .006, crack) * flat * .9)
    mix(c, '8A8176', np.exp(-((crack - .032) / .010) ** 2) * flat * .35)
    if x['edge'] is not None:
        mix(c, '9C8F7E', step(.55, 1.05, x['edge'] + (fbm(p * 2.6, 405, 4) - .5) * .9) * .75)
    mix(c, '100F10', step(.1, -.9, n[:, 2]) * .5)


def rock(x):
    """Broken floor without a colour of its own: the game gives it that of the floor it came out of. Pale top with cracks, darker broken sides."""
    c, p, n = x['c'], x['p'], x['n']
    f, g = fbm(p * 1.1, 411, 4), fbm(p * np.array([2.4, 2.4, .7]), 413, 3)
    flat = step(.35, .75, n[:, 2])
    groove = x['key'] == 'grockT'
    c[:] = rgb('E2DDD6' if x['key'] != 'grockD' else 'B5AEA6')
    mix(c, 'BDB6AD', step(.52, .36, f) * .65)
    mix(c, 'F6F2EB', step(.56, .72, f) * flat * .7)
    mix(c, '8C857D', (1 - flat) * (.45 + .4 * step(.55, .42, g)))                          # layers in the broken side
    if groove:                                                                             # the deeper, the darker, and ribs where it was pushed along
        deep = step(3.9, .6, np.abs(p[:, 0]))
        mix(c, '6B635C', deep * .85)
        rib = np.mod(p[:, 1] + .014 * p[:, 0] ** 2 + (fbm(p * .8, 421, 2) - .5) * .5, 1.)
        mix(c, '3F3935', step(.30, .12, np.abs(rib - .5)) * deep * .7)
        mix(c, 'EFE9E0', step(.16, .04, np.abs(rib - .02)) * deep * .35)
    else:                                                                                  # one long crack, and a finer one that leaves it
        for way, seed, wide in (((.95, .34), 415, .060), ((-.30, .9), 417, .036)):
            line = p[:, 0] * way[0] + p[:, 1] * way[1] + (fbm(p * .9, seed, 4) - .5) * 1.9 + .25
            crack = np.abs(np.mod(line, 2.3) - 1.15)
            mix(c, '3A3531', step(wide, wide * .4, crack) * (.5 + .45 * flat))
            mix(c, 'FFFDF8', np.exp(-((crack - wide * 1.5) / (wide * .4)) ** 2) * flat * .5)
    if x['edge'] is not None:
        mix(c, 'FFFCF6', step(.55, 1.0, x['edge'] + (fbm(p * 2.6, 419, 4) - .5) * .8) * .85)
    mix(c, '45403B', step(.15, -1.0, p[:, 2]) * .75)


def puff(x):
    """Dust as somebody would draw it, without a colour of its own."""
    c, p, n = x['c'], x['p'], x['n']
    way = n @ np.array([-.30, -.35, .89], 'f') + (fbm(p * .9, 421, 3) - .5) * .28
    c[:] = rgb('E4DCD2')
    mix(c, 'C6B9AD', step(.14, .06, way))
    mix(c, 'A2948A', step(-.22, -.32, way))
    mix(c, 'F4EEE5', step(.48, .56, way))
    mix(c, 'FFFFFF', step(.84, .90, way))
    mix(c, 'A99B90', step(.7, .0, p[:, 2]) * .45)


def gust(x):
    """Torn wind: nearly white, cool in the folds, ink at the tips. And the yellow tape of a floor that was walked on."""
    c, p, n = x['c'], x['p'], x['n']
    f = fbm(p * .9, 423, 3)
    if x['key'] == 'gsafe':
        c[:] = rgb('F6B727')
        mix(c, 'FFD35A', step(.52, .66, fbm(p * 1.4, 425, 3)) * .6)
        mix(c, '8E6210', step(.34, .27, fbm(p * 2.3, 427, 4)) * .55)
        return
    if x['key'] == 'ggustD':
        c[:] = rgb('5A5F72')
        return
    if x['key'] == 'ggustR':                                                                # drawn along the way it blows: round the ring
        a, r = np.arctan2(p[:, 0], p[:, 2]), np.hypot(p[:, 0], p[:, 2])
        f = .55 * fbm(np.column_stack([np.sin(a) * 3.2, np.cos(a) * 3.2, r * 2.3 + p[:, 1] * 1.7 + a * 1.2]), 423, 3) + .45 * f
    else:                                                                                  # or back from its point
        a, r = np.arctan2(p[:, 0], p[:, 2]), np.hypot(p[:, 0], p[:, 2])
        f = .6 * fbm(np.column_stack([np.sin(a - r * .05) * 7, np.cos(a - r * .05) * 7, p[:, 1] * .3]), 425, 3) + .4 * f
    c[:] = rgb('FAF7F1')
    mix(c, 'D3D5E0', step(.50, .42, f) * .85)
    mix(c, 'A7ABBE', step(.36, .30, f) * .8)
    mix(c, 'FFFFFF', step(.60, .66, f))


def cloud(x):
    """Round the hole the sun lies on it, further out it is white and grey."""
    c, p, n = x['c'], x['p'], x['n']
    way = n @ np.array([0, 0, -.45], 'f') + (fbm(p * .6, 429, 3) - .5) * .35
    far = np.hypot(p[:, 0], p[:, 1])
    inward = -(n[:, 0] * p[:, 0] + n[:, 1] * p[:, 1]) / np.maximum(far, .1)
    c[:] = rgb('E7E6EA')
    mix(c, 'B9BBC8', step(.16, .30, way))
    mix(c, 'FFFFFF', step(-.02, -.16, way))
    warm = step(12.4, 8.6, far + (fbm(p * .5, 431, 3) - .5) * 3)
    mix(c, 'F2C274', warm * .75)
    mix(c, 'FFF0BE', step(10.6, 8.4, far) * step(.05, .55, inward))


def net(p, k, seed, wide):
    """A net of light on the skin of water: the walls between the nearest and the second nearest of scattered points."""
    q = p * k + (np.column_stack([fbm(p * k * .8, seed + i, 2) for i in range(3)]) - .5) * .9
    f = np.floor(q)
    one, two = np.full(len(q), 9., 'f'), np.full(len(q), 9., 'f')
    for i in range(27):
        cell = f + np.array([i // 9 - 1, i // 3 % 3 - 1, i % 3 - 1])
        c = cell.astype(np.int64)
        at = cell + np.column_stack([_h(c, seed + 10 + j) for j in range(3)]) * .8 + .1
        d = np.linalg.norm(at - q, axis=1)
        two = np.where(d < one, one, np.minimum(two, d))
        one = np.minimum(one, d)
    return step(wide, wide * .55, two - one)


def meet(x):
    """Stone, mud, ice, flowers and water of the places that clash with their problem."""
    c, p, n, key = x['c'], x['p'], x['n'], x['key']
    e = x['edge'] if x['edge'] is not None else np.zeros(len(p), 'f')
    f = fbm(p * 1.3, 511, 4)
    if key in ('gbas', 'gbasD'):
        c[:] = rgb('3B3744')
        mix(c, '4D4857', step(.50, .62, f) * step(.4, .8, n[:, 2]))
        mix(c, '2A2732', step(.45, .32, f) * .8)
        crack = np.abs(np.mod(p[:, 0] * .8 + p[:, 1] * .5 + (fbm(p * .9, 513, 4) - .5) * 2.2, 1.9) - .95)
        mix(c, '1B1820', step(.045, .02, crack) * .9)
        mix(c, 'A59FB0', step(.40, .9, e + (fbm(p * 2.4, 515, 3) - .5) * .7) * step(.0, .5, n[:, 2]) * .75)
        if key == 'gbasD':                                            # lit by what is under it
            mix(c, 'B5401A', step(.05, -.75, p[:, 2] + (fbm(p * 1.8, 517, 3) - .5) * .3) * .9)
            mix(c, 'FF9A33', step(-.45, -1.1, p[:, 2]) * .85)
    elif key == 'gmud':
        way = n @ np.array([-.34, -.40, .85], 'f') + (fbm(p * 1.2, 521, 3) - .5) * .25
        c[:] = rgb('6B4023')
        mix(c, '4A2A17', step(.25, .12, way))
        mix(c, '85532E', step(.62, .70, way))
        mix(c, 'F3D9BC', step(.945, .965, n @ np.array([-.34, -.40, .85], 'f')) * .95)
    elif key == 'gmudW':
        r = np.hypot(p[:, 0], p[:, 1])
        c[:] = rgb('5A341C')
        for cx, cy in ((-1.5, .9), (1.7, .5), (.2, -1.6)):
            d = np.hypot(p[:, 0] - cx, p[:, 1] - cy) + (fbm(p * .7, 523, 2) - .5) * .3
            fade = step(1.75, .5, d)
            mix(c, '8A5933', step(.10, .05, np.abs(np.mod(d, .46) - .23)) * fade * .9)
            mix(c, '432514', step(.10, .05, np.abs(np.mod(d + .16, .46) - .23)) * fade * .8)
        mix(c, '35200F', step(3.2, 4.1, r) * .75)
        mix(c, 'D9B08A', step(.70, .74, fbm(p * np.array([.9, 2.2, 1]), 525, 3)) * .6)
    elif key in ('gice', 'gsnow'):
        c[:] = rgb('E9F6FD' if key == 'gsnow' else '9AD0EC')
        if key == 'gsnow':
            mix(c, 'C4E2F3', step(.50, .38, f) * .8)
            mix(c, 'FFFFFF', np.maximum(step(.55, .68, f), step(.4, .9, e)))
        else:
            mix(c, 'C9EAF8', step(.55, .66, f) * .8)
            mix(c, '4E9CCB', step(.05, -.45, p[:, 2]) * .9)
            mix(c, '6FB6DC', step(.07, .03, np.abs(np.mod(p[:, 0] * .9 + p[:, 2] * 1.4 + f * 2, 1.) - .5)) * .5)
    elif key == 'gleaf':
        c[:] = rgb('4FA53A')
        mix(c, '2F7A2E', step(.45, .0, p[:, 2]) * .9)
        mix(c, '8BD455', step(.62, .9, n[:, 2]) * .6)
    elif key in ('gpetY', 'gpetP'):
        r = np.hypot(p[:, 0], p[:, 1])
        c[:] = rgb('FFC928' if key == 'gpetY' else 'FF7FB2')
        mix(c, 'F09A12' if key == 'gpetY' else 'D94E8A', step(.34, .18, r) * .9 + step(.1, -.3, n[:, 2]))
        mix(c, 'FFE77A' if key == 'gpetY' else 'FFB6D5', step(.40, .52, r) * step(.3, .8, n[:, 2]) * .8)
    elif key == 'gheart':
        c[:] = rgb('E8871A')
        mix(c, 'FFD65C', step(.7, .95, n[:, 2]))
    else:                                                            # water that hangs in the air
        up = n @ np.array([-.40, -.45, .80], 'f')
        c[:] = rgb('2FB4BE')
        mix(c, '1A8296', step(-.1, -.7, up))
        mix(c, '63D9DA', step(.25, .75, up) * .8)
        mix(c, 'C9FFF8', net(p, .33, 531, .10) * .75)
        mix(c, 'FFFFFF', net(p, .33, 531, .045))
        q = p / np.linalg.norm(p, axis=1, keepdims=True)
        mix(c, '9DF3EC', step(.55, .95, q[:, 2]) * .45)
        for turn in (.3, 1.9, 3.5, 5.0):                              # a hard shine on every side: a long one, a dot below its end, a soft one low down
            a = np.arctan2(q[:, 1], q[:, 0]) - turn
            a = (a + np.pi) % (2 * np.pi) - np.pi
            high = np.arcsin(np.clip(q[:, 2], -1, 1))
            mix(c, 'FFFFFF', step(1.06, .94, np.hypot(a / .40, (high - .78 + .5 * a * a) / .13)))
            mix(c, 'FFFFFF', step(1.1, .9, np.hypot((a - .58) / .10, (high - .52) / .085)))
            mix(c, 'B8FFF6', step(1.06, .94, np.hypot((a + .2) / .34, (high + .62) / .07)) * .8)


def cloth(x):
    c, p = x['c'], x['p']
    f = fbm(p * 1.1, 433, 3)
    c[:] = rgb('F1E6D0' if x['key'] == 'gcloth' else 'C4B091')
    mix(c, 'D9C8A6', step(.5, .28, f) * .55)
    mix(c, 'FBF3E0', step(.55, .75, f) * .5)
    mix(c, 'B89F78', step(.06, .0, np.abs(np.mod(p[:, 2] * 2.2 + f * 1.6, 1.) - .5)) * .45)       # folds
    if x['edge'] is not None:
        mix(c, 'FFFDF4', step(.6, 1., x['edge']) * .6)


def food(x):
    """Half a sandwich, modelled five times as large as it is."""
    c, p, n, key = x['c'], x['p'], x['n'], x['key']
    f = fbm(p * 4.6, 411, 4)
    if key == 'gcrumb':
        c[:] = rgb('EBD2A4')
        mix(c, 'D6B27A', step(.54, .38, f) * .35)
        mix(c, 'FBEBCB', step(.55, .70, f) * .7)
        hole = noise(p * 5.2, 413)
        mix(c, 'B98B52', step(.74, .84, hole) * .8)
        mix(c, 'FFF3D8', np.exp(-((hole - .70) / .02) ** 2) * .5)
    elif key == 'gcrust':
        c[:] = rgb('B26A32')
        mix(c, '8A4A20', step(.55, .36, f) * .5)
        mix(c, 'CB8444', step(.52, .72, f) * .7)
        mix(c, 'E0A865', step(.35, .85, n[:, 2]) * .5)
    elif key == 'gleaf':
        c[:] = rgb('84AE30')
        mix(c, '55801C', step(.56, .36, f) * .8)
        mix(c, 'BEDB62', step(.52, .70, f) * .7)
    elif key == 'gtoma':
        c[:] = rgb('C73C22')
        mix(c, '8E1F14', step(.54, .38, f) * .6)
        mix(c, 'EE7A4E', step(.56, .70, f) * .6)
    else:
        c[:] = rgb('F4AC22')
        mix(c, 'D98A12', step(.54, .36, f) * .5)
        mix(c, 'FFD063', step(.55, .72, f) * .6)
    if x['edge'] is not None:
        mix(c, 'FFF0D0', step(.6, 1.05, x['edge'] + (f - .5) * .6) * .35)
    mix(c, '4A2A14', step(.0, -.95, n[:, 2]) * .45)
    mix(c, 'FFFFFF', (spot(n, (-.5, -.6, .65), 36) + .6 * spot(n, (.55, .6, .6), 40)) * (.45 if key in ('gtoma', 'gleaf', 'gchees') else .12))


def dried(x, k=1.):
    c, p, n = x['c'], x['p'] * k, x['n']
    c *= (.74 + .5 * fbm(p * 1.2, 105, 3))[:, None]
    mix(c, 'E3B872', step(.06, .2, p[:, 2] / k) * .8)
    mix(c, '7A4A1C', step(.6, -.2, n[:, 2]) * .8)
    mix(c, 'F6DDAA', step(.5, .72, fbm(p * 2.2, 107, 3)) * .35)


def enamel(x, k=1.):
    """Paint with chips along its edges and a few scratches."""
    c, p, n = x['c'], x['p'] * k, x['n']
    kind = x['key'][:4]
    chip, under, much = {'gred': ('CDAE92', '4A120E', .5), 'gora': ('F2B27A', '8A3A10', .3), 'givo': ('B58A52', '8A6234', .42), 'gsoo': ('B59A78', '1B1A1E', .6), 'gyel': ('7A5A2C', '8A4E12', .5), 'gblk': ('8E7A62', '17161A', .5), 'gwor': ('7A4426', '8E5530', .95), 'gstf': ('5A4A40', '6A6462', .8), 'gstd': ('8E8A88', '2E2C32', .6)}[kind]
    c *= (.84 + .32 * fbm(p * .9, 31))[:, None]
    mix(c, under, step(.58, .8, fbm(p * .55, 35, 3)) * (.22 if kind != 'givo' else .1))                            # old and a little uneven
    if x['edge'] is not None:
        rough = fbm(p * 2.1, 33, 4)
        place = step(.42, .6, fbm(p * .5, 34, 2))                                     # long stretches keep their paint
        e = x['edge'] * (.62 + .38 * place) + (rough - .6) * 1.3
        mix(c, under, step(.28, .5, e) * .7)
        mix(c, chip, step(.5, .72, e) * (.5 + much * .9))
        mix(c, {'gred': 'DE5A46', 'gora': 'FFB374', 'givo': 'FFF3DC', 'gsoo': '8C8680', 'gyel': 'FFD060', 'gblk': '8C8680', 'gwor': 'C98E5C', 'gstf': 'D4D0CA', 'gstd': '8C8A8C'}[kind], x['edge'] * .32)
    if kind == 'gwor':                                                                # flakes right down to the rust, each with a dark rim
        f = fbm(p * 4.5, 43, 4) * .6 + fbm(p * 1.1, 44, 2) * .4 + (0 if x['edge'] is None else x['edge'] * .07)
        mix(c, '5E331F', step(.605, .62, f))
        mix(c, '96542C', step(.625, .66, f) * .9)
        mix(c, 'B98A5E', step(.45, .6, fbm(np.column_stack([p[:, :2] * 1.6, p[:, 2] * .3]), 45, 3)) * .35)      # streaks run down
    if kind == 'gstf':                                                                # years of boots, trolleys and rain
        for i, (a, b) in enumerate(((.9, .5), (.7, -.9), (.25, 1.))):                 # long scratches, each with a bright lip
            u, v = p[:, 0] * a + p[:, 2] * b, p[:, 0] * -b + p[:, 2] * a
            d = noise(np.column_stack([u * .35, v * 2.6, p[:, 1] * .2]), 301 + i) - .5
            there = step(.48, .58, noise(np.column_stack([u * .8, v * .5, p[:, 1] * .2]), 311 + i))
            mix(c, '35302E', step(.020, .008, np.abs(d)) * there * .95)
            mix(c, 'E0DCD4', step(.012, .004, np.abs(d - .026)) * there * .7)
        mix(c, '7A4A2C', step(.60, .70, fbm(np.column_stack([p[:, 0] * 2.2, p[:, 1] * 2.2, p[:, 2] * .45]), 305, 3)) * .5)     # rust runs down
        mix(c, '54504E', step(1.1, .1, p[:, 2] + 1.2 * fbm(p * 1.3, 306, 3) - .6) * .55)                                      # wet at its foot
    line = np.abs(noise(np.column_stack([p[:, 0] * .8 + p[:, 2] * .5, p[:, 1] * .7, p[:, 2] * 3.2]), 37) - .5)
    mix(c, chip, step(.01, .002, line) * step(.6, .75, noise(p * .6, 39)) * much)
    sheen(c, p, n, {'gred': 'E8705A', 'gora': 'FFC08A', 'givo': 'FFF6E2', 'gsoo': '8E8A92', 'gyel': 'FFCF66', 'gblk': '6E6A72', 'gwor': 'FFF0D0', 'gstf': 'EDE8E0', 'gstd': '8C8A90'}[kind], .4)
    lit = spot(n, (-.5, -.6, .65), 40) + .7 * spot(n, (.55, .6, .6), 44)
    mix(c, 'FFF1E2', lit * .5)


def glossy(x):
    """An air bubble, clear as glass: dark at its foot, light from above, and the light that falls through it below."""
    c, n, q = x['c'], x['n'], x['local']
    c[:] = rgb('BAD3E9')
    ring = np.hypot(q[:, 0], q[:, 1])
    mix(c, '759DC2', step(.8, .97, ring) * .85)
    mix(c, '9DBCD9', step(.6, .0, np.hypot(q[:, 0] + .1, q[:, 1] - .12)) * .5)
    below = np.exp(-((ring - .66) / .13) ** 2) * step(.05, -.5, q[:, 1] * .8 - q[:, 0] * .5)
    mix(c, 'F0FAFF', below * .85)
    d = np.hypot((q[:, 0] + .34) / 1.25, q[:, 1] - .42)                               # the window
    mix(c, 'FFFFFF', step(.27, .15, d))
    d = np.hypot(q[:, 0] - .12, (q[:, 1] - .52) / .7)
    mix(c, 'F4FBFF', step(.12, .05, d) * .8)
    mix(c, 'D8ECF8', np.exp(-((ring - .84) / .05) ** 2) * step(-.1, .5, q[:, 1]) * .6)


def film(x, k=1.):
    c, p, n = x['c'], x['p'] * k, x['n']
    f = fbm(p * 1.1, 51, 4)
    mix(c, '8FB2D2', step(.5, .36, f) * .45)
    mix(c, 'E9F3FC', step(.56, .72, fbm(p * np.array([1.6, 1.6, .5]), 53, 3)) * .5)               # soft light on the film
    mix(c, 'DDEFFA', step(.5, .9, np.abs(n[:, 2])) * .25)


def layers(x, k=1.):
    """The end of the roll: many thin layers, wound up in a spiral."""
    c, p = x['c'], x['p'] * k
    film(x, k)
    r, a = np.hypot(p[:, 0], p[:, 1]), np.arctan2(p[:, 1], p[:, 0])
    t = ((r + .035 * np.sin(a * 7) + .05 * (fbm(p * 1.5, 57) - .5)) / .165 + a / (2 * np.pi)) % 1
    mix(c, '5F8CAE', step(.3, .05, np.abs(t - .5)) * .75)
    mix(c, 'EAF6FD', step(.16, .04, np.abs(t - .12)) * .7)
    mix(c, '6C97B8', step(1.5, 1.0, r) * .5)


def hide(x, k=1.):
    c, p, n = x['c'], x['p'] * k, x['n']
    grain = np.abs(fbm(p * 2.6, 81, 3) - .5)
    mix(c, '17171A', step(.045, .01, grain) * .5)
    mix(c, '5E5752', step(.5, .75, fbm(p * 1.1, 83, 3)) * .35)
    sheen(c, p, n, 'A89F97', .34)
    mix(c, '857C75', spot(n, (-.5, -.7, .5), 14) * .3)


def card_print(back=False, size=(3.1, 4.75), px=170):
    """One side of the time card, x to the right and z upwards from its lower left corner."""
    import cv2
    w, h = int(size[0] * px), int(size[1] * px)
    im = np.zeros((h, w, 4), np.uint8)
    im[:] = (235, 217, 180, 0)
    s = lambda v: int(v * px)

    def write(t, x, y, high, tone, thick):
        k = high * px / 21
        (tw, _), _ = cv2.getTextSize(t, cv2.FONT_HERSHEY_DUPLEX, k, thick)
        cv2.putText(im, t, (int(x * px - tw / 2), int(y * px + high * px / 2)), cv2.FONT_HERSHEY_DUPLEX, k, tone, thick, cv2.LINE_AA)
    cv2.rectangle(im, (0, 0), (w, s(.62)), (222, 100, 28, 255), -1)
    cv2.rectangle(im, (0, s(.6)), (w, s(.635)), (150, 66, 20, 255), -1)
    write('OVERTIME' if back else 'TIME CARD', 1.57, .33, .24, (252, 238, 208, 255), 9)
    blue = (70, 112, 140, 255)
    if back:                                                      # what the company has to say about it
        for i, t in enumerate(('THANK YOU', 'FOR STAYING', 'LATE AGAIN')):
            write(t, 1.35, 1.3 + .42 * i, .21, blue, 7)
        cv2.rectangle(im, (s(.25), s(1.0)), (s(2.45), s(2.45)), blue, 6)
        return im.astype('f')
    top, low = s(1.3), s(4.35)
    write('IN', 1.53, 1.06, .15, blue, 5), write('OUT', 2.4, 1.06, .15, blue, 5)
    for i in range(10):
        y = top + (low - top) * i // 9
        cv2.line(im, (s(.72), y), (s(2.86), y), blue, 5)
    for x in (.72, 1.12, 1.94, 2.86):
        cv2.line(im, (s(x), top), (s(x), low), blue, 5)
    for i in range(9):
        write(str(i + 1), .92, 1.3 + 3.05 * (i + .5) / 9, .12, blue, 3)
    for i, (a, b) in enumerate((('8:00', '5:00'), ('8:00', '6:10'), ('7:55', '7:45'), ('7:40', '9:30'), ('7:00', None))):      # the days get longer
        for x, t in ((1.53, a), (2.4, b)):
            if t:
                write(t, x, 1.3 + 3.05 * (i + .5) / 9 + (i * 37 % 5 - 2) * .008, .13, (96, 62, 190, 255), 4)
    return im.astype('f')


def note(x, k=1.):
    """Paper of a sticky note, folded: every facet has its own light, the folds are worn pale, and there are fibres in it."""
    c, p, n = x['c'], x['p'] * k, x['n']
    c[:] = rgb({'gnot': 'FFD426', 'gnotD': 'F7BC12', 'gnotL': 'FFF4D0', 'gman': 'F1E6D0', 'gmanD': 'E0D0B2', 'gmanH': '5C5149', 'gpen': '38291F'}[x['key']])
    if x['key'] == 'gpen':
        mix(c, '6B4A36', step(.55, .75, fbm(p * 5, 171)) * .5)
        return
    warm = x['key'].startswith('gnot')
    lit = n @ np.array((-.45, -.35, .82), 'f')
    mix(c, ('D98A06' if x['key'] != 'gnotL' else 'E8C98E') if warm else '9C8562', step(.35, -.7, lit) * .6)
    mix(c, 'FFF0A0' if warm else 'FFFAEE', step(.45, .95, lit) * .5)
    f = fbm(p * 3.1, 173, 3)
    mix(c, 'FFE88A' if warm else 'FFFFFF', step(.58, .75, f) * .3)
    mix(c, 'E89C08' if warm else 'C4AE86', step(.42, .28, f) * .25)
    mix(c, 'FFF8D6', step(.55, .95, x['edge']) * .55)


def coffee(x, k=1.):
    """Everything of the espresso. The coffee itself is nearly black, with amber where light goes through a thin edge, and a hard shine. Paper,
    cloth and shoes only have soft light and a little dirt, because they are seen for a blink."""
    c, p, n = x['c'], x['p'] * k, x['n']
    key = x['key']
    c[:] = rgb({'gcof': '45210E', 'gcofA': 'D07A1E', 'gcofF': 'F8E2BA', 'gcup': 'F8EDD8', 'gcupD': 'CFBB9A', 'gstri': 'E4582A', 'gwarn': 'F9B81F', 'gblak': '241C1E', 'gtrou': 'C9B08A', 'geye': 'FFFDF6', 'gsole': '8C6C4C', 'gbean': '4E2613', 'gbeanD': '26110A'}[key])
    f = fbm(p * 2.2, 181, 3)
    lit = spot(n, (-.5, -.6, .62), 40) + .8 * spot(n, (.58, .5, .64), 44) + .6 * spot(n, (.1, -.9, .35), 50) + spot(n, (-.85, .45, .3), 40) + spot(n, (.9, -.35, .3), 40)
    if key in ('gcof', 'gcofA'):
        flow = fbm(p * .9 + 1.8 * fbm(p * .5, 183, 2)[:, None], 185, 3)
        if key == 'gcof':
            mix(c, '8A4312', step(.50, .60, flow) * step(.70, .60, flow) * .9)        # threads of amber in it
            mix(c, 'D9852A', step(.55, .59, flow) * step(.64, .60, flow) * .8)
            mix(c, 'B8621A', np.exp(-((n[:, 2] + .15) / .2) ** 2) * .45)
            mix(c, '24100A', step(.44, .30, flow) * .6)
        else:                                                                        # the river: long threads that swirl along it, cream at its edges
            t = -x['p'][:, 1] / 8
            u = (x['p'][:, 0] - .35 * np.sin(2 * np.pi * t)) / 1.3
            warp = .55 * np.sin(2 * np.pi * (t * 2 + u * .35)) + .32 * np.sin(2 * np.pi * (t * 3 - u * .5) + 1.3) + .9 * (fbm(p * np.array([1.1, .5, 1.1]), 191, 3) - .5)
            v = np.mod(u * 2.1 + warp, 1.)
            c[:] = rgb('4A220D')
            z = x['p'][:, 2]
            thick = .5 + 1.0 * fbm(p * np.array([.6, .35, .6]), 195, 2)               # a thread gets broad and thin again
            d = np.abs(v - .45) / thick
            mix(c, '9A4A12', step(.36, .20, d))
            mix(c, 'E8952C', step(.21, .13, d))
            mix(c, 'FBD58C', step(.075, .04, d))
            edge = np.abs(u) + .5 * (fbm(p * 1.7, 193, 3) - .5) + .10 * np.sin(2 * np.pi * t * 5)
            flat = step(.22, .10, z)
            mix(c, 'C07A30', step(.62, .72, edge) * step(1.12, 1.0, edge) * flat * .8)
            mix(c, 'F8E0B4', step(.72, .78, edge) * step(1.04, .98, edge) * flat * .95)
            mix(c, '9A4A12', step(.25, .95, z) * .35)                                # light comes through the crest
            mix(c, 'D9852A', step(.75, 1.05, z) * .3)
            out = step(.05, .5, n[:, 0] * np.sign(x['p'][:, 0])) * step(.55, .8, np.abs(x['p'][:, 0]))  # the outer side of a crest stays dark, like the coffee
            mix(c, '5C2A0F', out * .8)
            mix(c, 'C8741E', out * step(.55, .85, z + .25 * fbm(p * 1.3, 197, 2)) * .7)
            lit = lit * .5
        mix(c, 'F7C987', step(.05, .3, lit) * .55)
        mix(c, 'FFF3DC', step(.35, .6, lit) * .95)
        return
    if key == 'gcofF':
        cell = fbm(p * 5.5, 187, 2)
        mix(c, 'D9A45E', step(.60, .70, cell) * .7)
        mix(c, 'FFF8E6', step(.48, .36, cell) * .7)
        mix(c, 'C98A42', step(.1, -.7, n[:, 2]) * .5)
        return
    shade = {'gcup': 'C9A878', 'gcupD': '8F7650', 'gstri': '9E2E12', 'gwarn': 'D98A0C', 'gblak': '0E0A0C', 'gtrou': '84694A', 'geye': 'C8D0DC', 'gsole': '5A4028', 'gbean': '24100A', 'gbeanD': '120804'}[key]
    mix(c, shade, step(.25, -.75, n @ np.array((-.45, -.35, .82), 'f')) * .6)
    if key in ('gbean', 'gblak'):
        mix(c, 'B98A62' if key == 'gbean' else '7A6C6E', step(.2, .6, lit) * .7)
    if key == 'gcup':                                                                # stained where it ran over, creased where it was squeezed
        ring = np.exp(-((p[:, 2] / max(1e-3, p[:, 2].max()) - .93) / .06) ** 2) if x['p'][:, 2].max() > 3 else 0
        mix(c, 'B97A3A', np.clip(ring + step(.60, .72, fbm(p * np.array([3., 3., .7]), 189, 3)) * .5, 0, 1) * .6)
        mix(c, 'FFFFFF', step(.55, .75, f) * .4)
    elif key in ('gstri', 'gwarn', 'gtrou', 'gsole'):
        mix(c, shade, step(.48, .30, f) * .35)
        mix(c, 'FFF1D0', step(.60, .78, f) * .22)


def iron(x, k=1.):
    """The company magnet: shining red paint that has been knocked off along every edge, bare poles with the marks of what hit them, and iron
    filings, each dark at its foot and bright towards its point."""
    c, p, n = x['c'], x['p'] * k, x['n']
    key = x['key']
    if key == 'gmsteL':                                                               # cutlery: nearly white where it mirrors a lamp, nearly black beside it
        c[:] = rgb('A9ADB4')
        lit = n @ np.array((-.5, -.45, .74), 'f')
        band = np.sin(np.arctan2(n[:, 0], -n[:, 1]) * 3 + p[:, 2] * .9 + .8 * fbm(p * .7, 233, 2))
        mix(c, '4B4F59', np.clip(step(.1, .85, band) * .75 * (1 - np.abs(n[:, 2])) + step(-.1, -.8, lit) * .5, 0, .85))
        mix(c, 'F4F6F8', np.clip(step(-.35, -.9, band) * .85 * (1 - np.abs(n[:, 2])) + step(.55, .95, lit) * .7, 0, .95))
        mix(c, 'E98A5E', step(-.45, -.9, n[:, 2]) * .35)
        mix(c, 'FFFFFF', step(.25, .8, x['edge']) * .7)
        return
    if key == 'gmste':
        metal({**x, 'key': 'gsteel'}, k)
        dents = fbm(p * 2.2, 221, 3)
        mix(c, '4A4644', step(.62, .74, dents) * .6)
        mix(c, 'E9E4DA', step(.3, .9, x['edge']) * .6)
        mix(c, 'F2683A', step(4.72, 4.35, x['p'][:, 2]) * .25)
        return
    if key == 'gmred':
        c[:] = rgb('D2241A')
        lit = n @ np.array((-.42, -.38, .82), 'f')
        mix(c, '7E0F12', step(.15, -.75, lit) * .8)
        mix(c, 'F2503A', step(.35, .9, lit) * .65)
        rough = fbm(p * 1.9, 223, 4)
        e = x['edge'] * .34 + (rough - .6) * 1.7
        mix(c, '5E0C0E', step(.36, .46, e))
        mix(c, 'B9AFA6', step(.46, .54, e))
        mix(c, '6E6460', step(.46, .54, e) * step(.5, .7, fbm(p * 6, 225, 2)) * .7)
        scratch = np.abs(noise(np.column_stack([p[:, 0] * .7 + p[:, 2] * .6, p[:, 1] * .6, p[:, 2] * 2.6]), 227) - .5)
        mix(c, 'F08A72', step(.012, .003, scratch) * step(.5, .7, noise(p * .5, 229)) * .8)
        band = np.abs(np.hypot(p[:, 0], p[:, 2] - 2.72) - 2.44)                     # one long light round the bend
        mix(c, 'FFD9CC', step(.10, .05, band) * step(.3, .6, np.abs(n[:, 1])) * step(3.6, 2.9, p[:, 2]) * step(.30, .42, fbm(p * .7, 231, 2)) * .9)
        return
    c[:] = rgb({'gfil': '26252C', 'gfilL': '8E939D', 'gfilE': 'E2481A', 'gfilD': '141318'}[key])
    lit = n @ np.array((-.45, -.3, .84), 'f')
    mix(c, {'gfil': '5A5C66', 'gfilL': 'F1F3F6', 'gfilE': 'FFB45A', 'gfilD': '24232A'}[key], step(.1, .9, lit) * .75)
    mix(c, {'gfil': '0F0E13', 'gfilL': '3A3C44', 'gfilE': '7E1A10', 'gfilD': '0C0B0F'}[key], step(-.1, -.8, lit) * .75)


def drill(x, k=1.):
    """The fire drill: red paint with chips and the rings that years of ringing wore into it, brass, black cloth with water on it, cardboard, water."""
    c, p, n = x['c'], x['p'] * k, x['n']
    key = x['key']
    e = np.zeros(len(p), 'f') if x['edge'] is None else x['edge']
    lit = n @ np.array((-.42, -.38, .82), 'f')
    if key in ('gdrR', 'gdrQ'):
        c[:] = rgb('D4221A')
        mix(c, '7A0E12', step(.15, -.85, lit) * .8)
        mix(c, 'F2543C', step(.35, .9, lit) * .6)
        rough = fbm(p * (1.3 if key == 'gdrR' else 2.4), 321, 4)
        chip = e * .30 + (rough - .6) * 1.6
        if key == 'gdrR':
            r, a = np.hypot(p[:, 0], p[:, 2]), np.arctan2(p[:, 2], p[:, 0])
            ring = fbm(np.column_stack([r * 5.2, np.cos(a) * .9 + 5, np.sin(a) * .9]), 323, 3)
            front = step(.15, .5, -n[:, 1])
            mix(c, '8E1012', step(.50, .62, ring) * front * .85)
            mix(c, 'FF7656', step(.46, .36, ring) * front * .7)
            glow = np.maximum(0, np.cos(a - 2.25)) ** 5 + .8 * np.maximum(0, np.cos(a + .95)) ** 7      # how a turned plate mirrors two lamps
            mix(c, 'FFB49A', glow * front * step(.9, 2.2, r) * step(5.6, 4.6, r) * (.30 + .45 * step(.55, .40, ring)))
            mix(c, '8C1012', step(.16, .05, np.abs(r - 5.42)) * front * .8)
            where = fbm(p * .42, 325, 2)
            chip += step(.50, .60, where) * step(.50, .60, fbm(p * 1.3, 327, 3)) * .6
        mix(c, '5E0C0E', step(.34, .44, chip))
        mix(c, 'E2B49A', step(.44, .52, chip))
        mix(c, 'B98468', step(.44, .52, chip) * step(.5, .7, fbm(p * 5, 329, 2)) * .7)
        if key == 'gdrQ':                                                             # one long light along a pipe
            mix(c, 'FFB9A6', spot(n, (-.55, -.70, .30), 34) * .85 + spot(n, (.75, .60, .2), 50) * .5)
        else:
            mix(c, 'FFE0D2', step(.5, .95, e) * step(.5, .35, rough) * .45)
        return
    if key == 'gdrS':
        metal({**x, 'key': 'gsteel'}, k)
        mix(c, '5A4038', step(.56, .72, fbm(p * 1.9, 331, 3)) * .55)
        mix(c, 'F0E6DA', step(.2, 1.1, e) * .28)
        return
    if key == 'gdrB':
        metal({**x, 'key': 'gbrass'}, k)
        mix(c, '8A4E18', step(.58, .74, fbm(p * 2.3, 333, 3)) * .5)
        mix(c, 'FFE9A6', step(.2, 1.1, e) * .30)
        return
    if key == 'gdrD':
        c[:] = rgb('1E1A1E')
        return
    if key in ('gdrU', 'gdrV'):
        c[:] = rgb('30303C' if key == 'gdrU' else '41404E')
        mix(c, '14141A', step(.1, -.8, lit) * .7)
        mix(c, '6E7690', step(.45, .95, lit) * .55)
        if key == 'gdrU':
            a = np.arctan2(p[:, 1], p[:, 0]) * 8 / (2 * np.pi)
            seam = np.abs(np.mod(a + .5, 1) - .5) * np.hypot(p[:, 0], p[:, 1])
            mix(c, '12121A', step(.24, .04, seam) * .7)
            bead = noise(np.column_stack([p[:, 0] * 6.5, p[:, 1] * 6.5, p[:, 2] * 3]), 335)
            mix(c, 'BFD9F2', step(.80, .86, bead) * .85)                                # drops on it
            mix(c, 'DCEBFA', step(3.06, 3.18, np.hypot(p[:, 0], p[:, 1])) * .55)
        return
    if key == 'gdrP':
        c[:] = rgb('F6E8C8')
        mix(c, 'E3CC9E', step(.50, .72, fbm(p * 1.4, 337, 3)) * .5)
        mix(c, 'C39A62', step(.5, .2, np.abs(n[:, 0])) * step(.5, .2, np.abs(n[:, 1])) * .55)
        mix(c, 'FFF8E6', step(.3, .8, e) * .5)
        return
    if key == 'gdrH':
        c[:] = rgb('7E4222')
        mix(c, '4E2412', step(.5, .7, fbm(p * np.array([5., 5., .8]), 339, 3)) * .7)
        mix(c, 'E09A62', spot(n, (-.5, -.7, .4), 20) * .7)
        return
    # Water: clear blue with threads of light, white where it breaks
    if key == 'gdrW':
        c[:] = rgb('7FB4E4')
        flow = fbm(p * .55 + 1.3 * fbm(p * .4, 341, 2)[:, None], 343, 3)
        mix(c, '4E86C4', step(.52, .68, flow) * .7)
        mix(c, 'D8EEFF', step(.035, .012, np.abs(flow - .47)) * .85)
        mix(c, 'EAF6FF', step(.02, .006, np.abs(flow - .58)) * .6)
    else:
        c[:] = rgb('D6EBFF')
        mix(c, '7FB2E6', step(.30, -.5, lit) * .75)
        mix(c, '9CC6F0', step(.55, .70, fbm(p * 1.8, 345, 2)) * .4)
        mix(c, 'FFFFFF', step(.45, .85, lit))


def hits(x, k=1.):
    """The hundred-hit shift: wet ink that gets dry towards the end of the stroke, hatched paper people, lacquer and gold."""
    c, p, n = x['c'], x['p'], x['n']
    key = x['key']
    lit = n @ np.array((-.45, -.38, .80), 'f')
    if key == 'ghtI':
        c[:] = rgb('131119')
        a = np.degrees(np.arctan2((p[:, 2] - 4.72) / 1.05, (p[:, 0] - 2.2) / .92))
        s = np.mod(262 - a, 360) / 222.                                              # 0 at the foot, 1 at the last bristle
        r = np.hypot((p[:, 0] - 2.2) / .92, (p[:, 2] - 4.72) / 1.05)
        v = r - (4.5 + .5 * np.sin(np.pi * np.minimum(1, s * 1.4)) + 6.6 * np.maximum(0, s - .52) ** 1.5)
        hair = fbm(np.column_stack([v * 5.5, s * 5., np.sign(n[:, 1]) * 3 + 7]), 401, 3)
        gloss = spot(n, (-.62, -.55, .55), 7) + spot(n, (-.5, .7, .5), 7)
        mix(c, '4B3A78', gloss * step(.40, .62, hair) * .9)                          # the light of the room in wet ink, in streaks
        mix(c, 'A79BD6', gloss * step(.58, .70, hair) * .75)
        mix(c, '3A2470', step(-.6, -1.7, v) * .8)                                    # the inner side is violet
        dry = step(.58, 1.05, s) * .62 + (hair - .5) * 1.5
        mix(c, '4A3A74', step(.30, .46, dry) * .85)
        mix(c, 'A98DE6', step(.46, .62, dry) * .9)                                  # lilac, since cream looked like straw under a street lamp
        return
    if key == 'ghtP':
        c[:] = rgb('F2E6CB')
        mix(c, 'DCC79E', step(.50, .74, fbm(p * 1.1, 403, 3)) * .5)
        where = fbm(p * .95, 405, 2) + .16 * np.clip(-(p[:, 0] * .25), -1, 1) + .10 * step(2.6, .2, p[:, 2])
        line = np.abs(np.mod((p[:, 0] * .85 + p[:, 2]) * 5.4 + .6 * fbm(p * 1.6, 407, 2), 1) - .5)
        mix(c, '2A2630', step(.17, .09, line) * step(.545, .585, where) * .85)
        return
    if key in ('ghtW', 'ghtR'):
        c[:] = rgb('FFF8E8' if key == 'ghtW' else 'FBF3DF')
        mix(c, 'E2D2AE', step(.52, .74, fbm(p * 1.3, 409, 3)) * .45)
        if key == 'ghtR':
            row = np.round(p[:, 2] / .17)
            ink = step(.030, .018, np.abs(p[:, 2] - row * .17)) * ((p[:, 0] < -.05 + .35 * np.sin(row * 2.1)) * (p[:, 0] > -.55) + (p[:, 0] > .33) * (p[:, 0] < .56))
            ink = ink * (p[:, 2] < .25) * (p[:, 2] > -1.5) + step(.03, .018, np.abs(np.abs(p[:, 2] - .78) - .52)) * (np.abs(p[:, 0]) < .58)
            mix(c, '4A4450', ink * .85)
            mix(c, 'D8C59C', step(.3, -.6, lit) * .6)
        return
    if key == 'ghtL':
        c[:] = rgb('201D27')
        mix(c, '4A4554', step(.54, .70, fbm(p * np.array([5., 5., 1.2]), 411, 3)) * .6)
        return
    if key == 'ghtG':
        metal({**x, 'key': 'gbrass'}, k)
        mix(c, 'E9B04A', np.full(len(p), .35))
        mix(c, 'FFF0B8', spot(n, (-.55, -.75, .30), 16) * .8)
        mix(c, '6E4312', step(.0, -.8, lit) * .5)
        return
    if key == 'ghtK':
        c[:] = rgb('1A1820')
        mix(c, '5C5476', spot(n, (-.62, -.72, .12), 22) * .9 + spot(n, (.80, -.40, .05), 40) * .55)
        mix(c, 'F4EDFF', spot(n, (-.62, -.72, .12), 160) * .9)
        mix(c, '5C5476', spot(n, (.5, .8, .1), 30) * .6)
        return
    c[:] = rgb('A878FF' if key == 'ghtE' else '0E0D12')
    if key == 'ghtE':
        mix(c, 'E6D6FF', step(.45, .70, fbm(p * 1.4, 413, 2)) * .7)


def late(x, k=1.):
    """The final deadline: ink twisted round a light, so it is lit from the inside, crumpled and burning paper, and a wall without a colour of its own."""
    c, p, n = x['c'], x['p'], x['n']
    key = x['key']
    lit = n @ np.array((-.40, -.45, .80), 'f')
    if key == 'gdlI':                                                                 # the beam lies along y
        c[:] = rgb('14111C')
        r = np.hypot(p[:, 0], p[:, 2]) + 1e-5
        inwards = -(n[:, 0] * p[:, 0] + n[:, 2] * p[:, 2]) / r
        a = np.arctan2(p[:, 2], p[:, 0]) + 2 * np.pi * p[:, 1] / 10.                   # goes along with the twist
        hair = fbm(np.column_stack([np.cos(a) * 7., np.sin(a) * 7., p[:, 1] * .5]), 501, 3)
        mix(c, '3A2470', step(.30, .55, hair) * .75)
        mix(c, '6A45C4', step(.56, .70, hair) * .85)                                   # wet streaks
        mix(c, '9C78F0', step(.66, .76, hair) * step(.1, .7, lit) * .8)
        mix(c, '8A5BF0', step(-.1, .75, inwards) * .9)                                 # the light of the core on its inner side
        mix(c, 'F0E2FF', step(.55, 1., inwards) * step(.50, .62, hair) * .7)
        return
    if key in ('gdlP', 'gdlQ', 'gdlS', 'gdlK'):
        sheet_ = key in ('gdlS', 'gdlK')
        c[:] = rgb('B79BEA' if key == 'gdlQ' else 'F6ECD4')
        grain = fbm(p * 6., 503, 3)
        mix(c, 'D8C49C', step(.52, .74, grain) * .4)
        mix(c, '9A86C4', step(.0 if sheet_ else .25, -.9, lit) * (.35 if sheet_ else .75))                                    # the folds: every facet has its own light
        mix(c, 'FFFCF0', step(.55, .95, lit) * .8)
        if key == 'gdlP':                                                              # lines of a form, here and there
            row = p[:, 2] * 5.2 + .25 * fbm(p * 2., 505, 2)
            pen = step(.17, .08, np.abs(np.mod(row, 1) - .5)) * step(.46, .52, fbm(np.column_stack([p[:, 0] * 5, np.floor(row) * 3.1, p[:, 1]]), 507, 2))
            mix(c, '4A4250', pen * step(.80, .55, np.abs(n[:, 2])) * .7)
        if key == 'gdlS':                                                              # a box to tick and a line of writing in each row
            row = np.round(p[:, 2] / .27)
            dz = p[:, 2] - row * .27
            wave = .025 * np.sin(p[:, 0] * 38 + row * 5) * step(.0, .1, p[:, 0] + .28)
            pen = step(.030, .016, np.abs(dz - wave)) * (p[:, 0] > -.28) * (p[:, 0] < .42 + .18 * np.sin(row * 2.7))
            box_ = np.maximum(np.abs(p[:, 0] + .50), np.abs(dz))
            pen = np.maximum(pen, step(.022, .010, np.abs(box_ - .085)))
            tick = step(.030, .014, np.abs(dz + .02 - np.abs(p[:, 0] + .52) * 1.1)) * (p[:, 0] > -.57) * (p[:, 0] < -.38) * (np.mod(row, 3) != 1)
            mix(c, '4A4250', np.maximum(pen, tick) * .88)
        if key == 'gdlK':                                                              # the days of a month, most of them crossed out
            gx, gz = np.mod(p[:, 0] + .12, .24) - .12, np.mod(p[:, 2] + .12, .24) - .12
            inside_ = (np.abs(p[:, 0]) < .72) * (p[:, 2] < .60)
            mix(c, '5A5266', step(.022, .010, .12 - np.maximum(np.abs(gx), np.abs(gz))) * inside_ * .85)
            day = np.round(p[:, 0] / .24) * 7 + np.round(p[:, 2] / .24) * 3
            cross = np.minimum(np.abs(gx - gz), np.abs(gx + gz)) / 1.41
            mix(c, 'D2452E', step(.022, .010, cross) * (np.maximum(np.abs(gx), np.abs(gz)) < .075) * (np.mod(day, 5) != 0) * inside_ * .9)
        if x['edge'] is not None and not sheet_:
            mix(c, 'FFFDF6', step(.5, .9, x['edge']) * .5)
        return
    if key == 'gdlA':                                                                  # burnt: brown, then black, with sparks in it
        c[:] = rgb('1B1411')
        mix(c, '5A3418', step(.48, .66, fbm(p * 4., 509, 3)) * .8)
        mix(c, 'FF7A1E', step(.66, .74, fbm(p * 9., 511, 2)) * .95)
        return
    if key == 'gdlF':
        c[:] = rgb('FF8418')
        mix(c, 'FFC23A', step(.40, .62, fbm(p * 3.5, 513, 2)))
        mix(c, 'FFF0A8', step(.62, .78, fbm(p * 3.5, 513, 2)) * .9)
        return
    if key in ('gdlW', 'gdlX'):                                                        # the game gives it the colour of the wall it was
        c[:] = rgb('DDD8D0' if key == 'gdlW' else '8B857E')
        hole = np.hypot(p[:, 0], p[:, 2]) - .84
        mix(c, 'B9B2A9', step(.52, .36, fbm(p * 6., 515, 4)) * .7)
        mix(c, 'F8F4EE', step(.56, .72, fbm(p * 7., 517, 4)) * .6)
        mix(c, 'A29B92', step(.0, -.5, lit) * .6)
        if x['edge'] is not None:
            mix(c, 'FFFCF6', step(.55, 1., x['edge'] + (fbm(p * 12., 519, 3) - .5) * .8) * .7)
        soot = hole + (fbm(p * 5., 521, 3) - .5) * .16
        mix(c, '3E3630', step(.17, .03, soot) * .85)                                   # blackened round the hole
        mix(c, '14100E', step(.06, -.02, soot) * .95)
        return
    c[:] = rgb({'gdlV': 'A878FF', 'gdlC': 'FFF6E0', 'gdlE': 'FF8A2A', 'gdlL': '3A3430'}[key])
    if key == 'gdlE':
        mix(c, 'FFD25A', step(.45, .70, fbm(p * 5., 523, 2)) * .8)


def promo(x, k=1.):
    """The promotion: brass lit from above, a tie with stripes that go on in the next piece, paper torn into clouds."""
    c, p, n = x['c'], x['p'], x['n']
    key = x['key']
    lit = n @ np.array((-.40, -.45, .80), 'f')
    if key in ('gprG', 'gprD'):
        c[:] = rgb('E2A42E' if key == 'gprG' else 'A56C1C')
        mix(c, '8A5414', step(.15, -.8, lit) * .85)
        mix(c, 'FFD56A', step(.25, .7, lit) * .9)
        mix(c, 'FFF3C4', step(.72, .95, lit) * .9)
        mix(c, '9C6A1E', step(.56, .72, fbm(p * 5., 601, 4)) * .45)
        mix(c, 'FFE9A0', step(.030, .012, np.abs(np.mod(p[:, 0] * 3. + p[:, 2] * 2.2 + .4 * fbm(p * 3., 603, 2), 1.) - .5)) * step(.5, .7, fbm(p * 8., 605, 2)) * .5)   # scratches
        if x['edge'] is not None:
            mix(c, 'FFF0B8', step(.5, .95, x['edge']) * .7)
        return
    if key == 'gprT':                                                                  # one stripe and a half to a piece, and it fits below itself
        s = np.mod(p[:, 2] * 2 + p[:, 0] * 1.5, 1.)
        c[:] = rgb('27305C')
        weave = np.sin(p[:, 0] * 130) * np.sin(p[:, 2] * 130)
        mix(c, '35407A', step(.1, .6, weave) * .35)
        red = step(.20, .235, s) * step(.66, .625, s)
        mix(c, 'D2332E', red)
        mix(c, 'F0584A', red * step(.1, .6, weave) * .35)
        gold = np.maximum(step(.10, .115, s) * step(.16, .145, s), step(.70, .715, s) * step(.76, .745, s))
        mix(c, 'F2C24A', gold)
        mix(c, '12152C', step(-.1, -.9, lit) * .45)
        mix(c, 'FFFFFF', step(.45, .1, np.abs(p[:, 0] + .22)) * step(.5, .9, -n[:, 1]) * .10)   # silk
        if x['edge'] is not None:
            mix(c, 'FFE9D8', step(.6, 1., x['edge']) * .25)
        return
    if key in ('gprP', 'gprQ'):
        c[:] = rgb('F8EFDA' if key == 'gprP' else 'E4D4B8')
        mix(c, 'CDB892', step(.50, .74, fbm(p * 2.2, 607, 4)) * .45)
        mix(c, 'FFFDF4', step(.3, .9, lit) * .6)
        mix(c, 'A795B4', step(.0, -.9, lit) * .5)
        mix(c, 'FFFFFF', step(.6, 1., 1 - np.abs(n[:, 1])) * .75)                       # the torn rim is white
        line = step(.030, .014, np.abs(np.mod(p[:, 2] * 2.4, 1.) - .5)) * step(.45, .52, fbm(np.column_stack([p[:, 0] * 2.2, np.floor(p[:, 2] * 2.4) * 3.7, p[:, 1]]), 609, 2))
        mix(c, '8A7C74', line * np.abs(n[:, 1]) * .55)
        return
    c[:] = rgb({'gprR': 'CB342E', 'gprW': 'DB4A2E', 'gprL': '4A3410'}[key])
    mix(c, '7E1A1C', step(.1, -.7, lit) * .6)
    mix(c, 'FF8A6A', step(.5, .9, lit) * .6)


def clause(x, k=1.):
    """The immortality clause: small print that is warm at the root and burnt at the tip, hot wax, gold and the black of a pen."""
    c, p, n = x['c'], x['p'], x['n']
    key = x['key']
    lit = n @ np.array((-.40, -.45, .80), 'f')
    if key in ('gclP', 'gclC', 'gclB', 'gclQ'):
        old = fbm(p * 1.1, 701, 3)
        c[:] = rgb('FBEBC6')
        mix(c, 'E6C88E', step(.46, .74, old) * .6)
        if key in ('gclP', 'gclC'):                                                    # lines across the feather, in two columns
            long = 4. if key == 'gclP' else 2.9
            r, a = np.hypot(p[:, 0], p[:, 2]), np.arctan2(p[:, 0], p[:, 2])
            gap = .096 if key == 'gclP' else .105
            row = np.floor(r / gap)
            words = fbm(np.column_stack([p[:, 0] * 8.5, row * 5.3, p[:, 2] * .2 + row]), 703, 2)
            ink = step(.33, .20, np.abs(np.mod(r / gap, 1.) - .5)) * step(.37, .44, words) * (np.mod(row, 9) > 0)
            ink = ink * step(.16, .24, r / long)
            thick = np.mod(row, 9) == 8
            mix(c, '5A3A22', ink * np.where(thick, .95, .62))
            mix(c, 'FFC04E', step(.42, .0, r / long) * .55)                          # the light of the seal
            u = r / long + (fbm(p * 2.6, 705, 3) - .5) * .22
            mix(c, 'D98A34', step(.66, .84, u) * .85)
            mix(c, '8A4214', step(.80, .93, u) * .9)
            mix(c, '2A1208', step(.90, .98, u) * .95)
        elif key == 'gclB':
            a = np.degrees(np.arctan2(p[:, 0], -p[:, 1])) / 45.
            z = (p[:, 2] - .62 * a) / 1.15                                            # -0.5 to 0.5 across
            row = np.floor(z * 15)
            words = fbm(np.column_stack([a * 17., row * 5.3, row]), 707, 2)
            ink = step(.34, .24, np.abs(np.mod(z * 15, 1.) - .5)) * step(.40, .47, words) * step(.43, .40, np.abs(z))
            mix(c, '5A3A22', ink * .75)
            mix(c, 'B98440', step(.43, .5, np.abs(z) + (old - .5) * .05) * .75)
            mix(c, 'FFF6DC', step(.3, .9, lit) * .4)
        else:
            mix(c, '5A3A22', step(.34, .24, np.abs(np.mod(p[:, 0] * 10., 1.) - .5)) * step(.38, .46, fbm(np.column_stack([np.floor(p[:, 0] * 10.) * 4., p[:, 1] * 8., p[:, 2] * 8.]), 709, 2)) * .6)
            mix(c, 'B07A3C', step(.0, -.9, lit) * .6)
        return
    if key == 'gclU':
        c[:] = rgb('C99A58')
        mix(c, '7A4E22', step(.1, -.6, lit) * .5)
        return
    if key == 'gclE':                                                                  # embers: almost white inside, red where they go out
        hot = fbm(p * 7., 711, 3)
        c[:] = rgb('FF8A1E')
        mix(c, 'FFD868', step(.50, .66, hot))
        mix(c, 'E8420E', step(.46, .32, hot) * .9)
        return
    if key == 'gclS':
        r = np.hypot(p[:, 0], p[:, 2])
        c[:] = rgb('E4521A')
        mix(c, 'A82A0C', step(.25, -.7, lit) * .85)
        mix(c, 'FF8A3A', step(.25, .75, lit) * .9)
        mix(c, 'FFD0A0', step(.80, .97, lit) * .9)
        mix(c, 'FF9A34', step(.66, .30, r) * .55)                                      # still hot in the middle
        mix(c, '8E200A', step(.035, .0, np.abs(r - .70)) * .6 + step(.03, .0, np.abs(r - .885)) * .7)
        mix(c, 'C23A10', step(.55, .72, fbm(p * 4., 713, 3)) * .35)
        return
    if key == 'gclR':
        c[:] = rgb('D8401E')
        mix(c, '8E1E12', step(.15, -.7, lit) * .7)
        mix(c, 'FF8456', step(.45, .9, lit) * .7)
        mix(c, 'F2A23C', step(.03, .02, np.abs(np.abs(p[:, 0]) - (.13 + .15 * np.clip(-p[:, 2] / 2.5, 0, 1)))) * .9)
        return
    c[:] = rgb({'gclG': 'F2B63A', 'gclK': '1E1B24', 'gclN': 'E8C25A'}[key])
    if key == 'gclK':
        mix(c, '5A5870', step(.45, .9, lit) * .9)
        mix(c, 'E8E6F4', step(.88, .98, lit) * .8)
    else:
        mix(c, '9A5E14', step(.1, -.7, lit) * .8)
        mix(c, 'FFF0B4', step(.55, .9, lit) * .9)


def notice(x, k=1.):
    """The notice of termination: a form in violet, wet ink, cardboard, and the things from a desk."""
    c, p, n = x['c'], x['p'], x['n']
    key = x['key']
    lit = n @ np.array((-.40, -.45, .80), 'f')
    base = {'gntB': '2A2540', 'gntF': 'F8F2E8', 'gntY': 'F6CF52', 'gntP': 'EE8FA6', 'gntM': '74D6BE', 'gntC': '8E8C9A', 'gntI': '7426E4', 'gntK': 'C88E56', 'gntT': 'EBD7AC', 'gntL': '3C9448', 'gntO': 'C85A2E',
            'gntE': '3A2418', 'gntW': 'F7F0E2', 'gntS': '3FA38C', 'gntR': '8C5830', 'gntV': '8CCBEA', 'gntG': '2F9078', 'gntU': 'FFF2B8', 'gntQ': '3C2012'}[key]
    c[:] = rgb(base)
    if key == 'gntU':
        return
    if key == 'gntF':
        u, v = p[:, 0] + .03, p[:, 2]
        line = lambda d, w=.012: step(w + .010, w, np.abs(d))
        ink = np.zeros(len(p), 'f')
        for z0, z1 in ((.40, .05),):                                                   # a table
            inside = (np.abs(u) < .96) * (v < z0 + .015) * (v > z1 - .015)
            for z in (z0, (z0 + z1) / 2, z1):
                ink = np.maximum(ink, line(v - z) * inside)
            for q in (-.96, -.36, .30, .96):
                ink = np.maximum(ink, line(u - q) * inside)
        for z in (-.16, -.36, -.56):                                                   # boxes and lines
            ink = np.maximum(ink, line(np.maximum(np.abs(u + .86), np.abs(v - z)) - .07))
            ink = np.maximum(ink, line(v - z, .010) * (u > -.66) * (u < .62 - .5 * (z + .36) ** 2 * 6))
        ink = np.maximum(ink, line(v + 1.02, .014) * (np.abs(u) < .98))                # here somebody signs
        ink = np.maximum(ink, line(np.maximum(np.abs(u - .45) - .42, np.abs(v + 1.32) - .09)))
        front_ = (n[:, 1] < -.3)
        mix(c, '5B3A9E', ink * .8 * front_)
        splat = step(.60, .66, fbm(p * 3.4, 801, 2)) * step(.9, 1.2, np.hypot(u + 1.3, v - 1.7) ** -1)
        mix(c, '7426E4', splat * front_ * .9)
        mix(c, 'D8CCE8', step(.1, -.8, lit) * .5)
        return
    if key in ('gntY', 'gntP', 'gntM'):
        mix(c, 'FFFFFF', step(.4, .9, lit) * .35)
        mix(c, '6A4A5E', step(.0, -.9, lit) * .35)
        return
    if key == 'gntI':
        mix(c, '4A10A8', step(.2, -.7, lit) * .8)
        mix(c, 'A45CFF', step(.2, .75, lit) * .8)
        mix(c, 'E6CCFF', step(.80, .95, lit) * .9)
        return
    if key == 'gntK':
        mix(c, '9C6636', step(.44, .72, fbm(p * 2.2, 803, 4)) * .5)
        mix(c, 'A87040', step(.30, .16, np.abs(np.mod((p[:, 0] + p[:, 1]) * 9, 1.) - .5)) * .22)   # the corrugation shows through
        mix(c, 'E8B888', step(.3, .9, lit) * .5)
        if x['edge'] is not None:
            mix(c, 'F0CB9C', step(.5, 1., x['edge']) * .7)
        return
    if key == 'gntL':
        mix(c, '1F6232', step(.45, .75, fbm(p * 3., 805, 3)) * .6)
        mix(c, '8CD070', step(.2, .85, lit) * .8)
        return
    if key == 'gntV':                                                                  # hills under a sky
        u, v = p[:, 0], p[:, 2]
        low = v - v.min()
        hill = .42 + .10 * np.sin(u * 5.)
        mix(c, 'FFFFFF', step(.52, .60, fbm(np.column_stack([u * 3, v * 6, u * 0]), 807, 2)) * step(.5, .6, low) * .9)
        mix(c, '6CB84C', step(hill + .02, hill - .02, low))
        mix(c, '3E8E3E', step(.24, .20, low + .08 * np.sin(u * 9 + 2)))
        return
    mix(c, {'gntB': '0F0C1C', 'gntC': '4A4858', 'gntT': 'BFA06C', 'gntO': '7A2E14', 'gntE': '1E120A', 'gntW': 'BFAE98', 'gntS': '1E5E50', 'gntR': '4E2C14', 'gntG': '124C3E', 'gntQ': '1E0E06'}[key], step(.15, -.8, lit) * .7)
    mix(c, {'gntB': '5A4E86', 'gntC': 'E4E2EE', 'gntT': 'FFF4D6', 'gntO': 'F09060', 'gntE': '5A3A26', 'gntW': 'FFFFFF', 'gntS': '8CE0CA', 'gntR': 'C88A54', 'gntG': '7CD8BC', 'gntQ': '7A4826'}[key], step(.45, .92, lit) * .8)
    if x['edge'] is not None and key in ('gntB', 'gntC', 'gntR', 'gntG'):
        mix(c, {'gntB': '7A6CB0', 'gntC': 'F4F2FA', 'gntR': 'D89A64', 'gntG': 'A0F0D8'}[key], step(.5, .95, x['edge']) * .5)


def scroll(x, k=1.):
    """The stapler scroll: old paper with a form printed along the spiral, steel that glows where it goes into the floor, and tar."""
    c, p, n = x['c'], x['p'], x['n']
    key = x['key']
    lit = n @ np.array((-.45, -.35, .82), 'f')
    if key in ('gscA', 'gscB', 'gscR', 'gscF', 'gscU'):
        old = fbm(p * .55, 251, 3)
        c[:] = rgb('F0DCAE')
        mix(c, 'D9B679', step(.50, .74, old) * .65)
        mix(c, 'FBEFCF', step(.46, .26, old) * .6)
        mix(c, 'B98F55', step(.62, .78, fbm(p * 2.1, 253, 3)) * .35)
        if key == 'gscU':
            mix(c, '9C7440', np.full(len(p), .45))
            return
        line = lambda d, w=.030: step(w + .022, w, np.abs(d))
        if key == 'gscF':                                                            # one page of it, 3 by 4
            u, v = p[:, 0], p[:, 1]
            rows = (1.3 - v) / .28
            ink = line((rows - np.round(rows)) * .28, .016) * (v < 1.35) * (v > -1.6) * (u > -.55) * (u < 1.1 + .3 * np.sin(np.round(rows) * 2.3))
            ink = np.maximum(ink, line(np.maximum(np.abs(u + .1) - 1.0, np.abs(v - 1.6) - .13), .02))
            for y in (.95, .15, -.65, -1.35):
                ink = np.maximum(ink, line(np.maximum(np.abs(u + .95), np.abs(v - y)) - .17, .022))
            mix(c, '2E2530', ink * .85)
            mix(c, '8C6638', step(.16, .0, np.minimum(1.5 - np.abs(u), 2 - np.abs(v)) + (fbm(p * 3, 255, 2) - .5) * .12) * .7)
            return
        if key == 'gscR':                                                            # the roll: lines that run on round it
            a, u = np.arctan2(p[:, 2] - 1.08, p[:, 1]), p[:, 0]
            mix(c, '2E2530', line(np.mod(u, .34) - .17, .02) * (np.abs(u) < 1.25) * (np.sin(a * 2 + np.round(u / .34) * 1.7) > -.5) * .7)
            mix(c, '8C6638', step(1.35, 1.62, np.abs(u)) * .55)
            mix(c, '9A7443', step(.1, -.9, n[:, 2]) * .5)
            return
        r, a = np.hypot(p[:, 0], p[:, 1]), np.degrees(np.arctan2(p[:, 1], p[:, 0])) / 45.
        v = (r / (8. * 1.10 ** a) - 1) / .42                                         # -0.5 inside to 0.5 outside, and a from 0 to 1
        s = a * 6.6                                                                  # studs along it, more or less
        ink = np.zeros(len(p), 'f')
        gap = .088
        row = np.round(v / gap)
        if key == 'gscA':
            ends = 3.0 + .55 * np.sin(row * 2.7)
            ink = line((v - row * gap) * 3.5) * (np.abs(row) <= 4) * (s > .55) * (s < ends)
            ink = np.maximum(ink, line((v + .30) * 3.5, .022) * (s > 3.7) * (s < 6.1))       # the line somebody signs on
            ink = np.maximum(ink, line(np.maximum(np.abs(s - 1.2) - .5, np.abs(v - .41) * 3.5 - .09)))
        else:
            ink = line((v - row * gap) * 3.5) * (np.abs(row) <= 3) * (s > 2.5 + .3 * (np.abs(row) % 2)) * (s < 4.6 + .4 * np.sin(row * 1.9))
            ink = np.maximum(ink, line(np.maximum(np.abs(s - 3.4) - 1.0, np.abs(v - .38) * 3.5 - .12)))
        ink = np.maximum(ink, line((np.abs(v) - .435) * 3.5, .020))                      # a rule along both sides
        mix(c, '2E2530', ink * (.62 + .3 * step(.3, .5, fbm(p * 2.2, 257, 2))))
        rim = (.5 - np.abs(v)) * 3.5
        mix(c, '8C6638', step(.30, .0, rim + (fbm(p * 2.6, 255, 3) - .5) * .3) * .75)
        mix(c, 'FFF8E2', step(.35, .9, x['edge']) * .5)
        mix(c, '8C6638', step(.75, .2, n[:, 2]) * .35)
        return
    if key == 'gscS':
        z = p[:, 2]
        c[:] = rgb('8E939E')
        mix(c, '565B68', np.clip(step(.1, -.7, lit) * .8, 0, 1))
        mix(c, 'E6EAF0', step(.55, .95, lit) * .8)
        g = fbm(p * np.array([5., 5., .5]), 259, 3)
        mix(c, 'C7CCD6', step(.56, .74, g) * .35), mix(c, '4A4E5A', step(.44, .28, g) * .35)
        mix(c, 'FFFFFF', step(.3, .85, x['edge']) * .8)
        heat = z + (fbm(p * 1.6, 261, 3) - .5) * .9
        for tone, high, low in (('7A2A14', 3.3, 2.3), ('D8400E', 2.6, 1.6), ('FF8A1E', 1.9, .9), ('FFD05A', 1.1, .3), ('FFF3C4', .5, .0)):
            mix(c, tone, step(high, low, heat) * .95)
        return
    if key in ('gscW', 'gscP'):
        g = fbm(p * np.array([1.2, 7., 7.]), 263, 3)
        c[:] = rgb('7E4C27' if key == 'gscW' else 'B88B48')
        mix(c, '4A2913' if key == 'gscW' else '6E4C20', step(.5, .28, g) * .75)
        mix(c, 'B97A45' if key == 'gscW' else 'F0D08A', step(.56, .76, g) * .5 + step(.3, .85, x['edge']) * .6)
        mix(c, '3A1E0E', step(.2, -.7, lit) * .5)
        return
    if key == 'gscT':
        c[:] = rgb('0D0C13')
        mix(c, '2A2836', step(.35, .8, fbm(p * np.array([2.4, .6, 1.]), 265, 3)) * step(.9, .99, n[:, 2]) * .4)
        mix(c, 'E8621A', np.exp(-((np.hypot(p[:, 0], p[:, 1] - 6.1) - .95) / .35) ** 2) * .30)
        return
    if key == 'gscI':
        c[:] = rgb('FF7A1A')
        mix(c, 'FFC24A', step(.45, .7, fbm(p * 1.9, 267, 3)) * .7)
        return
    c[:] = rgb({'gscC': '16131A', 'gscK': '5E6478', 'gscH': 'FFA834', 'gscL': 'FFE6B4'}[key])
    if key == 'gscK':
        mix(c, 'A9B0C2', step(.3, .9, lit) * .6), mix(c, 'F2702A', step(.5, .0, p[:, 2]) * .55)
    if key == 'gscH':
        mix(c, 'FFF6D0', step(.9, .1, np.hypot(p[:, 0], p[:, 1])) * .9)


def undo(x, k=1.):
    """Printed paper: a raster of blue dots, larger towards the shade, on a pale blue sheet with a white rim. And the keys, the crumpled ball and
    the board that belong to it."""
    c, p, n = x['c'], x['p'] * k, x['n']
    key = x['key']
    c[:] = rgb({'gkey': 'F5EFE1', 'gkeyD': 'CDC4B0', 'gnav': '1D2B58', 'ghal': 'C3DCFA', 'ghalD': '93BBF0', 'ghalW': 'F7FBFF', 'gdash': '9ADAFF', 'gcrum': 'DCEBFD', 'gplan': 'B9804A', 'gplanD': 'E0B27C'}[key])
    lit = n @ np.array((-.45, -.35, .82), 'f')
    f = fbm(p * 2.4, 201, 3)
    if key in ('ghal', 'ghalD', 'gnav') and key != 'gnav':
        u, v = (p[:, 0] + p[:, 2]) * 5.9, (p[:, 0] - p[:, 2]) * 5.9                # the raster lies at 45 degrees
        d = np.hypot(np.mod(u, 1) - .5, np.mod(v, 1) - .5)
        dark = np.clip(.20 + .24 * step(4.4, .4, p[:, 2]) + .30 * (fbm(p * .8, 203, 2) - .5) + (.10 if key == 'ghalD' else 0), .10, .47)
        mix(c, '3F7FDB' if key == 'ghal' else '2A62C0', step(dark + .05, dark - .05, d) * .95)
        mix(c, 'F2F8FF', step(.62, .80, f) * .25)
        return
    if key == 'ghalW':
        mix(c, 'CFE2FA', step(.42, .25, f) * .4)
        return
    if key == 'gnav':
        mix(c, '35498A', step(.35, .9, lit) * .5)
        mix(c, '10193A', step(.48, .30, f) * .5)
        return
    if key == 'gdash':
        mix(c, 'E6F7FF', step(.3, .9, lit) * .6)
        return
    if key == 'gcrum':
        mix(c, '86AEE6', step(.35, -.6, lit) * .75)
        mix(c, 'FFFFFF', step(.55, .95, lit) * .8)
        mix(c, '3F7FDB', step(.06, .02, np.abs(np.mod(p[:, 2] * 3.1 + 1.6 * fbm(p * 1.1, 205, 2), 1) - .5)) * .5)   # lines of writing that no longer are lines
        return
    if key in ('gplan', 'gplanD'):
        g = fbm(p * np.array([.7, 9., 9.]), 207, 3)
        mix(c, '7C4C25', step(.50, .30, g) * .7)
        mix(c, 'E3B27A', step(.58, .76, g) * .5)
        mix(c, 'F0CE9C', step(1.15, 1.5, np.abs(p[:, 0])) * .7)
        return
    mix(c, '9C927C' if key == 'gkeyD' else 'C2B79F', step(.3, -.7, lit) * .7)       # the keys: worn plastic, darker where fingers were
    mix(c, 'FFFFFF', step(.5, .95, lit) * .5)
    mix(c, 'B7A98B', step(.60, .76, fbm(p * 1.1, 209, 3)) * .35)
    mix(c, 'FFFDF6', step(.5, .95, x['edge']) * .6)


def torn(x, k=1.):
    """Coloured paper that was torn along its fibres: light and dark streaks the long way, and a pale soft edge."""
    c, p = x['c'], x['p'] * k
    f = fbm(p * np.array([2.6, .6, 2.6]), 141, 3)
    if x['key'] == 'gswapL':
        c[:] = rgb('FFF2D8')
        mix(c, 'E2C79A', step(.52, .72, f) * .6)
    else:
        a, lo, hi = ('9B47F2', '7432CE', 'BF8EFF') if x['key'] == 'gswap' else ('7A34CE', '55229A', 'A468F2') if x['key'] == 'gswapV' else ('2C2735', '1A1720', '4A4258')
        c[:] = rgb(a)
        mix(c, lo, step(.50, .34, f) * .8)
        mix(c, hi, step(.56, .72, f) * .7)
        mix(c, hi, np.exp(-((np.mod(p[:, 1] * .9 + f * .8, 1.) - .5) / .05) ** 2) * .28)     # creases across it


_CARD = None


def stock(x, k=1.):
    c, p, n = x['c'], x['p'] * k, x['n']
    c *= (.93 + .14 * fbm(p * 1.3, 61))[:, None]
    mix(c, 'D2AC74', step(.6, .8, fbm(p * .8, 63)) * .3)
    if x['edge'] is not None:
        mix(c, 'B98B52', step(.5, .9, x['edge'] + (fbm(p * 2, 65) - .6) * .9) * .5)


def printed(x):
    """The print of the card, on its front and on its back."""
    import cv2                                                    # Blender has no OpenCV, and only needs the colours of this file
    global _CARD
    if _CARD is None:
        _CARD = card_print(), card_print(True)
    c, p = x['c'], x['flat']
    h, w = _CARD[0].shape[:2]
    X = (p[:, 0] / 3.1 + .5) * w
    X = np.where(x['side'] > 0, w - X, X)
    Y = (1 - p[:, 1] / 4.75) * h
    worn = (.86 + .14 * step(.3, .5, fbm(x['p'] * 5, 67)))[:, None]
    for pic, side in zip(_CARD, (-1, 1)):
        v = cv2.remap(pic, np.pad(X, (0, -len(X) % 512)).reshape(-1, 512).astype('f'), np.pad(Y, (0, -len(Y) % 512)).reshape(-1, 512).astype('f'), cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE).reshape(-1, 4)[:len(X)]
        c += (v[:, :3] - c) * v[:, 3:] / 255 * worn * (x['side'] == side)[:, None]


def soaked(x, lines, k=1., inside=None):
    """Ink that soaked into the rubber along the lower rim, or around the frame of the word. lines: distance to what is wet, 0 on it."""
    c, p, n = x['c'], x['p'] * k, x['n']
    d = lines(p) + (fbm(p * 1.25, 71, 4) - .5) * 2.1
    mix(c, '35206E', step(1.0, .1, d) * .7)
    mix(c, '6236C8', step(.32, .18, d) * .95)
    shine = step(.56, .68, fbm(p * np.array([.7, .7, 2.2]), 77, 3))
    mix(c, '9C7BF6', step(.25, .1, d) * shine * .6)
    if inside is not None:                                                         # between the letters it stays dark, or nobody could read them
        mix(c, '1E1440', inside(p) * .92)
    sheen(c, p, n, '77718C', .25)
