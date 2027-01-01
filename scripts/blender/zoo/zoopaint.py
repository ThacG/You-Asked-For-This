"""Colours and finishes only the zoo uses, added to the tables of the town when models are built or baked."""
import junglepaint  # noqa: F401
import poolpaint  # noqa: F401
import tones

F = tones.looks.Finish
tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("zgr", "4C7459", "darkgreen"), ("zgrD", "35533F", "darkgreen"), ("zgrL", "6B9678", "green"), ("zcop", "6FA78C", "green"), ("zcopD", "5B8F77", "green"), ("zcopL", "86B89E", "mint"),
    ("zst", "AC9C86", "stone"), ("zstB", "9F8F7A", "stone"), ("zstC", "B9AA94", "stone"), ("zstD", "75695A", "stoneD"), ("zstL", "C9BBA6", "tan"),
    ("zel", "B39C80", "stone"), ("zelD", "937C62", "stone"), ("zelL", "CDB596", "stone"), ("zelM", "5B3A34", "woodD"), ("zmoss", "7F8C3A", "moss"), ("zmossL", "96A24A", "lettuce"), ("zmossD", "5F6C2C", "leafC"),
    ("zwd", "966B47", "woodM"), ("zwdB", "87603F", "woodM"), ("zwdC", "A67A53", "woodL"), ("zwdD", "5F422C", "woodD"), ("zwdL", "C79B66", "woodL"), ("zseat", "C98A48", "woodL"), ("zseatB", "BA7B3D", "woodL"),
    ("zth", "C39A58", "tan"), ("zthB", "B48A4A", "tan"), ("zthD", "7E5D33", "crust"), ("zthL", "D6B272", "tan"), ("zstraw", "D8AE55", "straw"), ("zstrawL", "E8C878", "straw"), ("zstrawD", "B08838", "crust"),
    ("zhip", "A8786C", "stone"), ("zhipD", "785650", "stoneD"), ("zhip2", "B88573", "stone"), ("zhip3", "C8917A", "tan"), ("zhipB", "DA9E83", "tan"), ("zmouth", "B24E52", "red"), ("zmouthD", "8A363C", "darkred"), ("ztongue", "E88A8A", "pink"), ("ztooth", "F2E6C8", "cream"),
    ("zgir", "E4B269", "tan"), ("zgirL", "F0D3A0", "cream"), ("zgirP", "AE6A31", "crust"), ("zgirM", "70422A", "woodD"), ("zhoof", "453630", "ink"),
    ("zfl", "F38C84", "pink"), ("zflL", "F9B3A6", "pink"), ("zflD", "E4706A", "pink"), ("zflR", "CF4F57", "red"), ("zflE", "E2524C", "red"), ("zbeak", "F5E4D6", "cream"), ("zink", "2C2624", "ink"), ("zwhite", "FFFDF6", "white"), ("ziris", "6B4327", "woodD"),
    ("zmk", "C69A68", "tan"), ("zmkL", "E6CEA4", "cream"), ("zmkD", "A07549", "crust"), ("zmkE", "4A362C", "woodD"),
    ("zli", "D9A55E", "tan"), ("zliL", "EBCF9C", "cream"), ("zliD", "B98343", "crust"), ("zma", "8C5430", "woodM"), ("zmaD", "6A3C22", "woodD"), ("zmaL", "A86A3C", "woodM"), ("zpad", "6E4A3C", "woodD"), ("znose", "4A3230", "ink"),
    ("zro", "9B9285", "stone"), ("zroB", "8D8478", "stone"), ("zroC", "AAA193", "stone"), ("zroD", "4C443B", "stoneD"), ("zlich", "B58A3E", "crust"),
    ("zsa", "D2A467", "tan"), ("zsaL", "DEB47C", "tan"), ("zsaD", "B58750", "crust"), ("zhole", "3D2C1E", "ink"), ("zpeb", "B5A692", "stone"),
    ("zice", "A4C6DF", "glazeL"), ("ziceD", "84AFCF", "glazeL"), ("ziceL", "C0DAEB", "glazeL"), ("zcave", "4F7390", "navy"), ("zsnow", "F3F8FC", "white"), ("zslide", "62B8E4", "glazeL"), ("zslideL", "8ACDEE", "glazeL"),
    ("zred", "A83A30", "red"), ("zredD", "7C2822", "darkred"), ("zredL", "BE4E40", "red"), ("zblk", "4A4440", "charcoal"), ("zblkD", "332F2D", "ink"), ("zgun", "6E665F", "gunmetal"), ("zbra", "CF9F43", "brass"), ("zbraD", "9C7430", "brass"), ("zroof", "5C5650", "charcoal"),
    ("zye", "E3A82A", "yellow"), ("zyeD", "B5801C", "crust"), ("zzinc", "9B9C9A", "steel"), ("zzincD", "7B7C7B", "gunmetal"), ("zzincL", "B6B7B5", "steel"),
    ("zban", "F3C52E", "yellow"), ("zbanD", "C4922A", "crust"), ("zapp", "C93A30", "red"), ("zora", "F09A2C", "orange"), ("zgrape", "5F3A6E", "violet"), ("zgrapeL", "7A5088", "violet"), ("zfish", "86A9BE", "glazeL"), ("zfishL", "D5E0E2", "white"), ("zfishD", "54788F", "navy"),
    ("zlf", "6E9434", "leafA"), ("zlfL", "93B548", "lettuce"), ("zlfD", "4C7028", "leafC"), ("zpaneB", "9FB3BD", "glazeL"), ("zpaneD", "7C929E", "glazeL"), ("zgreen", "4F7E3A", "leafA"), ("zgreenD", "35592C", "leafC"), ("zgreenL", "7FA648", "lettuce"), ("ztrunk", "7E563D", "woodD"), ("ztrunkL", "9A6E4E", "woodM"), ("zsoil", "5E442E", "soil"), ("zcream", "F0E2C4", "cream"), ("zflowR", "D9503F", "red"), ("zflowO", "EE8E3A", "orange"), ("ztyre", "3F3B3A", "ink"), ("ztyreL", "56514E", "ink"), ("zrope", "B98E56", "tan"), ("zballast", "8B8176", "stone")]})
