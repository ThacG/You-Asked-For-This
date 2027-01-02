"""Colours and finishes only the theme park uses, added to the tables of the town when models are built or baked."""
import cruisepaint  # noqa: F401
import tones

F = tones.looks.Finish
tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("prd", "A8362C", "red"), ("prdD", "762620", "darkred"), ("prdL", "C04A3C", "red"), ("pcr", "E6D3AA", "cream"), ("pcrD", "C9B288", "tan"), ("pcrL", "F2E5C6", "cream"),
    ("pte", "4A7168", "darkgreen"), ("pteD", "33524B", "darkgreen"), ("pteL", "6A9388", "green"), ("pye", "DDA136", "yellow"), ("pyeD", "AE7822", "crust"), ("pyeL", "ECBB58", "yellow"),
    ("pbl", "3B7BA2", "blue"), ("pblD", "28566F", "navy"), ("pblL", "5F9CBE", "blue"), ("pgn", "58914C", "green"), ("pgnD", "3D6836", "darkgreen"), ("pgnL", "7CB06C", "green"),
    ("pvi", "84589F", "violet"), ("pviD", "5C3C72", "violet"), ("pviL", "A57EBC", "lilac"), ("por", "D9722F", "orange"), ("porD", "A65221", "crust"), ("porL", "E9924F", "orange"),
    ("pwh", "ECD1AE", "cream"), ("pwhD", "C6A47E", "tan"), ("pwhL", "F6E3C8", "white"), ("pwd", "8C6443", "woodM"), ("pwdB", "7D5839", "woodM"), ("pwdC", "9B7250", "woodL"), ("pwdD", "553B28", "woodD"), ("pwdL", "B98C60", "woodL"),
    ("pgw", "84725F", "woodM"), ("pgwB", "776653", "woodM"), ("pgwC", "93806B", "woodL"), ("pgwD", "4E4238", "woodD"), ("psl", "85807A", "steel"), ("pslD", "57534F", "gunmetal"), ("pslL", "AFAAA2", "steel"),
    ("pir", "4B4743", "charcoal"), ("pirD", "34312F", "ink"), ("pirL", "6A6560", "gunmetal"), ("prb", "353130", "ink"), ("prbD", "262322", "ink"), ("prbL", "4A4543", "charcoal"),
    ("pbk", "9A4836", "brick"), ("pcc", "9B9285", "stone"), ("pccD", "756D62", "stoneD"), ("pccL", "B5AC9E", "stone"), ("pro", "7F7C76", "stone"), ("proB", "726F69", "stone"), ("proC", "8E8A83", "stone"), ("proD", "55524D", "stoneD"),
    ("pdk", "3A3633", "charcoal"), ("pvl", "5B3F6C", "violet"), ("pbs", "6F4A32", "bark"), ("pbsD", "50341F", "woodD"), ("pbsL", "875D40", "bark"), ("pen", "D9AC72", "woodL"), ("penD", "B07F49", "woodL"), ("penX", "8A5C32", "woodM"),
    ("paq", "4F8C88", "teal"), ("paqD", "37696A", "teal"), ("pti", "D7D6CE", "steel"), ("pfu", "B97A4A", "crust"), ("pfuL", "D7A06C", "tan"), ("pfuD", "8E5833", "crust")]})
tones.FINISHES.update({
    "pcoat": (F("blue_metal_plate", 6, .965, (.28, .54), .02, .6, "8A7B6C", .38), (.24, .15, 5, -1, None)),            # enamel on iron, chipped down to dull steel
    "pchip": (F("blue_metal_plate", 4.5, .95, (.24, .5), .02, 1.0, "6B5A4C", .42), (.2, .04, 5, -1, None)),               # the same on bumper cars: chipped all over
    "pthin": (F("blue_metal_plate", 5, .985, (.3, .54), .02, 0, "", .16), None),                                        # the same for thin things: even
    "pboard": (F("wood_peeling_paint_weathered", 5.5, .95, (.34, .66), 0, .7, "B98E62", .42), (.22, .1, 5, -1, None)),  # painted boards, bare wood at the edges
    "pwhite": (F("rough_wood", 4.6, .955, (.42, .72), 0, .6, "A97F52", .45, True), (.26, .22, 5, -1, None)),            # white timber: the photo of peeling paint turns it grey
    "ptin": (F("box_profile_metal_sheet", 5, .97, (.3, .56), .05, .45, "9A6A4C", .3), (.26, .16, 4.5, -1, "9C6B4A")),     # roofs of tin
    "ptimber": (F("rough_wood", 4.8, .93, (.55, .86), 0, .5, "D2A676", .7, True), (.3, .05, 5, -1, None)),
    "pdeck": (F("weathered_planks", 6, .9, (.55, .86), 0, .4, "C9A47C", .6), None),
    "psteel": (F("metal_plate_02", 4, .95, (.2, .46), .5, .5, "DDD7CC", .28), (.16, .12, 5, -1, "8A5C3C")),
    "piron": (F("metal_plate_02", 4, .965, (.36, .6), .3, .4, "9C9488", .3), (.18, .14, 5, -1, "8A5230")),
    "prubber": (F("leather_white", 3, .95, (.5, .78), 0, .5, "77706A", .32), (.2, 0, 5, -1, None)),              # rubber that has been bumped for years
    "pbrick": (F("red_brick", 6.6, .66, (.66, .94), 0, .3, "D09A7C", .8, True), None),
    "pconc": (F("concrete_wall_008", 6, .9, (.66, .93), 0, .5, "CFC6B6", .5), (.34, .08, 4.6, .3, "7F8450")),
    "prock": (F("rock_face_03", 7, .92, (.62, .92), 0, .55, "B9B2A6", .66), (.4, .06, 4.4, .3, "7E8448")),
    "pbarky": (F("pine_bark", 4.2, .84, (.66, .94), 0, .3, "B58A62", .9, True), None),
    "pcut": (F("rough_wood", 4.4, .95, (.5, .8), 0, .3, "F0CF9C", .4), None),
    "phide": (F("brown_leather", 2.4, .955, (.3, .56), 0, .5, "C97A62", .4), (.28, .08, 5, -1, None)),                   # red leather seats
    "pplush": (F("curly_teddy_natural", 1.6, .955, (.72, .95), 0, 0, "", .55), None),
    "pglaze": (F("white_plaster_02", 5, .985, (.1, .28), 0, .4, "8D6A4A", .1), (.2, .05, 5, -1, None)),             # china, glazed, with a few hairline cracks
    "pgloss": (F("leather_white", 3, .99, (.1, .26), 0, .2, "FFFFFF", .08), None)})
tones.add()
