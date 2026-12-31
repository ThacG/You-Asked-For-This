"""Writes town.json: the size from the finished models, and what is solid, how heavy and out of what they are.
Solid boxes are [x, y, z, width, depth, height] with the middle of the box, in the space of the model: Z up, front -Y.
moving: hands and water are models of their own. at is where their origin goes, turn is the side they look to."""
import json
import math
import pathlib

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE.parents[2]/"assets/.local/CapsuleRun/Town/models"
HOUSE = [0, 1, 0, 34.8, 12.4, 0]


def house(h):
    return [[0, 1, h/2, 34.8, 12.4, h]]


def climb(x0, x1, y, d, z0, z1, n=6):
    """A flight that people walk up on the line from (x0, z0) to (x1, z1), tilted around Y, and what closes the space under it."""
    run, rise = abs(x1-x0), z1-z0
    a, long, s = math.atan2(rise, run), math.hypot(run, rise), 1 if x1 > x0 else -1
    out = [[round((x0+x1)/2+s*math.sin(a)*.5, 2), y, round((z0+z1)/2-math.cos(a)*.5, 2), round(long, 2), d, 1, 0, round(-s*math.degrees(a), 2)]]
    for i in range(1, n):
        h = z0+rise*i/n-.9
        out.append([round(x0+(x1-x0)*(i+.5)/n, 2), y, round(h/2, 2), round(run/n, 2), d, round(h, 2)])
    return out


