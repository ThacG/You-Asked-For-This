"""Colours and finishes only the jungle uses, added to the tables of the town when models are built or baked."""
import moonpaint  # noqa: F401
import tones

F = tones.looks.Finish
tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("jst", "A0845C", "stone"), ("jstB", "927752", "stone"), ("jstC", "AE9268", "stone"), ("jstD", "5E4C38", "stoneD"), ("jstL", "C2A67A", "tan"), ("jstR", "A5694A", "brick"), ("jstRD", "7C4B36", "brick"), ("jstRL", "B87F58", "brick"),
    ("jcl", "947A5C", "stone"), ("jclB", "866C50", "stone"), ("jclD", "5A4836", "stoneD"), ("jclL", "A68C6C", "stone"), ("jdark", "2B241D", "ink"),
    ("jface", "C0A06C", "tan"), ("jfaceD", "5F4C3A", "woodD"), ("jfaceL", "D2B684", "tan"), ("jnose", "3B332C", "ink"), ("jtooth", "D9C79C", "cream"),
    ("jmoss", "84901F", "moss"), ("jmossL", "95A332", "lettuce"), ("jmossD", "59681C", "leafC"),
    ("jlf", "628A22", "leafA"), ("jlfL", "90A930", "lettuce"), ("jlfD", "476C1E", "leafC"), ("jlfY", "8DB63C", "lettuce"), ("jlfR", "8E4A34", "brick"), ("jlfK", "32561C", "leafC"),
    ("jcan", "527220", "leafA"), ("jcanL", "728C2A", "lettuce"), ("jcanD", "38541A", "leafC"),
    ("jbk", "98693F", "bark"), ("jbkL", "AF8350", "bark"), ("jbkD", "6B472B", "bark"), ("jvine", "75703A", "bark"), ("jvineL", "8C8644", "bark"),
    ("jwd", "7F5638", "woodM"), ("jwdB", "8F6443", "woodM"), ("jwdD", "573924", "woodD"), ("jwdL", "B98A57", "woodL"), ("jin", "6B472D", "woodD"), ("jinD", "4A3020", "woodD"),
    ("jrope", "C0924B", "tan"), ("jropeD", "95692F", "crust"),
    ("jpink", "A23C60", "pink"), ("jpinkD", "7E2A4A", "pink"), ("jlime", "A3B32E", "lettuce"), ("jlimeD", "84942A", "leafA"), ("jgum", "B23A52", "red"), ("jgumD", "6C1E33", "darkred"), ("jtongue", "D9607E", "pink"),
    ("jban", "F0B822", "yellow"), ("jbanD", "C98F1C", "crust"), ("jbud", "7E2B48", "pink"), ("jred", "D8452C", "red"), ("jredL", "EE7A42", "orange"), ("jorch", "B548C0", "pink"), ("jorchL", "DF8BE2", "pink"),
    ("jgold", "CF9122", "gold"), ("jgoldL", "E9B848", "gold"), ("jgoldD", "7E5416", "crust"), ("jgoldM", "8C5F1E", "crust"),
    ("jol", "77713F", "leafC"), ("jolD", "565230", "leafC"), ("jolL", "8C8650", "moss"), ("jseat", "8C4B2E", "leather"), ("jseatD", "63331F", "leather"), ("jtire", "453D36", "ink"), ("jiron", "4D443C", "charcoal"), ("jrust", "8A5433", "crust"), ("jpane", "8E9C80", "glazeL"), ("jpaneD", "5D6B58", "glazeL"),
    ("jhamR", "B94A30", "red"), ("jhamY", "D3AA6B", "tan"), ("jmach", "A83A26", "red"), ("jmachD", "70251A", "darkred"), ("jchr", "A9A49B", "steel"), ("jcup", "E8D3A4", "cream"), ("jcof", "40271A", "coffee"),
    ("jfur", "9B7F58", "fur"), ("jfurL", "D9C59A", "cream"), ("jfurD", "66503A", "furD"), ("jfurM", "836849", "fur"),
    ("jpar", "D22F26", "red"), ("jparD", "A32020", "darkred"), ("jparY", "F2B72B", "yellow"), ("jparB", "2C67B8", "blue"), ("jparG", "3F9A4A", "green"), ("jparW", "F2E9D8", "white"), ("jbeak", "33302E", "ink"), ("jbeakL", "E6D6B4", "cream"), ("jtie", "2C4F96", "blue"), ("jtieL", "F2C23A", "yellow"), ("jeye", "1C1814", "ink"),
    ("jmint", "65F5BE", "mint")]})
