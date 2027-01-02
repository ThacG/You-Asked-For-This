"""What stays open on purpose, for solid.py and solid_fit.py: piece -> rules. zone is x, y, z from and to in studs, everywhere without it."""
ALL = ("fall", "walk", "air")


def over(y, why, what=("fall",)):
    return [{"what": what, "zone": [-999, y, -999, 999, 999, 999], "why": why}]


OPEN = {}
for name in ("GraveHillA", "GraveHillB", "FarmHillA", "FarmHillB", "MesaEdgeA", "MesaEdgeB", "SeaCliffA", "SeaCliffB", "ForestCliffA", "ForestCliffB", "BasaltColumns", "IceCreamMountain", "TownEdgeA", "TownEdgeB",
             "IceCliff", "IceBerg", "ReefShelf", "CornerTower", "RingWall"):
    OPEN[name] = [{"what": ALL, "why": "stands behind the border of the map"}]
for name in ("CornBlock", "CornFar", "KelpBlock", "DuneGrass", "FernPatch", "DryGrass", "VolcanoFern", "CoralFan", "CoralTubes", "GiantLeaves", "BerryBush"):
    OPEN[name] = [{"what": ALL, "why": "leaves and grass"}]
for name, y in {"TallPine": 5, "GnarledOak": 10, "SilverBirch": 10, "HollowTree": 20, "PalmTwin": 8, "PalmTall": 10, "AppleTree": 8, "BareTree": 9, "CypressTree": 3, "KapokTree": 24, "CanopyTree": 24, "PavementTree": 8,
                "BananaPlant": 5, "TubPalm": 7, "RoundPlanter": 5, "FestiveFir": 1, "SnowFir": 1, "DeadTree": 6, "AshTree": 8, "SnapPlant": 2, "FernRock": 3, "HammockCamp": 4}.items():
    OPEN[name] = over(y, "leaves and thin branches", ("fall", "walk"))
OPEN["VineBough"] = [{"what": ALL, "why": "hangs in the trees, only to look at"}]
for name in ("RopeLadder", "RockLadder", "LiftDoor", "GuestDoor", "GateLeaf", "GateDoor", "GateGrille", "LockerLeaf", "RevolvingDoor", "BeltHatch", "BrassLift", "SlideCurve", "SnapJawTop", "RopeBridge", "TreeDeck", "WaveMachine"):
    OPEN[name] = [{"what": ALL, "why": "its place brings boxes of its own"}]
for name in ("TieParrot", "BreakSloth", "ShyAlien", "ZooGiraffe", "ZooFlamingo", "ZooMeerkat", "Hippo", "HippoJaw", "LionHead", "GiraffeNeck", "SleepingLion", "MoonRover", "FindWhale", "Water", "Minute"):
    OPEN[name] = [{"what": ALL, "why": "moves or is not furniture, its own rules stop people"}]
for name in ("OldAirliner", "HallRoof", "HangingWhale", "Chandelier", "StairTruck"):
    OPEN[name] = [{"what": ALL, "why": "nobody gets there, it hangs or stands behind glass"}]
for name in ("CarouselRubber", "CarouselRing", "BeltCornerRubber", "BeltStraightRubber", "RexSkeleton", "PillarTall", "Ropes", "TowerTop", "RubberDuck"):
    OPEN[name] = [{"what": ALL, "why": "the hall has boxes of its own for it, or people walk between its legs"}]
OPEN["FerrisWheel"] = over(5, "the wheel turns")
for name in ("WheelRing", "WheelCabin", "TeaCup", "CupPlate", "CoasterTrain", "FlumeLog", "GhostCar", "BumperCar", "TinPyramid"):
    OPEN[name] = [{"what": ALL, "why": "moves, RideController draws it and nobody bumps into it"}]
for name in ("LowArch", "CoasterTrack", "CoasterFrame", "FlumeTrough"):
    OPEN[name] = [{"what": ALL, "why": "hangs over the heads or belongs to the track, which people ride and do not climb"}]
OPEN["BigWheel"] = over(5, "thin beams between the legs, and the axle in the middle of the wheel")
OPEN["CoasterSkirt"] = [{"what": ("air",), "why": "filled on purpose, so that nobody walks under a train that runs low"}]
OPEN["TeacupRide"] = [{"what": ("air",), "why": "the cups stand there, a model of their own"}]
OPEN["PierWheel"] = over(10, "the wheel, its spokes are thin")
OPEN["WindPump"] = over(12, "thin blades")
OPEN["RangerTower"] = [{"what": ("fall",), "zone": [-10, 3, -10, 10, 27, 10], "why": "the beams of the frame, the stairs inside are solid"}]
for name in ("JellyHill", "JellyCube"):
    OPEN[name] = [{"what": ALL, "why": "soft, CandyActs bounces whoever lands on it"}]
for name in ("SteamVent", "BubbleVent"):
    OPEN[name] = [{"what": ALL, "why": "people stand in it on purpose, it lifts or burns them"}]
OPEN["Carousel"] = [{"what": ("fall", "walk"), "zone": [-999, 0, -999, 999, 20, 999], "why": "it turns, people and hunters step on and off it"}]
