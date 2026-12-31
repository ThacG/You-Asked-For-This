"""Colours and finishes only the mansion hall uses: warm walnut, old gold, purple velvet, carved stone, plate armour."""
import tones
import looks

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("mnwood", "7E4328", "woodM"), ("mnwoodD", "49261A", "woodD"), ("mnwoodL", "A35F34", "woodL"),
    ("mngold", "D29A38", "brass"), ("mngoldD", "8E6226", "brass"), ("mngoldL", "F1C45C", "brass"),
    ("mnplum", "762C7C", "lilac"), ("mnplumD", "4D1C58", "lilac"), ("mnplumL", "96429A", "lilac"),
    ("mnstone", "C3B09A", "tan"), ("mnstoneD", "8F8072", "stone"), ("mnstoneL", "DDCEB8", "cream"),
    ("mnsteel", "8C847C", "steel"), ("mnsteelD", "57504C", "gunmetal"),
    ("mncream", "F0E2BC", "cream"), ("mnwhite", "EEEAE4", "white"), ("mnblack", "241E26", "ink"), ("mnfire", "2E1C1A", "charcoal"),
    ("mnpink", "EE4F9E", "pink"), ("mnpinkL", "FF8FC4", "pink"), ("mnflower", "B650AE", "lilac"), ("mnflowerL", "D783CC", "pink"),
    ("mnleaf", "4E8030", "leafA"), ("mnleafD", "335C24", "leafC"),
    ("mnskin", "E9AC86", "tan"), ("mnskinD", "C98466", "tan"), ("mnhair", "D8D4D0", "white"), ("mncoat", "8C2634", "darkred"),
    ("mncanvas", "4A3326", "woodD"), ("mnmirror", "AFC0D8", "glazeL"), ("mnmirrorL", "E8F0FA", "white"),
    ("mnnight", "34286A", "navy"), ("mnnightM", "5A45A0", "lilac"), ("mnnightL", "8A72C8", "lilac"), ("mnmoon", "F6F0D8", "white"),
    ("mnarm", "7E7068", "gunmetal"), ("mnarmD", "4A403C", "charcoal"), ("mnrose", "E07C6C", "pink"), ("mnback", "6A4630", "woodD"),
    ("mngem", "A45ADC", "lilac")]})
tones.FINISHES.update({
    "mnbrass": (looks.Finish("metal_plate_02", 4, .97, (.24, .5), .7, .55, "6B4A1E", .3), (.3, .08, 4, -1, "7E5E28")),
    "mnwalnut": (looks.Finish("dark_wood", 5, .86, (.26, .5), 0, .45, "C08854", .42), None)})
tones.add()


tones.WANTED.update({"mnarm": ("B2A29A", "steel"), "mnarmD": ("7C6C66", "gunmetal"), "mnarmG": ("D29A38", "brass")})
tones.FINISHES.update({"mnplate": (looks.Finish("metal_plate_02", 3, .985, (.14, .3), .55, .5, "FFFFFF", .15), None)})
tones.add()


import numpy as np


def shine(colour, pos, normal):
    """Polish painted into the colour, for a map that shows nothing else: sky above, a dark horizon, warm floor and two bright streaks."""
    up, side, out = normal[:, 1], normal[:, 0], normal[:, 2]
    base = colour.mean(0)
    gold = base[0] > base[2] * 1.35
    wob = .05 * np.sin(pos[:, 0] * 2.3 + pos[:, 1] * 1.7) + .03 * np.sin(pos[:, 1] * 4.1 + pos[:, 2] * 3.1)
    h = up + wob
    stops = [(-1, 1.02, .86, .66), (-.55, .86, .7, .56), (-.22, .46, .42, .42), (-.02, .4, .38, .42), (.1, 1.08, 1.0, .92), (.32, 1.14, 1.08, 1.04), (.62, .92, .9, .92), (1, 1.32, 1.28, 1.22)]
    stops = np.array(stops, "f")
    colour *= np.column_stack([np.interp(h, stops[:, 0], stops[:, i]) for i in (1, 2, 3)]).astype("f")
    lamp = np.array([-.5, .45, .74], "f")
    lamp /= np.linalg.norm(lamp)
    dot = np.clip(normal @ lamp, 0, 1)
    white = np.array([255, 232, 160] if gold else [255, 250, 238], "f")
    glint = np.clip(dot ** 18 * 1.15, 0, 1)
    streak = np.clip(1 - np.abs(side - .62 + wob) / .13, 0, 1) * np.clip(out + .5, 0, 1) * .65
    back = np.clip(1 - np.abs(side + .8 + wob) / .12, 0, 1) * np.clip(.4 - out, 0, 1) * .6
    for how in (glint, streak, back):
        colour += (white - colour) * how[:, None]
