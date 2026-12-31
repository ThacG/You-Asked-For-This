"""Colours only the prison hall uses. They are added to the town's tables when it is built or baked."""
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("pstone", "C6BBB3", "stone"), ("pstoneL", "DCD3CA", "stone"), ("pstoneD", "978C90", "stoneD"), ("pdark", "666372", "gunmetal"), ("pdarkD", "454351", "charcoal"),
    ("porange", "F0741A", "orange"), ("porangeD", "BF520F", "orange"), ("pyellow", "FFC11E", "yellow"), ("pred", "D62A20", "red"), ("predD", "8F1B18", "darkred"),
    ("pwhite", "EDE8DE", "ceramic"), ("pcream", "E6D3AE", "cream"), ("ptile", "B7AEA2", "tan"), ("pblack", "22222A", "ink"),
    ("pbear", "B5732F", "crust"), ("pbearL", "E8B572", "tan"), ("pleaf", "6FB338", "leafB"), ("pleafD", "418032", "leafA"), ("pblue", "3E86D8", "blue")]})
tones.add()
