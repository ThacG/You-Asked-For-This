"""Colours only the castle uses. They are added to the town's tables when it is built or baked."""
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("kstone", "A39E95", "stone"), ("kstoneB", "938E86", "stone"), ("kstoneC", "B3ADA1", "stone"), ("kmortar", "6E6961", "stoneD"),
    ("kslate", "59637F", "stoneD"), ("kslateD", "454D66", "stoneD"), ("kslateL", "68728E", "stoneD"),
    ("kwood", "8F5C33", "woodM"), ("kwoodD", "5E3A22", "woodD"), ("kwoodL", "B57C45", "woodL"),
    ("kred", "BE2C24", "red"), ("kgold", "E9AE2C", "yellow"), ("kiron", "45464C", "charcoal"), ("kironL", "77797F", "gunmetal"),
    ("kblue", "2F57A0", "blue"), ("kstraw", "E6B440", "crust"), ("kburlap", "BE9258", "tan"), ("ksoot", "2C2624", "ink"), ("kfire", "D8642A", "orange")]})
tones.add()
