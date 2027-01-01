"""Colours only the sea floor uses. They are added to the town's tables when models are built or baked."""
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("sred", "B23C35", "red"), ("sredD", "742A2A", "darkred"), ("sredM", "93322F", "darkred"), ("sredL", "BE5138", "red"), ("sraw", "D9762C", "orange"), ("scream", "E2D9C4", "cream"), ("screamD", "A9A08C", "tan"), ("srust", "7C4B2F", "crust"), ("srustD", "4B342B", "crust"),
    ("siron", "474C54", "charcoal"), ("sironL", "6B727B", "gunmetal"), ("sironD", "2F333A", "ink"), ("sbrass", "BE8A36", "brass"), ("sbrassD", "84602A", "brass"), ("sbell", "DDA42B", "yellow"),
    ("srock", "53677A", "stoneD"), ("srockD", "3D4C5C", "stoneD"), ("srockL", "748898", "stone"), ("smoss", "7E9438", "moss"), ("smossD", "56702E", "moss"),
    ("skelp", "5E9E3E", "leafA"), ("skelpL", "C6CC42", "leafB"), ("skelpD", "357A42", "leafC"), ("sfloat", "E8B23A", "yellow"),
    ("spink", "E4568E", "pink"), ("spinkL", "F592B8", "pink"), ("sora", "EE7A2A", "orange"), ("soraL", "FFAE5C", "orange"), ("soraD", "8E3A16", "brick"), ("svio", "8C55D2", "violet"), ("svioL", "B88AEA", "lilac"), ("scor", "E85A3E", "orange"),
    ("sbarn", "D9CDBC", "cream"), ("sbarnD", "66564C", "ink"), ("slil", "B58ACB", "lilac"), ("slilD", "8A62A6", "violet"), ("slilL", "E3C4E6", "pink"), ("sflesh", "F0B7C4", "pink"),
    ("sstone", "BDB39E", "stone"), ("sstoneD", "918A78", "stoneD"), ("sstoneL", "D9CFB8", "stone"), ("sbone", "EDE4CF", "cream"), ("sboneD", "C9BB9C", "tan"),
    ("ssand", "D8BB88", "tan"), ("ssandD", "B89666", "tan"), ("swood", "754A32", "woodD"), ("swoodD", "4C3024", "woodD"), ("swoodL", "96643F", "woodM"), ("sgold", "F3BF3E", "gold"),
    ("sturt", "82B65A", "green"), ("sturtD", "4E8746", "darkgreen"), ("sturtL", "D3DF9C", "mint"), ("sshell", "9C6536", "crust"), ("sshellD", "6A4428", "crust"), ("sshellL", "C9985A", "tan"), ("sshellM", "AE7440", "crust"),
    ("swhale", "4E7FA9", "blue"), ("swhaleD", "345C84", "navy"), ("swhaleL", "7BA6C6", "blue"), ("sbelly", "ECEAE0", "white"), ("sbellyD", "B9C0C2", "stone"), ("seye", "1B1D2A", "ink"), ("siris", "8A4A22", "brick"), ("sinside", "B04A55", "pink"), ("sdark", "24272E", "ink"), ("spane", "2F5A6E", "navy"), ("sscreen", "3FC6D8", "teal")]})
# coral with little holes, and iron that rusted through
tones.FINISHES.update({
    "polyp": (tones.looks.Finish("leather_white", 2, .98, (.4, .65), 0, 0, "FFFFFF", .3), (.4, .3, 4, -1, None)),
    "sunk": (tones.looks.Finish("blue_metal_plate", 7, .96, (.45, .75), .02, .6, "7A4A30", .4), (.5, .22, 6, -1, "43302F")),        # paint that lay in the sea
    "shelly": (tones.looks.Finish("leather_white", 2, .96, (.3, .55), 0, 0, "FFFFFF", .5), (.3, .12, 3, -1, "F2D3C4")),
    "hide": (tones.looks.Finish("leather_white", 2, .98, (.45, .65), 0, 0, "FFFFFF", .3), (.25, .05, 4, -1, "86AEC8")),
    "rusty": (tones.looks.Finish("metal_plate_02", 4, .95, (.5, .85), .05, .35, "B5642E", .45), (.35, .2, 5, -1, "9A5430"))})
tones.add()
