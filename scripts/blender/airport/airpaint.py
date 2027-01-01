"""Colours only the airport uses, added to the tables of the town when models are built or baked."""
import moonpaint  # noqa: F401
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("ayel", "DB9F26", "yellow"), ("ayelD", "A87318", "crust"), ("ayelL", "EBB947", "yellow"),
    ("asteel", "96897C", "steel"), ("asteelD", "6B6158", "gunmetal"), ("asteelL", "978C80", "chrome"), ("airon", "474442", "charcoal"), ("aink", "29292C", "ink"),
    ("asteelB", "887D73", "steel"), ("asteelM", "9E9285", "steel"),
    ("asteelS", "857F7A", "steel"), ("asteelT", "767069", "steel"), ("asteelU", "918A83", "steel"), ("asteelC", "ABA49C", "steel"), ("arust", "7B665A", "crust"), ("arustD", "6C594E", "crust"),
    ("arub", "4B4542", "ink"), ("arubM", "554E4A", "ink"), ("arubD", "2B2827", "ink"), ("arubL", "6A625C", "gunmetal"),
    ("aconc", "B8AB99", "tan"), ("aconcD", "94897B", "stone"), ("aconcL", "CFC4B2", "cream"), ("ablue", "5F7380", "blue"), ("ablueD", "45545F", "navy"), ("ablueG", "7D898C", "glazeL"),
    ("acream", "C4B7A2", "cream"), ("acreamD", "A3957F", "tan"), ("acreamL", "E3D9C6", "white"),
    ("anavy", "3C465C", "navy"), ("anavyD", "2A3141", "navy"), ("anavyL", "55607A", "blue"),
    ("awal", "704630", "woodM"), ("awalD", "4B2F21", "woodD"), ("awalL", "97653F", "woodL"), ("aplank", "8F6649", "woodL"), ("aplankD", "6F4D37", "woodM"),
    ("abrass", "AD823F", "brass"), ("abrassD", "765428", "brass"), ("abrassL", "D3AA5A", "brass"),
    ("agreen", "7B7E6C", "darkgreen"), ("agreenD", "5B5E50", "darkgreen"), ("agreenL", "95977F", "leafC"), ("ashade", "3F7A66", "teal"),
    ("ablackf", "3D3937", "ink"),
    ("acaseR", "A93A2E", "red"), ("acaseT", "2F7B74", "teal"), ("acaseY", "DDA01F", "yellow"), ("acaseC", "E4D4B4", "cream"), ("acaseN", "2E3A5E", "navy"), ("acaseV", "35333A", "ink"), ("acaseB", "7A4229", "leather"),
    ("ashirt", "6C8FC4", "blue"), ("ashirtD", "4C6CA0", "blue"), ("abell", "C43A2C", "red"),
    ("amouseL", "3B3A3C", "ink"),
    ("apane", "6F8585", "glazeL"), ("apaneD", "3A4A50", "navy"), ("apaneL", "93A8A5", "glazeL"),
    ("ared", "A03A32", "red"), ("aredD", "6E2724", "darkred"), ("ahideT", "B98A55", "leatherL"), ("ahideC", "D5C3A0", "leatherL"), ("ahideR", "7C3A33", "leather"), ("ahideG", "4B5745", "leather"), ("ahideB", "5E3E2A", "leather"), ("ahideBD", "432B1F", "leather"), ("ahideN", "3F4859", "leather"), ("atire", "36353A", "ink"),
    ("apink", "E492B0", "pink"), ("apinkL", "F5C6D4", "pink"), ("amint", "8CCDB0", "mint"), ("alil", "AE93D0", "lilac"), ("asky", "84B9D6", "glazeL"), ("alemon", "F0CB57", "yellow"), ("aorange", "E38A3A", "orange"), ("ateddy", "B07F4C", "crust"), ("ateddyL", "DDB885", "tan"), ("apaper", "E6D9BE", "cream"), ("aface", "EFE8D6", "white"), ("amouse", "1D1D22", "ink")]})
tones.FINISHES.update({
    "worn": (tones.looks.Finish("blue_metal_plate", 6, .97, (.26, .52), .04, .9, "6B4327", .35), (.5, .13, 7, -1, None)),              # yellow paint that lost its edges to rust
    "plates": (tones.looks.Finish("metal_plate_02", 5, .93, (.24, .5), .4, .75, "CFC8BC", .42), (.34, .05, 9, -1, None)),              # brushed steel, bright along the edges
    "wall": (tones.looks.Finish("concrete_floor_worn_001", 7, .88, (.6, .9), 0, .55, "DDD3C2", .55), (.34, .07, 6, .12, "AB9E8B")),
    "desk": (tones.looks.Finish("dark_wood", 5, .86, (.24, .48), 0, .5, "B57D50", .5), None),
    "strip": (tones.looks.Finish("scuba_suede", 2, .97, (.6, .86), 0, .6, "8F8170", .4), (.3, .05, 5, -1, None)),
    "hide": (tones.looks.Finish("brown_leather", 3, .9, (.35, .68), 0, .6, "B08D66", .5), (.3, .05, 5, -1, None)),
    "case": (tones.looks.Finish("brown_leather", 2, .94, (.3, .55), 0, .3, "E2C9A0", .35), (.14, .03, 6, -1, None)),                    # single cases: only their edges are rubbed
    "skin": (tones.looks.Finish("brown_leather", 2, .95, (.3, .55), 0, 0, "", .3), None),                                              # handles, bows and stickers, too small for wear
    "shell": (tones.looks.Finish("metal_plate_02", 9, .9, (.2, .42), .7, .5, "D8CDBE", .3), (.3, .04, 9, -1, None)),                   # bare rolled steel
    "rusty": (tones.looks.Finish("metal_plate_02", 5, .9, (.35, .65), .35, .8, "85553A", .42), (.34, .05, 9, -1, None)),
    "rusted": (tones.looks.Finish("rusty_painted_metal", 4, .8, (.6, .9), .1, .2, "8A5A3C", .3), None),
    "tube": (tones.looks.Finish("metal_plate_02", 6, .95, (.22, .45), .45, .35, "CFC4B6", .14), None),              # thin pipes, where wear would cover everything
    "pane": (tones.looks.Finish("metal_plate_02", 7, .99, (.1, .22), 0, .25, "7F9292", .06), None),
    "hull": (tones.looks.Finish("metal_plate_02", 7, .95, (.28, .5), .25, .5, "F2EBDD", .35), (.25, .04, 9, -1, None))})
tones.add()
