"""Colours only Candyland uses. They are added to the town's tables when it is built or baked."""
import numpy as np
import tones
import looks

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("cginger", "AC621F", "crust"), ("cgingerD", "8A4A1E", "crema"), ("cbiscuit", "C88C42", "crust"), ("cbiscuitL", "EDC172", "crust"),
    ("cicing", "FBF0DC", "cream"), ("cicingD", "EBD6B4", "cream"), ("cred", "D4282C", "red"), ("credD", "9C1A20", "darkred"), ("cwhite", "F8F4EC", "white"),
    ("cpink", "F07FA8", "pink"), ("cpinkL", "F9B4CB", "pink"), ("cpinkD", "D85682", "pink"), ("cpinkM", "F595B6", "pink"), ("cchoc", "7C3A18", "coffee"), ("cchocM", "8C4A22", "woodD"),
    ("ccopper", "C4662A", "copper"), ("ccopperL", "FFC08A", "copper"), ("ccopperD", "A8501E", "copper"), ("ccopperE", "54200A", "copper"), ("ccopperW", "E8823A", "copper"), ("ccopperH", "FFE2C4", "copper"), ("ccookie", "BC7C36", "copper"), ("ccookieL", "E8BC78", "copper"), ("ccookieD", "7A4414", "copper"), ("ccookieC", "4E2410", "copper"), ("cgold", "CF9030", "brass"), ("cjellyG", "86C40E", "green"), ("cjellyGL", "C4E83A", "green"), ("cjellyR", "C81020", "red"),
    ("cjellyRL", "EE4A48", "red"), ("cblue", "5AA8EA", "glazeL"), ("cblueL", "A6DCF8", "glazeL"), ("cblueD", "3884D2", "glazeL"), ("cwafer", "E8B45A", "crust"),
    ("corange", "F28A1E", "orange"), ("cyellow", "F7C22A", "yellow"), ("cjellyGD", "62A008", "green"), ("cgreen", "8CC63A", "green"), ("cviolet", "8E5AC8", "lilac"),
    ("cjR0", "6E040C", "red"), ("cjR1", "890711", "red"), ("cjR2", "A40A16", "red"), ("cjR3", "B8111C", "red"), ("cjR4", "CC1822", "red"), ("cjR5", "DC2E34", "red"), ("cjR6", "EC4446", "red"), ("cjR7", "F56963", "red"), ("cjR8", "FF8E80", "red"), ("cjG0", "3C7604", "green"), ("cjG1", "4D8906", "green"), ("cjG2", "5E9C08", "green"), ("cjG3", "71AF0B", "green"), ("cjG4", "84C20E", "green"), ("cjG5", "9BD01E", "green"), ("cjG6", "B2DE2E", "green"), ("cjG7", "C7EA54", "green"), ("cjG8", "DCF67A", "green"), ("cjY0", "B06400", "yellow"), ("cjY1", "C67900", "yellow"), ("cjY2", "DC8E00", "yellow"), ("cjY3", "E9A10C", "yellow"), ("cjY4", "F6B418", "yellow"), ("cjY5", "FAC630", "yellow"), ("cjY6", "FFD848", "yellow"), ("cjY7", "FFE472", "yellow"), ("cjY8", "FFF09C", "yellow"), ("cjP0", "421E76", "lilac"), ("cjP1", "54278D", "lilac"), ("cjP2", "6630A4", "lilac"), ("cjP3", "7841B7", "lilac"), ("cjP4", "8A52CA", "lilac"), ("cjP5", "9E6AD8", "lilac"), ("cjP6", "B282E6", "lilac"), ("cjP7", "C7A1F0", "lilac"), ("cjP8", "DCC0FA", "lilac"), ("cliq", "2A2226", "ink"), ("cliqL", "5C4246", "ink"), ("cwheel", "C4251C", "red"), ("cglint", "D4ECF4", "white"), ("croof", "D9666A", "red"), ("croofD", "C24E54", "red"), ("croofL", "F0A6A0", "pink")]})
tones.FINISHES["cmetal"] = (looks.Finish("metal_plate_02", 5, .97, (.14, .32), .45, .5, "FFD9B0", .2), (0, 0, 5, -1, None, "copper 1"))
tones.add()

AXES = [(-26.2, -19.0), (-29.2, -16.6), (-21.6, 4), (9.6, -3), (18.0, -7), (-16.6, -6)]       # the round copper bodies of the factory


def copper(colour, pos):
    """Polished copper: a bright band, warm flanks and a second reflection run smoothly round every body. pos is x, height and minus depth."""
    x, z, y = pos[:, 0], pos[:, 1], -pos[:, 2]
    far = np.stack([np.hypot(x - a, y - b) for a, b in AXES])
    k = far.argmin(0)
    ax = np.array(AXES, "f")[k]
    turn = np.degrees(np.arctan2(x - ax[:, 0], -(y - ax[:, 1])))              # 0 is the front, positive to the right
    stops = np.array([(-180, 92, 36, 12), (-105, 78, 28, 10), (-72, 176, 84, 34), (-50, 226, 128, 62), (-32, 255, 214, 160), (-20, 246, 170, 104), (2, 198, 98, 42),
                      (34, 150, 64, 24), (62, 206, 108, 50), (82, 236, 146, 82), (104, 120, 48, 18), (150, 84, 32, 12), (180, 92, 36, 12)], "f")
    tone = np.column_stack([np.interp(turn, stops[:, 0], stops[:, i]) for i in (1, 2, 3)])
    light = np.clip(colour.mean(1, keepdims=True) / 98, .35, 1.25)
    colour[:] = tone * (.35 + .65 * light) * (1 + .05 * np.sin(z * 1.7 + x)[:, None])
