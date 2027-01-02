"""Colours and finishes only the cruise ship uses, added to the tables of the town when models are built or baked."""
import zoopaint  # noqa: F401
import tones

F = tones.looks.Finish
tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("qmh", "7C3A22", "woodM"), ("qmhD", "552615", "woodD"), ("qmhL", "96502E", "woodL"), ("qmhX", "3A1A10", "woodD"),
    ("qbr", "D39F45", "brass"), ("qbrD", "9C6F2C", "brass"), ("qbrL", "E6BC62", "brass"), ("qbrG", "A87C3C", "brass"),
    ("qcr", "DECDAA", "cream"), ("qcrD", "B7A583", "tan"), ("qcrL", "EEE2C8", "cream"), ("qcrS", "C9B896", "tan"),
    ("qrd", "A32428", "red"), ("qrdD", "701619", "darkred"), ("qrdL", "BE3934", "red"), ("qrdX", "4A1012", "darkred"),
    ("qgd", "CF9A3E", "brass"), ("qgdL", "EBC36A", "brass"), ("qgdD", "A07028", "crust"),
    ("qgn", "5A724A", "darkgreen"), ("qgnD", "3F5436", "darkgreen"), ("qgnL", "78915F", "green"), ("qgnX", "26382A", "darkgreen"),
    ("qst", "8E8781", "steel"), ("qstD", "5C5652", "gunmetal"), ("qstL", "B8B1A8", "steel"), ("qsv", "C2BCB4", "steel"), ("qsvL", "E0DAD0", "steel"), ("qsvD", "948C84", "steel"),
    ("qcx", "F6DFB0", "cream"), ("qcxL", "FFF9EC", "white"), ("qcxD", "E2B76E", "tan"), ("qcxB", "DFE6E4", "glazeL"), ("qcxS", "F3ECDF", "cream"), ("qcxM", "FFF3DC", "cream"),
    ("qln", "F2EADB", "cream"), ("qlnD", "D3C7B2", "tan"), ("qlnL", "FDF8EE", "white"), ("qbk", "38332F", "charcoal"), ("qbkD", "24211F", "ink"), ("qbkL", "5A524B", "gunmetal"),
    ("qor", "DC6A2C", "orange"), ("qorD", "AC4B1D", "crust"), ("qorL", "EC8C48", "orange"), ("qgy", "9A958C", "steel"), ("qgyD", "6C6760", "gunmetal"),
    ("qlr", "8E4028", "leather"), ("qlrD", "62301F", "leather"), ("qlrB", "5C3626", "leather"), ("qlrX", "3E241A", "leather"), ("qlrL", "B06A42", "leatherL"),
    ("qwd", "A87142", "woodM"), ("qwdB", "97633A", "woodM"), ("qwdC", "B98250", "woodL"), ("qwdD", "6A4225", "woodD"), ("qwdL", "CD9C66", "woodL"),
    ("qbs", "B0561F", "woodL"), ("qbsD", "7E3814", "woodM"), ("qbsL", "D07C34", "woodL"), ("qmb", "504D4A", "charcoal"), ("qmbL", "6E6964", "gunmetal"),
    ("qjl", "C81E28", "red"), ("qjlL", "EE4A4A", "red"), ("qjlD", "8E0F1A", "darkred"), ("qsea", "4E7C92", "glazeL"), ("qseaD", "2F556C", "navy"), ("qsky", "9CBFD0", "glazeL"), ("qskyL", "E4ECEC", "white"),
    ("qnight", "1E3A52", "navy"), ("qpane", "55707C", "glazeL"), ("qaqua", "4FA39C", "teal"), ("qaquaD", "37807E", "teal"), ("qface", "F1E8D2", "cream"), ("qrust", "8A5230", "crust")]})
tones.FINISHES.update({
    "qwood": (F("dark_wood", 5, .9, (.18, .4), 0, .45, "B87440", .45), (.26, .05, 5, -1, None)),                        # polished mahogany, its edges rubbed light
    "qrail": (F("dark_wood", 5, .94, (.16, .36), 0, 0, "", .3), None),                                                  # hand rails and turned wood: too thin for wear
    "qbrass": (F("metal_plate_02", 4, .965, (.16, .38), .6, .4, "F3D48C", .24), (.18, .05, 5, -1, "8C6830")),
    "qgilt": (F("metal_plate_02", 4, .985, (.16, .36), .55, 0, "", .14), None),                                          # thin brass
    "qenamel": (F("blue_metal_plate", 6, .97, (.28, .54), .02, .5, "8C5733", .36), (.2, .17, 5, -1, None)),             # ship's paint, rusty where it came off
    "qmachine": (F("blue_metal_plate", 5, .965, (.26, .5), .04, .6, "B98A4E", .4), (.24, .16, 5, -1, None)),            # green oil paint over brass and cast iron
    "qcarpet": (F("curly_teddy_natural", 1.7, .96, (.8, .97), 0, 0, "", .5), None),
    "qvelvet": (F("curly_teddy_natural", 1.1, .97, (.62, .86), 0, 0, "", .3), None),
    "qlinen": (F("hessian_230", 2.4, .975, (.68, .92), 0, 0, "", .35), None),
    "qcanvas": (F("hessian_230", 1.8, .965, (.66, .92), 0, .3, "FFF2DC", .45), (.14, .05, 6, -1, None)),
    "qsteel": (F("metal_plate_02", 4, .95, (.18, .42), .6, .5, "E8E2D8", .28), (.14, .1, 5, -1, "7C6248")),
    "qiron": (F("blue_metal_plate", 5, .965, (.34, .6), .15, .5, "A4602F", .45), (.16, .15, 5, -1, None)),                # the safe: dark paint, rusty where it has knocked against the walls
    "qsilver": (F("metal_plate_02", 5, .975, (.1, .26), .75, .35, "FFFFFF", .16), (.14, .05, 5, -1, None)),
    "qleather": (F("brown_leather", 2.2, .94, (.32, .6), 0, .5, "C98A58", .45), (.3, .08, 5, -1, None)),
    "qcrate": (F("rough_wood", 4.6, .92, (.55, .86), 0, .5, "DDB17C", .72, True), (.32, .05, 5, -1, None)),
    "qorange": (F("wood_peeling_paint_weathered", 5, .95, (.3, .6), 0, .6, "E9C29A", .4), (.24, .1, 5, -1, None)),
    "qmarble": (F("leather_white", 5, .96, (.14, .34), 0, .4, "A29A90", .2), (.2, .1, 5, -1, None)),
    "qcrystal": (F("white_plaster_02", 6, 1, (.04, .12), .05, .9, "FFFFFF", .02), (.16, .0, 5, -1, None))})
tones.add()
