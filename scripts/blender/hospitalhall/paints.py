"""Colours only the hospital hall uses. They are added to the town's tables when it is built or baked."""
import looks
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("hhwhite", "F0E6DB", "white"), ("hhcream", "DCCDC0", "cream"), ("hhcreamD", "B3A398", "tan"),
    ("hhteal", "2F8084", "teal"), ("hhtealD", "1E5A62", "darkgreen"), ("hhtealL", "4C9C9C", "teal"), ("hhmint", "8FBDB8", "glazeL"), ("hhmintD", "6A9A98", "glazeL"),
    ("hhorange", "FB7A10", "orange"), ("hhorangeD", "C4570E", "orange"), ("hhsteel", "B0A7A2", "steel"), ("hhsteelD", "7C7472", "gunmetal"),
    ("hhred", "DC1D18", "red"), ("hhredD", "971312", "darkred"), ("hhpane", "28303D", "ink"), ("hhpaneL", "56667C", "gunmetal"), ("hhpaneM", "3C4858", "gunmetal"), ("hhblack", "2A2A31", "ink"), ("hhdark", "474650", "charcoal"),
    ("hhyellow", "FFBE1A", "yellow"), ("hhplast", "EFB47E", "tan"), ("hhplastL", "F8CB9C", "cream"), ("hhplastD", "B9774A", "crust"),
    ("hhwood", "A9562A", "woodM"), ("hhwoodD", "6E3418", "woodD"), ("hhwoodL", "C87440", "woodL"), ("hhgold", "E3A03A", "brass"),
    ("hhleaf", "5CB02A", "leafB"), ("hhleafL", "86CF3A", "lettuce"), ("hhleafD", "3B8424", "leafA"), ("hhsoil", "4A3022", "soil"),
    ("hhblue", "3A7DE0", "blue"), ("hhblueD", "2A5FB8", "blue"), ("hhlinen", "F3EFEC", "white")]})
tones.FINISHES.update({                                       # a clean house: gloss paint, wiped seats and brushed steel, little wear
    "hhgloss": (looks.Finish("blue_metal_plate", 7, .985, (.2, .42), .02, .14, "EFE6DA", .16), None),
    "hhseat": (looks.Finish("leather_white", 2.6, .985, (.3, .52), 0, .12, "8CCBC6", .3), None),
    "hhbrush": (looks.Finish("metal_plate_02", 9, .98, (.2, .36), .35, .16, "F4EEE8", .1), None)})
tones.add()