tones.FINISHES.update({
    "ziron": (F("metal_plate_02", 5, .975, (.36, .6), .05, 0, "", .2), None),                                                       # thin painted bars: even, nothing rubbed off
    "zpaint": (F("blue_metal_plate", 5, .97, (.34, .62), .02, .42, "9C8A66", .38), (.2, .16, 5, -1, None)),                        # paint on larger iron and wood
    "zstone": (F("rock_face_03", 6, .94, (.64, .93), 0, .5, "D3C8B5", .5), (.42, .06, 4.4, .3, "8A8C4E")),
    "zcarve": (F("rock_face_03", 4.5, .95, (.62, .92), 0, .55, "CFC4B4", .42), (.34, .1, 4.2, .2, "8C8A58")),                       # the elephants, with a little lichen
    "zhide": (F("leather_white", 3.4, .95, (.38, .66), 0, .35, "D8A79A", .5), (.2, .16, 4.5, -1, None)),
    "zskin": (F("leather_white", 2.6, .985, (.42, .68), 0, .15, "F2D8B8", .2), None),
    "zwet": (F("leather_white", 2.4, .985, (.16, .34), 0, .2, "FFD5D0", .2), None),
    "zfur": (F("curly_teddy_natural", 2.6, .965, (.7, .95), 0, 0, "", .5), None),
    "zhair": (F("thatch_roof_angled", 1.7, .95, (.55, .85), 0, .3, "C98A58", .6, True), None),
    "zthatch": (F("thatch_roof_angled", 3.4, .93, (.62, .94), 0, .3, "E9CC8E", .85, True), None),
    "zlog": (F("rough_wood", 4.6, .93, (.55, .86), 0, .5, "CDA070", .72, True), (.32, .05, 5, -1, None)),
    "zsandy": (F("coast_sand_01", 5, .95, (.75, .97), 0, .3, "EBC997", .7), (.3, .07, 5, .12, None)),
    "zicy": (F("rock_face_03", 7, .96, (.12, .34), 0, .55, "E6F3FB", .4), (.22, .0, 5, .25, None)),
    "zsnowy": (F("white_plaster_02", 4, .985, (.5, .78), 0, 0, "", .5), None),
    "zzincy": (F("metal_plate_02", 3.2, .95, (.26, .5), .45, .4, "D6D6D2", .32), (.3, .16, 4.5, -1, "9A6B45")),
    "zleafy": (F("leaves_forest_ground", 4.2, .86, (.5, .85), 0, .3, "B9D06A", .75), None),
    "zglossy": (F("leather_white", 3, .985, (.12, .3), 0, .25, "FFF4E0", .1), None)})
tones.add()
