"""Fourth round, 31 December 2026: every sound the judge put below 8, rebuilt after its advice. Run from the root of the repository with the Python of the ears:

    <ears python> scripts/audio/recipes4.py <out folder> [names]

Takes are in assets/.local/Creatures/audio/takes, round3/takes and round4/takes. Everything random is seeded per name, so the same takes give the same sounds."""
import pathlib
import sys
import zlib

import lameenc
import miniaudio
import numpy as np

R = 44100
A = pathlib.Path("assets/.local/Creatures/audio")
O, T3, T4 = A / "takes", A / "round3/takes", A / "round4/takes"
rng = np.random.default_rng(1)


def n(s):
    return int(round(s * R))


def t(s):
    return np.arange(n(s)) / R


def load(at, a=0, b=None, pitch=0.0):
    x = np.array(miniaudio.decode_file(str(at), output_format=miniaudio.SampleFormat.FLOAT32, nchannels=1, sample_rate=R).samples, "f8")
    x = x[n(a):n(b) if b else None]
    if pitch:
        x = np.interp(np.arange(0, len(x) - 1, 2 ** (pitch / 12)), np.arange(len(x)), x)
    return fade(x, .004, .012)


def bend(x, semis):
    """semis: a number for every moment of the result, in semitones."""
    where = np.cumsum(2 ** (semis / 12))
    where = where[where < len(x) - 1]
    return np.interp(where, np.arange(len(x)), x)


def stretch(x, k, size=.05):
    """Longer or shorter at the same pitch."""
    w = n(size)
    hop = w // 4
    y, weight = np.zeros(int(len(x) * k) + w), np.zeros(int(len(x) * k) + w)
    win = np.hanning(w)
    x = np.pad(x, (0, w * 2))
    for a in range(0, len(y) - w, hop):
        b = min(int(a / k), len(x) - w)
        y[a:a + w] += x[b:b + w] * win
        weight[a:a + w] += win
    return y[:int(len(y) - w)] / np.maximum(weight[:int(len(y) - w)], .5)


def shape(x, points):
    """A curve of gains in dB over frequency: [(Hz, dB), ...], straight lines between them on a scale of octaves."""
    f = np.fft.rfftfreq(len(x), 1 / R)
    hz, db = zip(*points)
    return np.fft.irfft(np.fft.rfft(x) * 10 ** (np.interp(np.log2(f + 1), np.log2(np.array(hz) + 1), db) / 20), len(x))


def band(x, low=None, high=None):
    """Keeps what is between low and high."""
    f, g = np.fft.rfftfreq(len(x), 1 / R), 1.0
    if low:
        g = g / np.sqrt(1 + (low / np.maximum(f, 1e-3)) ** 6)
    if high:
        g = g / np.sqrt(1 + (f / high) ** 6)
    return np.fft.irfft(np.fft.rfft(x) * g, len(x))


def bell(x, low, high, db):
    return shape(x, [(low * .7, 0), (low, db), (high, db), (high * 1.4, 0)])


def env(x, points):
    """Gains in dB over time: [(seconds, dB), ...]."""
    at, db = zip(*points)
    return x * 10 ** (np.interp(np.arange(len(x)) / R, at, db) / 20)


