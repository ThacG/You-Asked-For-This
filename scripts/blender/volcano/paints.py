"""Colours only the volcano uses. They are added to the town's tables when it is built or baked."""
import numpy as np
import tones
import looks

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("vyel", "E8A41C", "yellow"), ("vyelD", "B7741A", "crust"), ("vsteel", "A39C97", "steel"), ("vsteelD", "5E5756", "gunmetal"),
    ("vrock", "4C4248", "stoneD"), ("vrockD", "342D34", "charcoal"), ("vrockL", "6B5C5E", "stone"), ("vorange", "D8671E", "orange"),
    ("vrust", "93502C", "brick"), ("vrustD", "5E3423", "woodD"), ("vwood", "8E5A32", "woodM"), ("vwoodD", "5B381F", "woodD"), ("vwoodL", "B67C43", "woodL"),
    ("vblock", "A8917A", "tan"), ("vblockD", "7E6C5E", "stone"), ("vteal", "4F7264", "teal"), ("vtealD", "35504A", "darkgreen"), ("vbrass", "BA8636", "brass"),
    ("vcopper", "C06A36", "copper"), ("vblue", "4C7BAC", "blue"), ("vblueD", "355A86", "navy"), ("vice", "DDEBF4", "snow"), ("vrope", "D7AE72", "tan"),
    ("vleaf", "85A828", "leafA"), ("vleafL", "B0C636", "lettuce"), ("vleafD", "55801F", "leafC"), ("vflower", "EE6426", "orange"),
    ("vbark", "4E3A34", "bark"), ("vbarkD", "372927", "woodD"), ("vobs", "2F283C", "ink"), ("vobsL", "52466A", "violet"),
    ("vhead", "857270", "stone"), ("vheadD", "4A3C3C", "stoneD"), ("vmoss", "8C9526", "moss"),
    ("vsh", "C98A52", "copper"), ("vshL", "EEC384", "gold"), ("vshV", "9C7488", "lilac"), ("vblack", "26222A", "ink"), ("vhose", "3A2A26", "ink")]})
tones.FINISHES.update({
    "vpaint": (looks.Finish("blue_metal_plate", 7, .97, (.3, .62), .04, .7, "E9C27A", .35), (0, 0, 5, -1, None, "drill 1")),     # chipped, sooty paint on steel
    "vscrew": (looks.Finish("metal_plate_02", 5, .95, (.22, .46), .35, .8, "D8CEC6", .4), (0, 0, 5, -1, None, "drill 1")),       # the screw: scratched steel that glows at the tip
    "vlava": (looks.Finish("rock_face_03", 7, .97, (.35, .7), 0, .02, "FFB040", .35), (0, 0, 5, -1, None, "drill 1")),
    "vglow": (looks.Finish("rock_face_03", 7, .92, (.6, .93), 0, .6, "BDB6AC", .56), (.45, .08, 4.2, .4, None))})   # crag in the light of the lava
tones.add()


def mix(colour, to, how):
    colour += (np.array(to, "f") - colour) * np.clip(how, 0, 1)[:, None]


def ramp(t, stops):
    """Colour along stops of (place, red, green, blue)."""
    stops = np.array(stops, "f")
    return np.column_stack([np.interp(t, stops[:, 0], stops[:, i]) for i in (1, 2, 3)]).astype("f")


