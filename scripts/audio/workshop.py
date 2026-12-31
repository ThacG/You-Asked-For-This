"""Builds or repairs sounds from code, without spending credits. Every one follows what the ear asked for, see docs/RATINGS.md.

    assets/.local/Tools/ears/venv/Scripts/python.exe scripts/audio/workshop.py <folder> [names]

Reads the versions in use and writes mp3 files into <folder>. Then rate them with scripts/quality/trial.py.
Anything noisy is shaped in the frequency domain, so a loop has no seam by itself."""
import pathlib
import sys

import lameenc
import miniaudio
import numpy as np

ROOT, RATE = pathlib.Path(__file__).resolve().parents[2], 48000
HOMES = [ROOT / "assets/.local/Creatures/audio", ROOT / "assets/.local/BossDesk/audio"]
PI = np.pi


def read(name):
    at = next(h / f"{name}.mp3" for h in HOMES if (h / f"{name}.mp3").exists())
    d = miniaudio.decode_file(str(at), output_format=miniaudio.SampleFormat.FLOAT32, nchannels=1, sample_rate=RATE)
    return np.array(d.samples, float)


def write(at, x):
    e = lameenc.Encoder()
    e.set_bit_rate(160), e.set_in_sample_rate(RATE), e.set_channels(1), e.set_quality(2), e.silence()
    at.write_bytes(e.encode((np.clip(x, -1, 1) * 32767).astype(np.int16).tobytes()) + e.flush())


def n(seconds):
    return int(round(seconds * RATE))


def time(seconds):
    return np.arange(n(seconds)) / RATE


def db(v):
    return 10 ** (v / 20)


def band(x, low, high, soft=.35):
    """Keeps low to high, with soft shoulders, `soft` octaves wide."""
    f = np.maximum(np.fft.rfftfreq(len(x), 1 / RATE), 1)
    up, down = 1 / (1 + np.exp(-(np.log2(f / low)) / soft * 4)), 1 / (1 + np.exp((np.log2(f / high)) / soft * 4))
    return np.fft.irfft(np.fft.rfft(x) * up * down, len(x))


def curve(points, seconds):
    t, v = zip(*points)
    return np.interp(time(seconds), t, v)


def drift(rng, seconds, every, low, high):
    """A value that wanders without a seam at the end."""
    k = max(2, int(round(seconds / every)))
    v = rng.uniform(low, high, k)
    at = np.arange(n(seconds)) / n(seconds) * k
    i, f = at.astype(int) % k, at % 1
    f = f * f * (3 - 2 * f)
    return v[i] * (1 - f) + v[(i + 1) % k] * f


def put(out, x, at, gain=1., around=False):
    i = n(at)
    if around:
        out[(i + np.arange(len(x))) % len(out)] += gain * x
    elif i < len(out):
        part = x[:len(out) - i]
        out[i:i + len(part)] += gain * part


def hall(rng, x, seconds, low, high, wet, around=False):
    """The echo of a room: noise that dies away."""
    tail = rng.standard_normal(n(seconds * 1.2)) * 10 ** (-3 * time(seconds * 1.2) / seconds)
    tail = band(tail, low, high)
    tail /= np.sqrt(np.sum(tail ** 2))
    size = len(x) if around else len(x) + len(tail)
    if around and len(tail) > size:
        tail = tail[:size]
    y = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(tail, size), size)[:len(x)]
    return x + wet * y


def ring(rng, tones, seconds, die, click=.4):
    """Something small and hard is struck: a few tones that die away and a click."""
    t = time(seconds)
    x = sum(a * np.sin(2 * PI * f * t + rng.uniform(0, 6)) * np.exp(-t / (die * d)) for f, a, d in tones)
    return x + click * rng.standard_normal(len(t)) * np.exp(-t / .0012)


def smooth(x, seconds):
    k = max(1, n(seconds))
    return np.convolve(x, np.ones(k) / k, "same")


def pitch(x, semitones):
    f = 2 ** (semitones / 12)
    return np.interp(np.arange(0, len(x) - 1, f), np.arange(len(x)), x)


