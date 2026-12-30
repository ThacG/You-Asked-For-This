"""Colours and finishes only the town uses, added to the shared tables when it is built or baked. Nothing in the shared files changes.

The baked surface mixes a fifth of grey into every colour, so these are made stronger by as much and come out as written here.
WALLS are finishes that run level and carry on from piece to piece: bricks, old plaster and slates."""
import looks
import palette

WANTED = {  # name: what it should look like, and the field of the plain palette it borrows
    "tbrick": ("A6482F", "brick"), "tbrickD": ("8C3F2E", "brick"), "tbrickP": ("A85B43", "brick"), "tbrown": ("8E5540", "brick"), "tstone": ("B9A796", "tan"), "tstoneB": ("AC9A88", "tan"), "tstoneC": ("C4B3A0", "tan"), "tbronze": ("8A5A34", "woodM"), "tbronzeD": ("4E3222", "woodD"), "tstoneD": ("9A8A77", "stone"), "tstoneL": ("D9CBB4", "cream"), "tplaster": ("EFDDCB", "cream"), "tcurtain": ("E39A3E", "crust"), "twarm": ("D98F3C", "crust"), "twarmL": ("F2B964", "warmwall"),
    "tbrownS": ("97604A", "brick"), "tbrownD": ("7A4A38", "brick"), "tcorn": ("4B4038", "woodD"),
    "tstoneG": ("B3A79A", "tan"), "tgreenS": ("2C4440", "darkgreen"), "tglassR": ("8FA3AA", "gunmetal"), "tamberD": ("8A5A1C", "crust"), "tgreenD": ("1F5A3A", "darkgreen"), "tbinD": ("2F5230", "leafC"), "trust": ("8A4E2C", "brick"), "tskyD": ("8CCFE2", "glazeL"), "tbark": ("7A553A", "bark"),
    "tslate": ("525F78", "stoneD"), "tslateD": ("3F4958", "charcoal"), "tred": ("B5251D", "red"), "tredD": ("7E1A17", "darkred"), "tcream": ("F3E3C0", "cream"), "tblue": ("2C5A9A", "blue"), "tblueD": ("284A74", "navy"),
    "taqua": ("6FB0CC", "glazeL"), "taquaD": ("3E7C96", "glazeL"), "tgreen": ("1E5A42", "darkgreen"), "tgreenL": ("2F7A5A", "green"), "tbin": ("3F6B3C", "leafA"), "tiron": ("34383F", "charcoal"), "tironL": ("565C66", "gunmetal"), "tchrome": ("B9BEC4", "steel"),
    "tclay": ("B4532F", "brick"), "twood": ("7A4527", "woodM"), "twoodD": ("4A2A1A", "woodD"), "twoodL": ("B5713A", "woodL"), "tbread": ("D58A35", "crust"), "tbreadD": ("A85A1F", "crema"), "tleaf": ("4F8A2C", "leafA"), "tleafL": ("7CB233", "lettuce"), "tleafD": ("35661F", "leafC"),
    "tpurple": ("B06CC8", "lilac"), "tpink": ("E48AB4", "pink"), "ttaxi": ("F4B01C", "yellow"), "tvanD": ("A89C88", "tan"), "tvan": ("EFE6DA", "cream"), "tglass": ("2A3A48", "ink"), "tglassL": ("6F8794", "glazeL"), "tblack": ("202328", "ink"), "twhite": ("F4F0E6", "white"),
    "ttank": ("8A5A3C", "woodM"), "tbag": ("2B2D33", "ink"), "tgold": ("D9A13C", "brass"), "ttile": ("E5DCC6", "cream"), "tskyw": ("8FD0E4", "glazeL"), "tamber": ("F0A020", "orange"), "tpaperA": ("F0E2BE", "paper"), "tpaperB": ("A9CBDE", "noteB"), "tpaperC": ("EFA070", "paper")}
FINISHES = {
    "bricks": (looks.Finish("red_brick", 6.6, .62, (.64, .94), 0, .3, "D09A7C", .8), None),
    "oldplaster": (looks.Finish("damaged_plaster", 21, .84, (.7, .95), 0, .4, "B4735A", .7), None),
    "slates": (looks.Finish("roof_slates_02", 19, .93, (.55, .88), 0, .4, "8494AC", .6), None),
    "tiles": (looks.Finish("square_tiles_03", 7, .9, (.2, .45), 0, .2, "F7F0E0", .5), None),
    "sett": (looks.Finish("sandstone_cracks", 8, .94, (.62, .92), 0, .8, "EFE2CC", .4), (.35, .06, 5, .1, None)),              # stone that was cut to blocks
    "coat": (looks.Finish("blue_metal_plate", 7, .98, (.24, .5), .02, .5, "D9CDBB", .25), (0, 0, 5, -1, None)),               # paint on metal, light along the edges
    "ironwork": (looks.Finish("metal_plate_02", 4, .97, (.4, .7), .25, .5, "7C8590", .35), (.3, .1, 6, -1, None)),
    "shiny": (looks.Finish("metal_plate_02", 5, .97, (.16, .36), .5, .7, "F4F4F0", .22), (.12, .03, 6, -1, None)),
    "cloth2": (looks.Finish("hessian_230", 2.6, .97, (.6, .9), 0, .3, "F0E6D4", .3), None)}
WALLS = ("bricks", "oldplaster", "slates", "tiles")


def add(kit=None):
    for name, (hexa, like) in WANTED.items():
        c = [int(hexa[i:i+2], 16) for i in (0, 2, 4)]
        mean = sum(c)/3
        strong = "".join(f"{round(max(0, min(255, (v-.2*mean)/.8))):02X}" for v in c)
        palette.MORE[name] = (strong, like)
        palette.SWATCHES[name] = (strong, *palette.SWATCHES[like][1:])
        looks.DEFAULT[name] = "plastic"
    for name, (finish, wear) in FINISHES.items():
        looks.FINISH[name] = finish
        if wear:
            looks.WEAR[name] = wear
    if kit:
        kit.FAMILIES += tuple(FINISHES)
