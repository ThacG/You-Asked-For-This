"""Colours and finishes only the theme park uses, added to the tables of the town when models are built or baked."""
import sys
from pathlib import Path
sys.path.append(str(Path(__file__).resolve().parents[1] / "cruise"))
import cruisepaint  # noqa: F401,E402
import tones  # noqa: E402

F = tones.looks.Finish
tones.WANTED.update({name: (colour, like) for name, colour, like in [
    ("ypu", "62506A", "violet"), ("ypuB", "584760", "violet"), ("ypuC", "6F5B77", "violet"), ("ypuD", "3B3044", "violet"), ("ypuL", "857088", "lilac"), ("ypuX", "2A2236", "ink"),
    ("yhg", "59682F", "green"), ("yhgB", "4C5B2A", "green"), ("yhgL", "7B8740", "green"), ("yhgD", "36421F", "darkgreen"), ("yrf", "6A4874", "violet"), ("yrfB", "5C3E66", "violet"), ("yrfC", "795682", "violet"), ("yrfD", "42304A", "violet"),
    ("ygh", "FFF3DA", "white"), ("yghD", "D6C8B4", "steel"), ("yin", "221A26", "ink"), ("yto", "D9607E", "pink"), ("ycb", "B98E5C", "tan"), ("ycbD", "8C683F", "crust"),
    ("yrd", "A42E2A", "red"), ("yrdB", "96272A", "red"), ("yrdD", "6E1C1E", "darkred"), ("yrdL", "C4483E", "red"),
    ("ycr", "EFE0BE", "cream"), ("ycrB", "E6D5AF", "cream"), ("ycrD", "C6B288", "tan"), ("ycrL", "F8EED6", "cream"),
    ("ywd", "A06E42", "woodM"), ("ywdB", "916139", "woodM"), ("ywdC", "B07C4C", "woodL"), ("ywdD", "5F3F28", "woodD"), ("ywdL", "CFA06A", "woodL"),
    ("yye", "E3A82A", "yellow"), ("yyeD", "AC7818", "crust"), ("yyeL", "F2C452", "yellow"),
    ("ygr", "2F5A4C", "darkgreen"), ("ygrD", "1E3E34", "darkgreen"), ("ygrL", "4C7E6A", "green"),
    ("ybl", "46699A", "blue"), ("yblB", "3E5E8C", "blue"), ("yblD", "2C4467", "navy"), ("yblL", "6E92C2", "noteB"),
    ("yfu", "BC7A34", "crust"), ("yfuD", "96602C", "woodM"), ("yfuL", "D9A562", "tan"), ("ymz", "F0D9AE", "cream"), ("ymzD", "C9A974", "tan"), ("yst", "7A4A22", "woodM"),
    ("yca", "8C5430", "woodM"), ("ycaD", "633820", "woodD"), ("ycaL", "AC7040", "woodL"),
    ("yti", "A39C90", "steel"), ("ytiD", "84807A", "gunmetal"), ("ytiL", "C4BEB2", "steel"), ("yir", "4B4542", "charcoal"), ("yirD", "322E2D", "ink"), ("yirL", "6C6561", "gunmetal"),
    ("ypc", "FFE89C", "cream"), ("ypcD", "E3BE62", "yellow"), ("ysn", "A39C94", "stone"), ("ysnD", "7B746D", "stoneD"), ("ysnL", "BDB5AB", "stone"), ("yba", "D42E2E", "red"), ("ybaL", "F0685E", "red"), ("ywi", "452A1A", "woodD")]})
tones.FINISHES.update({
    "ypeel": (F("wood_peeling_paint_weathered", 5, .962, (.38, .68), 0, .55, "B98C5C", .42), (.26, .22, 5, -1, None)),           # old paint on boards, wood at the edges
    "yshin": (F("rough_wood", 4.4, .968, (.5, .8), 0, .3, "A78BC0", .45, True), (.3, .06, 5, -1, None)),                        # painted shingles
    "ymet": (F("blue_metal_plate", 6, .965, (.26, .52), .03, .6, "8C5733", .38), (.22, .2, 5, -1, None)),                      # paint on tin, rust where it came off
    "ypaint": (F("rough_wood", 4.4, .982, (.4, .66), 0, .3, "D9B98C", .25, True), None),
    "ycream": (F("rough_wood", 4.4, .962, (.4, .7), 0, .6, "B98C5C", .42, True), (.26, .22, 5, -1, None)),                      # cream on boards: the other photo turns it grey
                              # a fresh coat, for faces and signs
    "ychip": (F("blue_metal_plate", 4, .95, (.26, .52), .04, .95, "B8743A", .6), (.3, .22, 4, -1, "A8703C")),                  # a car that has hit a lot of doors
    "ygloss": (F("blue_metal_plate", 6, .985, (.16, .36), .02, .3, "FFE6C8", .18), (.12, .06, 5, -1, None)),
    "ypelt": (F("curly_teddy_natural", 2.0, .95, (.74, .96), 0, 0, "", .62), None),
    "yfelt": (F("hessian_230", 2.0, .975, (.7, .94), 0, 0, "", .3), None),
    "ycarve": (F("rough_wood", 4.4, .94, (.4, .7), 0, .6, "D9A66C", .5, True), (.3, .07, 5, -1, None)),
    "ytin": (F("metal_plate_02", 3.4, .95, (.18, .42), .6, .5, "EFEAE0", .3), (.24, .14, 5, -1, "8A6244")),
    "yiron": (F("blue_metal_plate", 5, .965, (.34, .6), .15, .5, "A4602F", .42), (.16, .14, 5, -1, None)),
    "yhedge": (F("curly_teddy_natural", 2.2, .93, (.66, .92), 0, .5, "C9CC78", .8), (.36, .05, 5, -1, None)),                     # small leaves, lighter at their tips
    "ygranite": (F("rock_face_03", 5, .93, (.6, .9), 0, .5, "D8D0C4", .45), (.36, .07, 4.6, .2, None)),
    "ycard": (F("hessian_230", 1.4, .975, (.72, .95), 0, .4, "D8B88C", .2), (.1, .03, 6, -1, None))})
tones.add()