def seam(x, seconds):
    k = n(seconds)
    w = np.sin(np.linspace(0, PI / 2, k))
    y = x[:-k].copy()
    y[:k] = y[:k] * w + x[-k:] * w[::-1]
    return y


def level(x, peak):
    return x / np.abs(x).max() * peak


def ends(x, start=.002, stop=.02):
    x = x.copy()
    x[:n(start)] *= np.linspace(0, 1, n(start))
    x[-n(stop):] *= np.linspace(1, 0, n(stop)) ** 2
    return x


def loud(x, at, wide, gain):
    """Turns one moment up or down."""
    t = np.arange(len(x)) / RATE
    return x * (1 + (db(gain) - 1) * np.exp(-((t - at) / wide) ** 4))


def voice(rng, f0, formants, rough=.0, breath=.05):
    """A throat: pulses at f0 (one value for every sample) through a mouth made of formants (frequency, width, gain)."""
    size = len(f0)
    f0 = f0 * (1 + .012 * smooth(rng.standard_normal(size), .004) * np.sqrt(n(.004)))
    phase = np.cumsum(f0) / RATE
    saw = 2 * (phase % 1) - 1
    saw = saw + rough * np.sign(np.sin(PI * phase)) * np.abs(saw)            # every second pulse is stronger, which rasps
    saw = saw + breath * rng.standard_normal(size)
    f = np.maximum(np.fft.rfftfreq(size, 1 / RATE), 1)
    mouth = sum(g / (1 + ((f - c) / (w / 2)) ** 2) for c, w, g in formants) + .015
    return np.fft.irfft(np.fft.rfft(saw) * mouth, size)


def shop_power_cut(rng):
    """A building hums. Five relays drop, every time a row of tubes sputters out and the hum gets thinner, then nothing."""
    long = 4.2
    out, t = np.zeros(n(long)), time(long)
    cuts = [.75, 1.25, 1.6, 2.1, 2.65]
    for k, cut in enumerate(cuts):
        base = 100 * (1 + .0006 * k)                                                # one mains, so no chord
        sag = np.where(t < cut, 1, np.exp(-(t - cut) * 5))                      # the pitch sinks while it dies
        phase = 2 * PI * np.cumsum(base * (.55 + .45 * sag)) / RATE
        hum = sum(a * np.sin(h * phase) for h, a in ((1, 1), (2, .55), (3, .7), (5, .45), (7, .3), (9, .2), (11, .16), (15, .1)))
        buzz = band(rng.standard_normal(len(t)), 1800 + 500 * k, 5200 + 500 * k) * np.clip(np.sin(phase), 0, 1) ** 4
        gone = np.where(t < cut, 1, np.exp(-(t - cut) / .07))
        out += (.05 * hum + .11 * buzz) * gone
        tones = [(rng.uniform(.9, 1.1) * f, a, d) for f, a, d in ((310, 1, 1.4), (870, .8, 1), (1650, .6, .7), (2900, .4, .4))]
        clack = ring(rng, tones, .16, .009, 1.1)
        snap = band(rng.standard_normal(n(.09)), 500, 6500) * np.exp(-time(.09) / .010)
        put(out, snap, cut, .20), put(out, snap[::-1][-n(.03):] * np.linspace(1, 0, n(.03)), cut + .028, .10)
        put(out, clack, cut, .30 if k else .26), put(out, clack[::1], cut + .028, .13)
        thud = np.sin(2 * PI * 85 * time(.2)) * np.exp(-time(.2) / .045)
        put(out, thud, cut, .22 if k < 4 else .34)
        at = cut + .03
        for _ in range(rng.integers(3, 6)):                                       # the tubes flicker once more
            wide = rng.uniform(.012, .04)
            spark = band(rng.standard_normal(n(wide) + 600), 1500, 7500)[:n(wide)] * np.sin(2 * PI * 100 * time(wide) + 1) ** 2
            put(out, spark, at, rng.uniform(.10, .22))
            at += wide + rng.uniform(.015, .05)
    out = hall(rng, out, 1.1, 180, 5000, .32)
    return ends(level(out, .72), .03, .5)


