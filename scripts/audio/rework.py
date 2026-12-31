"""Second round of the workshop: the sounds and music that still failed the gate, put together from takes we already have and from code. No credits.

    assets/.local/Tools/ears/venv/Scripts/python.exe scripts/audio/rework.py <folder> [names]

Reads the versions from before (Creatures/audio/t78/before) and the old takes, never the files in use, so it can be run again at any time.
Loops are written without silence at their ends: a whole number of mp3 frames, encoded three times in a row, and only the middle is kept."""
import pathlib
import sys

import lameenc
import miniaudio
import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import song  # noqa: E402
from workshop import PI, RATE, ROOT, band, curve, db, drift, ends, grains, hall, level, n, pitch, put, ring, time, write  # noqa: E402

AUDIO = ROOT / "assets/.local/Creatures/audio"
FRAME = 1152


def take(name, sides=1):
    d = miniaudio.decode_file(str(AUDIO / f"{name}.mp3"), output_format=miniaudio.SampleFormat.FLOAT32, nchannels=sides, sample_rate=RATE)
    x = np.array(d.samples, float)
    return x if sides == 1 else x.reshape(-1, sides).T


def frames(seconds):
    """The nearest length that is a whole number of mp3 frames."""
    return round(seconds * RATE / FRAME) * FRAME


