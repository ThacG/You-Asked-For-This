"""Colours and finishes only the hotel uses: walnut, aged brass, teal enamel, red velvet, cracked marble."""
import tones
import looks

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("hwal", "6E3A26", "woodM"), ("hwalD", "43221A", "woodD"), ("hwalL", "8E5232", "woodL"),
    ("hbrass", "B98C42", "brass"), ("hbrassD", "7C5A28", "brass"), ("hbrassL", "E0B660", "brass"),
    ("hteal", "2E6458", "teal"), ("htealD", "1F463F", "teal"), ("htealL", "41857A", "teal"),
    ("hred", "A32C34", "red"), ("hredD", "6C1C26", "darkred"),
    ("hmarble", "DCD2C2", "cream"), ("hmarbleD", "776E68", "stoneD"), ("hmarbleP", "C4A48E", "tan"),
    ("hcream", "EBDDBB", "cream"), ("hlinen", "F1ECE0", "white"), ("hsand", "CBB58E", "tan"),
    ("hpink", "E078A8", "pink"), ("hpinkL", "F6B0D0", "pink"), ("hlil", "9E7CCE", "lilac"), ("hlilL", "CBB2EA", "lilac"), ("hbloom", "6E4670", "lilac"), ("hpinkD", "C25E90", "pink"), ("hlilD", "8262B0", "lilac"), ("hdelft", "3E5A96", "glazeL"),
    ("hgreen", "3F7A42", "leafA"), ("hgreenL", "669C45", "leafB"), ("hblack", "232023", "ink"), ("hivory", "F2EAD6", "white"),
    ("hsilver", "BFC3C8", "steel"), ("hpat", "34533F", "darkgreen"), ("hpatD", "22382C", "darkgreen"), ("hpatL", "4A6B50", "darkgreen"), ("hbrassP", "8E6628", "brass"),
    ("hsteel", "8A8578", "gunmetal"), ("hsteelD", "5A564E", "charcoal"), ("hcrystal", "F4E8CC", "steel"),
    ("hhide", "8A5530", "leather"), ("hhideD", "5C3420", "leatherL"), ("hhideG", "3D5A48", "leather"), ("hhideT", "C29560", "leatherL"),
    ("hjuiceO", "EC8A1E", "orange"), ("hjuiceR", "BC3028", "red"), ("hjuiceG", "6E9C2E", "green"), ("hjuiceY", "EDC22E", "yellow")]})
tones.FINISHES.update({
    "brass": (looks.Finish("metal_plate_02", 4, .97, (.24, .5), .72, .55, "6B5124", .3), (.3, .08, 4, -1, "7E6430")),
    "enamel": (looks.Finish("blue_metal_plate", 7, .97, (.2, .42), .03, .6, "B08A50", .22), (.3, .14, 3.5, -.1, "3E4A36")),
    "marble": (looks.Finish("sandstone_cracks", 9, .97, (.14, .34), 0, .35, "F4EEE2", .12), (.42, .02, 3.2, .34, "B4A595")),
    "walnut": (looks.Finish("dark_wood", 5, .86, (.24, .48), 0, .45, "B47E52", .4), None),
    "velvet": (looks.Finish("velour_velvet", 3, .94, (.56, .86), 0, 0, "", .5), None)})
tones.add()