def scorpion_nest(rng):
    """Eight pairs of claws run over stone, shells knock against each other."""
    long = 2.3
    out = np.zeros(n(long))
    for k in range(9):
        at, tone, gain = rng.uniform(0, .5), rng.uniform(1300, 3300), rng.uniform(.35, 1)
        stop = rng.uniform(1.5, 2.15)
        while at < stop:
            for _ in range(rng.integers(3, 8)):                                 # a short run, then a halt
                f = tone * rng.uniform(.85, 1.2)
                tap = ring(rng, [(f, 1, 1), (f * 1.73, .35, .6), (f * .46, .7, .9)], .045, rng.uniform(.005, .010), .28)
                put(out, tap, at, gain * rng.uniform(.4, 1))
                at += rng.uniform(.018, .052)
            at += rng.uniform(.03, .17)
    for _ in range(26):                                                       # shells
        f = rng.uniform(700, 1500)
        put(out, ring(rng, [(f, 1, 1), (f * 2.4, .4, .5)], .05, .006, .3), rng.uniform(.05, 2.05), rng.uniform(.25, .6))
    for _ in range(5):                                                        # gritty scrapes
        wide = rng.uniform(.05, .13)
        grit = band(rng.standard_normal(n(wide)), 1800, 6500) * np.abs(smooth(rng.standard_normal(n(wide)), .0012)) * 9 * np.sin(PI * time(wide) / wide) ** 2
        put(out, grit, rng.uniform(.1, 2), rng.uniform(.18, .4))
    out = out * curve([(0, .25), (.35, .8), (1, 1), (1.6, .8), (2.3, .1)], long)
    return ends(level(hall(rng, out, .35, 400, 6000, .22), .8), .003, .12)


def penguin_honk(rng):
    x = read("PenguinHonk")[n(.30):n(.76)]
    x = pitch(band(x, 260, 9000), -1.5)
    t = np.arange(len(x)) / RATE
    rasp = band(x * (np.abs((t * 47) % 1 * 2 - 1) ** 5), 700, 4200)
    one = .55 * x / np.abs(x).max() + rasp / np.abs(rasp).max()
    long = len(one) / RATE
    one = ends(one, .008, .06)
    out = np.zeros(n(long * 2 + .5))
    put(out, one[:n(long * .55)] * np.linspace(1, .0, n(long * .55)) ** .4, 0, .7), put(out, one, long * .55 + .10, 1)      # a short call, then the long one
    return ends(level(hall(rng, out, .5, 300, 5000, .16), .8), .003, .1)


def room(rng):
    x = loud(band(read("Room"), 65, 12000), 6.75, .55, -11)
    x = seam(x, 1.5)
    long = len(x) / RATE
    air = band(rng.standard_normal(len(x)), 150, 400)
    air = air / np.std(air) * db(-50) * drift(rng, long, 3, .85, 1.15)[:len(x)]
    return (x + air) * db(5)


def room_graveyard(rng):
    """Wind that comes and goes through bare trees, and an owl far away that gets an answer."""
    long = 20.
    size = n(long)
    noise = rng.standard_normal(size)
    low, mid, thin = band(noise, 90, 260), band(noise, 260, 700), band(rng.standard_normal(size), 700, 1500)
    gust = drift(rng, long, 2.6, .25, 1) ** 1.5
    wind = low / np.std(low) * (.55 + .45 * gust) + mid / np.std(mid) * .55 * gust + thin / np.std(thin) * .16 * gust ** 2
    leaves = band(rng.standard_normal(size), 2600, 6500)
    leaves = leaves / np.std(leaves) * .05 * gust ** 3 * drift(rng, long, .23, .1, 1.4)
    owls = np.zeros(size)

    def hoot(at, f, wide, gain):
        t = time(wide)
        pitch_ = f * (1 + .035 * np.sin(PI * np.minimum(t / wide, 1)) - .02 * t / wide) * (1 + .004 * np.sin(2 * PI * 5.5 * t))
        ph = 2 * PI * np.cumsum(pitch_) / RATE
        x = (np.sin(ph) + .16 * np.sin(2 * ph) + .05 * np.sin(3 * ph)) * np.sin(PI * np.clip(t / wide, 0, 1)) ** .7
        put(owls, x, at, gain, True)
    for at, f, gain in ((5.2, 372, 1), (13.4, 430, .45)):                       # hoo, hoo-hoo, hoo
        hoot(at, f, .30, .8 * gain), hoot(at + .62, f * 1.01, .15, .7 * gain), hoot(at + .83, f * 1.01, .17, .8 * gain), hoot(at + 1.32, f * .985, .40, gain)
    owls = hall(rng, owls, 1.3, 250, 1800, .45, True)
    out = wind * db(-39) + leaves * db(-39) + owls * db(-29)
    return out


