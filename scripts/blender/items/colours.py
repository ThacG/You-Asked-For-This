"""Colours and finishes only the items use, added to the shared tables when a batch is built or baked. Nothing in the shared files changes.

The baked surface mixes a fifth of grey into every colour. Something as small as an item has to be read from its colour, so these are
stronger by just as much and come out as written here."""
import looks
import palette

WANTED = {  # name: what it should look like, and the field of the plain palette it borrows
    "vredP": ("B41E18", "red"), "vblood": ("C41410", "red"), "vgunm": ("6E675F", "gunmetal"),
    "vpetrol": ("3C7A70", "teal"), "vlinen": ("EFE9DE", "ceramic"), "veggP": ("E8CDAE", "ceramic"), "vmarbleG": ("2E5E48", "darkgreen"), "vpeaG": ("5E7A2A", "leafA"), "vpeaB": ("9A6A2E", "brass"), "vpeaS": ("1F8FC8", "blue"), "vgranite": ("8E8B86", "stone"), "vmossL": ("7C8F34", "moss"),
    "vcoast": ("3F5F84", "navy"), "vrasp": ("DC4A74", "pink"), "vsugar": ("F2A62A", "crust"), "vfair": ("AE2A22", "red"),
    "vred": ("DC2A1E", "red"), "vcrimson": ("8C1524", "darkred"), "vorange": ("F47A1E", "orange"), "vyellow": ("FBC21C", "yellow"), "vgold": ("F4A81C", "gold"), "vgoldD": ("BC7418", "brass"),
    "vgreen": ("2C9E46", "green"), "vlime": ("8CC63E", "lettuce"), "volive": ("8C8130", "moss"), "vmoss": ("6B7430", "leafA"), "vteal": ("14A79C", "teal"), "vaqua": ("2CC4C0", "teal"), "vsea": ("0E7F8E", "teal"),
    "vblue": ("2558C0", "blue"), "vsky": ("62AEEA", "noteB"), "vnavy": ("1E2F66", "navy"), "vpurple": ("6A3FB0", "violet"), "vlilac": ("B49AEC", "lilac"), "vpink": ("FA82B6", "pink"), "vmagenta": ("D83A86", "pink"),
    "vterra": ("C85530", "brick"), "vbrown": ("85502E", "woodM"), "vdark": ("4A2C1C", "woodD"), "vtan": ("D9A86C", "tan"), "vcream": ("F6EAD2", "cream"), "vivory": ("EFE3CB", "ceramic"), "vwhite": ("FAF7F0", "snow"),
    "vink": ("202329", "ink"), "viron": ("4A4C54", "gunmetal"), "vsteel": ("B4BCC4", "steel"), "vsteelD": ("7C858F", "gunmetal"), "vcoffee": ("4A2210", "coffee"), "vcrema": ("C58A4C", "crema"),
    "vmelonD": ("1F6B2E", "darkgreen"), "vwine": ("6E2420", "darkred"), "vham": ("B8413C", "tomato"), "vcheese": ("E09A14", "cheese"), "vmanila": ("E2C987", "cream"), "vtape": ("B8702A", "crust"), "vtapeD": ("8F5522", "crust"), "vbrownL": ("A5663A", "woodL"), "vbear": ("8A5A34", "woodM"), "vsapphire": ("1C4FE0", "blue"), "vice": ("D8F2FF", "snow"), "vberry": ("A81C34", "darkred"), "vmint": ("5ED49A", "mint"), "vmintL": ("A8F0C4", "mint"),
    "vjade": ("4E9A72", "green"), "vdragon": ("5DA63A", "leafB"), "vtea": ("A85A22", "crema"), "vclay": ("DE6A22", "orange"), "vrock": ("A3937E", "stone"), "vrockD": ("6A5D50", "stoneD"), "vamber": ("D08A3E", "crust"), "vamberD": ("9A5A28", "woodM"), "vbulb": ("FFCB80", "cream"), "vskin": ("F2D3A8", "cream"),
    "vwax": ("DDA2EA", "lilac"), "vflight": ("E4531A", "orange"), "vcone": ("84452A", "woodM"), "vmarble": ("DDD5CC", "ceramic"), "vsandstone": ("CF9A5E", "tan"), "vpump": ("EE7418", "orange"), "vpink4": ("D88AC0", "pink"), "vviolet2": ("A848B4", "violet"), "vghost": ("D8D6D0", "steel"), "vdark2": ("4E4B49", "stoneD"), "vblue2": ("4A8FD0", "noteB"), "vwinedark": ("3A2430", "ink"), "vcoco": ("7C4A2A", "woodM"), "vorangeD": ("A83A12", "orange"), "vpink3": ("F0B8CC", "pink"), "vconcD": ("8C897F", "stone"), "vruby": ("A8101C", "darkred"), "vrubyL": ("FF5A50", "red"),
    "vcoral": ("F0685A", "pink"), "vchoc": ("6B3A24", "woodD"), "vhoney": ("F6A81E", "crust"), "vamber2": ("B8560E", "crust"), "vsage": ("C9D3A0", "leafA"), "vpink2": ("EE8C80", "pink"), "vpearl": ("F4D6DC", "ceramic"), "vconc": ("A9A69C", "stone"), "vsandy": ("DDBB82", "tan"), "vstone": ("8F8E88", "stone"), "vbutter": ("FAE08A", "cheese"), "vviolet": ("7E35B8", "violet"), "vpebble": ("8A837C", "stone"), "vamethyst": ("9A48E0", "violet"), "vamethystL": ("BE78FA", "lilac"), "vember": ("D86A12", "orange"), "vhay": ("F4C24A", "tan"), "vfelt": ("4C6B2C", "leafA"), "vglassb": ("9FD8E0", "teal"),
    "vbrassD": ("B08030", "brass"), "vslate": ("625F78", "gunmetal"), "vbrassY": ("D8A23A", "brass"), "vjadeL": ("5DB88C", "mint"), "vsteelL": ("C9CDD0", "steel"), "vochre": ("EBA81A", "yellow"), "vwicker": ("F0B466", "crust"), "vglassL": ("B4B8EA", "lilac"), "vglassC": ("BFE6F0", "snow"), "vslateD": ("35323F", "gunmetal"), "vblue2E": ("2C4678", "navy"), "vlemon": ("F8D838", "yellow"), "vliq": ("2A1A1C", "ink"), "vcandyP": ("F05CA8", "pink"), "vcheeseR": ("F2B030", "cheese"), "vcheeseL": ("FBD860", "yellow"), "vsockL": ("A6EE7C", "lettuce"), "vsockD": ("2F6B3A", "darkgreen"), "vanvil": ("8C8E98", "gunmetal"), "vmoonrock": ("B4AEAC", "stone"), "vmoonrockD": ("8A8486", "stone"), "vquilt": ("3E63AE", "blue"), "vkey": ("B9AECB", "steel"), "vkeyD": ("8E82A4", "steel"), "vgrille": ("A8A8A4", "steel"), "vscreen": ("3E9C78", "mint"), "vcrysA": ("BDF2F2", "snow"), "vcrysB": ("7CDDE2", "teal"), "vcrysC": ("4EC4CE", "teal"), "vegg": ("E0BE94", "cream"), "veggD": ("8E4E2C", "woodM"), "vlava": ("3A3436", "stoneD"), "vlavaR": ("8A3E2A", "brick"), "vstitch": ("E8D3B0", "cream"), "vframe": ("5A2A1E", "woodD"), "vjadeP": ("86C9AA", "mint"), "vkeyE": ("766A90", "steel"), "vurchin": ("74389A", "violet"), "vurchinL": ("B98AD8", "lilac"), "vverd": ("4FA58C", "teal"), "vbarna": ("E8DFD0", "ceramic"), "vobsidM": ("52267A", "violet"), "vseaT": ("34ACB0", "teal"), "vfishT": ("2A9DA0", "teal"), "vfishB": ("BFE8BE", "mint"), "vfinT": ("57CDB4", "mint"), "vsafe": ("566A82", "gunmetal"), "vsafeD": ("3C4C60", "gunmetal"), "vstar": ("EC7A34", "orange"), "vweed": ("4F8A2E", "leafB"), "vweedL": ("7BAE3A", "lettuce"), "vshell": ("A6DCE4", "snow"), "vshellD": ("5FB4C4", "teal"), "vsandG": ("D8B47A", "tan"), "vgemB": ("7CC4DC", "noteB"), "vbasalt": ("342C30", "stoneD"), "vbasaltL": ("4C4246", "stoneD"), "vbronze": ("B8743A", "brass"), "vbronzeD": ("7C4A26", "brass"), "vobsid": ("1E1628", "ink"), "vobsidP": ("6A2E96", "violet"), "vobsidL": ("3A2250", "violet"), "vopalR": ("E83A1E", "red"), "vopalO": ("F87A1C", "orange"), "vopalY": ("FFC02E", "yellow"), "vopalG": ("8CC84A", "lettuce"), "vrope": ("D9A648", "tan"), "vash": ("77706E", "stone"), "vburg": ("7E1F38", "darkred"), "vmahog": ("6A2E22", "woodD"), "vtrunk": ("5E3226", "woodD"), "vpeach": ("F4B08A", "orange"), "vpearlA": ("F6F0F0", "ceramic"), "vpearlB": ("E6CFE4", "lilac"), "vpearlC": ("CFE6E4", "mint"), "vcryA": ("D4E6F6", "snow"), "vcryB": ("B9D4EE", "noteB"), "vcryC": ("F2F8FF", "snow"), "vcryD": ("C8C2EA", "lilac"), "vcork": ("D08C4C", "tan"), "vnightB": ("16507C", "navy"), "vmintL": ("6FE3A0", "mint"), "vlemonL": ("FBE978", "yellow"), "vgummyL": ("8FD63A", "lettuce"), "vchocM": ("6E3520", "coffee"), "viceD": ("3E93C8", "noteB"), "vnight": ("0C2A4C", "navy"), "vtealD": ("0F5F66", "teal"), "vnavyD": ("1C2140", "navy"), "vsnow": ("F2F6FC", "snow"), "vsnowB": ("9CC8EE", "noteB"), "viceA": ("BFE4F8", "snow"), "viceB": ("8CC8EA", "noteB"), "viceC": ("E6F6FF", "snow"), "voak": ("AE6A36", "woodM"), "vfish": ("F0702A", "orange"), "vfishD": ("C24A2A", "orange"), "vchocD": ("5A2E1C", "coffee"), "vchocL": ("A56A48", "woodL"), "vgummy": ("7ED02A", "lettuce"), "vgummyD": ("4FA41C", "leafB"), "vswan": ("FCE6EE", "snow"), "vcandyR": ("DE2438", "red"), "vfeltT": ("8E7E50", "moss"), "vblue2D": ("3F62A0", "blue"), "vbrassO": ("9C6A2A", "brass"), "vironW": ("4C4B50", "gunmetal")}
