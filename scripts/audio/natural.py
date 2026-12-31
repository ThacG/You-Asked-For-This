"""Sounds made from one natural recording each, with light treatment only: trim, level, join, a little room.

    assets/.local/Tools/ears/venv/Scripts/python.exe scripts/audio/natural.py <folder> [names]

The recordings are ElevenLabs takes in assets/.local/Creatures/audio/t78/takes. Loops end on nothing, so that the join does not click."""
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from rework import AUDIO, LOOPS, PI, RATE, band, bend, close, curve, db, ends, even, frames, hall, level, n, one, put, rasp, ring, rms, shelf, take, tick, time, write, write_loop  # noqa: E402,F401

HERE = "t78/takes/"


def goose_honk(rng):
    """Two real honks with a big throat under them. The first starts at once, the second is longer and louder."""
    out = np.zeros(n(1.6))
    a, b = take(HERE + "Honk_1")[n(.40):n(.86)], take(HERE + "Honk_2")[n(1.25):n(1.76)]
    for x, at, gain in ((a, 0, .85), (b, .62, 1.)):
        x = even(x, .06, .55, False)
        x = x / rms(x)
        low = bend(x, [(0, -5), (1, -5)])[:len(x)]
        x = x + db(-7) * band(low, 170, 900) / rms(band(low, 170, 900)) + db(-11) * rasp(rng, x, 45, 200, 1200)
        put(out, ends(x, .008, .07), at, gain)
    return ends(level(np.tanh(.4 * hall(rng, out, .4, 300, 3000, .08)), .88), .002, .12)


def goose_hiss(rng):
    """The real hiss, but it strikes at once: a grunt in the throat, the breath, a snap of the beak."""
    x = shelf(take(HERE + "Hiss_1"), [(150, -15), (300, 0), (4000, 0), (9000, -4)])[n(.15):n(.90)]
    x = even(x, .12, .9, False)
    x = x / rms(x) * curve([(0, 0), (.03, 1.5), (.2, 1.1), (.5, .8), (.75, .2)], .75)[:len(x)]
    low = rasp(rng, take(HERE + "Honk_2")[n(1.25):n(1.70)], 38, 230, 700)
    out = np.zeros(n(.85))
    put(out, x, 0), put(out, ends(low, .01, .25), .01, db(-8))
    put(out, ring(rng, [(1250, 1, 1), (2700, .8, .7), (720, .7, 1.2)], .03, .003, 1.6), .68, 1.6)
    return ends(level(np.tanh(.4 * out), .7), .001, .08)


def penguin_honk(rng):
    """The real call in two uneven syllables, a third lower, with the second voice that a penguin has."""
    x = bend(shelf(take(HERE + "Emperor_1"), [(120, -20), (300, 0), (3000, 0), (9000, -3)]), [(0, -4), (1, -4)])
    x = x / rms(x)
    out = np.zeros(n(1.3))
    for a, wide, at, gain, turn in ((.12, .26, 0, .75, (0, 1.5, -1)), (.45, .75, .36, 1., (-1, .8, -3))):
        y = bend(x[n(a):n(a + wide)], [(0, turn[0]), (.4, turn[1]), (1, turn[2])])
        two = bend(x[n(a):n(a + wide)], [(0, turn[0] + 1.6), (.5, turn[1] + 1.1), (1, turn[2] + 1.9)])
        k = min(len(y), len(two))
        y = y[:k] + db(-4) * two[:k] + db(-7) * rasp(rng, y[:k], 32, 350, 3000)
        put(out, ends(y, .012, .09), at, gain)
    return ends(level(np.tanh(.4 * out), .8), .002, .1)


