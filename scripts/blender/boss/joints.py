"""The joints of the boss, the one source for models.py, look.py, go.py and stage.py. As in Roblox: (x, height, front), front is +Z, studs from the
point between his feet. L is his left, +X, like in all our creatures. Parents come first.

A turn is (x, y, z) in degrees, applied as CFrame.Angles would. Every piece is saved in its place, so all turns 0 is Rest."""
EYE = (.9, 7.05, 1.6)                                          # middle of his left eyeball
RIGHT = (-EYE[0], *EYE[1:])
JOINTS = {
    "Body": (None, (0, 1.5, 0)), "Head": ("Body", (0, 5.5, 0)), "Jaw": ("Head", (0, 6.2, -.1)),
    "PupilL": ("Head", EYE), "PupilR": ("Head", RIGHT), "LidL": ("Head", EYE), "LidR": ("Head", RIGHT),
    "ArmL": ("Body", (1.95, 4.75, 0)), "ArmR": ("Body", (-1.95, 4.75, 0)), "ForeL": ("ArmL", (2.95, 3.55, .05)), "ForeR": ("ArmR", (-2.95, 3.55, .05)),
    "LegL": (None, (.95, 1.7, 0)), "LegR": (None, (-.95, 1.7, 0)), "Tie": ("Body", (0, 4.75, 1.85)), "Phone": ("Head", (-2.05, 6.1, 1.15)),
}
# Faces and gestures after assets/previews/Concept_Boss_A.png, as turns of the joints. The code can ease from one to the other.
# Lids: 0 is half closed, his usual face. Minus opens, plus closes. The third number slants them, so that they lean down to the middle.
POSES = {
    "Rest": {},
    "Boss": {"ArmL": (0, 0, 34), "ArmR": (0, 0, -34), "ForeL": (-38, 0, -92), "ForeR": (-38, 0, 92), "Head": (0, 0, -4), "PupilL": (4, 14, 0), "PupilR": (4, 14, 0)},
    "Talk": {"Jaw": (19, 0, 0), "LidL": (-14, 0, 0), "LidR": (-14, 0, 0), "Head": (-4, 0, 5)},
    "Laugh": {"Jaw": (21, 0, 0), "LidL": (47, 0, 0), "LidR": (47, 0, 0), "Head": (-9, 0, 0)},
    "Angry": {"Jaw": (17, 0, 0), "LidL": (10, 0, 26), "LidR": (10, 0, -26), "Head": (3, 0, 0)},
    "Surprised": {"Jaw": (14, 0, 0), "LidL": (-68, 0, 0), "LidR": (-68, 0, 0)},
    "Wink": {"LidL": (47, 0, 0), "LidR": (-6, 0, 0), "Head": (0, 0, 6)},
    "Point": {"ArmR": (-80, -8, 0), "ForeR": (-8, 0, 0), "Jaw": (16, 0, 0), "Head": (0, -8, 0), "Tie": (-6, 0, 4)},
    "Wave": {"ArmL": (0, 0, 98), "ForeL": (0, 0, 62), "Jaw": (19, 0, 0), "LidL": (-20, 0, 0), "LidR": (-20, 0, 0)},
}
PIECES = tuple(JOINTS)
