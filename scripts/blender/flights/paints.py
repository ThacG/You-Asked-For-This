"""Colours and finishes of the straight flights. Each place keeps the tones of its own set, so a flight stands beside those models as one of them."""
import looks
import tones

F = looks.Finish
tones.WANTED.update({name: (colour, like) for name, colour, like in [
    # school: indigo, cream tiles, gold rails
    ("fsnavy", "322F74", "navy"), ("fsnavyD", "201D4E", "navy"), ("fsnavyL", "46439A", "navy"), ("fscream", "E6D2BE", "cream"), ("fscreamL", "EEDDCB", "cream"), ("fscreamD", "C3AB96", "tan"),
    ("fscreamM", "D8C1AB", "cream"), ("fsyellow", "F2B21E", "yellow"), ("fsgold", "E8A826", "brass"), ("fsgoldL", "FFCC48", "brass"),
    # hospital: white, teal, mint, one orange line, brushed steel
    ("fhwhite", "F0E6DB", "white"), ("fhcream", "DCCDC0", "cream"), ("fhteal", "2F8084", "teal"), ("fhtealD", "1E5A62", "darkgreen"), ("fhtealL", "4C9C9C", "teal"), ("fhmint", "8FBDB8", "glazeL"),
    ("fhorange", "FB7A10", "orange"), ("fhsteel", "B0A7A2", "steel"), ("fhsteelD", "7C7472", "gunmetal"),
    # prison: concrete, dark paint, yellow pipes, orange band
    ("fpstone", "AFA5A5", "stone"), ("fpstoneL", "C6BCB8", "stone"), ("fpstoneD", "82787F", "stoneD"), ("fpstoneM", "9C9296", "stone"), ("fpdark", "666372", "gunmetal"), ("fpdarkD", "454351", "charcoal"),
    ("fporange", "F0741A", "orange"), ("fpyellow", "FFC11E", "yellow"),
    # mansion: walnut, old gold, purple velvet
    ("fmwood", "7E4328", "woodM"), ("fmwoodD", "49261A", "woodD"), ("fmwoodL", "A35F34", "woodL"), ("fmgold", "D29A38", "brass"), ("fmgoldD", "8E6226", "brass"), ("fmgoldL", "F1C45C", "brass"),
    ("fmplum", "762C7C", "lilac"), ("fmplumD", "4D1C58", "lilac"), ("fmplumL", "96429A", "lilac"),
    # station: lilac metal, orange treads, gold
    ("ftmetal", "9C93AE", "steel"), ("ftmetalL", "C4BCD0", "steel"), ("ftmetalD", "5F5874", "gunmetal"), ("ftdeep", "3A3550", "charcoal"), ("ftwhite", "E9E2E0", "white"), ("ftorange", "F27F14", "orange"),
    ("ftorangeD", "B8560C", "orange"), ("ftgold", "EE9C12", "yellow"), ("ftgoldD", "B06608", "crust"),
    # hotel: cracked marble, sand stone, worn red carpet, aged brass, walnut
    ("fomarble", "CDBDA8", "cream"), ("fomarbleD", "A99B8C", "stone"), ("fosand", "B9A27E", "tan"), ("fored", "A32C34", "red"), ("foredD", "6C1C26", "darkred"), ("foredW", "8A2A30", "darkred"),
    ("fobrass", "B98C42", "brass"), ("fobrassD", "7C5A28", "brass"), ("fobrassL", "E0B660", "brass"), ("fowal", "6E3A26", "woodM"), ("fowalD", "43221A", "woodD"), ("foteal", "2E6458", "teal"),
    # museum: white marble, deep red, polished gold
    ("fuwhite", "E6DACC", "cream"), ("fuwhiteD", "CDBFB0", "tan"), ("fugrey", "B7AAA0", "stone"), ("fured", "9C1F26", "red"), ("furedD", "6E151C", "darkred"), ("fugold", "D9A13C", "brass"), ("fugoldD", "9A6A2A", "brass"), ("fugoldL", "F3C865", "brass")]})
tones.FINISHES.update({
    "flgloss": (F("leather_white", 3, .98, (.22, .44), 0, .12, "F1EDE5", .15), None),
    "flbrass": (F("metal_plate_02", 4, .97, (.24, .5), .68, .5, "7A5420", .3), (.26, .07, 4, -1, "7E5E28")),
    "flwalnut": (F("dark_wood", 5, .86, (.26, .5), 0, .45, "C08854", .42), None),
    "flmarble": (F("sandstone_cracks", 9, .97, (.16, .36), 0, .35, "F4EEE2", .14), (.42, .02, 3.2, .34, "B4A595")),
    "flpolish": (F("sandstone_cracks", 9, .98, (.14, .32), 0, .25, "FFF8EC", .1), (.2, .01, 5, .2, None)),
    "flvelvet": (F("velour_velvet", 3, .94, (.56, .86), 0, 0, "", .5), None),
    "flbrush": (F("metal_plate_02", 9, .98, (.2, .36), .35, .16, "F4EEE8", .1), None)})
tones.add()
