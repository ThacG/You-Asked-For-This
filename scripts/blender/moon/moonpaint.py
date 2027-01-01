"""Colours only the moon and the sea floor use. They are added to the town's tables when models are built or baked."""
import tones

tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("mcream", "EDE5D6", "cream"), ("mcreamD", "C6BBA8", "tan"), ("mcreamL", "F8F3E8", "white"), ("morange", "E2682A", "orange"), ("morangeD", "A8481E", "brick"),
    ("mdark", "3C414B", "charcoal"), ("mdarkL", "5A606C", "gunmetal"), ("mink", "23262E", "ink"), ("msteel", "AEB4BE", "steel"), ("msteelD", "70767F", "gunmetal"),
    ("mbrass", "C98F38", "brass"), ("mgold", "EDB031", "gold"), ("mgoldD", "B97A1C", "crust"),
    ("mrock", "8C8A93", "stone"), ("mrockD", "6A6872", "stoneD"), ("mrockL", "A9A7AF", "stone"),
    ("myel", "ECB02C", "yellow"), ("mred", "C93A2C", "red"), ("mblue", "3E8CBF", "blue"), ("mblueD", "2C618C", "navy"),
    ("mtan", "C39A66", "tan"), ("mtanD", "95703F", "crust"), ("mpane", "2C4764", "navy"), ("mpaneL", "5F87A8", "glazeL"),
    ("msolar", "24489A", "blue"), ("msolarL", "3E6CC4", "blue"), ("msolarD", "17305F", "navy"),
    ("mcrys", "48CBD8", "teal"), ("mcrysL", "A4F1F0", "glazeL"), ("mcrysD", "2391AC", "teal"),
    ("mwhite", "F6F4EE", "white"), ("mseat", "C2622C", "brick"), ("mseatD", "8E4420", "brick"), ("mwarm", "D9974C", "crust"), ("mwarmL", "E7C693", "tan"), ("mwarmD", "A8631F", "crust"), ("myelD", "B87F18", "crust"), ("mblock", "A7A39C", "stone"), ("mstrap", "DE7A28", "orange"), ("mscope", "5F7698", "blue"), ("mscopeD", "41536F", "navy"),
    ("mlens", "9C8BD6", "lilac"), ("mlensD", "4C4690", "navy"), ("mmint", "8CCB86", "mint"), ("mmintL", "CBEAB6", "mint"), ("mmintD", "5FA56C", "green"), ("meye", "1B1D2A", "ink"), ("mblush", "E59A86", "orange"), ("mrubber", "34363C", "ink"), ("mtile", "8E949E", "steel")]})
# paint with rusty chips along the edges, and brass that gets darker there
tones.FINISHES.update({
    "chip": (tones.looks.Finish("blue_metal_plate", 7, .98, (.26, .52), .02, .5, "8A5434", .25), (.3, .025, 5, -1, None)),
    "flown": (tones.looks.Finish("blue_metal_plate", 6, .97, (.26, .55), .02, .9, "8A5434", .35), (.5, .2, 6, -1, "C2A684")),         # paint of the rocket, which flew often
    "brassy": (tones.looks.Finish("metal_plate_02", 5, .97, (.2, .42), .5, .35, "8E5E22", .25), (.2, .03, 6, -1, None))})
tones.add()