tones.FINISHES.update({
    "jstone": (F("rock_face_03", 6, .93, (.62, .93), 0, .6, "C9B998", .5), (.5, .07, 4.4, .34, "7B8235")),              # cut stone with moss stains
    "jslab": (F("sandstone_cracks", 7, .95, (.6, .9), 0, .6, "D2C19D", .4), (.42, .05, 5, .3, None)),
    "jcliff": (F("rock_face_03", 8, .93, (.6, .92), 0, .6, "BBAE9A", .6), (.45, .05, 5.5, .35, "6F7434")),
    "jfacing": (F("sandstone_cracks", 9, .96, (.6, .88), 0, .45, "D8C59C", .34), (.45, .07, 4.8, .3, "8A7B45")),
    "jbark": (F("bark_brown_02", 5, .86, (.62, .92), 0, .4, "C79D69", .9, True), (.2, .0, 6, -1, "7C8236")),
    "jlog": (F("rough_wood", 5, .92, (.55, .88), 0, .5, "D6A264", .8, True), (.3, .03, 6, -1, None)),
    "jplank": (F("rough_wood", 4.4, .93, (.55, .86), 0, .55, "C99C68", .75, True), (.35, .05, 5, -1, "6B6232")),
    "jmossy": (F("curly_teddy_natural", 2.4, .93, (.75, .97), 0, 0, "", .85), None),
    "jwaxy": (F("leather_white", 2.6, .99, (.22, .46), 0, .5, "B9D06A", .22), (.0, .0, 5, -1, None)),                   # light along every rib
    "jcanopy": (F("leather_white", 2.6, .99, (.45, .7), 0, .4, "B4CC55", .22), (.0, .0, 5, -1, None)),
    "jcord": (F("thatch_roof_angled", .9, .9, (.6, .9), 0, .35, "E4BE7A", .8, True), None),
    "jsmooth": (F("leather_white", 2, .99, (.3, .52), 0, .15, "F2E8D0", .15), None),
    "jskin": (F("leather_white", 2.4, .99, (.24, .46), 0, .4, "D6DE74", .3), (.3, .22, 5, -1, None)),                   # the snapping plant, with freckles
    "jgilt": (F("metal_plate_02", 4, .96, (.2, .42), .55, .6, "FFE08A", .25), (.5, .08, 5, -1, None)),
    "jpainted": (F("blue_metal_plate", 5, .96, (.42, .72), .02, .9, "86502F", .45), (.5, .2, 5, -1, "8A5A33")),
    "jrusty": (F("rusty_painted_metal", 4, .8, (.55, .85), .15, .4, "6B4029", .5), None),
    "jfurry": (F("curly_teddy_natural", 2.6, .96, (.7, .95), 0, 0, "", .6), None),
    "jhide": (F("leather_white", 2.6, .94, (.45, .72), 0, .6, "C98A5E", .5), (.35, .05, 5, -1, None)),
    "jcloth": (F("hessian_230", 2.2, .97, (.65, .92), 0, .3, "F0DDB0", .5), None),
    "jplume": (F("thatch_roof_angled", 1.5, .98, (.45, .7), 0, .3, "FFE0A0", .25, True), None)})
tones.add()