FINISHES = {
    "chipped": (looks.Finish("blue_metal_plate", 6, .97, (.27, .55), .02, .55, "E6D3B4", .3), (0, 0, 5, -1, None)),       # paint that came off along the edges
    "oldpaint": (looks.Finish("blue_metal_plate", 6, .97, (.35, .6), 0, .5, "9A6A3C", .3), (0, 0, 5, -1, None)),            # dark paint over wood
    "beaten": (looks.Finish("blue_metal_plate", 6, .97, (.3, .6), .05, .9, "8A4F2C", .4), (.2, .12, 4, .25, "7A4526")),      # paint that has hit things, with rust
    "bare": (looks.Finish("metal_plate_02", 4, .95, (.24, .5), .7, .9, "F2EEE2", .3), (.25, .05, 6, -1, None)),            # worn metal with bright edges
    "gilt": (looks.Finish("metal_plate_02", 5, .97, (.18, .4), .4, .6, "FFE9A6", .22), (.3, .04, 6, -1, None)),            # gold with bright edges
    "aged": (looks.Finish("metal_plate_02", 5, .95, (.25, .5), .5, .8, "DDAF62", .36), (.1, .05, 6, -1, None)),            # brass that has been to sea
    "iron": (looks.Finish("sandstone_cracks", 7, .9, (.5, .8), .25, .7, "9C6A48", .5), (.08, .04, 5, .3, None)),            # cast iron, rubbed to copper at the edges
    "satin": (looks.Finish("leather_white", 2, .99, (.2, .4), 0, 0, "", .1), None),
    "gloss": (looks.Finish("white_plaster_02", 2, .99, (.08, .22), 0, 0, "", .05), None)}


def add(kit=None):
    for name, (hexa, like) in WANTED.items():
        c = [int(hexa[i:i+2], 16) for i in (0, 2, 4)]
        mean = sum(c)/3
        strong = "".join(f"{round(max(0, min(255, (v-.2*mean)/.8))):02X}" for v in c)
        palette.MORE[name] = (strong, like)
        palette.SWATCHES[name] = (strong, *palette.SWATCHES[like][1:])
        looks.DEFAULT[name] = "plastic"
    for name, (finish, wear) in FINISHES.items():
        looks.FINISH[name] = finish
        if wear:
            looks.WEAR[name] = wear
    if kit:
        kit.FAMILIES += ("velvet", "alloy", *FINISHES)