def drill(colour, pos, family, cells):
    """What the lava does to the drill, painted by place. pos is x, height and minus depth; the pool lies around the middle."""
    x, z, y = pos[:, 0], pos[:, 1], pos[:, 2]
    r = np.hypot(x, y)
    slow = (np.sin(x * .9 + 1.1 * np.sin(y * .7)) + np.sin(y * 1.1 + 1.3 * np.sin(z * .8 + x * .5)) + np.sin(z * 1.3 + x * .4)) / 3
    if family == "vlava":
        bend = np.column_stack([np.sin(y * 1.3 + z) * .5, np.zeros(len(x)), np.sin(x * 1.5) * .5]).astype("f")
        flat = pos * np.array([1, .35, 1], "f") + bend
        one, two, who = cells(flat, 1.9, 11)
        crack = np.clip(1 - (two - one) / .42, 0, 1)
        heat = 1.08 - r / 8.6 + .16 * slow - .05 * np.clip(z - 1.2, 0, 3)
        crust = np.clip((r - 2.9) / 2.4, 0, 1) * np.clip(who * 1.5 - .25, 0, 1) * (z < 1.7)
        heat = heat - .5 * crust * (1 - crack) + .22 * crack * np.clip((9.2 - r) / 3, 0, 1)
        colour[:] = ramp(heat, [(-.25, 46, 34, 38), (.02, 74, 38, 34), (.16, 138, 40, 20), (.34, 214, 66, 14), (.55, 246, 118, 18), (.78, 255, 176, 40), (1.0, 255, 226, 110), (1.15, 255, 244, 178)]) * (.94 + .06 * colour.mean(1, keepdims=True) / max(1., colour.mean()))
        return
    if family == "vglow":
        near = np.clip((12.6 - r) / 5.6, 0, 1) ** 1.2 * np.clip(1.15 - z / 6.5, .1, 1)
        mix(colour, (236, 92, 22), near * .62)
        mix(colour, (255, 150, 40), near * np.clip(1.3 - z / 1.8, 0, 1) * .8)
        one, two, who = cells(pos, 2.1, 12)
        vein = np.clip(1 - (two - one) / .16, 0, 1) * np.clip((13.5 - r) / 4, 0, 1) * (z < 2.6)
        mix(colour, (255, 168, 44), vein * .35)
        mix(colour, (134, 142, 44), np.clip((z - 2.7) * 1.6, 0, 1) * np.clip((r - 13.5) / 2, 0, 1) * np.clip(slow * 1.6 + .1, 0, 1) * .6)
        return
    if family == "vpaint":
        stretched = pos * np.array([1, .62, 1], "f")
        rough = np.column_stack([np.sin(y * 5.1 + z * 3), np.sin(x * 6.3 + y * 2), np.sin(z * 4.7 + x * 3)]).astype("f") * .07
        mix(colour, (112, 62, 22), np.clip(slow * .9 - .05, 0, 1) * .42)                    # dirt in clouds
        mix(colour, (52, 36, 30), np.clip(1 - (z - 3.2) / 3.4, 0, 1) * (.5 + .25 * slow))    # soot near the ground
        for size, seed, many, big in ((.5, 21, .22, .30), (1.0, 22, .16, .30), (2.3, 23, .10, .26)):
            one, _, who = cells(stretched + rough, size, seed)
            chip = np.clip((big * size * (.55 + .6 * who / many) - one) / .035, 0, 1) * (who < many)
            rim = np.clip(1 - np.abs(big * size * (.55 + .6 * who / many) + .045 - one) / .04, 0, 1) * (who < many)
            mix(colour, (255, 214, 128), rim * .35)
            mix(colour, (70, 42, 30), chip * .92)
        mix(colour, (255, 122, 26), np.clip((11 - r) / 5, 0, 1) * np.clip((13 - z) / 12, 0, 1) * .4)
        return
    # the screw
    streak = .5 + .5 * np.sin(z * 9 + 2 * np.sin(x * 2 + y * 3))
    mix(colour, (60, 40, 40), np.clip(slow * .8 + .1, 0, 1) * .4 + streak * .1)
    hot = np.clip((9.5 - z) / 7.0, 0, 1) * (r < 6)
    mix(colour, (236, 84, 20), hot ** 1.3 * .85)
    mix(colour, (255, 206, 90), np.clip((4.6 - z) / 3.0, 0, 1) * (r < 6))


tones.WANTED.update({"vfoil": ("C4844E", "copper"), "vidol": ("76625A", "stone"), "vidolD": ("33282A", "stoneD"), "vidolL": ("93807A", "tan"),
                     "vmouth": ("2A1418", "ink")})
tones.FINISHES.update({
    "vplate": (looks.Finish("metal_plate_02", 3.5, .93, (.22, .46), .45, .6, "FFDFB0", .35), (0, 0, 5, -1, None, "shield 2")),
    "vface": (looks.Finish("rock_face_03", 8, .93, (.6, .92), 0, .35, "C0AC98", .5), (0, 0, 5, -1, None, "idol 2"))})
tones.add()


def shield(colour, pos, normal, cells):
    """A heat shield that glows in the middle: courses of bent plates, creases, soot below and heat tint at the rim."""
    x, z = pos[:, 0], pos[:, 1]
    front = normal[:, 2] > 0
    slow = (np.sin(x * 1.3 + 1.4 * np.sin(z * .9)) + np.sin(z * 2.1 + x * .7) + np.sin(x * 3.1 - z * 1.7)) / 3
    wide = np.abs(x) / 4.1 + .06 * slow
    colour[:] = ramp(wide, [(0, 255, 238, 180), (.1, 250, 196, 112), (.32, 212, 134, 70), (.62, 172, 98, 58), (.85, 196, 122, 74), (1.1, 116, 66, 48)])
    if not front.any():
        pass
    colour[~front] *= np.array([.55, .5, .5], "f")
    one, two, who = cells(pos * np.array([1, 1, .2], "f") + np.column_stack([np.sin(z * 3.1) * .25, np.sin(x * 2.7) * .25, x * 0]).astype("f"), 1.7, 31)
    colour *= (.95 + .1 * who + .05 * np.sin(x * 5 + 2 * np.sin(z * 4)) * np.sin(z * 6 + x))[:, None]                                            # creases: every dent takes the light differently
    mix(colour, (255, 232, 196), np.clip(1 - (two - one) / .06, 0, 1) * (who > .7) * .22)
    mix(colour, (128, 112, 164), np.clip((z - 6.2) / 1.6, 0, 1) * np.clip(np.abs(x) / 3 + slow * .8 - .25, 0, 1) * .75)   # heat tint in clouds
    mix(colour, (96, 134, 170), np.clip((z - 7.0) / 1.0, 0, 1) * np.clip(slow * 1.6, 0, 1) * np.clip(np.abs(x) / 2 - .5, 0, 1) * .55)
    mix(colour, (232, 150, 60), np.clip((z - 5.6) / 1.2, 0, 1) * np.clip(1 - np.abs(z - 6.6 - slow) / .7, 0, 1) * .35)
    course = np.floor((z - 1.2) / 2.3)
    seam = np.abs((z - 1.2) - np.round((z - 1.2) / 2.3) * 2.3)
    joint = np.abs(np.mod(x + course * 1.25, 2.5) - 1.25)
    line = np.maximum(np.clip(1 - seam / .09, 0, 1), np.clip(1 - (1.25 - joint) / .08, 0, 1)) * front
    lip = np.maximum(np.clip(1 - np.abs(seam - .17) / .08, 0, 1), np.clip(1 - np.abs(1.25 - joint - .16) / .07, 0, 1)) * front
    mix(colour, (255, 230, 184), lip * .5)
    mix(colour, (74, 40, 30), line * .75)
    soot = np.clip((3.6 - z) / 2.4, 0, 1) * np.clip(.55 + slow, 0, 1)
    mix(colour, (50, 34, 30), soot * .8)