# name: solids, weight, material, colour, hides
MADE = {
    "ClockTower": ([[0, 0, 1.1, 17.9, 17.9, 2.2], [0, 0, 19, 14, 14, 34], [0, 0, 45.5, 16.4, 16.4, 19], [0, 0, 60, 9, 9, 11]], "Fixed", "Stone", "B9A796", True),
    "BakeryHouse": (house(42), "Tall", "Stone", "A6482F", True),
    "BarberHouse": (house(33)+[[0, 1, 35, 34.8, 6, 5]], "Tall", "Stone", "EFDDCB", True),
    "FireEscapeHouse": (house(44)+[[7, 1.6, 49, 6, 6, 10]], "Tall", "Stone", "A6482F", True),
    # the wall stands further back, the stairs are a ramp of three steps
    "BrownstoneHouse": ([[0, 2.3, 18, 34.8, 10.2, 36], [-8.6, -3.4, 2.7, 6.2, 1.6, 5.4], [-8.6, -5, 1.8, 6.2, 1.6, 3.6], [-8.6, -6.7, .9, 6.2, 1.8, 1.8]], "Tall", "Stone", "8E5540", True),
    # hollow: floor, back, two sides, front left and right of the door, over the door, roof, counter
    "Diner": ([[0, 1.6, .22, 33.4, 20.6, .45], [0, 10.95, 6.7, 32, .7, 13], [-15.7, 1.6, 6.7, .7, 19.2, 13], [15.7, 1.6, 6.7, .7, 19.2, 13], [-5.7, -7.7, 6.7, 20.6, .7, 13], [13.2, -7.7, 6.7, 5.2, .7, 13],
               [7.6, -7.7, 11.6, 5.8, .9, 3.2], [-2, 3.72, 2.3, 18.8, 3.24, 4],
               # the terrace on the roof with a hole for the stairs, its rail, the rail of the stairs, two tables and the machine
               [0, -1.6, 13.55, 33, 14, .9], [8.85, 8.1, 13.55, 15.3, 5.4, .9], [-13.25, 8.1, 13.55, 6.5, 5.4, .9], [0, 11.3, 13.55, 33, 1, .9],
               [0, -7.6, 15.7, 32, .8, 3.4], [0, 10.9, 15.7, 32, .6, 3.4], [-15.7, 1.6, 15.7, .8, 19, 3.4], [15.7, 1.6, 15.7, .8, 19, 3.4],
               [-3.35, 5.3, 15.7, 9.3, .3, 3.4], [1.3, 8, 15.7, .3, 5.4, 3.4], [-9.4, -1.8, 15.3, 3, 3, 2.6], [.6, -1.8, 15.3, 3, 3, 2.6], [11, -3.4, 15.1, 5.8, 4.6, 2.2], *climb(8, -10, 8, 5.2, .45, 14)], "Firm", "Metal", "B9BEC4", True),
    "LaunderetteHouse": ([[0, 1.7, .2, 34.4, 19, .4], [0, 10.8, 6.8, 34.4, .8, 13.2], [-16.8, 1.7, 6.8, .8, 19, 13.2], [16.8, 1.7, 6.8, .8, 19, 13.2], [-9.9, -7.4, 6.8, 14.4, .9, 13.2], [9.9, -7.4, 6.8, 14.4, .9, 13.2],
                          [0, -7.4, 11.3, 5.6, .9, 4.2], [0, 1.7, 31, 34.8, 19.2, 16.8], [-8.7, -4, 5, 12, 3.8, 9.6],
                          # the flat over it: floor with a hole for the stairs, four walls, bed, sofa, drawers, rail, and the machines beside and under the flight
                          [0, -1.3, 13.6, 33, 12.8, .8], [10.1, 7.75, 13.6, 13, 5.3, .8], [-11.8, 7.75, 13.6, 9.6, 5.3, .8],
                          [0, 10.8, 18, 34.4, .8, 9.4], [0, -7.4, 18, 34.4, .9, 9.4], [-16.8, 1.7, 18, .8, 19, 9.4], [16.8, 1.7, 18, .8, 19, 9.4],
                          [-13.6, -3.4, 15.2, 4.6, 7, 2.4], [14.4, -1.5, 15.2, 3.2, 7.2, 2.4], [13.4, 8.6, 15.7, 5, 2.2, 3.4], [-.65, 5, 15.7, 8.7, .3, 3.4], [3.7, 7.7, 15.7, .3, 5.4, 3.4],
                          [-11.8, 7.75, 4.8, 9.6, 5.3, 9.2], *climb(11, -7, 7.75, 5.3, .4, 14)], "Tall", "Stone", "EFDDCB", True),
    "Cinema": ([[0, 2.6, 15.5, 58.8, 23.6, 31], [0, -9.4, 27, 31, 3.4, 26], [0, -12, 18.6, 40, 5, 9.6], [0, 5, 32.6, 30, 14, 4]], "Tall", "Stone", "B3A79A", True),
    "CityBus": ([[0, 0, 7.3, 8.8, 29.4, 13.2]], "Firm", "Metal", "B5251D", True),
    "CityTaxi": ([[0, 0, 2.4, 6.6, 14.6, 3.6], [0, 1, 5, 5.4, 7.6, 2.2]], "Firm", "Metal", "F4B01C", True),
    "CityVan": ([[0, -6.6, 3, 7.2, 3.4, 4], [0, 1.4, 4.6, 7.2, 13.4, 7.6]], "Firm", "Metal", "EFE6DA", True),
    "SubwayStairs": ([[0, -4.5, 1.05, 16, 1, 2.1], [0, 4.5, 3.35, 16, 1, 6.7], [-7.5, 0, 3.35, 1, 9, 6.7], [-5.6, 0, 1.6, 3, 8, 3.2], [0, 0, .3, 14, 8, .6], [-7.4, -4.4, 6.3, 1.4, 1.4, 12.6], [7.4, -4.4, 6.3, 1.4, 1.4, 12.6]], "Firm", "Stone", "1E5A42", True),
    "BusShelter": ([[0, 2.3, 3.6, 13.4, .5, 7.2], [-6.5, 0, 3.6, .5, 5, 7.2], [6.5, 0, 3.6, .5, 5, 7.2], [0, 0, 8.1, 14, 6, 1.8], [.1, .9, 1.1, 7, 2, 2.2]], "Firm", "Metal", "2C4440", False),
    "CallBox": ([[0, 0, 5, 4.3, 4.3, 10]], "Firm", "Metal", "B5251D", True),
    "OldStreetLamp": ([[0, 0, 6, 1.1, 1.1, 12]], "Tall", "Metal", "34383F", False),
    "TrafficLight": ([[0, 0, 4, 1.1, 1.1, 8], [0, 0, 9.7, 2.3, 1.4, 4.4]], "Tall", "Metal", "202328", False),
    "PavementTree": ([[0, 0, 1.1, 5, 5, 2.2], [0, 0, 6, 1.6, 1.6, 12]], "Tall", "Wood", "7A553A", False),
    "RedHydrant": ([[0, 0, 2, 2, 2, 4]], "Firm", "Metal", "B5251D", False),
    "WasteContainer": ([[-.9, .9, 3, 7.4, 5.2, 6], [2.8, -2.3, 1.3, 4, 2.4, 2.6]], "Firm", "Metal", "3F6B3C", True),
    "StoneFountain": ([[0, 0, 1.55, 17.6, 12.4, 3.1], [0, 0, 1.55, 12.4, 17.6, 3.1], [0, 0, 5, 4, 4, 10], [0, 0, 6.3, 7.6, 7.6, 1.4]], "Firm", "Stone", "B9A796", False),
    "PaperKiosk": ([[0, .7, 5.8, 10.4, 7.2, 11.2]], "Firm", "Wood", "1E5A42", True),
    "TownEdgeA": ([[0, .9, 18, 60, 13, 36], [0, .9, 40, 20, 13, 10]], "Fixed", "Stone", "A6482F", True),
    # both sides of the tunnel, 14 wide and 16 high, and what is over it
    "TownEdgeB": ([[-18.5, .9, 16, 23, 13, 32], [18.5, .9, 18, 23, 13, 36], [0, .9, 29.3, 22, 13, 26.6]], "Fixed", "Stone", "D9CBB4", True),
    "Hour": ([], "Fixed", "Metal", "202328", False), "Minute": ([], "Fixed", "Metal", "202328", False), "Water": ([], "Light", "Glass", "8FD0E4", False)}
