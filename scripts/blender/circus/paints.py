"""Colours only the fair uses. They are added to the town's tables when it is built or baked."""
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("fred", "B52F29", "red"), ("fredD", "84211F", "darkred"), ("fcream", "E8D3A8", "cream"), ("fcreamD", "CBAF83", "cream"),
    ("fblue", "33559A", "blue"), ("fblueD", "263C70", "navy"), ("fgold", "E3A52E", "yellow"), ("fgoldL", "F6CB5A", "yellow"),
    ("fwood", "8B5A33", "woodM"), ("fwoodD", "57361F", "woodD"), ("fwoodL", "BC8450", "woodL"), ("fgreen", "4A7A40", "leafA"), ("fgreenD", "2F572D", "leafC"),
    ("firon", "3C3D45", "charcoal"), ("fpink", "E67F9C", "pink"), ("fpinkL", "F7B5C6", "pink"), ("fwhite", "F4EFE4", "white"),
    ("fmirror", "B8CCE8", "glazeL"), ("fmirrorB", "5F87CC", "glazeL"), ("fmirrorV", "9C7CCB", "lilac"), ("fpop", "F6DA78", "cream"),
    ("fbrown", "B0722F", "crust"), ("fblack", "28262C", "ink"), ("fyellow", "F2B820", "yellow"), ("fpatch", "4A6390", "navy"), ("ftan", "C69D66", "tan"), ("fglass", "5C7890", "glazeL")]})
tones.add()
