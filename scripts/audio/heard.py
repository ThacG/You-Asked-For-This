"""The round of 1 January 2027, the first one judged by a model that hears (scripts/quality/hearing.py). Turns the best takes into finished files.

    assets/.local/Tools/ears/venv/Scripts/python.exe scripts/audio/heard.py <folder> [names]

Reads the takes in Creatures/audio/heard, never the files in use, so it can be run again at any time."""
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from rework import frames, rms, shelf, smooth, take, write_loop  # noqa: E402
from workshop import RATE, band, db, ends, level, n, write  # noqa: E402


def cut(x, lead=.004, floor=.012):
    """Without the silence before and after."""
    on = np.flatnonzero(np.abs(x) > np.abs(x).max() * floor)
    return x[max(0, on[0] - n(lead)):on[-1] + n(.03)]


def even(x, seconds, power=.8):
    """Takes swells out: slow changes in loudness become smaller."""
    slow = np.sqrt(smooth(np.pad(x, n(seconds), "reflect") ** 2, seconds))[n(seconds):-n(seconds)] + 1e-6
    return x * (np.median(slow) / slow) ** power


def round_loop(x, seconds, seam=.8):
    """A loop that fades from its end back into its beginning."""
    long, k = frames(seconds), n(seam)
    x = x[:long + k]
    long = min(long, (len(x) - k) // 1152 * 1152)
    out, up = x[:long].copy(), np.sin(np.linspace(0, np.pi / 2, k)) ** 2
    out[:k] = np.sqrt(up) * out[:k] + np.sqrt(1 - up) * x[long:long + k]
    return out


def clap(rng):
    """One dry pair of hands."""
    t = np.arange(n(.16)) / RATE
    noise = band(rng.standard_normal(len(t)), 850, 5200)
    shape = sum(np.where(t >= a, np.exp(-(t - a) / d), 0) * g for a, d, g in ((0, .004, .7), (.009, .004, .8), (.019, .028, 1)))
    return level(noise * shape, 1)


def brainrot(name, first):
    """Sixteen beats of the song. Everything falls silent before the next beat, because that is when players freeze, and every beat gets its clap."""
    x, beat, early = take(name), .6, .014
    from_ = first * beat + .58 % beat if name.endswith("_2") else first * beat + .28
    out = np.zeros(n(16 * beat))
    rng = np.random.default_rng(6)
    hands = clap(rng)
    t = np.arange(n(beat)) / RATE
    gate = np.clip((t - .0) / .004, 0, 1) * np.clip((.47 - t) / .06, 0, 1)
    for k in range(16):
        a = n(from_ + k * beat - .012)
        bit = x[a:a + len(t)] * gate
        at = n(k * beat)
        out[at:at + len(bit)] += bit / (np.abs(x).max()) * .62
        out[at + n(.012):at + n(.012) + len(hands)] += hands * .5
    return np.roll(np.tanh(out * 1.15) * .8, n(early) - n(.012))


def lamps():
    """A hall full of humming tubes. Four rows of them go, each further away, and the hum loses a layer every time."""
    hum, slam = take("heard/ShopPowerCut_2"), cut(take("heard/ShopPowerCut_3"))
    steady = hum[n(.05):n(.85)]
    steady = steady / rms(steady)
    long = n(4.2)
    bed = np.resize(np.concatenate([steady, steady[::-1]]), long)
    t = np.arange(long) / RATE
    falls = ((.55, 1.0), (1.25, .62), (1.8, .4), (2.7, .8))
    out = np.zeros(long)
    for i, (low, high) in enumerate(((2400, 9000), (900, 2400), (300, 900), (40, 300))):
        stop = falls[i][0]
        dying = np.where(t < stop, 1, np.exp(-(t - stop) / (.05 if i < 3 else .35)))
        flick = np.where((t > stop - .16) & (t < stop) & (np.sin(t * 2 * np.pi * 27) > .2), .25, 1)
        out += band(bed, low, high) * dying * flick * .16
    for i, (at, gain) in enumerate(falls):
        bit = slam[:n(1.5)]
        bit = band(bit, 45, (12000, 5200, 3000, 1400)[i]) * gain
        a = n(at)
        out[a:a + len(bit)] += (bit / np.abs(slam).max())[:long - a]
    return ends(level(out, .6), .004, .4)


def night_office():
    """The clock goes softer, the street stays even."""
    x = take("heard/Room_2")
    low, rest = band(x, 20, 160), x - band(x, 20, 160)
    fast, slow = np.sqrt(smooth(rest ** 2, .006)) + 1e-6, np.sqrt(smooth(rest ** 2, .25)) + 1e-6
    rest = rest * np.minimum(1, (1.9 * slow / fast)) ** .75
    x = shelf(even(low, 2.5) * .9 + even(rest, 3, .5), ((1, 0), (2500, 0), (6000, -4), (16000, -8)))
    return level(round_loop(x, 19), .1)


MAKE = {
    "GooseHonk": lambda: ends(level(cut(take("heard/GooseHonk_2"), floor=.002), .85), .002, .03),
    "GooseHiss": lambda: ends(level(cut(take("heard/GooseHiss_1")), .5), .002, .04),
    "AlienChatter": lambda: ends(level(cut(take("heard/AlienChatter_4")), .7), .002, .04),
    "ShopPowerCut": lamps,
    "RoomGraveyard": lambda: level(round_loop(take("heard/RoomGraveyard_4"), 21), .28),
    "Room": night_office,
    "BrainrotSong": lambda: brainrot("heard/BrainrotSong_2", 0),
    "BrainrotSong_b": lambda: brainrot("heard/BrainrotSong_2", 16),
    "BrainrotSong_c": lambda: brainrot("heard/BrainrotSong_4", 0),
}
LOOPS = ("Room", "RoomGraveyard", "BrainrotSong")

if __name__ == "__main__":
    out = pathlib.Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or MAKE:
        x = MAKE[name]()
        (write_loop if name.startswith(LOOPS) else write)(out / f"{name}.mp3", x)
        print(name, round(len(x) / RATE, 2), "s, peak", round(float(np.abs(x).max()), 2), "loudness", round(20 * np.log10(rms(x)), 1), "dB")
