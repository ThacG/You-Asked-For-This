"""Colours only the airport uses, added to the tables of the town when models are built or baked."""
import moonpaint  # noqa: F401
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("ayel", "DB9F26", "yellow"), ("ayelD", "A87318", "crust"), ("ayelL", "EBB947", "yellow"),
    ("asteel", "A7A29A", "steel"), ("asteelD", "75716C", "gunmetal"), ("asteelL", "C6C2BA", "chrome"), ("airon", "4E4C4B", "charcoal"), ("aink", "29292C", "ink"),
    ("asteelB", "9A968F", "steel"), ("asteelM", "B3ADA3", "steel"),
    ("arub", "414144", "ink"), ("arubM", "4A4848", "ink"), ("arubD", "29292B", "ink"), ("arubL", "58575A", "gunmetal"),
    ("aconc", "B8AB99", "tan"), ("aconcD", "94897B", "stone"), ("aconcL", "CFC4B2", "cream"), ("ablue", "62798A", "blue"), ("ablueD", "475A6A", "navy"), ("ablueG", "8698A0", "glazeL"),
    ("acream", "CDC0AA", "cream"), ("acreamD", "A3957F", "tan"), ("acreamL", "E3D9C6", "white"),
    ("anavy", "42506E", "navy"), ("anavyD", "2C364D", "navy"), ("anavyL", "56668A", "blue"),
    ("awal", "7E452B", "woodM"), ("awalD", "4C2818", "woodD"), ("awalL", "9C6039", "woodL"), ("aplank", "A06C45", "woodL"), ("aplankD", "7B4F31", "woodM"),
    ("abrass", "BD9146", "brass"), ("abrassD", "835F2C", "brass"), ("abrassL", "E2BA66", "brass"),
    ("agreen", "717C6C", "darkgreen"), ("agreenD", "515B4F", "darkgreen"), ("agreenL", "8D9885", "leafC"), ("ashade", "3F7A66", "teal"),
    ("apane", "63797A", "glazeL"), ("apaneD", "3A4A50", "navy"), ("apaneL", "869C9A", "glazeL"),
    ("ared", "A03A32", "red"), ("aredD", "6E2724", "darkred"), ("ahideT", "B98A55", "leatherL"), ("ahideC", "D5C3A0", "leatherL"), ("ahideR", "8C4038", "leather"), ("ahideG", "53614C", "leather"), ("ahideB", "6B4631", "leather"), ("ahideBD", "432B1F", "leather"), ("ahideN", "3F4859", "leather"), ("atire", "36353A", "ink"),
    ("apink", "E492B0", "pink"), ("apinkL", "F5C6D4", "pink"), ("amint", "8CCDB0", "mint"), ("alil", "AE93D0", "lilac"), ("asky", "84B9D6", "glazeL"), ("alemon", "F0CB57", "yellow"), ("aorange", "E38A3A", "orange"), ("ateddy", "B07F4C", "crust"), ("ateddyL", "DDB885", "tan"), ("apaper", "E6D9BE", "cream"), ("aface", "EFE8D6", "white"), ("amouse", "1D1D22", "ink")]})
tones.FINISHES.update({
    "worn": (tones.looks.Finish("blue_metal_plate", 6, .97, (.26, .52), .04, 1., "6B4A30", .35), (.42, .1, 5, -1, "8F6A3A")),        # yellow paint that lost its edges to rust
    "plates": (tones.looks.Finish("metal_plate_02", 5, .96, (.24, .5), .45, .8, "DAD5CA", .34), (.3, .07, 6, -1, "8A7C6C")),         # brushed steel with a few stains
    "wall": (tones.looks.Finish("concrete_floor_worn_001", 7, .9, (.6, .9), 0, .5, "DDD3C2", .5), (.34, .05, 6, .2, "9C8D78")),
    "desk": (tones.looks.Finish("dark_wood", 5, .9, (.24, .48), 0, .5, "BE8556", .42), None),
    "hide": (tones.looks.Finish("brown_leather", 3, .93, (.35, .68), 0, .55, "C09A70", .5), (.3, .08, 5, -1, "5A3A26")),
    "hull": (tones.looks.Finish("metal_plate_02", 7, .97, (.28, .5), .25, .5, "F2EBDD", .3), (.22, .05, 7, -1, "9A8A74"))})
tones.add()
