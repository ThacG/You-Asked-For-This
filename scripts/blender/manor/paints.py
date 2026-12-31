"""Colours and finishes only the mansion hall uses: warm walnut, old gold, purple velvet, carved stone, plate armour."""
import tones
import looks

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("mnwood", "7E4328", "woodM"), ("mnwoodD", "49261A", "woodD"), ("mnwoodL", "A35F34", "woodL"),
    ("mngold", "D29A38", "brass"), ("mngoldD", "8E6226", "brass"), ("mngoldL", "F1C45C", "brass"),
    ("mnplum", "762C7C", "lilac"), ("mnplumD", "4D1C58", "lilac"), ("mnplumL", "96429A", "lilac"),
    ("mnstone", "C3B09A", "tan"), ("mnstoneD", "8F8072", "stone"), ("mnstoneL", "DDCEB8", "cream"),
    ("mnsteel", "8C847C", "steel"), ("mnsteelD", "57504C", "gunmetal"),
    ("mncream", "F0E2BC", "cream"), ("mnwhite", "EEEAE4", "white"), ("mnblack", "241E26", "ink"), ("mnfire", "2E1C1A", "charcoal"),
    ("mnpink", "EE4F9E", "pink"), ("mnpinkL", "FF8FC4", "pink"), ("mnflower", "B650AE", "lilac"), ("mnflowerL", "D783CC", "pink"),
    ("mnleaf", "4E8030", "leafA"), ("mnleafD", "335C24", "leafC"),
    ("mnskin", "E9AC86", "tan"), ("mnskinD", "C98466", "tan"), ("mnhair", "D8D4D0", "white"), ("mncoat", "8C2634", "darkred"),
    ("mncanvas", "4A3326", "woodD"), ("mnmirror", "AFC0D8", "glazeL"), ("mnmirrorL", "E8F0FA", "white"),
    ("mnnight", "34286A", "navy"), ("mnnightM", "5A45A0", "lilac"), ("mnnightL", "8A72C8", "lilac"), ("mnmoon", "F6F0D8", "white"),
    ("mnarm", "7E7068", "gunmetal"), ("mnarmD", "4A403C", "charcoal"), ("mnrose", "E07C6C", "pink"), ("mnback", "6A4630", "woodD"),
    ("mngem", "A45ADC", "lilac")]})
tones.FINISHES.update({
    "mnbrass": (looks.Finish("metal_plate_02", 4, .97, (.24, .5), .7, .55, "6B4A1E", .3), (.3, .08, 4, -1, "7E5E28")),
    "mnwalnut": (looks.Finish("dark_wood", 5, .86, (.26, .5), 0, .45, "C08854", .42), None)})
tones.add()
