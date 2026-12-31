"""Colours and the two finishes only the arctic uses (snow, ice). Added to the town's tables when it is built or baked."""
import looks
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("asnow", "E6F0FC", "snow"), ("asnowB", "CFE2F6", "snow"), ("asnowS", "A9C4E2", "snow"), ("asnowW", "F1C98E", "snow"), ("asnowW2", "E5B06A", "snow"),
    ("aice", "8CC9EA", "glazeL"), ("aiceL", "C9EBFA", "glazeL"), ("aiceD", "3C86C4", "glazeL"), ("aiceX", "2F7AB8", "glazeL"),
    ("awood", "8A5A36", "woodM"), ("awoodD", "55341F", "woodD"), ("awoodL", "B47C4A", "woodL"), ("awoodW", "E0A45E", "woodL"), ("alog", "9C643A", "woodM"), ("aend", "D2A86E", "woodL"),
    ("ared", "B23A2E", "red"), ("aredD", "7C2A23", "darkred"), ("aorange", "E2691F", "orange"), ("aorangeD", "AE4A14", "orange"),
    ("awhite", "E4E2DC", "white"), ("agrey", "9CA2AA", "gunmetal"), ("airon", "3A3D44", "charcoal"), ("aironL", "777C86", "gunmetal"), ("asteel", "B4BAC2", "steel"),
    ("astone", "7B7B82", "stone"), ("astoneD", "55565E", "stoneD"), ("aconc", "9B9A96", "stone"), ("arock", "7E848E", "stone"), ("arockD", "5C616B", "stoneD"),
    ("apine", "2E6044", "leafC"), ("apineD", "1E4531", "darkgreen"), ("apineL", "43794A", "leafA"), ("abark", "5C3D28", "bark"),
    ("arope", "C4A474", "tan"), ("afur", "B9925F", "tan"), ("afurD", "8A6540", "woodM"), ("ablanket", "A5302A", "darkred"),
    ("akraft", "C29059", "tan"), ("akraftD", "A57445", "woodL"), ("aribR", "C4261F", "red"), ("aribG", "2C7A3E", "green"),
    ("agold", "E8B032", "gold"), ("ayellow", "E7A81C", "yellow"), ("abred", "CB2C24", "red"), ("arub", "2A2B30", "ink"),
    ("amam", "7C4B2D", "woodM"), ("amamD", "5A3420", "woodD"), ("amamL", "B28669", "skin"), ("aivory", "F2E6C8", "cream"), ("asoot", "211C1B", "ink"), ("aember", "8A3A1C", "brick"), ("awindow", "24405E", "ink"), ("amamP", "C98F7A", "skin")]})
tones.add()
looks.FINISH["snow"] = looks.Finish("snow_02", 11, .965, (.55, .82), 0, 0, "", .17)
looks.FINISH["ice"] = looks.Finish("snow_02", 9, .96, (.06, .24), 0, .85, "EFFAFF", .2)
looks.WEAR["ice"] = (.2, .0, 4.6, .3, None)          # thin cracks with a light rim and light along the edges
FAMILIES = ("snow", "ice")