def idol(colour, pos, normal, cells):
    """The carved face: warm light from above, soot and shade in every cut, cracks, moss that grew over the top."""
    x, z, y = pos[:, 0], pos[:, 1], pos[:, 2]
    up = normal[:, 1]
    slow = (np.sin(x * .9 + 1.3 * np.sin(z * .8)) + np.sin(z * 1.4 + y * .9) + np.sin(y * 1.2 + x * .6)) / 3
    colour *= (.93 + .2 * np.clip((z - 5) / 11, 0, 1))[:, None]
    mix(colour, (232, 212, 184), np.clip(up - .25, 0, 1) * .55)                     # the light catches every upper side
    mix(colour, (48, 36, 36), np.clip(-up - .05, 0, 1) * .75)                       # and every lower side lies in shade
    front = y > 2.6
    for cx, cz, rx, rz, how in ((-2.3, 10.4, 1.9, 1.3, .55), (2.3, 10.4, 1.9, 1.3, .55), (0, 6.6, 4.3, 2.1, .35), (-.95, 9.6, .5, 1.5, .5), (.95, 9.6, .5, 1.5, .5)):
        d = np.hypot((x - cx) / rx, (z - cz) / rz)
        mix(colour, (50, 36, 34), np.clip(1.5 - d, 0, 1) * how * front)
    for s in (-1, 1):                                                               # a warm blush, painted
        d = np.hypot((x - s * 3.4) / 1.2, (z - 8.5) / .65)
        mix(colour, (214, 108, 62), np.clip(1.3 - d, 0, 1) * .8 * front)
    mix(colour, (46, 34, 34), np.clip(1 - np.abs(z - 12.9) / .5, 0, 1) * (y > 0) * .55)   # under the headband
    bend = np.column_stack([np.sin(z * 2.1 + x), np.sin(x * 1.7 + y), np.sin(y * 2.3 + z)]).astype("f") * .3
    one, two, who = cells(pos + bend, 3.6, 41)
    keep = np.clip(np.sin(x * .8 + 2) + np.sin(z * .7 + who * 7) + .2, 0, 1)
    crack = np.clip(1 - (two - one) / .14, 0, 1) * keep
    lit = np.clip(1 - np.abs(two - one - .24) / .1, 0, 1) * keep
    mix(colour, (226, 206, 180), lit * .45)
    mix(colour, (36, 26, 28), crack * .9)
    mix(colour, (52, 44, 40), np.clip((6.5 - z) / 3, 0, 1) * np.clip(.4 + slow, 0, 1) * .6)     # soot from below
    one, two, who = cells(pos + bend * 1.5, .9, 42)
    grow = np.clip((z - 14.2) / 1.6 + slow * 1.5 + (who - .5) * .25, 0, 1) * np.clip(up + .75, 0, 1)
    drip = np.clip(np.sin(x * 2.3) * np.sin(x * 1.1 + 2) * 2 - .5, 0, 1) * np.clip((z - 12.0) / 2, 0, 1) * (y > 0)
    moss = np.clip(np.maximum(grow, drip) * 2.2 - .5, 0, 1)
    mix(colour, (106, 112, 38), moss * .9)
    mix(colour, (148, 140, 40), moss * np.clip(slow * 2 + up - .4, 0, 1) * .8)
    mix(colour, (190, 168, 52), moss * np.clip(who * 3 - 2, 0, 1) * np.clip(up + .2, 0, 1))
    mix(colour, (70, 84, 30), moss * np.clip(.5 - who, 0, 1))
