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
