"""Colours only the school hall uses: indigo tiles, cream tiles, red velvet, honey wood, paper greens, rope and chrome."""
import numpy as np
import tones
import looks

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("shnavy", "322F74", "navy"), ("shnavyD", "201D4E", "navy"), ("shnavyL", "46439A", "navy"), ("shcloth", "241F56", "navy"), ("shpool", "E5A452", "woodL"), ("shpoolL", "F2BC6C", "woodL"), ("shclothL", "2C2862", "navy"), ("shclothW", "66416A", "lilac"),
    ("shcream", "E6D2BE", "cream"), ("shcreamD", "C3AB96", "tan"), ("shyellow", "F2B21E", "yellow"),
    ("shred", "B81E22", "red"), ("shredD", "861218", "darkred"), ("shredL", "D5302C", "red"),
    ("shwood", "BC7330", "woodL"), ("shwoodL", "D69342", "woodL"), ("shwoodD", "83461F", "woodM"), ("shoak", "C9853C", "woodL"),
    ("shcase", "6E3818", "woodM"), ("shcaseD", "461F0E", "woodD"), ("shcaseL", "94521F", "woodL"),
    ("shgold", "E8A826", "brass"), ("shgoldL", "FFCC48", "brass"), ("shgoldD", "A8701C", "brass"),
    ("shrope", "DDB064", "tan"), ("shropeD", "B4863F", "tan"),
    ("shgreen", "64A826", "leafA"), ("shgreenL", "82C232", "lettuce"), ("shgreenD", "4A8A22", "leafC"), ("shgreenM", "559A2A", "green"),
    ("shbelly", "E5A64C", "crust"), ("shbellyD", "C98A36", "crust"), ("shspike", "E89A3A", "orange"), ("shspikeD", "C97A28", "orange"),
    ("shtooth", "F4EBD6", "cream"), ("shmouth", "9E1C28", "darkred"), ("shtongue", "E05A62", "pink"), ("shblack", "1E1C22", "ink"), ("shwhite", "F2EEE8", "white"),
    ("shmat", "2440A8", "blue"), ("shleather", "E6CBA4", "cream"),
    ("shsteel", "B9BDC4", "steel"), ("shsteelD", "6E727C", "gunmetal"), ("shboard", "1C1B20", "ink"),
    # the stage: darker tiles, rosy columns and brighter velvet than the furniture
    ("stnavy", "2F2E68", "navy"), ("stnavyL", "3D3B80", "navy"), ("stcream", "E4C6B0", "cream"), ("stred", "C81E1E", "red"), ("stredL", "E8342A", "red"), ("stredD", "8E1218", "darkred"),
    ("shball", "D9601C", "orange"), ("shlredL", "E8555A", "red"), ("shlyelL", "FFD04A", "yellow"), ("shlblueL", "5A5CC0", "navy"), ("shlred", "B8222A", "red"), ("shlyel", "EDAA14", "yellow"), ("shlblue", "2C2E82", "navy")]})
tones.FINISHES.update({
    "shbrass": (looks.Finish("metal_plate_02", 4, .97, (.2, .45), .65, .45, "8A5E20", .25), (.2, .06, 4, -1, None)),
    "shwoodf": (looks.Finish("oak_veneer_01", 5, .82, (.24, .5), 0, .3, "E9BE86", .5, True), None),
    "shbeam": (looks.Finish("velour_velvet", 4, .95, (.6, .88), 0, .02, "3A3578", .5), (0, 0, 5, -1, None, "light 3")),
    "shstage": (looks.Finish("oak_veneer_01", 5, .82, (.18, .4), 0, .2, "E9BE86", .5, True), (0, 0, 5, -1, None, "light 3")),
    "shgloss": (looks.Finish("leather_white", 3, .98, (.2, .42), 0, .1, "F1EDE5", .15), None)})
tones.add()


def light(colour, pos, family):
    """The two spots of the stage, painted into the cloth and the boards. pos is x, height and minus depth."""
    x, z, y = pos[:, 0], pos[:, 1], -pos[:, 2]
    glow = np.zeros(len(x), "f")
    for lamp in (-6.2, 6.2):
        if family == "shbeam":
            low = np.clip(23.8 - z, 0, 20)
            wide = 1.3 + .36 * low
            side = np.clip(1.12 - np.abs(x - lamp) / wide, 0, 1)
            glow += np.clip(side * 2.2, 0, 1) ** 1.4 * np.clip((24.0 - z) / 3.5, 0, 1) * (.8 * np.exp(-low / 5.0) + .20)
        else:
            d = np.sqrt(((x - lamp) / 5.2) ** 2 + ((y - 1.0) / 5.8) ** 2)
            glow += np.exp(-(d * 1.35) ** 2) * .85
    glow = np.clip(glow, 0, .9)[:, None]
    if family == "shbeam":
        colour += (np.array([236, 160, 92], "f") - colour) * glow * .8
    else:
        colour *= 1 - .16 * np.clip((np.abs(x)[:, None] - 9) / 13, 0, 1)
        colour += (np.array([255, 222, 150], "f") - colour) * glow * .72
