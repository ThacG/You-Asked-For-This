"""Colours only the station hall uses. They are added to the town's tables when it is built or baked."""
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("shmetal", "9C93AE", "steel"), ("shmetalL", "C4BCD0", "steel"), ("shmetalD", "5F5874", "gunmetal"), ("shdeep", "3A3550", "charcoal"),
    ("shwhite", "E9E2E0", "white"), ("shwhiteD", "C6BCC4", "cream"), ("shorange", "F27F14", "orange"), ("shorangeD", "B8560C", "orange"),
    ("shgold", "EE9C12", "yellow"), ("shgoldD", "B06608", "crust"), ("shteal", "1C6E62", "teal"), ("shtealD", "124840", "darkgreen"),
    ("shnavy", "1A2160", "navy"), ("shsky", "121845", "navy"), ("shsky2", "231F66", "navy"), ("shsky3", "3A2580", "violet"),
    ("shneb", "7A3EC0", "violet"), ("shnebP", "C455C8", "pink"), ("shblue", "2A48C4", "blue"), ("shblueD", "1C2F86", "navy"),
    ("shlet", "7FBF22", "lettuce"), ("shletL", "BCE83C", "lettuce"), ("shrope", "BE7F24", "crust"), ("shink", "232033", "ink"),
    ("shplum", "7D6690", "lilac")]})


def mix(a, b, t):
    return "".join("%02X" % round(int(a[i:i + 2], 16) * (1 - t) + int(b[i:i + 2], 16) * t) for i in (0, 2, 4))


# The planet behind the glass: five bands, each from the violet shadow to the light. Its ring and the rocks.
for band, colour in enumerate(("FFB48C", "F78F78", "FFA684", "E87F7C", "FF9C80")):
    for level in range(7):
        tones.WANTED[f"shpl{band}{level}"] = (mix("4A2F8C", colour, (0, .3, .55, .75, .9, 1, 1)[level]) if level < 6 else mix(colour, "FFE6C8", .35), "white")
tones.WANTED.update({"shring0": ("F9A6A0", "white"), "shring1": ("B86AA8", "white"), "shring2": ("FFC4B0", "white"),
                     "shrock0": ("B9AEDA", "white"), "shrock1": ("8478B4", "white"), "shrock2": ("4E4684", "white")})
tones.add()