def double_giggle(rng):
    """A real chuckle with uneven gaps. Only the last two breaths are doubled, a little higher and a moment late."""
    x = shelf(take(HERE + "Chuckle_1"), [(70, -12), (130, 0), (400, 3), (1500, 4), (3000, 2), (9000, -6)])
    step, out = .178, np.zeros(n(1.7))
    starts = [.115 + step * k for k in range(7)]
    at = .02
    for k, a in enumerate(starts):
        y = ends(bend(x[n(a):n(a + step - .012)], [(0, .6 - .3 * k + (1.2 if k in (1, 4) else 0)), (1, -.2 - .3 * k)]), .006, .03)
        put(out, y, at, 1)
        if k > 4:
            put(out, bend(y, [(0, 2), (1, 2)]), at + .035, db(-10))
        at += step + (.035, -.02, .055, -.015, .06, .02, 0)[k]
    return ends(level(np.tanh(1.2 * one(hall(rng, out, .25, 300, 4000, .07))), .8), .003, .08)


def alien_chatter(rng):
    """The strange speech as it was recorded, a quiet throat an octave below it, wet clicks of the tongue in its pauses."""
    x = shelf(take(HERE + "Alien_2"), [(150, -15), (300, 0), (3000, 0), (9000, -3)])[:n(1.85)]
    x = one(even(x, .12, .55, False))
    low = np.interp(np.arange(len(x)) / 2 + len(x) / 4, np.arange(len(x)), x)
    env = np.sqrt(np.convolve(x ** 2, np.ones(n(.02)) / n(.02), "same"))
    x = x + db(-13) * band(low, 150, 1500) / rms(band(low, 150, 1500)) * env
    for at in (.50, .98, 1.13, 1.80):
        put(x, ring(rng, [(1700, 1, 1), (3100, .5, .6), (800, .5, 1.2)], .03, .004, .8), at, .22)
    return ends(level(np.tanh(1.3 * x), .8), .004, .1)


def scorpion_nest(rng):
    """The clicks of one take, five groups of legs that start one after the other, and scrapes of the other take far below."""
    a = even(shelf(take(HERE + "Insects_2"), [(500, -30), (1500, 0), (9000, 0)]), .3, .5, False)[n(.4):]
    b = shelf(take(HERE + "Insects_1"), [(300, -24), (900, -3), (3000, 0), (9000, -3)])[n(.3):]
    out = np.zeros(n(2.0))
    for at, up, gain in ((0, 0, 1), (.22, 3, .7), (.45, -2, .9), (.8, 5, .6), (1.05, -4, .8)):
        y = bend(a / rms(a), [(0, up), (1, up)])[:len(out) - n(at)]
        gate = (np.abs(y) > 1.2 * rms(y)).astype(float)
        gate = np.convolve(gate, np.ones(n(.008)) / n(.008), "same").clip(0, 1)              # only the taps, not the rustle between them
        put(out, ends(y * (.15 + .85 * gate), .01, .05), at, gain)
    put(out, b[:len(out)] / rms(b), 0, .3)
    return ends(level(np.tanh(.16 * out), .72), .02, .3)


def shop_power_cut(rng):
    """The hum of the recording drops by a step with every row of lamps, a short relay each, then its big switch and the machines run down."""
    x = take(HERE + "Outage_1")
    switch, hum = x[n(.36):n(.95)], x[n(1.0):n(1.9)]
    relay = shelf(switch, [(120, -24), (400, -8), (1500, 3), (5000, 4), (9000, 0)])
    out = np.zeros(n(4.3))
    bed = ends(np.concatenate([close(hum, .15, n(.7))] * 3)[:n(1.8)], .03, .05) * 1.7
    cuts = (.40, .76, 1.18, 1.47)
    for k, at in enumerate(cuts):
        bed[n(at):] *= db(-2.5)
        up = 2 - k * .7
        put(out, ends(bend(relay, [(0, up), (1, up)])[:n(.14)], .001, .08), at, 1.1)
        for j in range(3):                                                              # the tubes of the row flutter and die
            w = n(.03)
            z = band(rng.standard_normal(w + 400), 2000, 5500)[:w] * (np.sin(2 * PI * 100 * np.arange(w) / RATE) ** 2)
            put(out, z / rms(z), at + .08 + .055 * j + rng.uniform(0, .02), .022 * (1 - .25 * j))
    put(out, bed, 0, 1)
    put(out, x[n(.36):n(3.0)], 1.85, 1)
    return ends(level(np.tanh(1.5 * out), .85), .003, .5)


