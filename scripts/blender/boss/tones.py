"""Colours of the boss, after assets/previews/Concept_Boss_A.png without its light. Added to the shared tables only while he is built or baked.
The baked surface mixes a fifth of grey into every colour, so these are stronger by just as much."""
import looks
import palette

WANTED = {
    "bfur": ("7E1F68", "violet"), "bfurL": ("8E2A76", "violet"), "bfurD": ("4E1240", "violet"), "bskin": ("7A1E64", "violet"), "bhorn": ("F6B02C", "yellow"), "bhornD": ("D98A1C", "orange"),
    "blid": ("EBCDBF", "skin"), "bwhite": ("FFF7EC", "snow"), "bink": ("1C1518", "ink"), "bglass": ("B4B2BC", "steel"), "bvest": ("3B3742", "charcoal"), "bvestD": ("2A2730", "charcoal"),
    "btie": ("F7B32B", "yellow"), "btieD": ("C07A1E", "orange"), "bbutton": ("F2BE45", "brass"), "bphone": ("DC2F24", "red"), "bphoneD": ("A51F1A", "red"), "bshoe": ("18151B", "ink"), "bsole": ("5E3F2C", "woodD"),
    "bleg": ("35313C", "charcoal"), "bmouth": ("5C1A26", "darkred"), "btongue": ("E8676B", "pink"),
}


def add():
    for name, (hexa, like) in WANTED.items():
        c = [int(hexa[i:i+2], 16) for i in (0, 2, 4)]
        mean = sum(c)/3
        strong = "".join(f"{round(max(0, min(255, (v-.2*mean)/.8))):02X}" for v in c)
        palette.MORE[name] = (strong, like)
        palette.SWATCHES[name] = (strong, *palette.SWATCHES[like][1:])
        looks.DEFAULT[name] = "plastic"
    looks.FINISH["felt"] = looks.Finish("curly_teddy_natural", 2.6, .92, (.69, .95), 0, .3, "C0609C", .9)
    looks.FINISH["denim"] = looks.Finish("rough_linen", 5, .95, (.7, .92), 0, .5, "8D86A0", .6)
    looks.FINISH["shine"] = looks.Finish("leather_white", 2, .99, (.12, .3), 0, .25, "8A8494", .08)
    looks.FINISH["satin"] = looks.Finish("leather_white", 2, .99, (.2, .4), 0, .2, "FFF1D8", .1)
