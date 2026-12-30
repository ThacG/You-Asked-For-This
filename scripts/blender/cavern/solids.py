"""Writes cavern.json: the size from sheet.json, and what is solid, how heavy and out of what the models are. python solids.py
Solid boxes are [x, y, z, width, depth, height] with the middle of the box, in the space of the model: Z up, front -Y.
way: where the origin is. ground: middle of the foot. wall: middle of the back, the model stands out towards -Y. ceiling: middle of the top, it hangs down."""
import json
import pathlib

HERE = pathlib.Path(__file__).resolve().parent
BOOK = json.loads((HERE/"sheet.json").read_text())["models"]
OUT = HERE.parents[2]/"assets/.local/CapsuleRun/Cavern/models"
# name: solids, weight, material, colour, hides
MADE = {
    "CaveTicketHut": ([[0, .9, 1.75, 7, 5.2, 3.5], [0, 3.2, 5.6, 7, .6, 4.4], [-3.2, 1, 5.6, .7, 5, 4.4], [3.2, 1, 5.6, .7, 5, 4.4], [0, .4, 9.2, 8, 6, 3.4], [-4, -1.7, 1.6, 1.2, 1.4, 3.2], [4, -1.7, 1.2, 1.2, 1.4, 2.4]], "Tall", "Wood", "8C402C", True),
    "LakeBoat": ([[0, 0, 1, 7.2, 4, 2]], "Firm", "Metal", "9AA6AC", False),
    "LakeJetty": ([[0, 0, 1.15, 13.6, 4.8, 2.3], [-6.4, -2, 2.2, .9, .9, 4.4], [6.4, -2, 2.2, .9, .9, 4.4], [-6.4, 2, 2.2, .9, .9, 4.4], [6.4, 2, 2.2, .9, .9, 4.4]], "Firm", "Wood", "A05A30", False),
    "CaveRopeFence": ([[-4.2, 0, 2, 1.2, 1.2, 4], [4.2, 0, 2, 1.2, 1.2, 4], [0, 0, 1.7, 7.4, .5, 1.2]], "Light", "Wood", "A05A30", False),
    "CaveHelmetRack": ([[0, .8, 3.5, 8, 1.1, 7], [.4, -.4, 1.2, 3.6, 1.8, 2.4]], "Tall", "Wood", "A05A30", True),
    "CaveWorkLamp": ([[0, 0, 2.1, 2.6, 2.6, 4.2], [0, 0, 6, 3.2, 2.2, 3.4]], "Light", "Metal", "B07A3A", False),
    "CaveSignpost": ([[.8, .2, 4.2, .8, .8, 8.4], [0, -.2, 3.5, 2.8, .6, 4]], "Light", "Wood", "A05A30", False),
    "MintMushrooms": ([[0, 0, .7, 4.4, 4.4, 1.4], [0, .3, 3, 2.6, 2.6, 2.6]], "Light", "Plant", "35C9A0", False),
    "GiantMushroom": ([[0, 0, .6, 5.4, 5.4, 1.2], [0, 0, 4, 2.4, 2.4, 8], [0, 0, 9.4, 5.8, 5.8, 2.8]], "Tall", "Plant", "35C9A0", True),
    "DripColumn": ([[0, 0, 2.2, 5.2, 5.2, 4.4], [0, 0, 6.4, 3.8, 3.8, 4.4], [0, 0, 11.3, 3.2, 3.2, 5.4]], "Fixed", "Stone", "BE7A4A", True),
    "StalagmiteGroup": ([[0, 0, 1.6, 5.2, 4.6, 3.2], [0, .4, 4.6, 2.4, 2.2, 3.4]], "Firm", "Stone", "BE7A4A", False),
    "StalagmiteTall": ([[0, 0, 2.4, 3.2, 3.2, 4.8], [0, 0, 6.9, 1.9, 1.9, 4.6]], "Tall", "Stone", "BE7A4A", False),
    "CaveDripstone": ([[0, 0, -1.6, 4, 4, 3.2], [0, 0, -4.6, 2.4, 2.4, 3], [0, 0, -7.4, 1.1, 1.1, 2.8]], "Firm", "Stone", "BE7A4A", False),
    "StoneRubble": ([[0, 0, .7, 5.2, 4, 1.4], [-.2, .3, 2, 3.8, 2, 1.9]], "Light", "Stone", "C4A184", False),
    "CaveLantern": ([], "Light", "Metal", "80522C", False),
    "MineCart": ([[0, 0, .9, 5.4, 7, 1.8], [0, 0, 3.2, 5.6, 8.4, 2.8]], "Firm", "Metal", "80685C", True),
    "MineRails": ([[0, 0, .15, 5.6, 16, .3]], "Fixed", "Metal", "A05A30", False),
    # one may walk through below the lantern
    "MineFrame": ([[-5.3, 0, 5, 2.8, 2.6, 10], [5.3, 0, 5, 2.8, 2.6, 10], [0, 0, 11, 14, 2.6, 2]], "Tall", "Wood", "A05A30", False),
    "PickRack": ([[0, .4, 3.7, 8.6, .9, 6], [-4, 0, 3.5, 1, 2.6, 7], [4, 0, 3.5, 1, 2.6, 7]], "Tall", "Wood", "A05A30", True),
    # open at the front, the floor is low enough to step onto
    "MineLift": ([[0, 0, .35, 7.6, 7.6, .7], [0, 3.5, 4.4, 7.6, .7, 8.2], [-3.5, 0, 4.4, .7, 7.6, 8.2], [3.5, 0, 4.4, .7, 7.6, 8.2], [0, 0, 8.5, 7.6, 7.6, .7], [0, 0, 10.6, 3.6, 2.6, 3.4]], "Fixed", "Metal", "FFB60E", False),
    "PowderCrates": ([[-1.45, .1, 1.2, 2.9, 2.9, 2.4], [1.45, -.6, 1.2, 2.9, 3, 2.4], [-.1, .8, 3.7, 2.8, 2.8, 2.5]], "Light", "Wood", "A05A30", True),
    "CaveSouvenirs": ([[0, .4, 3.4, 13.4, 2.8, 6.8], [0, 0, 7.4, 14, 3.8, 1.2]], "Tall", "Wood", "A05A30", True),
    "CrystalCluster": ([[0, 0, .9, 5.2, 4.2, 1.8], [.1, .2, 3.7, 3.6, 2.6, 4]], "Firm", "Glass", "8E5AD6", True),
    "CrystalGiant": ([[0, 0, 1.2, 7, 6, 2.4], [0, .3, 4.8, 5.8, 3.6, 5], [.2, .4, 9.6, 3, 3, 4.8]], "Fixed", "Glass", "8E5AD6", True),
    "FlowstoneShelf": ([[0, 0, 1.4, 13.4, 3.7, 2.8], [0, .5, 3.9, 12, 2.8, 2.4], [1, 1, 6.4, 9.4, 1.9, 3], [1.9, 1, 8.4, 6.4, 1.8, 1.2]], "Firm", "Stone", "BE7A4A", True),
    "CaveBoulder": ([[0, 0, 1.6, 6.4, 5.4, 3.2], [0, .2, 4, 4.6, 3.8, 1.8]], "Firm", "Stone", "866750", True),
    "BatRow": ([], "Light", "Wood", "6A4660", False),
    "RockLedge": ([[0, -.7, .4, 5.6, 1.4, 1]], "Fixed", "Stone", "BE7A4A", False),
    "HangingRoots": ([], "Light", "Wood", "8A6040", False),
    "CaveMapBoard": ([], "Light", "Wood", "A05A30", False),
    # only the stones at its edge stop anybody, the water is ankle deep
    "LakeWater": ([[0, 0, .15, 16, 10.4, .3]], "Fixed", "Stone", "07777C", False)}