def dry(rng, size, often, low=2500, high=9000):
    """Dry grains: bare clicks of every loudness with no ring in them. Grains that ring are heard as slime."""
    x = np.zeros(size)
    at = rng.integers(0, size, int(often * size / RATE))
    x[at] = rng.uniform(.15, 1, len(at)) ** 3 * rng.choice([-1, 1], len(at))
    return band(x, low, high, .4)


def sand(rng, long):
    """The dry sand as it ran, its swings evened out by a second layer of the same sand, with fine grains that never stop."""
    x = shelf(take(HERE + "Sand_1"), [(150, -15), (300, 0), (9000, 0)])
    x = even(x, .25, .45)
    x = x / rms(x)
    x = close(x + .6 * np.roll(x, n(2.63)), .15, long)
    fine = dry(rng, long, 260)
    return x / rms(x) + db(-6) * fine / rms(fine)


def sand_pour_loop(rng):
    x = sand(rng, frames(6.6))
    return x / np.abs(x).max() * .5


def dust_trickle(rng):
    """The same dry sand, thin at first, then grit that falls faster and faster, two real stone chips and a moment of quiet."""
    size = n(1.8)
    out = .7 * sand(rng, frames(6.6))[:size] * curve([(0, .6), (.8, .7), (1.5, 1.3), (1.7, .7), (1.74, 0), (1.8, 0)], 1.8)[:size]
    grit = dry(rng, size, 60, 1200, 6000)
    out += grit / rms(grit) * curve([(0, .5), (.8, .6), (1.5, 1.6), (1.72, 1), (1.75, 0), (1.8, 0)], 1.8)[:size]
    chip = shelf(take(HERE + "Grit_1"), [(200, -24), (600, 0), (9000, 0)])[n(.33):n(.47)]
    for at, up, gain in ((.04, 5, 3), (.62, 3, 3), (1.42, 0, 6), (1.60, -3, 6)):
        put(out, ends(bend(one(chip), [(0, up), (1, up)]), .001, .05)[:size - n(at)], at, gain)
    return ends(level(np.tanh(.25 * out), .78), .003, .02)


def room(rng):
    """The office as it was recorded: a fan, a clock, and the wood of a desk that settles twice."""
    x = take(HERE + "Office_1")[:frames(9)]
    x = np.pad(x, (0, frames(9) - len(x)), mode="wrap")
    x = shelf(x, [(40, -24), (80, -8), (130, 0), (250, -2), (600, -3), (2000, -6), (9000, -8)])
    x = x / rms(x)
    x = np.tanh(x / 3) * 3                                                                 # the ticks step back into the room
    for at, f, wide in ((3.4, 250, .26), (6.6, 190, .34)):
        t = time(wide)
        c = rasp(rng, np.sin(2 * PI * np.cumsum(f * (1 + .2 * t / wide)) / RATE) + .35 * rng.standard_normal(len(t)), 30, 180, 1400) * np.sin(PI * t / wide) ** 1.4
        put(x, c / rms(c), at, .30, True)
    return x / rms(x) * .022


MAKE = {"GooseHonk": goose_honk, "GooseHiss": goose_hiss, "PenguinHonk": penguin_honk, "DoubleGiggle": double_giggle, "AlienChatter": alien_chatter, "ScorpionNest": scorpion_nest,
        "ShopPowerCut": shop_power_cut, "SandPourLoop": sand_pour_loop, "DustTrickle": dust_trickle, "Room": room}

if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    to = pathlib.Path(sys.argv[1])
    to.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or MAKE:
        x = np.asarray(MAKE[name](np.random.default_rng(11)), float).copy()
        if name in LOOPS:
            x[-n(.004):] *= np.linspace(1, 0, n(.004))
        (write_loop if name in LOOPS else write)(to / f"{name}.mp3", x)
        print(name, round(len(x) / RATE, 2), "s, peak", round(float(np.abs(x).max()), 2), flush=True)