def write_loop(at, x):
    """x: samples, or two rows for stereo. The same trick as song.write, for any length."""
    x = np.atleast_2d(x)
    sides, long = x.shape
    assert long % FRAME == 0, long
    kbit, code = 128, 9
    e = lameenc.Encoder()
    e.set_bit_rate(kbit), e.set_in_sample_rate(RATE), e.set_channels(sides), e.set_quality(2), e.silence()
    wave = np.tile(np.roll(x, -song.LATE, 1), 3)
    data = bytes(e.encode((np.clip(wave, -1, 1).T * 32767).astype("<i2").tobytes()) + e.flush())
    small, big, wide = kbit * 3, 960, 17 if sides == 1 else 32
    head, first = 4 + wide, 18 if sides == 1 else 20
    room, out = b"", []
    for i in range(0, len(data) - small + 1, small):
        f = data[i:i + small]
        assert f[0] == 0xFF and f[1] & 1 and f[2] >> 4 == code, "not a plain frame"
        side = int.from_bytes(f[4:head], "big")
        bits = sum(side >> (wide * 8 - first - 59 * g - 12) & 0xFFF for g in range(2 * sides))
        back = side >> (wide * 8 - 9)
        room = room[-back:] if back else b""
        sound = (room + f[head:])[:(bits + 7) // 8] if len(room) == back else b""
        room = (room + f[head:])[-600:]
        side &= (1 << (wide * 8 - 9)) - 1
        new = f[:2] + bytes([0xE0 | f[2] & 0x0F, f[3]]) + side.to_bytes(wide, "big") + sound
        assert len(new) <= big, len(new)
        out.append(new.ljust(big, b"\0"))
    count = long // FRAME
    at.write_bytes(b"".join(out[count:2 * count]))


def smooth(x, seconds):
    """A running average, fast for wide windows too."""
    k = max(1, n(seconds)) | 1
    c = np.cumsum(np.concatenate([np.zeros(k // 2 + 1), x, np.zeros(k // 2)]))
    return (c[k:] - c[:-k]) / k


def rms(x):
    return np.sqrt(np.mean(x ** 2)) + 1e-9


def one(x):
    return x / (np.abs(x).max() + 1e-9)


def shelf(x, points):
    """An equaliser: (frequency, dB) points, straight lines between them."""
    f = np.maximum(np.fft.rfftfreq(x.shape[-1], 1 / RATE), 1)
    hz, gain = zip(*points)
    return np.fft.irfft(np.fft.rfft(x) * db(np.interp(np.log2(f), np.log2(hz), gain)), x.shape[-1])


def bend(x, points):
    """Plays x at a pitch that moves: (share of the way, semitones)."""
    at, semi = zip(*points)
    speed = 2 ** (np.interp(np.linspace(0, 1, len(x)), at, semi) / 12)
    clock = np.concatenate([[0], np.cumsum(1 / speed)])
    out = np.arange(int(clock[-1]))
    return np.interp(np.interp(out, clock, np.arange(len(clock))), np.arange(len(x)), x)


def even(x, wide, power=1., around=True):
    """Takes slow swings out of a loop."""
    k = n(wide)
    y = np.concatenate([x[-k:], x, x[:k]]) if around else np.pad(x, k, mode="reflect")
    env = np.sqrt(smooth(y ** 2, wide))[k:-k] + 1e-6
    return x * (rms(x) / env) ** power


def close(x, seconds, long):
    """A loop of `long` samples: what comes after its end is blended over its start."""
    k = n(seconds)
    w = np.linspace(0, PI / 2, k)
    y = x[:long].copy()
    y[:k] = y[:k] * np.sin(w) + x[long:long + k] * np.cos(w)
    return y


def rasp(rng, x, hertz, low, high, deep=.85):
    """The coarse shake of a throat: a band of the sound itself, chopped at an uneven rate."""
    speed = hertz * (1 + .25 * np.interp(np.arange(len(x)), np.linspace(0, len(x), max(3, len(x) // n(.03))), rng.uniform(-1, 1, max(3, len(x) // n(.03)))))
    phase = np.cumsum(speed) / RATE % 1
    y = band(x, low, high) * (1 - deep + deep * 2.2 * np.exp(-phase * 5))
    return y / rms(y)


def throat(x, low, high):
    y = np.interp(np.arange(len(x)) / 2, np.arange(len(x)), x)
    y = band(y, low, high)
    return y / rms(y)


# ---------------------------------------------------------------- animals

def goose_honk(rng):
    """Two honks of the same goose, 0.38 and 0.5 s: it scoops up, rasps, and the voice breaks down at the end."""
    x = shelf(take("round3/takes/GooseHonk_4"), [(60, -30), (120, -6), (200, 0), (6000, 0), (12000, -8)])
    out = np.zeros(n(1.5))
    for at, a, b, gain, low in ((.01, .195, .50, -2.5, -4), (.57, .69, 1.10, 0, -4.4)):
        h = bend(x[n(a):n(b)], [(0, low - 4), (.13, low), (.45, low + .7), (.78, low), (1, low - 4.5)])
        h = h / rms(h)
        size = len(h)
        h = h + .55 * rasp(rng, h, 62, 800, 4200) + db(-7) * 1.5 * throat(h, 120, 220)
        air = band(rng.standard_normal(size), 900, 5000)
        h += .13 * air / rms(air)
        h = np.tanh(.5 * h) * np.interp(np.arange(size) / size, [0, .05, .16, .62, .85, 1], [0, .75, 1, .95, .62, 0])
        put(out, h, at, db(gain))
    return ends(level(hall(rng, out, .5, 250, 4500, .14), .88), .002, .2)


def penguin_honk(rng):
    """A jackass penguin: three short huffs, then the long bray that rises, breaks and falls into breath."""
    a, b = (shelf(take(f"round3/takes/PenguinHonk_{k}"), [(80, -40), (160, -8), (260, 0), (9000, 0)]) for k in (4, 1))
    out = np.zeros(n(1.62))
    for k, (at, spot) in enumerate(((.01, .365), (.17, .415), (.32, .48))):
        h = bend(a[n(spot):n(spot + .085)], [(0, -3), (.4, k), (1, -4)])
        h = h / rms(h)
        h = h + .5 * rasp(rng, h, 70, 400, 1300)
        air = band(rng.standard_normal(len(h)), 700, 4500)
        put(out, ends(h + .35 * air / rms(air), .006, .03), at, [.34, .42, .52][k])
    h = bend(b[n(.175):n(.50)], [(0, -5), (.12, 0), (.4, 1.8), (.52, 2), (.55, -.6), (.8, -1.2), (1, -6)])
    h = np.concatenate([h, bend(b[n(.30):n(.43)], [(0, -4), (1, -9)])]) if len(h) < n(.5) else h
    h = h / rms(h)
    h = h + .8 * rasp(rng, h, 48, 400, 1400) + .35 * rasp(rng, h, 48, 1400, 4500) + .28 * throat(h, 150, 330)
    air = band(rng.standard_normal(len(h)), 700, 5000)
    s = np.arange(len(h)) / len(h)
    h = h * np.interp(s, [0, .03, .15, .5, .8, 1], [0, .9, 1, .95, .5, 0]) + .28 * air / rms(air) * np.interp(s, [0, .1, .7, .9, 1], [0, .8, 1, 1.5, 0])
    put(out, np.tanh(.5 * h), .52, 1.35)
    return ends(level(hall(rng, out, .5, 300, 5000, .15), .85), .002, .15)


def goose_hiss(rng):
    """The beak snaps, a short rasp from the throat, then an angry breath with uneven pressure."""
    long = .98
    size, t = n(long), time(long)
    x = shelf(take("takes/GooseHiss_4")[n(.12):n(.76)], [(200, -45), (360, -8), (600, 0), (7000, 0), (12000, -9)])
    x = even(x, .05, .9, False)
    x = np.concatenate([x[:-n(.05)], x[::-1][n(.05):], np.zeros(size)])[:size]
    x = x / rms(x[:n(.7)])
    air = band(rng.standard_normal(size), 1500, 6500) + .7 * band(rng.standard_normal(size), 2300, 3600)
    push = curve([(0, 0), (.025, 0), (.045, 1.5), (.10, 1.15), (.22, .8), (.29, 1.1), (.40, .75), (.5, .95), (.7, .5), (.9, .1), (.98, 0)], long) * drift(rng, long, .07, .72, 1.25)
    out = (1.0 * x + .35 * air / rms(air)) * push
    croak = bend(take("round3/takes/GooseHonk_4")[n(.70):n(.86)], [(0, -8), (.3, -6), (1, -12)])
    croak = band(croak, 330, 1000)
    croak = croak / rms(croak) + .5 * rasp(rng, croak, 55, 330, 1000)
    put(out, ends(croak, .008, .1), .035, db(-5))
    low = band(rng.standard_normal(size), 380, 1100)
    out += db(-11) * low / rms(low) * push * drift(rng, long, .03, .5, 1.4)
    snap = ring(rng, [(1150, 1, 1), (2300, .7, .7), (620, .8, 1.3)], .04, .004, 1.6)
    put(out, snap, 0, 2.2), put(out, snap, .019, 1.2)
    return ends(level(np.tanh(.42 * out), .85), .0005, .1)


def alien_chatter(rng):
    """One small creature: seven syllables of a take, each with its own vowel, hard consonants, two breaths, and a last word that slides down."""
    x = shelf(take("round3/takes/AlienChatter_2"), [(120, -30), (260, -4), (400, 0), (9000, 0), (14000, -8)])
    vowels = {"a": (850, 1500), "i": (380, 2700), "o": (520, 950), "e": (560, 2100), "u": (380, 800)}
    said = [(.02, .235, -1, "oa", "k"), (.275, .53, 3, "ie", "t"), (.555, .74, -3, "ao", "b"), (None, "in"), (.77, .895, 2, "ui", "k"), (.91, 1.05, 5, "ea", "t"), (1.06, 1.25, -2, "oi", "g"),
            (None, "out"), (.275, .53, -3, "ia", "k")]
    out, at = np.zeros(n(2.4)), .012
    for word in said:
        if word[0] is None:
            wide = .11
            breath = band(rng.standard_normal(n(wide)), 1100, 3600) * np.sin(PI * time(wide) / wide) ** 1.5
            put(out, breath / rms(breath), at + .015, .11)
            at += wide + .035
            continue
        a, b, semi, mouth, first = word
        last = word is said[-1]
        h = bend(x[n(a):n(b)], [(0, semi - 1), (.35, semi), (.6, semi), (1, semi - 6)] if last else [(0, semi - 1.5), (.3, semi + .5), (1, semi)])
        h = h / rms(h)
        s = np.linspace(0, 1, len(h))
        tones = [np.zeros(len(h)), np.zeros(len(h))]
        for k, v in enumerate(mouth):                                            # the mouth moves from one vowel to the next
            for f in vowels[v]:
                tones[k] += band(h, f * .8, f * 1.25, .5)
        h = .35 * h + 1.3 * (tones[0] * (1 - s) + tones[1] * s)
        h = h / rms(h) * np.minimum(1, s * len(h) / n(.008)) * np.minimum(1, (1 - s) * len(h) / n(.10 if last else .025))
        under = bend(h, [(0, -7.3), (1, -7.3)])[:len(h)]                          # a second throat, a little out of tune
        under = band(under, 110, 800)
        h[:len(under)] += db(-12) * under / rms(under) * 1.2 + db(-15) * rasp(rng, h, 41, 150, 900)[:len(under)]
        for hz, gain in {"k": ((1900, .9), (3100, .4)), "t": ((3900, .8), (5600, .5)), "b": ((280, 1.2), (700, .4)), "g": ((900, .9), (1500, .5))}[first]:
            put(out, ring(rng, [(hz, 1, 1), (hz * 1.31, .5, .7)], .03, .004, .9), max(0, at - .012), gain * .9)
        put(out, h, at, [.85, 1, .8, 0, .85, 1.1, .85, 0, 1.0][said.index(word)] * .5)
        at += len(h) / RATE + .022
    out = out[:n(at + .22)]
    return ends(level(hall(rng, out, .3, 300, 4500, .14), .8), .001, .12)


def double_giggle(rng):
    """A warm chuckle as in the first version. Only its last two pulses are wrong: higher, and doubled."""
    x = take("before/DoubleGiggle") if (AUDIO / "before/DoubleGiggle.mp3").exists() else take("t78/before/DoubleGiggle")
    cut = n(.985)
    warm = shelf(x[:cut], [(70, -8), (140, 1), (220, 4), (500, 3), (1200, 0), (3000, -4), (9000, -8)])
    warm = ends(warm, .004, .015)
    end = x[cut:]
    end = shelf(bend(end, [(0, 2), (1, 2)]), [(90, -20), (150, -8), (240, 0), (500, 3), (3000, 0)])
    end = end / np.abs(end).max() * np.abs(warm).max() * .85
    out = np.zeros(n(1.62))
    put(out, warm, 0), put(out, end, .985)
    odd = np.zeros(len(out))
    put(odd, bend(end, [(0, .25), (1, .4)]), .985 + .035, db(-15) * 1.0)
    out = hall(rng, out, .28, 200, 3500, .10) + odd
    return ends(level(out, .8), .002, .12)


# ---------------------------------------------------------------- small hard things

def tick(rng, f, wide, dry=.35):
    """A grain or a claw on stone: more noise than tone, so it does not ring like a bubble."""
    size = n(wide)
    x = band(np.concatenate([rng.standard_normal(size), np.zeros(size)]), f * .6, f * 1.7)[:size]
    x = x / rms(x) * np.exp(-np.arange(size) / RATE / (wide / 7))
    t = np.arange(size) / RATE
    return one(x) + dry * np.sin(2 * PI * f * t) * np.exp(-t / (wide / 9))


def dust_trickle(rng):
    """Real grit from two takes, less of its hiss, with grains and pebbles that come faster and faster, and a scrape of rock."""
    long = 1.8
    size = n(long)
    a, b = (shelf(take(f"takes/DustTrickle_{k}"), [(150, -20), (400, -3), (1000, 2), (4000, 0), (6000, -5), (12000, -9)]) for k in (2, 1))
    a = even(np.concatenate([a, np.zeros(size)])[:n(1.05)], .25, .7, False)
    b = even(np.concatenate([b, np.zeros(size)])[n(.15):n(1.15)], .25, .7, False)
    bed = np.zeros(size)
    put(bed, ends(a / rms(a), .03, .25), .0), put(bed, ends(b / rms(b), .25, .1), .80)
    grow = curve([(0, .25), (.4, .55), (1.2, .85), (1.6, 1), (1.68, .8), (1.8, 0)], long)
    out = 1.25 * bed * grow
    at = .05
    while at < 1.64:                                                             # single grains, always closer together
        f = np.exp(rng.uniform(np.log(1000), np.log(4000)))
        put(out, tick(rng, f, rng.uniform(.006, .014)), at, rng.lognormal(0, .5) * 1.0)
        at += rng.exponential(.05 - .036 * at / 1.7) + .004
    for at in (.22, .55, .82, 1.02, 1.2, 1.33, 1.45, 1.55):                       # pebbles bounce
        f = rng.uniform(700, 1700)
        for hop, gain in ((0, 1), (.075, .5), (.12, .28), (.15, .15)):
            if at + hop < 1.66:
                put(out, tick(rng, f * (1 + hop), .022, .6), at + hop, gain * rng.uniform(2.6, 4))
    scrape = band(rng.standard_normal(size), 150, 420) / .11
    out += db(-14) * scrape * curve([(0, 0), (1.05, 0), (1.35, .8), (1.6, 1), (1.72, 0), (1.8, 0)], long) * drift(rng, long, .08, .5, 1.3)
    return ends(level(np.tanh(.28 * hall(rng, out, .4, 300, 4500, .16)), .72), .004, .1)


def sand_pour_loop(rng):
    """Eight seconds of a real stream with its swings taken out, grains that strike stone, and the room around it."""
    size = frames(7.2)
    out = np.zeros(size)
    for name, share in (("round3/takes/SandPourLoop_4", 1.), ("round3/takes/SandPourLoop_3", .8)):
        x = even(take(name)[n(.05):], .3, .9)
        peak = np.maximum(1, smooth(np.abs(x), .003) / (2.0 * rms(x)))             # crackling peaks come down
        x = x / peak
        x = close(x, .5, size)
        out += share * x / rms(x)
    out = shelf(out, [(120, -18), (350, -4), (600, 2), (3000, 2), (6000, -3), (11000, -10)])
    out = out / rms(out)
    stone = np.zeros(size)
    for _ in range(int(size / RATE * 55)):
        f = np.exp(rng.uniform(np.log(500), np.log(1900)))
        put(stone, tick(rng, f, rng.uniform(.008, .02)), rng.uniform(0, size / RATE), rng.lognormal(0, .5), True)
    for _ in range(14):
        put(stone, tick(rng, rng.uniform(900, 2300), .03, .8), rng.uniform(0, size / RATE), 4.2, True)
    out = out + .30 * stone / rms(stone) * 1.5 + .35 * band(rng.standard_normal(size), 500, 2600) / .3
    out = hall(rng, out, .5, 250, 4000, .28, True)
    out = even(out / rms(out), .5, .8)
    return np.tanh(.26 * out) * 1.0


def scorpion_nest(rng):
    """One scorpion, then many: claws in runs of 15 to 40 ms, shells that knock, and something damp underneath."""
    long = 2.4
    out = np.zeros(n(long))
    legs = [(.02, .75, 1.0), (.28, 1.0, .8), (.45, 1.55, .9), (.55, 1.7, .7), (.65, 1.6, .75), (.8, 1.9, .8), (.95, 2.0, .65), (1.25, 2.25, .55)]
    for start, stop, gain in legs:
        at, tone = start, rng.uniform(2300, 5000)
        while at < stop:
            run, pace = rng.integers(4, 9), rng.uniform(.015, .036)
            for k in range(run):
                put(out, tick(rng, tone * rng.uniform(.9, 1.12), rng.uniform(.007, .013), .5), at, gain * rng.uniform(.5, 1) * (1.4 if k == 0 else 1))
                at += pace * rng.uniform(.8, 1.2)
            at += rng.uniform(.07, .2)
    for at in (.3, .52, .74, .9, 1.06, 1.17, 1.38, 1.55, 1.74, 1.98):               # shell against shell
        f = rng.uniform(800, 1700)
        for k, gap in enumerate((0, rng.uniform(.02, .035))):
            put(out, ring(rng, [(f, 1, 1), (f * 1.62, .7, .7), (f * 2.75, .4, .4)], .05, .007, .5), at + gap, [.5, .3][k])
    for at in (.62, 1.0, 1.3, 1.62):                                               # dry scratches
        wide = rng.uniform(.06, .11)
        put(out, rasp(rng, rng.standard_normal(n(wide)), 90, 1300, 4200) * np.sin(PI * time(wide) / wide) ** 2, at, .16)
    wet = shelf(take("SlimeSquish"), [(80, -20), (200, 0), (1500, 0), (4000, -8), (9000, -20)])
    for at, semi, gain in ((.4, 3, .08), (.98, 5, .11), (1.5, 1, .09)):
        put(out, ends(one(pitch(wet, semi))[:n(.4)], .01, .1), at, gain)
    return ends(level(np.tanh(1.1 * hall(rng, out, .3, 300, 5500, .14)), .82), .001, .15)


def shop_power_cut(rng):
    """The mains hum with its lamps. A breaker falls, then five relays, and every time a row of tubes sputters out and the hum loses a layer."""
    long = 4.4
    out, t = np.zeros(n(long)), time(long)
    hum = np.concatenate([take("takes/PowerHum_2")[n(.1):n(3.8)]] * 2)
    lamp = take("takes/PowerLamp_1")
    lamp = np.tile(lamp[n(.02):int(len(lamp) * .93)], 9)
    hum, lamp = hum / rms(hum), lamp / rms(lamp)
    clunk = [take(f"takes/PowerClunk_{k}")[n(.08):n(.62)] for k in (1, 2)]
    clunk = [one(c) for c in clunk]
    cuts = [1.0, 1.45, 1.85, 2.38, 2.80]
    gain = np.ones(len(t))
    for k, c in enumerate([.58] + cuts):
        gain *= 1 - (1 - db([-3, -4, -4, -4.5, -5, -60][k])) * np.clip((t - c) / .05, 0, 1)
    sink = np.interp(t, [0, 1.8, 2.8, 4.4], [1, 1, .84, .7])                         # the note droops towards the end
    at = np.cumsum(sink).astype(int) % len(hum)
    out += .085 * hum[at] * gain
    for k, c in enumerate(cuts):                                                    # five rows of tubes buzz until their relay falls
        row = band(np.roll(lamp, 7000 * k), 700 + 300 * k, 6500)[:len(t)]
        out += .028 * row / rms(row) * (1 - np.clip((t - c) / .01, 0, 1)) * (.8 + .2 * drift(rng, long, .12, 0, 1))
    boom = np.sin(2 * PI * np.cumsum(np.interp(time(.4), [0, .06, .4], [68, 62, 58])) / RATE) * np.exp(-time(.4) / .075)
    big = bend(clunk[0], [(0, -5), (1, -5)])
    put(out, big, .58, .95), put(out, boom, .59, .55)
    for k, c in enumerate(cuts):
        x = shelf(bend(clunk[k % 2], [(0, 3 - k * 1.2), (1, 3 - k * 1.2)]), [(90, -14), (250, 0), (4000, 0), (9000, -6)])
        put(out, x, c, [1, .88, .95, .84, 1.05][k])
        at_ = c + .07
        for _ in range(rng.integers(3, 6)):                                          # sputter
            wide = rng.uniform(.012, .045)
            i = rng.integers(0, len(lamp) - n(.1))
            spark = shelf(lamp[i:i + n(wide)], [(300, -20), (900, 0), (7000, 3)]) if n(wide) > 64 else 0
            spark = spark / rms(spark) + .5 * band(rng.standard_normal(n(wide)), 1800, 7000) / .4
            put(out, ends(spark, .002, .006), at_, rng.uniform(.11, .2))
            at_ += wide + rng.uniform(.018, .06)
    out = hall(rng, out, 1.2, 120, 4000, .22)
    return ends(level(np.tanh(1.1 * out), .85), .05, .7)


# ---------------------------------------------------------------- places

def swells(rng, size, points):
    """A curve in dB around the loop, smooth and without a seam."""
    at, v = zip(*points)
    at, v = np.array(at) * size, np.array(v, float)
    i = np.arange(size)
    y = np.interp(i, np.concatenate([[at[-1] - size], at, [at[0] + size]]), np.concatenate([[v[-1]], v, [v[0]]]))
    k = n(.8)
    return smooth(smooth(np.concatenate([y[-k:], y, y[:k]]), .4), .4)[k:-k]


def room(rng):
    """The office at night: warm air from the vent, a radiator that ticks, wood that settles, one car far below."""
    size = frames(24)
    long = size / RATE
    fan = band(rng.standard_normal(size), 90, 420)
    fan = fan / rms(fan)
    x = take("round3/takes/Room_1")
    x = close(even(shelf(x, [(55, -30), (80, -6), (150, 0), (900, 0), (2500, -9), (8000, -18)])[:n(19.8)], 1.5, .8, False), 1.5, frames(18))
    x = np.tile(x, 2)
    x = np.concatenate([x[:size - n(1)], x[size - n(1):size] * np.linspace(1, 0, n(1)) + x[len(x) // 2 - n(1):len(x) // 2] * np.linspace(0, 1, n(1))])   # ends where it began
    out = .75 * x / rms(x) + .55 * fan
    out *= db(swells(rng, size, [(0, 0), (.2, 1), (.45, -.8), (.7, .8), (.9, -.5)]))
    out = out / rms(out) * db(-37.5)
    car = band(rng.standard_normal(size), 70, 330)
    s = np.arange(size) / size
    car = car / rms(car) * (np.exp(-((s - .36) / .075) ** 2) + .6 * np.exp(-((s - .82) / .06) ** 2))
    out += car * db(-40.5)
    small = np.zeros(size)
    for at, f, gain in ((3.1, 640, .5), (3.55, 660, .35), (4.3, 650, .4), (14.8, 610, .45), (15.5, 625, .3), (17.1, 615, .35)):                       # the radiator
        put(small, ring(rng, [(f, 1, 1), (f * 2.76, .4, .5), (f * 5.4, .15, .3)], .25, .035, .12), at, gain, True)
    for at, base in ((11.2, 190), (20.6, 165)):                                    # wood settles: a few slow stick slips
        for k in range(7):
            put(small, tick(rng, base * rng.uniform(.95, 1.1) * (1 + .03 * k), .05, 1.2), at + k * .055 + rng.uniform(0, .02), .5 * np.sin(PI * (k + 1) / 8), True)
    small = hall(rng, small, .6, 150, 3000, .4, True)
    return out + small * db(-24)


def room_graveyard(rng, owl=-33.489, real=.8294, dark=-5.4451, low=-1.1978, leaf=.6165, deep=1.1263, bed=-1., gusts=None, calls=None):
    """Gusts of four to seven seconds that sigh through bare branches, dry leaves, and an owl that gets an answer from far away."""
    size = frames(24)
    long = size / RATE
    gust = swells(rng, size, gusts or [(0, -5), (.1, 2), (.2, -3), (.27, -6), (.42, 3.5), (.53, -2), (.6, -6), (.74, 2.5), (.86, -1), (.93, -5)])
    push = (gust + 6) / 9.5
    wind = [even(take(f"round3/takes/ColdWind_{k}"), 1.2, .8, False) for k in (1, 2, 3)]
    out = np.zeros(size)
    for k, (x, soft) in enumerate(zip(wind, (1., .7, .5))):                          # three recordings of wind, blended around the loop
        k_ = n(1.)
        x = close(x, 1., len(x) - k_ - 1)
        x = np.tile(x, size // len(x) + 2)
        out += soft * close(x / rms(x), 2., size) if len(x) > size + n(2.) else 0
    calm, wild = shelf(out, [(60, -20), (140, -3), (250, 0), (900, -6), (1800, -18), (6000, -32)]), shelf(out, [(60, -20), (160, -4), (300, 0), (1500, -3), (4000, -12), (9000, -24)])
    calm, wild = calm / rms(calm), wild / rms(wild)
    out = .75 * calm * db(gust * .5 * deep) + 1.05 * wild * db(gust * deep) * np.clip(push, .05, 1)
    leaves = grains(rng, long, 160, 1800, 5200, True)[:size]
    leaf = band(rng.standard_normal(size), 1800, 4500)
    out += leaf * (.10 * leaves + .05 * leaf / rms(leaf)) * np.clip(push, 0, 1) ** 2.5 * drift(rng, long, .2, .2, 1.4)[:size]
    out = out / rms(out) * db(-31)
    owls = np.zeros(size)

    def hoot(at, hz, end, wide, gain):
        t = time(wide)
        s = t / wide
        ph = 2 * PI * np.cumsum((hz + (end - hz) * s ** 1.5) * (1 + .004 * np.sin(2 * PI * 5 * t))) / RATE
        air = band(rng.standard_normal(len(t)), hz * .8, hz * 2)
        put(owls, (np.sin(ph) + .12 * np.sin(2 * ph) + .08 * air / rms(air)) * np.sin(PI * s ** .8) ** 1.2, at, gain, True)
    for at, up, gain in calls or ((6.0, 1, 1), (14.9, 1.09, .5)):
        hoot(at, 445 * up, 425 * up, .34, (.8 if not calls else 1.25) * gain), hoot(at + .62, (425 if not calls else 385) * up, 352 * up, .72, gain)
    call = band(take("takes/RoomGraveyard_1")[n(7.6):n(10.2)], 300, 1500, .2)
    call = ends(one(call), .1, .3)
    owls *= 1 - real
    put(owls, call, 5.6, 2.2 * real, True), put(owls, shelf(pitch(call, 2), [(300, 0), (900, -8), (2000, -20)]), 14.4, 1.2 * real, True)
    owls = shelf(hall(rng, owls, 1.6, 250, 1800, 1., True), [(700, 0), (1400, -8)])
    return shelf(out, [(80, low), (400, 0), (1500, dark * .5), (4000, dark), (6000, dark - 4)]) * db(bed) + owls * db(owl)


def room_cavern(rng, body=1., splash=1., wet=1.3):
    """Slow air in a big hall of stone, and drops that fall when they like: a small splash, then the hollow note of the pool, then the walls."""
    size = frames(22)
    long = size / RATE
    x = take("round3/takes/RoomCavern_1")[n(1.0):n(12.6)]                          # the part without its loud drop
    x = even(x, .8, .8, False)
    x = close(x, 1.2, frames(10.2))
    x = np.tile(x, 3)[:size]
    k = n(1.2)
    x[-k:] = x[-k:] * np.cos(np.linspace(0, PI / 2, k)) + np.roll(np.tile(x[:frames(10.2)], 1), k)[:k] * np.sin(np.linspace(0, PI / 2, k))
    air = band(rng.standard_normal(size), 80, 210)
    x = shelf(x, [(60, -8), (120, 0), (1000, -1), (3000, -6), (9000, -10)])
    bed = .7 * x / rms(x) + .75 * air / rms(air)
    bed = bed / rms(bed) * db(swells(rng, size, [(0, 0), (.17, 2.3), (.34, -1.5), (.55, 2), (.70, -1.8), (.86, 1.4)]))
    drops = np.zeros(size)
    for at, hz, gain in ((1.3, 880, .9), (3.1, 640, .55), (3.42, 660, .3), (7.4, 1040, 1), (9.2, 760, .5), (13.9, 930, .85), (15.6, 1130, .4), (15.85, 1100, .25), (19.7, 700, .9)):
        t = time(.16)
        drop = .8 * np.sin(2 * PI * np.cumsum(hz * (1 + .35 * np.minimum(1, t / .05))) / RATE) * np.exp(-t / .034) * np.sin(PI / 2 * np.minimum(1, t / .012)) ** 2
        hit = band(rng.standard_normal(len(t)), 2000, 5200)
        drop = body * drop + .20 * splash * hit / rms(hit) * np.exp(-t / .010) * np.minimum(1, t / .006)
        put(drops, drop, at, gain, True)
        for _ in range(3):                                                        # little drops that jump up again
            put(drops, tick(rng, rng.uniform(2200, 4600), .012, .5), at + rng.uniform(.03, .12), .22 * gain, True)
    echo = hall(rng, drops, 2.3, 350, 2600, 1.0, True) - drops
    drops = drops + wet * echo
    return bed * db(-31.5) + drops * db(-23)


# ---------------------------------------------------------------- music

TRIADS = {"C": (0, 4, 7), "Dm": (2, 5, 9), "Em": (4, 7, 11), "F": (5, 9, 0), "G": (7, 11, 2), "Am": (9, 0, 4)}


def heard_chords(x, half):
    """Which chord of C major sounds in every half bar, from the notes that are really there."""
    f = np.fft.rfftfreq(half, 1 / RATE)
    m = (f > 80) & (f < 1200)
    note = np.round(12 * np.log2(f[m] / 440) + 69).astype(int) % 12
    out, last = [], None
    for i in range(len(x) // half):
        p = np.sqrt(np.bincount(note, np.abs(np.fft.rfft(x[i * half:(i + 1) * half] * np.hanning(half)))[m] ** 2 / f[m], 12))
        score = {k: p[t[0]] * 1.2 + p[t[1]] + p[t[2]] - .35 * sum(p[j] for j in range(12) if j not in t) + (.12 * p.max() if k == last else 0) for k, t in TRIADS.items()}
        last = max(score, key=score.get)
        out.append(last)
    return out


def tines(midi, seconds, hard=1.):
    """An electric piano: a warm body, a small bell at the start, a slow tremble."""
    t = time(seconds)
    hz = 440 * 2 ** ((midi - 69) / 12)
    x = np.sin(2 * PI * hz * t + (.9 * hard * np.exp(-t / .45)) * np.sin(2 * PI * hz * t)) * np.exp(-t / 1.1) + .10 * hard * np.sin(2 * PI * hz * 7 * t) * np.exp(-t / .06)
    return x * np.minimum(1, t / .004) * np.minimum(1, (seconds - t) / .08) * (1 + .12 * np.sin(2 * PI * 4.6 * t))


def reedpipe(midi, seconds):
    """A muted clarinet, for the answers."""
    t = time(seconds)
    hz = 440 * 2 ** ((midi - 69) / 12) * (1 + .004 * np.sin(2 * PI * 5 * t) * np.minimum(1, t / .3))
    ph = 2 * PI * np.cumsum(hz) / RATE
    return sum(np.sin(k * ph) / k ** 1.7 for k in (1, 3, 5, 7)) * np.minimum(1, t / .035) * np.minimum(1, (seconds - t) / .07)


def music(rng):
    """The lobby track without its fade: forty bars, and what still rings after the last one runs on under the first.
    An electric piano plays the chords that are heard, and every eight bars a clarinet answers with a little joke."""
    x = take("t78/before/Music", 2)
    beat = 60 / 92
    long = frames(160 * beat)
    out = []
    for side in x:
        y = side[:long].copy()
        k = n(1.6)
        y[:k] += side[long:long + k] * np.linspace(1, 0, k) ** 2 * np.minimum(1, np.arange(k) / n(.004))
        y[-n(.004):] *= np.linspace(1, .8, n(.004))
        out.append(y)
    y = np.array(out)
    fast, slow = (np.sqrt(smooth((y ** 2).mean(0), w)) for w in (.006, .12))
    y = y * np.clip(slow / np.maximum(fast, 1e-6), db(-3), 1)                         # the plucks of the guitar start softer
    y = shelf(y, [(30, -5), (90, -2), (140, 1.5), (260, 2), (900, 1), (1500, 0), (3000, -4), (4800, -8), (9000, -10), (16000, -10)])
    chords = heard_chords(x.mean(0)[:long], n(2 * beat))
    piano, pipe = np.zeros((2, long)), np.zeros(long)
    for i, c in enumerate(chords):
        keys = sorted(52 + (k - 52) % 12 + (12 if (k - 52) % 12 < 3 else 0) for k in TRIADS[c])
        for at, share, hard in ((0, 1, 1), (1.5, .55, .7)) if i % 2 == 0 else ((0, .8, .8), (.75, .45, .6)):
            for j, k in enumerate(keys):
                tone = tines(k, 1.25, hard)
                for side, pan in enumerate((.8 - .2 * j, .4 + .2 * j)):
                    put(piano[side], tone, (2 * i + at) * beat + .012 * j, share * pan, True)
    jokes = [[(0, 76, .4), (.5, 79, .4), (1, 81, .9), (2.5, 79, .4), (3, 76, 1.2)], [(0, 81, .4), (.5, 79, .4), (1, 76, .4), (1.5, 74, .4), (2, 72, 1.4)],
             [(0, 79, .3), (.33, 79, .3), (.67, 79, .3), (1, 84, 1), (2.5, 81, .4), (3, 79, 1.)]]
    for k, bar in enumerate((7, 15, 23, 31, 39)):
        for at, midi, wide in jokes[k % 3]:
            put(pipe, reedpipe(midi, wide * beat), (4 * bar + at) * beat, 1, True)
            for side in (0, 1):                                                       # the piano plays the answer too, an octave lower
                put(piano[side], tines(midi - 12, wide * beat + .5, 1.2), (4 * bar + at) * beat, 1.1, True)
    pipe = hall(rng, pipe, .9, 300, 4000, .3, True)
    piano = shelf(piano, [(110, -9), (220, 0), (2500, 0), (6000, -6)])
    loud = rms(y)
    y = y + piano / rms(piano) * loud * db(-5.5) + pipe / rms(pipe) * loud * db(-19)
    return np.tanh(y / np.abs(y).max() * 1.15) * .92


def pluck(hz, seconds, bright=1.):
    """The hook: something between a marimba and a toy trumpet."""
    t = time(seconds)
    x = sum(np.sin(2 * PI * hz * k * d * t + k) / k ** 1.25 * np.exp(-t * (2.5 + 1.6 * k / bright)) for k in range(1, 9) for d in (.997, 1.003) if hz * k < 11000)
    x += .5 * np.sin(2 * PI * hz * 4 * t) * np.exp(-t / .025)
    return x * np.minimum(1, t / .003) * np.minimum(1, (seconds - t) / .03)


def problem_music(rng, lead=0., claps=1., deep=0.):
    """The track we had, levelled, with its hole filled and a tune on top. 128 beats a minute, 16 bars, A minor and C major share the notes of the tune."""
    beat = 60 / 128
    size = n(64 * beat)
    x = take("t78/before/ProblemMusic")[:size]
    b = lambda k: n(k * beat)
    x[b(28):b(32)] = x[b(24):b(28)]                                                  # the hole is one bar long
    t = np.arange(size) / RATE
    half = 32 * beat
    x = x * db(np.interp(t, [0, half - .01, half, size / RATE], [4, 4, -2, -2]))
    low = band(x[b(32):b(64)], 62, 230)                                               # the bass of the second half plays under the first as well
    out = x.copy()
    out[:b(32)] += low * db(-2.5)
    note = lambda k: 440 * 2 ** (k / 12)
    riff = [[(0, 7, .5), (.75, 7, .5), (1.5, 10, .5), (2, 7, .75), (3, 3, .5), (3.5, 5, .5)], [(0, 7, .5), (.75, 5, .5), (1.5, 3, .5), (2, 0, 1.2), (3.5, -2, .5)],
            [(0, 0, .5), (.75, 3, .5), (1.5, 5, .5), (2, 7, .75), (3, 10, .5), (3.5, 7, .5)], [(0, 5, .5), (.75, 3, .5), (1.5, 5, .5), (2, 3, 1.2)]]
    last = [(0, 5, .5), (.75, 7, .5), (1.5, 10, .5), (2, 12, .5), (2.5, 10, .5), (3, 7, .5), (3.5, 5, .5)]
    tune = np.zeros(size)
    for k in range(16):
        for at, step, wide in (last if k in (7, 15) else riff[k % 4]):
            put(tune, pluck(note(step), wide * beat + .12), (4 * k + at) * beat, 1, True)
            if k % 8 >= 4:                                                            # the second time with a third voice above
                put(tune, pluck(note({12: 15, 10: 15, 7: 12, 5: 10, 3: 7, 0: 3, -2: 3}[step]), wide * beat + .1), (4 * k + at) * beat, .45, True)
    delay = np.roll(tune, n(.75 * beat)) * .28 + np.roll(tune, n(1.5 * beat)) * .1
    tune = hall(rng, tune + delay, .8, 400, 6000, .15, True)
    out += tune / rms(tune) * db(-16.5 + lead)
    hits = np.zeros(size)
    for k in range(64):
        if k >= 32:                                                                  # the kick of the second half as strong as in the first
            t_ = time(.22)
            put(hits, np.sin(2 * PI * np.cumsum(52 + 95 * np.exp(-t_ / .018)) / RATE) * np.exp(-t_ / .07) + .25 * np.exp(-t_ / .002) * rng.standard_normal(len(t_)), k * beat, 1.15, True)
        if k % 2:
            c = song.clap()
            put(hits, c / np.abs(c).max() * rng.uniform(.9, 1), k * beat, 1.9 * claps, True)
        t_ = time(.13)
        put(hits, np.sin(2 * PI * 105 * t_) * np.minimum(1, t_ / .003) * np.exp(-t_ / .045), k * beat, .55, True)   # a round knock that small speakers can play
        for half_ in (.5,):
            hat = band(rng.standard_normal(n(.05)), 6500, 13000) * np.exp(-time(.05) / .012)
            put(hits, hat / np.abs(hat).max(), (k + half_) * beat, .13 if k < 32 else .07, True)
    for start in (28, 60):                                                            # a roll into the next half
        for i in range(16):
            s = band(rng.standard_normal(n(.09)), 250, 5500) * np.exp(-time(.09) / .025)
            put(hits, s / np.abs(s).max(), (start + i / 4) * beat, .10 + .022 * i, True)
    out += hits * .22
    out = shelf(out, [(35, -5 + deep), (62, -3 + deep), (90, 0), (5500, 0), (7500, -2), (14000, -2)])
    env = np.sqrt(smooth(np.concatenate([out, out, out]) ** 2, .012))[size:2 * size]
    out = out * np.minimum(1, (.27 / np.maximum(env, 1e-6)) ** .7)                    # the loudest hits come down to the others
    return np.tanh(out * 1.35) * .85


def tuned(x, target, seconds, mouth=1.):
    """Sings a spoken word on one note and keeps the mouth of the speaker: every pulse of the voice is cut out and set at a new distance (PSOLA)."""
    hop, win = 240, 2048
    low, high = RATE // 420, RATE // 75
    y = np.pad(x, win)
    marks_f = []
    for i in range(0, len(x), hop):
        c = y[i + win - win // 2:i + win + win // 2] * np.hanning(win)
        r = np.fft.irfft(np.abs(np.fft.rfft(c, 2 * win)) ** 2)[:high + 1]
        k = int(np.argmax(r[low:high])) + low
        marks_f.append(k if r[0] > 1e-6 and r[k] > .35 * r[0] else 0)
    f = np.array(marks_f)
    good = f[f > 0]
    mid = np.median(good) if len(good) else RATE / 150
    f = np.where((f > mid * 1.9) | (f < mid / 1.9), 0, f)
    voiced = f > 0
    period = np.where(voiced, f, mid)
    marks, at = [], 0
    while at < len(x):
        p = int(period[min(at // hop, len(period) - 1)])
        a = max(0, at - p // 4)
        at = a + int(np.argmax(np.abs(x[a:at + p // 4 + 1])))
        marks.append((at, p, bool(voiced[min(at // hop, len(voiced) - 1)])))
        at += p
    out, t = np.zeros(int(seconds * RATE) + 4 * high), 0.
    where = np.array([m[0] for m in marks])
    stretch = min(1.35, max(.75, seconds * RATE / len(x)))
    while t < min(len(x) * stretch, seconds * RATE):
        i = int(np.argmin(np.abs(where - t / stretch)))
        at, p, v = marks[i]
        s = t / RATE
        natural = np.clip(mid / p, .8, 1.25) ** .25
        now = RATE / (target * natural * (1 + .012 * np.sin(2 * PI * 5.5 * s) * min(1, s / .15)) * (1 - .06 * np.exp(-s / .03))) if v else p
        grain = np.zeros(2 * p)
        a, b = max(0, at - p), min(len(x), at + p)
        grain[a - at + p:b - at + p] = x[a:b]
        if mouth != 1:                                                                # above 1: a bigger head, a deeper colour at the same note
            grain = np.interp(p + (np.arange(2 * p) - p) / mouth, np.arange(2 * p), grain)
        j = int(t)
        grain = grain * np.hanning(2 * p)
        lo = j - p
        put_from = max(0, -lo)
        out[lo + put_from:lo + 2 * p] += grain[put_from:]
        t += now
    return out[:int(seconds * RATE)]


def squeeze(midi_from_a4, seconds, rng):
    """One stab of an accordion: three reeds a little apart, the breath of the bellows, a quick swell."""
    t, hz = time(seconds), 440 * 2 ** (midi_from_a4 / 12)
    x = sum(np.sin(2 * PI * hz * d * k * t + k * d * 7) * (1 if k % 2 else .75) / k ** .9 for d in (.992, 1, 1.008) for k in range(1, 22) if hz * k < 10000)
    air = band(rng.standard_normal(len(t)), 900, 4500)
    return (x / rms(x) + .12 * air / rms(air)) * np.minimum(1, t / .022) * np.minimum(1, (seconds - t) / .06)


def brainrot_song(rng):
    """16 beats of 600 ms. On every beat a dry clap, a sung syllable and a stab of the accordion, then at least 150 ms of nothing, in which everybody freezes."""
    BEAT, putl, note = song.BEAT, song.put, song.note
    box, voice, hands, tuba = (np.zeros(song.LONG) for _ in range(4))
    chords = [(-7, -3, 0), (-7, -3, 0), (-14, -10, -7), (-12, -8, -5)] * 2
    chords[6:] = [(-12, -8, -5), (-7, -3, 0)]
    tune = [-7, -3, 0, -3, 2, 2, 2, 0, 0, -3, -5, -3, -5, -5, -7, -7]
    take_ = take("t78/takes/BrainrotVoice")                                          # from, how long, in seconds
    said = [((.80, .30), (1.80, .40)), ((3.09, .19), (3.50, .13)), ((3.91, .42),), ((5.31, .18), (5.54, .15)), ((5.77, .15),), ((6.03, .17),), ((6.41, .40),), ((3.70, .14), (1.51, .12)),
            ((.80, .30),), ((1.80, .42),), ((5.31, .18), (5.54, .15)), ((3.91, .42),), ((5.77, .15),), ((6.03, .17),), ((3.09, .19), (3.50, .13)), ((6.41, .42),)]
    for i, k in enumerate(tune):
        c = chords[i // 2]
        for j, m in enumerate((c[0] - 12, *c)):
            putl(box, squeeze(m, .24, rng), i * BEAT, .5 if j else .7)
            if i % 2:
                putl(box, squeeze(m, .13, rng), (i + .5) * BEAT, .4)
        putl(box, squeeze(k + 12, .30, rng), i * BEAT, .7)
        t = time(.26)
        low = note(c[0] - 24 + (7 if i % 4 == 3 else 0))
        putl(tuba, sum(np.sin(2 * PI * low * h * t) / h ** 1.6 for h in range(1, 7)) * np.minimum(1, t / .015) * np.minimum(1, (.26 - t) / .08), i * BEAT)
        at = 0.
        for a, wide in said[i][:2]:
            room_ = .42 - at
            if room_ < .1:
                break
            x = take_[n(a):n(a + wide)]
            y = tuned(x, note(k - 12 + (2 if at else 0)), min(room_, max(wide, .17)))
            putl(voice, ends(y / rms(y), .003, .04), i * BEAT + n(at))
            at += len(y) / RATE + .01
        c = pitch(song.clap(), rng.uniform(-1, 1))[:n(.085)]
        putl(hands, c / np.abs(c).max() * np.minimum(1, (n(.085) - np.arange(len(c))) / n(.02)) * rng.uniform(.92, 1), i * BEAT)
    voice = shelf(voice, [(100, -12), (200, 0), (900, 2), (1100, 6), (1800, 3), (3200, 4), (9000, 0)])
    box = shelf(box, [(120, -6), (400, 0), (2600, 2), (5000, -6), (9000, -18)])
    mix = voice / rms(voice) * 1.3 + box / rms(box) * .2 + tuba / rms(tuba) * .2
    mix = np.tanh(mix / rms(mix) * .55) * .62
    mix += hands * 1.05
    return np.tanh(mix * .85) * .95


MAKE = {"GooseHonk": goose_honk, "PenguinHonk": penguin_honk, "GooseHiss": goose_hiss, "AlienChatter": alien_chatter, "DoubleGiggle": double_giggle, "DustTrickle": dust_trickle, "SandPourLoop": sand_pour_loop,
        "ScorpionNest": scorpion_nest, "ShopPowerCut": shop_power_cut, "Room": room, "RoomGraveyard": room_graveyard, "RoomCavern": room_cavern, "Music": music, "ProblemMusic": problem_music,
        "BrainrotSong": brainrot_song}
EARLY = {"Music": .03, "ProblemMusic": .03, "BrainrotSong": .014}                        # a decoder fades the first 12 ms in, so the file starts just before the beat and not on it
LOOPS = {"SandPourLoop", "Room", "RoomGraveyard", "RoomCavern", "Music", "ProblemMusic", "BrainrotSong"}

if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    to = pathlib.Path(sys.argv[1])
    to.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or MAKE:
        x = MAKE[name](np.random.default_rng(11))
        x = np.roll(x, n(EARLY.get(name, 0)), -1)
        if name in LOOPS:
            x[..., -n(.004):] *= np.linspace(1, 0, n(.004))                              # and it ends on nothing, or the join would click
        (write_loop if name in LOOPS else write)(to / f"{name}.mp3", x)
        print(name, round(x.shape[-1] / RATE, 2), "s, peak", round(float(np.abs(x).max()), 2), "power", round(float(20 * np.log10(np.std(x))), 1), "dB", flush=True)