def grains(rng, seconds, every, low, high, around):
    """Many tiny hard hits: random impulses, each through one of eight small bodies."""
    size, out = n(seconds), np.zeros(n(seconds))
    for k in range(8):
        hits = (rng.random(size) < every / 8 / RATE) * rng.lognormal(0, .55, size) * rng.choice([-1, 1], size)
        f = low * (high / low) ** ((k + rng.random()) / 8)
        wide = n(.012)
        body = band(np.concatenate([rng.standard_normal(wide), np.zeros(wide)]), f * .7, f * 1.5)[:wide] * np.exp(-np.arange(wide) / RATE / (.0009 + 1.0 / f))
        out += np.fft.irfft(np.fft.rfft(hits, size) * np.fft.rfft(body, size), size) * (low / f) ** .35
    return out / np.std(out)


def sand_pour_loop(rng):
    long = 6.
    size = n(long)
    flow = band(rng.standard_normal(size), 350, 3200)
    flow = flow / np.std(flow) * drift(rng, long, .35, .85, 1.15)
    fine, stone = grains(rng, long, 1500, 1100, 4200, True), grains(rng, long, 420, 400, 2200, True)
    fine, stone = np.tanh(fine * .6), np.tanh(stone * .5)
    out = .26 * flow + .55 * fine + .70 * stone * drift(rng, long, .5, .8, 1.2)
    for _ in range(16):
        f = rng.uniform(900, 2300)
        put(out, ring(rng, [(f, 1, 1), (f * 2.2, .5, .5)], .05, .005, .5), rng.uniform(0, long), rng.uniform(.8, 1.7), True)
    out = hall(rng, out, .5, 250, 4000, .30, True)
    return np.tanh(out / np.std(out) * .30) * .42


def dust_trickle(rng):
    long = 1.8
    shape = curve([(0, 0), (.06, .5), (.35, 1), (.8, .75), (1.2, .9), (1.65, .5), (1.78, 0)], long)
    puff = band(rng.standard_normal(n(long)), 900, 5000)
    out = (.16 * puff / np.std(puff) + .5 * grains(rng, long, 420, 1000, 4500, False)) * shape * drift(rng, long, .09, .4, 1.3)
    for at in sorted(rng.uniform(.1, 1.6, 9)):
        f, gain = rng.uniform(800, 2100), rng.uniform(1.5, 3.4)
        for hop in range(3):                                                   # a pebble bounces
            put(out, ring(rng, [(f, 1, 1), (f * 1.9, .5, .5)], .05, .006, .6), at + [0, .07, .115][hop], gain * [1, .5, .25][hop])
    return ends(level(hall(rng, out, .45, 300, 5000, .25), .6), .004, .08)


def goose_hiss(rng):
    x = band(read("GooseHiss")[n(.02):], 420, 11000)
    size = n(1.0)
    x = np.concatenate([x, np.zeros(max(0, size - len(x)))])[:size]
    t = time(1.0)
    push = curve([(0, 0), (.03, 1.25), (.12, 1), (.35, .8), (.42, 1.05), (.62, .75), (.85, .1), (1, 0)], 1.0) * drift(rng, 1.0, .11, .85, 1.12)
    air = band(rng.standard_normal(size), 1400, 7500)
    out = .55 * x / np.abs(x).max() + .16 * air / np.std(air) * push
    throat = band(rng.standard_normal(size), 350, 1300)
    out = out + db(-8) * throat / np.abs(throat).max() * push
    clack = ring(rng, [(620, 1, 1), (1350, .6, .7), (330, .6, 1.2)], .05, .004, .8)
    out = np.concatenate([np.zeros(n(.03)), out])
    put(out, clack, 0, .30), put(out, clack, .022, .16)
    return ends(level(out, .8), .001, .08)