def fade(x, up=.003, down=.02):
    x = x.copy()
    a, b = min(n(up), len(x) // 2), min(n(down), len(x) // 2)
    if a:
        x[:a] *= np.linspace(0, 1, a)
    if b:
        x[-b:] *= np.linspace(1, 0, b) ** 2
    return x


def mean_over(p, w):
    """The average around every sample, without the slow convolution."""
    c = np.cumsum(np.concatenate([np.zeros(w // 2 + 1), p, np.zeros(w - w // 2 - 1)]))
    return np.maximum(c[w:] - c[:-w], 0) / w


def loud(x):
    e = mean_over(x ** 2, n(.1)) if len(x) > n(.1) else x ** 2
    return 10 * np.log10(max(np.mean(e[e >= e.max() * .1]), 1e-12))


def unit(x, db=0.0):
    """Every layer starts equally loud, then db is added."""
    return x * 10 ** ((db - 18 - loud(x)) / 20)


def even(x, amount=.6, size=.4, wrap=False):
    """Narrows the swings of the level."""
    p = x ** 2
    if wrap:
        p = np.concatenate([p[-n(size):], p, p[:n(size)]])
    e = np.sqrt(mean_over(p, n(size)))
    if wrap:
        e = e[n(size):-n(size)]
    e = np.maximum(e, np.median(e) * .25)
    return x * (np.median(e) / e) ** amount


def squash(x, over=2.0):
    """Peaks that stick out bend down."""
    top = np.percentile(np.abs(x), 99.7) * 10 ** (-over / 40)
    return np.where(np.abs(x) > top, np.sign(x) * (top + top * .5 * np.tanh((np.abs(x) - top) / (top * .5))), x)


def noise(s, low=None, high=None):
    return band(rng.standard_normal(n(s)), low, high)


def tone(hz, s=None):
    """hz is a number or one for every moment."""
    hz = np.full(n(s), hz) if np.isscalar(hz) else hz
    return np.sin(2 * np.pi * np.cumsum(hz) / R)


def ring(partials, s, attack=.002):
    """Something struck: [(Hz, loudness, how fast it dies)]."""
    x = sum(g * tone(f, s) * np.exp(-t(s) * d) for f, g, d in partials)
    return fade(x, attack, .01)


def tick(low, high, s=.012, die=300):
    return unit(fade(noise(s + .004, low, high) * np.exp(-t(s + .004) * die), .0007, .003))


def chirp(a, b, s, die=20.0):
    return fade(tone(a * (b / a) ** (t(s) / s)) * np.exp(-t(s) * die), .004, .012)


def hall(x, length=1.5, die=4.2, wet=.3, low=120, high=3800, wait=.018):
    t_ = t(length)
    room = band(np.random.default_rng(3).standard_normal(len(t_)) * np.exp(-t_ * die), low, high)
    room[:n(wait)] = 0
    size = len(x) + len(room)
    y = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(room, size), size)
    y *= wet * np.sqrt(np.sum(x ** 2) / max(np.sum(y ** 2), 1e-20))
    y[:len(x)] += x
    return y


class Mix:
    def __init__(self, seconds, loop=False):
        self.y, self.loop = np.zeros(n(seconds)), loop

    def add(self, x, at=0.0, db=None):
        """db: brought to the usual loudness and then moved by so much. Without db it goes in as it is."""
        x = x if db is None else unit(x, db)
        a = n(at)
        if self.loop:                                              # what runs over the end comes back at the start
            np.add.at(self.y, (a + np.arange(len(x))) % len(self.y), x)
        else:
            m = max(0, min(len(x), len(self.y) - a))
            self.y[a:a + m] += x[:m]
        return self


def seam(x, s):
    """The last s seconds are blended into the first ones at equal power."""
    m = n(s)
    k = np.linspace(0, np.pi / 2, m)
    y = x.copy()
    y[:m] = y[:m] * np.sin(k) + y[-m:] * np.cos(k)
    return y[:-m]


def bed(take, seconds, start=0.0):
    """A background that is long enough: the take, repeated with soft overlaps."""
    x = load(take, start)
    while len(x) < n(seconds):
        more = load(take, start)
        m = n(.8)
        k = np.linspace(0, np.pi / 2, m)
        x = np.concatenate([x[:-m], x[-m:] * np.cos(k) + more[:m] * np.sin(k), more[m:]])
    return x[:n(seconds)]


MADE = {}


def sound(level, loop=False):
    def keep(make):
        MADE[make.__name__] = (make, level, loop)
        return make
    return keep


# ---- the closest ones

@sound(-20.5)
def ShopPowerCut():
    m = Mix(3.9)
    hum = load(O / "PowerHum_1.mp3")
    for a, b, at, db, high in ((.3, 1.45, 0, -4, 1500), (1.45, 1.85, 1.15, -8, 1200), (1.85, 2.25, 1.55, -12, 900), (2.25, 2.65, 1.95, -15, 700)):
        m.add(fade(band(hum[n(a):n(b)], None, high), .02, .03), at, db)
    dying = bend(band(hum[n(1.0):n(3.6)], None, 600), np.linspace(0, -16, n(.95)))
    m.add(fade(dying, .02, .35), 2.35, -15)
    clunk = load(O / "PowerClunk_1.mp3", .05, .25)
    m.add(clunk, .6, -3)
    m.add(ring([(82, 1, 22), (164, .5, 28), (55, .4, 25)], .2), .6, 1)               # the heavy breaker
    latch = load(A / "LockerDoor.mp3", 0, .25, 5)
    for at, pitch, db in ((1.15, 2, -1), (1.55, -3, -6), (1.95, 1, -2), (2.35, -5, -7), (2.82, -7, -3)):
        m.add(load(O / "PowerClunk_2.mp3", .01, .14, pitch), at, db)
        m.add(latch, at + .05, db - 8)
    return fade(hall(m.y, 1.2, 5, .2)[:n(4.0)], .001, .3)


@sound(-21.5)
def CapybaraMunch():
    bites = [load(T3 / "CapybaraMunch_1.mp3", .15, .45), load(T3 / "CapybaraMunch_1.mp3", .67, .9, -1), load(T3 / "CapybaraMunch_3.mp3", .18, .45), load(T3 / "CapybaraMunch_1.mp3", 1.15, 1.35, -2)]
    m = Mix(1.55)
    for bite, at, db in zip(bites, (0, .34, .76, 1.09), (0, -1, -.5, -1.5)):
        m.add(squash(unit(bite), 2), at, db)
        jaw = noise(.13, 180, 350) + .5 * tone(np.linspace(260, 190, n(.13)))
        m.add(fade(jaw * np.sin(np.pi * t(.13) / .13), .01, .03), at + .07, db - 10)
    return m.y


@sound(-29.5, True)
def ColdWind():
    x = load(T3 / "ColdWind_3.mp3", .1, 7.9)
    x = even(band(x, 60), .55, .6)                                     # the last gust comes down with the rest
    x = env(x, [(0, 0), (5.5, 0), (6.3, -2), (7.8, -2)])
    return seam(x, .8)


@sound(-21.5)
def CrowCaw():
    take = T3 / "CrowCaw_3.mp3"
    one, two, three = load(take, .03, .40), load(take, .71, 1.09, -2), load(take, 1.45, 1.72, 1)

    def rough(x, hz, deep):
        return x * (1 - deep + deep * np.sin(2 * np.pi * hz * np.arange(len(x)) / R))
    m = Mix(1.75)
    m.add(rough(one, 41, .12), 0, 0)
    m.add(band(rough(two, 33, .22), None, 4200), .50, -2.5)
    m.add(fade(shape(rough(three, 52, .18), [(600, -2), (1500, 2), (8000, 0)]), .004, .06), 1.19, -1)
    return fade(hall(m.y, .5, 9, .12)[:n(1.82)], .001, .12)


@sound(-22.5)
def GraveThinks():
    take = T3 / "GraveThinks_3.mp3"
    m = Mix(3.45)
    for at, pitch, db, a, b in ((0, 0, -2, .2, .95), (1.05, 2, -1, .2, .95), (2.05, 4, 0, .2, 1.2)):
        m.add(fade(load(take, a, b, pitch), .05, .35), at, db)
    m.add(fade(ring([(180, 1, 3.5), (271, .35, 5), (362, .15, 7)], .9), .03, .2), 0, -8)       # hollow stone
    air = noise(3.3, 2500, 7000) * (1 + .4 * np.sin(2 * np.pi * 3.1 * t(3.3))) + 1.5 * (tone(1319, 3.3) + tone(1976, 3.3)) * .15
    m.add(fade(air, .25, .5), .05, -15)
    m.add(fade(chirp(880, 1175, .9, 0) * np.sin(np.pi * t(.9) / .9 * .6), .1, .4), 2.45, -13)  # it stays up, undecided
    return fade(hall(m.y, 1.0, 5, .18)[:n(3.8)], .001, .3)


@sound(-25.5, True)
def LiftMusic():
    x = load(T3 / "LiftMusic_2.mp3")
    step = n(.01)
    e = np.sqrt((x[:len(x) // step * step].reshape(-1, step) ** 2).mean(1))
    quiet = e < e.max() * .05
    parts, i, last = [], 0, 0
    while i < len(quiet):                                          # every long rest loses 90 ms
        j = i
        while j < len(quiet) and quiet[j] == quiet[i]:
            j += 1
        if quiet[i] and j - i >= 22:
            mid = (i + j) // 2 * step
            parts.append(x[last:mid - n(.045)])
            last = mid + n(.045)
        i = j
    x = np.concatenate(parts + [x[last:]])
    second = band(x ** 2 - np.mean(x ** 2), 350, 2500)
    reed = np.interp(np.arange(0, len(x) - 1, 1.006), np.arange(len(x)), x)
    m = Mix(len(x) / R, True).add(x, 0, 0).add(second, 0, -15).add(reed, .012, -15)
    block = len(x) // 4
    for k in range(4):                                             # a soft chord under each quarter, from its own strongest note
        part = x[k * block:(k + 1) * block]
        f = np.fft.rfftfreq(len(part), 1 / R)
        p = np.abs(np.fft.rfft(part))
        root = f[(f > 150) & (f < 700)][np.argmax(p[(f > 150) & (f < 700)])]
        while root > 220:
            root /= 2
        s = block / R
        chord = sum(tone(root * r, s) + .4 * tone(root * r * 2.003, s) for r in (1, 1.5, 2))
        m.add(fade(chord * (1 + .12 * np.sin(2 * np.pi * 5.5 * t(s))), .12, .25), k * s, -15)
    return m.y


def candy(source):
    """Single hard knocks out of a take, for sweets."""
    x = load(source)
    step = n(.005)
    e = np.abs(x[:len(x) // step * step].reshape(-1, step)).max(1)
    found = []
    for i in np.argsort(e)[::-1]:
        if all(abs(i - j) > 10 for j in found):
            found.append(i)
        if len(found) == 12:
            break
    return [unit(fade(x[i * step - 40 if i else 0:i * step + n(.022)], .001, .008)) for i in found]


@sound(-18.5)
def PinataBurst():
    m = Mix(2.3)
    rip = load(T3 / "PinataBurst_3.mp3", .19, .5)
    m.add(bell(rip, 2000, 5000, 4), 0, 0)
    m.add(load(O / "InviteKnock_1.mp3", .45, .6, -7), 0, -5)
    m.add(band(noise(.09, 2000, 5000) * np.exp(-t(.09) * 30), 2000), 0, -4)
    knocks = candy(T3 / "ScorpionNest_2.mp3") + candy(T3 / "ScorpionNest_3.mp3")
    at, gap, db = .16, .012, 0.0
    while at < 2.05:
        k = knocks[rng.integers(len(knocks))]
        k = np.interp(np.arange(0, len(k) - 1, 2 ** (rng.uniform(-5, 3) / 12)), np.arange(len(k)), k)
        m.add(band(k, 700, 7500), at, db + 3 + rng.uniform(-4, 2))
        if db > -9 and rng.random() < .6:                            # a sweet that bounces
            m.add(band(k, 900, 7000), at + rng.uniform(.06, .11), db - 5)
        at += gap * rng.uniform(.6, 1.5)
        gap *= 1.055
        db -= .27
    for i, at in enumerate((2.03, 2.1, 2.15, 2.19)):                  # the last ones roll away
        m.add(band(knocks[i], 900, 6000), at, -8 - 2 * i)
    return m.y


@sound(-33.5, True)
def Room():
    s = 21.0
    m = Mix(s)
    m.add(shape(band(bed(T3 / "Room_2.mp3", s), 65, 1200), [(100, 0), (150, -3), (220, -3), (300, 0), (8000, 0)]), 0, 0)
    m.add(band(bed(A / "RoomCity.mp3", s), None, 500), 0, -13)
    fan = noise(s, 500, 1200) * (1 + .08 * np.sin(2 * np.pi * .23 * t(s))) + 1.2 * tone(620, s) * .12
    m.add(fan, 0, -11)
    creak = band(load(T3 / "GateCreak_2.mp3", .9, 1.3, -5), 200, 900)
    m.add(hall(creak, 1.2, 3.5, 1.2), 12.6, -15)
    return seam(m.y, 1.0)


def drop(hz, s=.09):
    return chirp(hz * .8, hz * 1.35, s, 38)


@sound(-27.4, True)
def RoomCavern():
    s = 21.0
    water = even(np.concatenate([load(T3 / "RoomCavern_1.mp3", 0, 13.0), load(T3 / "RoomCavern_1.mp3", 1, 9.0)]), .5, .25)
    water = squash(water, 7)[:n(s)]
    air = band(bed(T3 / "ColdWind_1.mp3", s), 70, 300) + .6 * band(bed(T3 / "ColdWind_2.mp3", s, 1), 100, 450)
    air *= 10 ** (2.5 * np.sin(2 * np.pi * t(s) / 10) / 20)
    m = Mix(s, True).add(water, 0, -3).add(air, 0, -8)
    for at, hz, db in ((2.1, 1400, 9), (5.8, 2300, 6), (9.4, 1150, 8), (12.9, 1900, 5), (16.6, 1550, 8)):
        m.add(hall(unit(drop(hz), db), 2.2, 2.2, 1.6, 400, 4500, .11), at)
    return seam(m.y, 1.0)


def hoot(s, hz=440):
    k = t(s) / s
    f = hz * (1 + .05 * np.sin(np.pi * k) - .06 * k ** 3) * (1 + .006 * np.sin(2 * np.pi * 6 * t(s)))
    x = tone(f) + .16 * tone(f * 2) + .05 * tone(f * 3) + .12 * band(noise(s, 300, 700), 300, 700)
    return fade(x * np.sin(np.pi * np.minimum(k * 1.1, 1)) ** .7, .05, .09)


@sound(-29.5, True)
def RoomGraveyard():
    s = 21.0
    wind = band(bed(T3 / "RoomGraveyard_2.mp3", s), 65, 2500) + .7 * band(bed(T3 / "ColdWind_1.mp3", s), 80, 900)
    wind = unit(shape(even(wind, .3, 1.0), [(1500, 0), (2500, -3), (10000, -3)]))
    owl = Mix(1.9).add(unit(hoot(.3, 455)), 0).add(unit(hoot(.55, 425)), .9).y            # hoo ... hooo, 0.6 s between them
    m = Mix(s, True).add(wind)
    m.add(hall(owl, 1.8, 3, .45, 200, 2500, .05) * 10 ** (4 / 20), 8.0)
    return seam(m.y, 1.0)


@sound(-18.4)
def SnowBurst():
    m = Mix(.75)
    m.add(env(load(T3 / "SnowBurst_3.mp3", .07, .6), [(0, -4), (.06, -4), (.12, 0), (.53, 0)]), 0, 0)
    crunch = squash(unit(load(T3 / "SnowRollLoop_1.mp3", 3.0, 3.2)), 8)
    m.add(band(crunch, 900, 5000) * np.exp(-t(len(crunch) / R)[:len(crunch)] * 14), 0, -3)
    m.add(tick(1000, 4000, .05, 60), 0, -5)
    for i in range(26):                                             # crumbs fall
        at = .05 + .28 * rng.beta(1.3, 2.2)
        m.add(tick(900, rng.uniform(2500, 4500), rng.uniform(.012, .03), 130), at, -10 - at * 30 + rng.uniform(-4, 2))
    return m.y


@sound(-20.5)
def TagYou():
    def note(hz, s, die, scoop=False):
        f = np.full(n(s), hz)
        if scoop:
            f = f * 2 ** (np.minimum(t(s) / .04, 1) * 2 / 12 - 2 / 12)
        x = sum(g * tone(f * k) * np.exp(-t(s) * d) for k, g, d in ((1, 1, die), (3.93, .3, die * 3), (9.2, .08, die * 6)))
        return fade(x, .003, .02)

    def mallet():
        return fade(noise(.05, 150, 900) * np.exp(-t(.05) * 90), .002, .01)
    m = Mix(1.0)
    for at, x in ((0, note(988, .5, 9)), (.17, note(784, .16, 26)), (.34, note(1319, .62, 6.5, True))):
        m.add(x, at, 0)
        m.add(mallet(), at, -12)
    return hall(m.y, .35, 12, .1)[:n(1.05)]


@sound(-20.5)
def TeacherWhistle():
    s = .35
    real = band(load(T3 / "TeacherWhistle_3.mp3", .1, .46), 2000, 4600)[:n(s)]
    flutter = 1 - .45 * (.5 + .5 * np.sin(2 * np.pi * 31 * t(s)))
    second = tone(3020 * (1 + .012 * np.sin(2 * np.pi * 31 * t(s)))) * flutter
    m = Mix(.42)
    m.add(fade(real * (.7 + .3 * flutter[:len(real)]), .01, .03), 0, 0)
    m.add(fade(second, .01, .03), 0, -5)
    return hall(m.y, .3, 14, .1)[:n(.45)]


@sound(-19.5)
def TigerGrowl():
    x = load(T3 / "TigerGrowl_2.mp3", .1, 1.3)
    x = shape(x, [(60, 0), (90, 3), (180, 3), (300, 0), (800, 0), (1000, -3), (2000, -3), (3000, 0)])
    m = Mix(1.62).add(fade(x, .01, .12), 0, 0)
    for at, db in ((1.22, -8), (1.38, -10)):                        # a friendly chuff: two puffs of breath
        puff = noise(.11, 250, 1800) * np.sin(np.pi * t(.11) / .11) ** 2 * (1 + .6 * np.sin(2 * np.pi * 34 * t(.11)))
        m.add(puff, at, db)
    return m.y


def formant(x, hz):
    return shape(x, [(hz * .5, -2), (hz, 7), (hz * 2, -2), (20000, -2)])


@sound(-20.5)
def AlienChatter():
    v, w = T3 / "AlienChatter_4.mp3", T3 / "AlienChatter_3.mp3"
    m, at = Mix(1.95), 0.0
    for take, a, b, pitch, hz, db in ((v, .04, .24, 0, 900, 0), (w, .30, .45, 5, 2200, -1), (v, .36, .55, -3, 600, 0), (w, .52, .66, 7, 2800, -2), (v, .82, 1.02, -1, 1400, 0),
                                      (w, .88, 1.10, 4, 1000, -1), (v, 1.2, 1.38, 1, 2000, -5)):
        x = formant(load(take, a, b, pitch), hz)
        m.add(x, at, db)
        low = load(take, a, b, pitch - 9)[:len(x) + n(.02)]
        low = low * (.5 + .5 * np.sin(2 * np.pi * 63 * np.arange(len(low)) / R))
        m.add(band(low, 100, 1500), at, db - 12)
        at += len(x) / R + (.09 if len(m.y) and .5 < at < .7 else .025)
    return m.y[:n(at + .08)]


def cork(rate, s, low, high):
    """Rustle: many tiny ticks."""
    m = Mix(s, True)
    for _ in range(int(rate * s)):
        m.add(tick(low, high, .008, 420), rng.uniform(0, s), rng.uniform(-14, 0))
    return m.y


@sound(-28.5, True)
def RoomFarm():
    s = 21.0
    crickets = band(bed(T3 / "RoomFarm_2.mp3", s), 250, 6500)
    gust = .55 + .45 * np.sin(2 * np.pi * t(s) / 7) ** 2
    corn = (noise(s, 600, 2000) * .4 + unit(cork(45, s, 700, 2200))[:n(s)] * 5) * gust
    m = Mix(s).add(crickets, 0, 0).add(corn, 0, -5).add(band(bed(T3 / "ColdWind_1.mp3", s), 90, 500), 0, -13)
    for at, pitch, db in ((3.2, 0, -9), (3.75, -1, -13), (11.9, 0, -12), (16.8, -1, -10), (17.2, 0, -14)):
        clank = shape(load(T3 / "RoomFarm_3.mp3", 4.40, 4.95, pitch), [(2000, 0), (3000, -6), (6000, -10)])
        m.add(hall(fade(band(clank, 300), .004, .15), 1.0, 4, .5), at, db)
    return seam(m.y, 1.0)


@sound(-26.5, True)
def SandPourLoop():
    s = 8.3
    base = load(A / "round3/SandPourLoop.mp3", .05, 7.6)
    base = np.concatenate([base, base[n(1.0):n(1.0) + n(s) - len(base)]])[:n(s)]
    base = squash(shape(base, [(3000, 0), (5000, -3), (16000, -5)]), 6)
    grit = band(bed(T3 / "SandPourLoop_grit.mp3", s), 700, 1800)
    heap = cork(160, s, 700, 1800)
    m = Mix(s).add(base, 0, 0).add(grit, 0, -6).add(heap, 0, -7)
    return seam(even(m.y, .75, .25), .3)


# ---- the ones that needed more

@sound(-22.5)
def GooseHiss():
    s = .7
    hiss = band(load(T3 / "GooseHiss_2.mp3", .1, .75), 250)
    hiss = shape(hiss, [(4000, 0), (6000, -3), (16000, -4)])[:n(.62)]
    hiss = fade(hiss * (1 + .18 * noise(len(hiss) / R, None, 25)[:len(hiss)] * 12).clip(.6, 1.5), .04, .28)
    throat = load(T4 / "GooseHonk_2.mp3", .25, .85, -5)[:len(hiss)]
    throat = band(throat, 350, 850) * (.55 + .45 * np.sin(2 * np.pi * 34 * np.arange(len(throat)) / R))
    m = Mix(s).add(hiss, .03, 0).add(fade(throat, .03, .25), .035, -6)
    m.add(tick(900, 3500, .016, 260), 0, -2).add(ring([(640, 1, 90), (1480, .6, 120)], .05, .001), .004, -6)
    return m.y


@sound(-17.5)
def GooseHonk():
    take = T4 / "GooseHonk_2.mp3"

    def honk(a, b, pitch):
        x = load(take, a, b, pitch)
        x = shape(x, [(150, 0), (180, 4), (350, 4), (600, 0), (1000, 2), (2000, 2), (4000, -3), (8000, -6)])
        chest = load(take, a, b, pitch - 12)[:len(x)]
        rasp = 1 - .3 * (.5 + .5 * np.sin(2 * np.pi * 27 * np.arange(len(x)) / R))
        chest = np.pad(band(chest, 150, 500), (0, len(x) - len(chest)))
        return fade((unit(x) + unit(chest, -7)) * rasp, .012, .05)
    m = Mix(1.35)
    m.add(honk(.22, .55, -4), 0, -2)
    m.add(honk(.22, .88, -5), .59, 1)
    return hall(m.y, .5, 10, .1)[:n(1.45)]


@sound(-20.5)
def PenguinHonk():
    take = T4 / "PenguinHonk_1.mp3"

    def cry(a, b, long, pitch, wob):
        x = stretch(load(take, a, b), long / (b - a), .035)
        k = np.arange(int(len(x) * 1.2)) / R
        x = bend(x, pitch + wob * np.sin(2 * np.pi * 13 * k) + 1.5 * np.sin(np.pi * np.minimum(k / long, 1)) - .75)
        x = x * (1 - .35 * (.5 + .5 * np.sin(2 * np.pi * 58 * np.arange(len(x)) / R)))
        return fade(shape(x, [(300, -2), (900, 3), (1500, 2), (2500, -1), (6000, -6)]), .015, .04)
    m = Mix(1.0)
    m.add(cry(.68, .85, .17, 1, .5), 0, -3)
    m.add(cry(.69, .84, .44, 3, 1.3), .19, 0)
    m.add(fade(noise(.2, 700, 3000) * np.exp(-t(.2) * 12), .02, .06), .64, -15)
    m.add(cry(.12, .28, .13, -2, .4), .73, -8)
    return m.y


def pebble(hz, die=130):
    return ring([(hz, 1, die), (hz * 1.63, .5, die * 1.4), (hz * 2.71, .2, die * 2)], .05, .0006) + .4 * np.pad(tick(1500, 4000, .006, 500), (0, n(.05) - n(.01)))


@sound(-24.4)
def DustTrickle():
    m = Mix(1.8)
    for _ in range(330):                                            # few grains at first, then more and more
        at = .03 + 1.7 * rng.random() ** .55
        low = rng.uniform(900, 4000)
        low = low * .65
        m.add(tick(low, low * rng.uniform(1.6, 2.4), rng.uniform(.004, .016), 300), at, rng.uniform(-8, 1) + 2 * at / 1.8)
    hiss = band(load(T4 / "DustTrickle_1.mp3", .25, 1.15), 2500, 7000)
    m.add(fade(stretch(hiss, 1.75), .3, .15), .05, -19)
    for at, hz, db in ((1.33, 620, 0), (1.52, 1150, 0), (1.67, 870, 2)):
        m.add(pebble(hz), at, db)
    return fade(m.y, .002, .05)


@sound(-20.5)
def ScorpionNest():
    m = Mix(2.4)
    for start, length, many, db in ((0, 1.2, 75, 0), (.12, 1.5, 65, -2), (.3, 1.7, 55, -3), (.75, 1.6, 30, -6)):     # clusters with their own pace
        at = start
        for i in range(many):
            at += length / many * rng.uniform(.25, 1.9)
            if at > 2.32:
                break
            low = rng.uniform(2000, 3800)
            m.add(tick(low, low * 1.6, rng.uniform(.01, .026), rng.uniform(180, 380)), at, db - 6 + rng.uniform(-7, 2) - 6 * max(0, at - 1.3))
    for _ in range(38):                                             # shells knock together
        at = 2.2 * rng.beta(1.6, 2.2)
        hz = rng.uniform(800, 1600)
        m.add(ring([(hz, 1, 170), (hz * 1.47, .6, 230)], .035, .0006), at, -11 + rng.uniform(-4, 1) - 4 * max(0, at - 1.3))
    scrape = noise(2.3, 700, 2600) * np.abs(noise(2.3, None, 40) * 9).clip(0, 1.5) * np.interp(t(2.3), [0, .25, 1.2, 2.3], [.2, 1, .6, 0])
    m.add(scrape, .05, -17)
    return m.y


@sound(-22.4)
def RibbonTug():
    s = .33
    rough = np.abs(noise(s, None, 90))
    rough /= rough.max()
    cloth = noise(s, 300, 3200) * (.25 + rough) * np.linspace(.15, 1, n(s)) ** 1.5
    real = band(load(T4 / "RibbonTug_2.mp3", .08, .41), 250, 5000)
    f = 950 * 2 ** (np.minimum(t(.13) / .09, 1) * 4 / 12) * (1 + .015 * np.sin(2 * np.pi * 70 * t(.13)))
    squeak = fade((tone(f) + .35 * tone(f * 2) + .2 * tone(f * 3)) * np.sin(np.pi * t(.13) / .13) ** .6, .008, .02)
    m = Mix(.58)
    m.add(fade(cloth, .03, .03), 0, -2)
    m.add(env(fade(real, .02, .03), [(0, -10), (.3, 0), (.4, 0)]), 0, -8)
    m.add(squeak, .28, -1)
    m.add(tick(1200, 5000, .008, 500), .43, -5).add(ring([(430, 1, 60), (905, .4, 80)], .08, .001), .43, -9)
    return m.y


@sound(-18.5)
def PinataBonk():
    m = Mix(.62)
    m.add(tick(1800, 6000, .008, 420), 0, 5)                               # the stick
    m.add(ring([(720, 1, 110), (1650, .5, 160)], .04, .0006), 0, -5)
    m.add(ring([(285, 1, 30), (410, .7, 36), (170, .3, 45)], .13, .001), .002, -3)    # the hollow card
    m.add(noise(.11, 250, 450) * np.exp(-t(.11) * 32), .002, -8)
    m.add(band(load(T4 / "PinataBonk_2.mp3", .1, .3), 900, 6000), .005, -12)
    knocks = candy(T3 / "ScorpionNest_3.mp3") + candy(T3 / "ScorpionNest_2.mp3")
    for i, at in enumerate((.09, .125, .15, .19, .225, .28, .33, .39, .45)):
        k = knocks[(i * 5) % len(knocks)]
        m.add(band(k, 1200, 7500), at, 1 - i + rng.uniform(-2, 1))
    return m.y


@sound(-19.5)
def IceGiveWay():
    crack = band(load(T4 / "IceCrack_1.mp3", .11, .22), 2500, 8500)
    glass = ring([(3600, 1, 60), (5200, .6, 80), (6900, .3, 110)], .09, .001)
    m = Mix(1.35)
    for at, pitch, db in ((0, 0, -4), (.075, 3, -2)):
        x = np.interp(np.arange(0, len(crack) - 1, 2 ** (pitch / 12)), np.arange(len(crack)), crack)
        m.add(x, at, db).add(glass, at, db - 9)
    splash = load(A / "ProblemSplash.mp3")
    m.add(shape(splash, [(150, -8), (400, -4), (900, 0), (16000, 0)]), .15, 0)
    m.add(chirp(230, 720, .14, 9), .45, -5)                                   # bloop
    for at, a, b, db in ((.66, 1400, 2100, -11), (.91, 750, 1900, 2)):              # one small drip, then the big one
        m.add(hall(unit(chirp(a, b, .1, 26), db), .6, 7, .5, 400, 5000), at)
    return m.y


@sound(-22.5, True)
def SnowRollLoop():
    s = 4.2
    grain = even(band(bed(T4 / "SnowRollLoop_1.mp3", s), 250, 5000), .7, .12)
    crunch = cork(95, s, 1000, 4000)
    rumble = even(band(bed(T3 / "SnowRollLoop_3.mp3", s), 80, 400), .6, .3)
    turn = 1 + .18 * np.sin(2 * np.pi * 1.5 * t(s))
    m = Mix(s).add(grain * turn, 0, 0).add(crunch, 0, -5).add(rumble * turn, 0, -5)
    return seam(even(m.y, .4, .15), .2)


@sound(-22.5)
def SnowMelt():
    s = .8
    spit = cork(130, s, 3000, 9000)
    sizzle = unit(noise(s, 3500, 9000)) * .55 + unit(spit) * 1.4
    sizzle = sizzle * np.interp(t(s), [0, .02, .45, .8], [0, 1, .6, 0])
    m = Mix(1.3).add(sizzle, 0, 0)
    for at, hz, db in ((.42, 1250, 3), (.74, 1850, 2), (1.02, 2450, 3)):
        m.add(hall(unit(drop(hz, .08), db), .4, 11, .3, 500, 6000), at)
    return m.y[:n(1.3)]


@sound(-20.5)
def CapybaraHum():
    hum = stretch(load(T4 / "CapybaraHum_1.mp3", .6, 1.22), 1.9)
    hum = fade(shape(hum, [(200, 0), (500, 0), (700, -4), (16000, -6)]), .12, .25)
    s = len(hum) / R
    f = 148 * (1 + .03 * np.sin(np.pi * t(s) / s)) * (1 + .008 * np.sin(2 * np.pi * 5 * t(s)))
    chest = (tone(f) + .5 * tone(f * 2) + .12 * tone(f * 3))[:len(hum)] * np.sin(np.pi * t(s) / s)[:len(hum)] ** .6
    m = Mix(s + .3).add(hum, 0, 0).add(chest, 0, -3)
    m.add(load(T3 / "CapybaraHum_nose.mp3"), s - .2, -13)
    return m.y


@sound(-22.5)
def SweetPick():
    m = Mix(.36)
    paper = band(load(T4 / "SweetPick_1.mp3", .04, .17), 4000, 9500)
    m.add(paper, 0, -3).add(tick(4500, 9000, .012, 260), .012, -5).add(tick(4000, 8500, .014, 220), .075, -4)
    pop = chirp(760, 1760, .085, 24)
    m.add(band(pop + .25 * chirp(1520, 3520, .085, 34), 300), .125, 2)
    return m.y


@sound(-20.5)
def LiftGate():
    rattle = load(T4 / "LiftGate_1.mp3", .1, .72)
    rattle = shape(rattle, [(3000, 0), (4500, -4), (16000, -4)])
    s = .82
    rail = noise(s, 300, 700) * (1 + .5 * np.sin(2 * np.pi * 17 * t(s))) * np.interp(t(s), [0, .1, .7, .82], [0, .7, 1, 0])
    m = Mix(1.3).add(rattle, .08, 0).add(rail, 0, -6)
    knocks = candy(T3 / "LiftGate_rattle.mp3")
    for i, at in enumerate((.06, .2, .31, .44, .55, .64, .72)):
        m.add(band(knocks[i], 500, 4500), at, -9 + i * .8)
    m.add(load(T3 / "LiftGate_1.mp3", .94, 1.12, -4), .84, -1)
    m.add(ring([(165, 1, 20), (205, .7, 24), (615, .35, 18), (1240, .15, 22)], .35, .001), .84, 1)
    return m.y


def glass(hz, s, die):
    return ring([(hz, 1, die), (hz * 2.76, .5, die * 1.3), (hz * 5.4, .22, die * 1.8), (hz * 1.004, .7, die)], s, .02)


@sound(-19.4)
def RainbowEnd():
    m = Mix(3.0)
    m.add(tick(1500, 5000, .014, 260), 0, -2).add(ring([(820, 1, 45), (1930, .5, 60)], .1, .001), 0, -5)          # the brass latch
    at, gap = .08, .075
    while at < .72:                                                 # the gear winds up
        m.add(ring([(540 * (1 + at), 1, 110), (1450 * (1 + at * .5), .5, 160)], .035, .0007), at, -8)
        m.add(tick(1200, 3500, .006, 500), at, -11)
        at += gap
        gap = max(gap * .86, .022)
    wake = band(load(A / "MachineWake.mp3", .45, 1.5), 60, 1500)
    m.add(shape(fade(wake, .05, .35), [(200, 0), (300, -5), (900, -5), (1200, 0)]), .05, -9)
    for at, hz in ((.55, 523), (.82, 659), (1.09, 784), (1.36, 1047), (1.62, 1319)):
        m.add(glass(hz, 2.9 - at, 1.9), at, -5 + (hz > 1000) * -1)
    for i in range(18):                                             # sparkle
        m.add(glass(rng.choice((2093, 2637, 3136, 4186, 5274)), .25, 16), 1.6 + i * .055 + rng.uniform(-.02, .02), -12 - i * .4)
    y = hall(m.y, 1.0, 4.5, .18, 300, 6500)[:n(3.2)]
    high = band(y, 2000, 6000) * np.interp(np.arange(len(y)) / R, [1.2, 1.8], [0, .6])
    return fade(y + high, .001, .3)


def grind(s, hz):
    """A dry hinge: it catches and slips many times a second."""
    x = np.zeros(n(s))
    at = 0.0
    while at < s - .02:
        a = n(at)
        k = ring([(hz * 3.1, 1, 260), (hz * 5.7, .7, 300), (hz * 9.4, .4, 380)], .018, .0005) + .7 * tick(900, 3800, .014, 350)[:n(.018)]
        x[a:a + len(k)] += k[:len(x) - a] * rng.uniform(.3, 1)
        at += rng.uniform(.5, 1.5) / hz * (1.3 - .6 * at / s)
    return fade(x, .01, .025)


@sound(-18.5)
def GateCreak():
    m = Mix(2.05)
    for at, s, hz, db in ((.02, .12, 48, -5), (.24, .08, 70, -6), (.42, .15, 56, -3), (.70, .07, 84, -5), (.86, .14, 64, -2), (1.1, .09, 92, -3), (1.27, .15, 74, 0), (1.5, .1, 105, -1)):
        m.add(grind(s, hz), at, db)
    old = load(T3 / "GateCreak_2.mp3", .9, 1.8)
    for at, a, b in ((.1, .0, .14), (.55, .3, .45), (.98, .5, .62), (1.38, .65, .85)):
        m.add(fade(old[n(a):n(b)], .01, .03), at, -6)
    deep = band(load(T3 / "GateCreak_1.mp3", .2, 1.9), 50, 350)
    m.add(fade(deep, .2, .25), .05, -9)
    for at, db in ((.36, -7), (1.0, -5), (1.43, -4), (1.62, -2)):              # wood splits
        m.add(load(T4 / "GateCreak_1.mp3", .7, .8), at, db)
    m.add(ring([(182, 1, 22), (520, .6, 16), (1320, .25, 24)], .3, .001), 1.73, 0).add(tick(800, 3000, .014, 260), 1.73, -4)
    return m.y


@sound(-21.5)
def IceCrack():
    takes = [load(T4 / "IceCrack_1.mp3", .11, .2), load(T4 / "IceCrack_2.mp3", .24, .33), load(T3 / "IceCrack_1.mp3", 1.17, 1.28, 4), load(T3 / "IceCrack_3.mp3", 1.11, 1.22, 5)]
    m = Mix(1.75)
    for i, at in enumerate((0, .42, .73, .97, 1.14, 1.27, 1.37, 1.44)):
        k = i / 7
        x = shape(takes[i % 4], [(300, 0), (400, -4), (900, -4), (1100, 0), (8000, 0), (16000, -3)])
        m.add(squash(unit(x), 6), at, -7 + 7 * k)
        hz = 1500 * (4000 / 1500) ** k
        m.add(ring([(hz, 1, 26), (hz * 1.52, .45, 34)], .2, .001), at + .008, -13 + 3 * k)
    sheet = (tone(72, 1.7) + .6 * tone(108, 1.7)) * (1 + .5 * np.sin(2 * np.pi * 9 * t(1.7))) * np.linspace(.15, 1, n(1.7))
    m.add(fade(sheet, .2, .1), 0, -22)
    return fade(m.y, .001, .05)


@sound(-23.5, True)
def TigerPurr():
    s = 8.0                                                        # everything here goes round a whole number of times, so the loop has no join
    k = t(s)
    breath = np.sin(2 * np.pi * .25 * k)                             # two breaths in eight seconds
    rate = 25 + 2 * breath
    phase = np.cumsum(rate) / R
    phase *= round(phase[-1]) / phase[-1]
    flutter = (.5 + .5 * np.cos(2 * np.pi * phase)) ** 2.2
    body = load(T4 / "TigerPurr_1.mp3", .05, 3.95)
    body = even(band(body, 50, 900), .85, .15)
    body = np.tile(seam(body, .2), 4)[:n(s)]
    air = np.tile(seam(noise(4.2, 90, 650), .2), 2)[:n(s)]
    chest = sum(g * np.sin(2 * np.pi * f * k) for f, g in ((50, 1), (75, .7), (100, .6), (150, .45), (200, .3), (275, .15)))
    y = unit(chest, 0) + unit(body, -3) + unit(air, -4)
    y = y * (.22 + .78 * flutter) * 10 ** (2.2 * np.sin(2 * np.pi * .25 * k - .6) / 20)
    return y


@sound(-20.5)
def DoorKnock():
    knock = load(O / "InviteKnock_1.mp3", .45, .62)
    knock = squash(unit(shape(knock, [(200, 0), (900, 0), (2500, -4), (8000, -8)])), 4)
    knock = env(knock, [(0, -4), (.012, 0), (.2, 0)])
    wood = ring([(265, 1, 34), (355, .8, 40), (432, .5, 46)], .2, .004)
    one = Mix(.26).add(knock, 0, -2).add(wood, .004, 0).y
    m = Mix(.62).add(one, 0).add(one * 10 ** (-2 / 20), .28)
    return hall(m.y, .3, 14, .12)[:n(.66)]


def save(at, y, level, loop):
    if not loop:
        y = fade(y, .001, .008)
    y = y * 10 ** ((level - loud(y)) / 20)
    y = np.where(np.abs(y) > .8, np.sign(y) * (.8 + .17 * np.tanh((np.abs(y) - .8) / .17)), y)
    lame = lameenc.Encoder()
    lame.set_bit_rate(160)
    lame.set_in_sample_rate(R)
    lame.set_channels(1)
    lame.set_quality(2)
    at.write_bytes(bytes(lame.encode((y * 32767).astype("<i2").tobytes()) + lame.flush()))
    print(f"{at.stem:<15}{len(y) / R:6.2f} s  {loud(y):6.1f} dB  peak {np.abs(y).max():.2f}")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    out = pathlib.Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or MADE:
        make, level, loop = MADE[name]
        rng = np.random.default_rng(zlib.crc32(name.encode()))
        save(out / f"{name}.mp3", make(), level, loop)
