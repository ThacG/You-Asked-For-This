"""Colours and finishes only the swimming pool uses, added to the tables of the town when models are built or baked."""
import moonpaint  # noqa: F401
import tones

F = tones.looks.Finish
tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("ptC", "EBD5B0", "cream"), ("ptC2", "E2C9A2", "cream"), ("ptC3", "F1E0C0", "cream"), ("ptC4", "E0C9A2", "tan"),
    ("ptM", "A0B694", "mint"), ("ptM2", "92A987", "mint"), ("ptM3", "AFC3A2", "mint"), ("ptR", "E27F61", "red"), ("ptR2", "D57254", "red"), ("ptR3", "EB957A", "red"),
    ("pgrout", "BFA47C", "tan"), ("pgroutD", "8C7759", "stoneD"),
    ("pcon", "E0CDAA", "tan"), ("pconD", "BBA681", "stone"), ("pconL", "ECDCBE", "cream"), ("pconI", "8B7A60", "stoneD"),
    ("pbr", "A67B3B", "brass"), ("pbrD", "7C5A2A", "brass"), ("pbrL", "CDA256", "brass"), ("pcop", "8E5B3A", "copper"), ("pcopD", "6B432B", "copper"),
    ("pmint", "A3B898", "mint"), ("pmintD", "83997B", "teal"), ("pmintL", "B8CAAA", "mint"), ("pcor", "E4704F", "red"), ("pcorD", "C25A40", "red"), ("pcorL", "EE8C6C", "red"),
    ("pslide", "F3EEE4", "white"), ("pyel", "E3B02E", "yellow"),
    ("psteel", "6A665F", "gunmetal"), ("psteelD", "54504A", "charcoal"), ("pchr", "B39E86", "steel"), ("pchrD", "8E7A64", "steel"), ("prust", "8E5638", "crust"), ("piron", "5E4A40", "charcoal"), ("pironD", "453731", "charcoal"),
    ("pwh", "F3E6CE", "white"), ("pwhD", "E2D0AF", "cream"), ("pwd", "C78241", "woodL"), ("pwdB", "B97538", "woodL"), ("pwdC", "D29150", "woodL"), ("pwdD", "7E4C26", "woodM"), ("pwdI", "96602F", "woodM"),
    ("prub", "3E3936", "ink"), ("prubL", "504A45", "ink"), ("prubD", "2A2624", "ink"),
    ("pduck", "EDB423", "yellow"), ("pduckD", "D69A1C", "crust"), ("pbeak", "E2662F", "orange"), ("pbeakD", "9C3A1E", "orange"), ("peye", "1B1917", "ink"), ("pgl", "FFFFFF", "white"),
    ("pcl", "F5E6CA", "cream"), ("pclR", "E37A5E", "red"), ("pclM", "98B493", "mint"), ("pred", "C8402F", "red"), ("pbell", "CC4836", "red"), ("pbellD", "9E3527", "darkred"), ("prope", "C39B60", "tan"), ("propeD", "9E7843", "crust"),
    ("pst", "868079", "stone"), ("pstB", "767069", "stone"), ("pstC", "98928A", "stone"), ("psoil", "5A4028", "soil"), ("ptrunk", "8A5C38", "bark"), ("ptrunkD", "65412A", "bark"), ("ptrunkL", "A3724A", "bark"),
    ("plf", "7E8C36", "leafA"), ("plfL", "9BA648", "lettuce"), ("plfD", "64742C", "leafC"), ("pcone", "D69A52", "crust"), ("pconeD", "AD7436", "crust"),
    ("pice1", "F2E4BC", "cream"), ("pice2", "E88E96", "pink"), ("pice3", "9CCBA0", "mint"), ("pice4", "7A4A30", "coffee"), ("ppane", "8FA9A2", "glazeL"), ("ppaneD", "5C736E", "glazeL"), ("ppaneL", "D9B296", "tan"), ("pdark", "2E2823", "ink"),
    ("pskin", "E0A683", "tan"), ("pskinD", "C98667", "crust"), ("phair", "EFE8DA", "cream"), ("pvoid0", "3F6A62", "teal"), ("pvoid1", "355A54", "teal"), ("pvoid2", "2B4A46", "teal"), ("pvoid3", "233B39", "teal"), ("pvoid4", "1C2E2E", "ink"), ("pvoid5", "172424", "ink")]})
tones.FINISHES.update({
    "ptile": (F("white_plaster_02", 2.4, .985, (.1, .28), 0, .55, "FFF9EC", .1), (.3, .0, 4.6, .12, None)),                         # glazed, a few hairline cracks
    "pgrouty": (F("concrete_floor_worn_001", 5, .95, (.7, .95), 0, 0, "", .5), None),
    "pconc": (F("concrete_floor_worn_001", 8, .93, (.6, .9), 0, .55, "EFE4CE", .55), (.34, .09, 6.5, .1, "C2A87F")),
    "pbrassy": (F("metal_plate_02", 4, .95, (.2, .46), .6, .42, "D9B56C", .35), (.36, .1, 5, -1, "7E8E6C")),                         # verdigris
    "pcoat": (F("blue_metal_plate", 5, .97, (.34, .62), .02, .55, "EBCDA6", .4), (.2, .3, 5, -1, None)),                      # paint that came off at the edges
    "pchrome": (F("metal_plate_02", 5, .95, (.14, .38), .5, .5, "F6E6CC", .25), (.34, .14, 5, -1, "9A5E38")),
    "pboard": (F("rough_wood", 4.2, .92, (.45, .78), 0, .6, "E6B272", .62, True), (.3, .05, 5, -1, None)),
    "pwhite": (F("rough_wood", 4.2, .965, (.5, .8), 0, .5, "A9814F", .4, True), (.3, .1, 5, -1, None)),                         # white paint, wood at the edges
    "prubber": (F("scuba_suede", 2, .97, (.6, .86), 0, .8, "7A7068", .35), (.4, .05, 3.2, .32, "6B4A34")),
    "pgel": (F("leather_white", 3, .985, (.18, .38), 0, .7, "FFFFFF", .12), (.14, .09, 5, .05, None)),
    "pvinyl": (F("leather_white", 3, .98, (.28, .5), 0, .5, "FFE596", .16), (.15, .1, 5.5, -1, None)),
    "pglossy": (F("leather_white", 3, .985, (.12, .3), 0, .3, "FFF4E0", .1), None),
    "pterry": (F("curly_teddy_natural", 1.6, .96, (.8, .97), 0, 0, "", .6), None),
    "pcanvas": (F("hessian_230", 2.2, .965, (.62, .9), 0, .4, "FFF2DC", .4), (.16, .05, 6, -1, "C9AE86")),
    "pcord": (F("thatch_roof_angled", .9, .9, (.6, .9), 0, .35, "E8CB92", .8, True), None),
    "prusty": (F("rusty_painted_metal", 4, .82, (.55, .85), .15, .5, "8C5A40", .5), (.36, .1, 5, -1, "9A5230")),
    "pstony": (F("rock_face_03", 4, .93, (.6, .9), 0, .6, "A8A49C", .5), None),
    "ptrunky": (F("palm_tree_bark", 3, .84, (.6, .92), 0, .5, "C7935E", .8, True), None),
    "pleafy": (F("leather_white", 2.6, .985, (.35, .6), 0, .4, "BFD27A", .2), None),
    "pcream": (F("white_plaster_02", 2, .97, (.4, .65), 0, 0, "", .3), None)})
tones.add()