def goose_honk(rng):
    def honk(wide, high):
        t = time(wide)
        f0 = high * np.interp(t / wide, [0, .06, .16, .75, 1], [.62, .72, 1, .95, .7])
        x = voice(rng, f0, [(430, 170, .55), (1180, 230, 1.1), (1750, 300, .85), (2900, 500, .3)], .75, .22)
        x = x / np.abs(x).max()
        deep = voice(rng, f0 / 2, [(230, 130, 1), (620, 200, .4)], .3, .05)
        x = np.tanh(1.8 * (x + .42 * deep / np.abs(deep).max()))
        return x * np.interp(t / wide, [0, .05, .2, .7, 1], [0, .8, 1, .85, 0])
    out = np.zeros(n(1.5))
    put(out, honk(.36, 345), .01, db(-2)), put(out, honk(.52, 365), .55, 1)
    return ends(level(hall(rng, out, .55, 250, 4500, .16), .85), .002, .15)


def alien_chatter(rng):
    x = read("AlienChatter")
    a, b, c = x[:n(.44)], x[n(.44):n(.98)], x[n(.98):]
    out = np.zeros(n(2.25))
    put(out, ends(a, .002, .03), .03), put(out, ends(pitch(b, -2.5), .004, .03), .56), put(out, ends(pitch(c, -1), .004, .06), 1.45)
    breath = band(rng.standard_normal(n(.13)), 900, 3800) * np.sin(PI * time(.13) / .13) ** 2
    put(out, breath, 1.27, .10)
    for at, f in ((.0, 2300), (.53, 900), (1.42, 1500)):                        # t, k and a wet click
        put(out, ring(rng, [(f, 1, 1), (f * 1.9, .6, .5)], .04, .005, 1), at, .22)
    t = np.arange(len(out)) / RATE
    throat = band(out * np.sin(2 * PI * 41 * t), 120, 900)
    out = out + db(-14) * throat / np.abs(throat).max() * np.abs(out).max()
    return ends(level(hall(rng, out, .35, 300, 4500, .2), .75), .002, .14)


def room_cavern(rng):
    x = read("RoomCavern")
    x = seam(loud(x, 9.7, .5, -7), .5)
    size, long = len(x), len(x) / RATE
    air = band(rng.standard_normal(size), 100, 300)
    gust = np.interp(np.arange(size), np.arange(n(long)), drift(rng, long, 3.1, .5, 1.2)) if n(long) != size else drift(rng, long, 3.1, .5, 1.2)
    drops = np.zeros(size)
    for at in (1.1, 3.0, 4.35, 6.8, 8.2, 11.4, 12.9, 15.2, 16.6):
        wide, f = .11, rng.uniform(750, 1500)
        t = time(wide)
        drop = np.sin(2 * PI * np.cumsum(f * (1 + .55 * t / wide)) / RATE) * np.exp(-t / .022) * np.minimum(1, t / .002)
        put(drops, drop, at, rng.uniform(.5, 1), True)
        if rng.random() < .5:
            put(drops, drop, at + rng.uniform(.13, .3), .3, True)
    drops = hall(rng, drops, 1.3, 400, 4500, .9, True)
    return db(-5) * x + air / np.std(air) * db(-38) * gust + drops * db(-15)


MAKE = {"ShopPowerCut": shop_power_cut, "ScorpionNest": scorpion_nest, "PenguinHonk": penguin_honk, "Room": room, "RoomGraveyard": room_graveyard, "SandPourLoop": sand_pour_loop,
        "DustTrickle": dust_trickle, "GooseHiss": goose_hiss, "GooseHonk": goose_honk, "AlienChatter": alien_chatter, "RoomCavern": room_cavern}

if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    to = pathlib.Path(sys.argv[1])
    to.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or MAKE:
        x = MAKE[name](np.random.default_rng(7))
        write(to / f"{name}.mp3", x)
        print(name, round(len(x) / RATE, 2), "s, peak", round(float(np.abs(x).max()), 2), "power", round(float(20 * np.log10(np.std(x))), 1), "dB")
