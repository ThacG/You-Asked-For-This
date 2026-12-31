"""Colours of the office hall, taken from assets/previews/Concept_Offices_A.png with its warm light removed. Added to the shared tables only while this hall is
built or baked. The baked surface mixes a fifth of grey into every colour, so these are stronger by just as much and come out as written."""
import looks
import palette

WANTED = {
    "oviolet": ("7A53C4", "violet"), "ovioletD": ("573A98", "violet"), "oteal": ("2B7A84", "teal"), "oblue": ("3F5CC0", "blue"), "oplum": ("7C4180", "violet"), "orose": ("C86F9A", "pink"), "oamber": ("DB8740", "orange"),
    "ogreen": ("3E8A6A", "green"), "oruler": ("FFC23C", "yellow"), "obrass": ("F2B348", "brass"), "obrassD": ("A86E22", "brass"), "opost": ("F0B474", "woodL"), "opostD": ("B87640", "woodM"), "oclip": ("CDBCEA", "lilac"),
    "odesk": ("B8683A", "woodM"), "odeskD": ("7E4026", "woodD"), "ochair": ("4666C6", "blue"), "ochairD": ("2E3F80", "navy"), "opot": ("F3EAE6", "ceramic"), "oleaf": ("74B84E", "leafB"), "oleafD": ("559A44", "leafA"),
    "obox": ("6B55CE", "violet"), "oboxD": ("4A3AA0", "violet"), "opaper": ("F6EBD6", "paper"), "opink": ("EE7FA8", "pink"), "oink": ("33233F", "ink"), "ostitch": ("F6E3BC", "cream"), "onote": ("FFD24A", "noteY"),
    "oplinth": ("8A62B4", "violet"), "oplinthD": ("5C3D86", "violet"), "ofelt": ("52A48E", "teal"), "ored": ("D8402F", "red"), "osoil": ("5A3A2C", "soil"), "odark": ("3A2348", "ink"), "ogreyL": ("C9C4D0", "steel"),
}


def add():
    for name, (hexa, like) in WANTED.items():
        c = [int(hexa[i:i+2], 16) for i in (0, 2, 4)]
        mean = sum(c)/3
        strong = "".join(f"{round(max(0, min(255, (v-.2*mean)/.8))):02X}" for v in c)
        palette.MORE[name] = (strong, like)
        palette.SWATCHES[name] = (strong, *palette.SWATCHES[like][1:])
        looks.DEFAULT[name] = "plastic"
    looks.FINISH["felt"] = looks.Finish("velour_velvet", 5, .97, (.6, .9), 0, 0, "", .5)
    looks.FINISH["board"] = looks.Finish("white_plaster_02", 5, .97, (.5, .8), 0, .45, "D8C2F0", .3)              # painted cardboard, light along the edges
    looks.FINISH["gilt"] = looks.Finish("metal_plate_02", 5, .97, (.18, .4), .4, .6, "FFE9A6", .22)
    looks.FINISH["pine"] = looks.Finish("oak_veneer_01", 4.6, .74, (.4, .7), 0, .3, "FFE0B0", .8, True)
