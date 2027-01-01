"""Colours and surfaces only the tutorial uses, after assets/previews/Concept_Tutorial_A.png with its warm light taken out.
They are added to the town's tables when something is built or baked."""
import looks
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("ccard", "C98F58", "tan"), ("ccardD", "9C6638", "woodM"), ("ccardL", "E6B983", "cream"), ("cflute", "7A4A28", "woodD"), ("ctape", "EBCDA2", "cream"),
    ("cviolet", "4E4A98", "violet"), ("cvioletD", "3A2F70", "navy"), ("cvioletL", "7A66C4", "violet"), ("cwhite", "F4E9E2", "white"), ("cgrey", "BDB0BC", "steel"), ("cgreyD", "7E7488", "gunmetal"),
    ("cink", "2B2333", "ink"), ("cscreen", "2A2540", "ink"), ("cgold", "F4A828", "yellow"), ("cgoldD", "B8741C", "crust"), ("cred", "CF2F2A", "red"), ("credD", "8E1D20", "darkred"), ("corange", "EE8A2C", "orange"), ("cwarm", "FFD27A", "warmwall"),
    ("cleaf", "6CBF35", "leafB"), ("cleafL", "93DB4C", "lettuce"), ("cleafD", "468F2C", "leafA"), ("cpot", "BC5A34", "brick"), ("csoil", "4A3022", "soil"),
    ("cbookB", "3F7FC4", "blue"), ("cbookR", "C03A3C", "red"), ("cbookL", "6C6CDC", "violet"), ("cbookT", "3C9A8C", "teal"), ("cpage", "F3DDBE", "paper"), ("cpageD", "C9A37C", "tan"), ("cruler", "FFC63A", "yellow"), ("cchalk", "FBF0F0", "white"), ("cboard", "4A4078", "violet"),
    ("cshelfB", "3E68D4", "blue"), ("cledB", "7FA2F0", "blue"), ("cledP", "D08CF2", "lilac"), ("cshelfG", "5DA438", "leafB"), ("cshelfP", "A44FD6", "lilac"), ("ccanR", "D8332C", "red"), ("ccanO", "F0702A", "orange"), ("ccanY", "F5B52C", "yellow"), ("ccanG", "9AB832", "moss"), ("ccanB", "4C86C0", "blue"), ("csteel", "CFC6CC", "steel"),
    ("cstand", "8A52CC", "lilac"), ("cskinA", "DE9468", "skin"), ("cskinB", "C47A4C", "tan"), ("cskinC", "EFB083", "skin"), ("chair", "6B3B28", "woodD"), ("chairG", "C2B8C4", "steel"), ("cnavy", "3B4A8C", "navy"), ("cplum", "6A3E7C", "violet"), ("cbrown", "7C4A34", "woodD"),
    ("cspike", "3FA04A", "green"), ("cwheel", "DC302C", "red"), ("ccrate", "C98442", "woodL"), ("ccrateD", "935A2C", "woodM"), ("clocker", "5A6CB8", "blue"), ("clockerD", "3C4786", "navy"), ("cmint", "65F5BE", "mint"), ("ciron", "3F3650", "charcoal"),
    ("csky", "5E97DC", "blue"), ("chill", "6DAA48", "leafB"), ("ctree", "4E9440", "leafA"), ("ctrunk", "8A4A30", "woodM"), ("ccloud", "F4E3EC", "white"),
    ("ccase", "3566CC", "blue"), ("ccaseD", "22408E", "navy"), ("cwall", "FFC04A", "crust"), ("cwallD", "DB9238", "woodM"), ("cyellow", "FFD843", "yellow"), ("cpad", "3F9C6C", "green"), ("cbanner", "FCDDBC", "cream"), ("crib", "C9742C", "orange"),
    ("cpencil", "FFC02E", "yellow"), ("cpencilD", "E89A1E", "orange"), ("cpencilW", "EBC08C", "tan"), ("crubber", "EE86B0", "pink"), ("cferr", "D9CFC0", "steel"), ("cmug", "2E2C50", "navy"), ("cbrass", "C48A44", "brass"), ("cbrassD", "855424", "crust"), ("cclear", "E9AC66", "cream"), ("cclearL", "EFBD80", "cream"), ("cclearH", "F6D09E", "cream")]})
tones.FINISHES.update({
    "card": (looks.Finish("white_plaster_02", 4.2, .97, (.68, .92), 0, .42, "EBC191", .22), None),             # plain cardboard, light where it is rubbed
    "board": (looks.Finish("white_plaster_02", 5.5, .97, (.5, .8), 0, .55, "DDAE7C", .17), None),                   # painted cardboard, brown shows at the edges
    "gloss": (looks.Finish("blue_metal_plate", 7, .985, (.2, .42), .02, .34, "FFF3E6", .16), None),             # enamel and plastic
    "gilt": (looks.Finish("metal_plate_02", 5, .97, (.18, .4), .4, .5, "FFEDB0", .2), None),
    "crate": (looks.Finish("oak_veneer_01", 4.2, .72, (.45, .75), 0, .45, "F2C48A", .8, True), None),
    "chalk": (looks.Finish("concrete_floor_worn_001", 2.4, .9, (.8, .98), 0, 0, "", .9), None),
    "rug": (looks.Finish("velour_velvet", 5, .97, (.7, .95), 0, 0, "", .5), None),
    "sheet": (looks.Finish("white_plaster_02", 1.8, .97, (.66, .9), 0, .15, "FFF6E6", .16), None)})
tones.add()