def main():
    assert set(MADE) == set(BOOK), set(MADE) ^ set(BOOK)
    rows = []
    for n, (solid, weight, material, colour, hides) in MADE.items():
        w, d, h = BOOK[n]["size"]
        way = BOOK[n].get("way", "ground")
        x, z, y = json.loads((OUT/f"{n}.json").read_text())["size"]
        assert max(abs(x-w), abs(y-d), abs(z-h)) < .16, (n, "is not as large as it should be", x, y, z)
        low, high = {"ground": (0, h), "wall": (-h/2, h/2), "ceiling": (-h, 0)}[way]
        for a, b, c, i, j, k in solid:
            assert abs(a)+i/2 <= w/2+.12 and (abs(b)+j/2 <= d/2+.12 or way == "wall") and low-.02 <= c-k/2 and c+k/2 <= high+.1, (n, "stands out", a, b, c, i, j, k)
        if n == "MineFrame":
            assert 5.3-1.4-(-5.3+1.4) > 7
        rows.append(f' "{n}": {json.dumps({"size": [w, d, h], "solid": solid, "weight": weight, "material": material, "colour": colour, "hides": hides, "way": way})}')
    (HERE/"cavern.json").write_text("{\n"+",\n".join(rows)+"\n}\n", encoding="utf-8", newline="\n")
    print(len(rows), "models in cavern.json")


if __name__ == "__main__":
    main()