OPEN = {"Diner": [7.6, -7.7, 4.4, 5, 8.5], "LaunderetteHouse": [0, -7.4, 4.6, 5, 8.6], "TownEdgeB": [0, .9, 7.9, 14, 15.6]}      # x, y, z, width and height of what has to stay free


def main():
    moving = json.loads((HERE/"moving.json").read_text())
    rows = []
    for n, (solid, weight, material, colour, hides) in MADE.items():
        w, h, d = json.loads((OUT/f"{n}.json").read_text())["size"]
        for x, y, z, a, b, c, *_ in solid:
            assert z-c/2 > -.3 and z+c/2 < h+.6, (n, "too high or too low", z, c)
        if n in OPEN:                                               # nothing solid may stand in a door or in the tunnel
            x, y, z, wide, high = OPEN[n]
            for s in solid:
                hit = abs(s[0]-x) < (s[3]+wide)/2-.35 and abs(s[1]-y) < (s[4]+1)/2 and abs(s[2]-z) < (s[5]+high)/2-.5
                assert not hit or s[5] < .6, (n, "closes the way in", s)
        row = {"size": [round(w, 1), round(d, 1), round(h, 1)], "solid": solid, "weight": weight, "material": material, "colour": colour, "hides": hides}
        if n in moving:
            row["moving"] = [{"name": m, "at": p[:3], "turn": p[3]} for m, p in moving[n]]
        if n == "Cinema":
            row["sign"] = [0, -14.6, 18.5, 25, 6.6]                   # middle of the empty sign, its width and height
        rows.append(f' "{n}": {json.dumps(row)}')
    (HERE/"town.json").write_text("{\n"+",\n".join(rows)+"\n}\n", encoding="utf-8", newline="\n")
    print(len(rows), "models in town.json")


if __name__ == "__main__":
    main()
