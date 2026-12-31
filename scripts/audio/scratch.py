"""Sounds built from nothing but numbers, after the last advice of the judge, where every recording we had was the wrong thing.

    assets/.local/Tools/ears/venv/Scripts/python.exe scripts/audio/scratch.py <folder> [names]

Only the wind of the graveyard, the track of the freeze dance and the words of the song still come from recordings. Nothing in use is touched."""
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import last  # noqa: E402
import rework  # noqa: E402
import song  # noqa: E402
from last import bellows, quiet_seam  # noqa: E402
from rework import (AUDIO, LOOPS, PI, RATE, band, bend, close, curve, db, ends, even, frames, hall, level, n, one, put, rasp, ring, rms, shelf, smooth, swells, take, time,  # noqa: E402
                    write, write_loop)
from workshop import drift  # noqa: E402


def noise(rng, size, low, high):
    x = band(rng.standard_normal(size), low, high)
    return x / rms(x)


def patter(rng, size, rate, low, high, wide, spread=.6, tone=.35, kinds=28, around=True):
    """Many tiny hits. rate: how many a second, one number or a curve. Every kind of grain has its own pitch and length."""
    out = np.zeros(size)
    chance = np.broadcast_to(np.asarray(rate, float), (size,)) / RATE / kinds
    for f in np.exp(rng.uniform(np.log(low), np.log(high), kinds)):
        long = rng.uniform(.6, 1.5) * wide
        t = time(long)
        g = band(np.concatenate([rng.standard_normal(len(t)), np.zeros(len(t))]), f * .7, f * 1.45)[:len(t)]
        g = g / rms(g) + tone * 1.4 * np.sin(2 * PI * f * t + rng.uniform(0, 6))
        g = g * np.minimum(1, t / .0003) * np.exp(-t / (long / 6))
        hits = np.where(rng.random(size) < chance, rng.lognormal(0, spread, size), 0)
        full = np.fft.rfft(hits, size if around else size + len(g)) * np.fft.rfft(g, size if around else size + len(g))
        out += np.fft.irfft(full, size if around else size + len(g))[:size]
    return out


def shop_power_cut(rng, hum_=.075, buzz_=.035, click_=.38, clunk_=.62):
    """Mains hum and five rows of tubes. A breaker clunks, then five relays, each takes its row and a layer of hum with it. A last snap, and nothing."""
    long = 4.4
    t, size = time(long), n(long)
    cuts, off = [1.02, 1.45, 1.98, 2.36, 2.93], 3.50
    out = np.zeros(size)
    wobble = 1 + .0006 * np.sin(2 * PI * .7 * t)
    turns = np.cumsum(50 * wobble) / RATE
    # the hum loses its upper layers one by one, the 50 and 100 Hz stay to the end and sag
    for k, tones in enumerate(([(10, .35), (12, .3), (14, .2)], [(8, .4), (9, .12)], [(6, .5), (7, .15)], [(4, .7), (5, .2)], [(3, .4)], [(1, .8), (2, 1.0)])):
        end = (cuts + [off])[k]
        gate = np.clip(1 - (t - end) / (.06 if k < 5 else .07), 0, 1) ** 1.5
        out += hum_ * gate * sum(a * np.sin(2 * PI * h * turns + h) for h, a in tones)
    for k, c in enumerate(cuts):                                                     # one row: sharp pulses at 100 Hz through a long thin tube
        side = (np.cumsum(100 * wobble * (1 + .0004 * k)) / RATE + .19 * k) % 1
        row = np.exp(-side / .06) - .06 + .10 * rng.standard_normal(size) * np.exp(-side / .2)
        f = 1900 + 520 * k
        row = shelf(band(row, 600, 8000), [(600, -9), (f * .8, -2), (f, 5), (f * 1.25, -2), (8000, -8)])
        row = row / rms(row)
        dying = np.where(t < c, 1, 0).astype(float)
        a = c + .03                                                                  # it flutters and dies: three or four shorter and weaker sparks
        for j in range(4):
            wide = [.055, .04, .03, .018][j]
            dying += [1.5, 1.1, .8, .45][j] * ((t >= a) & (t < a + wide)) * (1 - (t - a) / wide * .5)
            a += wide + rng.uniform(.018, .042)
        out += buzz_ * row * smooth(dying, .0015) * [1, .8, .95, .75, .85][k]

    def relay(hard, low):                                                            # a spring, a contact that bounces, a small tin box
        x = np.zeros(n(.09))
        for at, g in ((0, .5), (.007, 1), (.0135, .35)):
            put(x, ring(rng, [(2300 * low, .6, 1), (3900 * low, .5, .7), (5600 * low, .25, .5), (820 * low, .5, 1.4)], .06, .0045, 1.6), at, g * hard)
        return x
    big = np.zeros(n(.22))                                                           # the breaker: iron on iron in a steel cabinet, nothing below 100 Hz
    for at, g in ((0, .35), (.022, 1), (.041, .45)):
        put(big, ring(rng, [(172, .9, 1.6), (268, .9, 1.3), (455, .8, 1), (790, .6, .7), (1480, .45, .5), (2600, .3, .4)], .16, .020, 1.8), at, g)
    big = shelf(big, [(60, -30), (120, -4), (200, 0), (3000, 0), (9000, -6)])
    hits = np.zeros(size)
    put(hits, one(big), .55, clunk_)
    for k, c in enumerate(cuts):
        put(hits, one(relay(1, [1, .9, 1.08, .95, .86][k])), c, click_ * [1, .8, .95, .75, .9][k])
    put(hits, one(relay(1, .7)), off, click_ * 1.35), put(hits, one(big), off + .004, clunk_ * .4)
    out = out + hall(rng, hits, .45, 250, 5000, .22)
    out *= np.clip((4.08 - t) / .25, 0, 1) ** 1.5                                    # the last 300 ms are silent
    return ends(out / np.abs(out).max() * .7, .06, .02)


def dust_trickle(rng, grit_=1., body_=.05, ticks=.3, real=8., rock=-6.):
    """Exactly 1.8 s: single grains, then more and more dry grit between 2 and 6 kHz, and tiny pebbles hop at the end."""
    size, long = n(1.8), 1.8
    grow = curve([(0, 14), (.35, 30), (.7, 90), (1.1, 420), (1.45, 1500), (1.62, 2200), (1.68, 300), (1.74, 0), (1.8, 0)], long)
    out = patter(rng, size, grow, 2000, 6200, .006, .75, .2, 40, False)
    fine = noise(rng, size, 2500, 7000) * np.abs(patter(rng, size, grow * 3, 300, 900, .010, .5, 0, 12, False)) ** .5
    out = grit_ * out + .10 * fine * curve([(0, 0), (.7, .1), (1.6, 1), (1.72, 0), (1.8, 0)], long)
    out += body_ * patter(rng, size, grow * .25, 900, 2000, .009, .5, .4, 20, False)
    if real:
        y = last.dust_trickle(np.random.default_rng(11))[:size]                      # the mark of 7: its stones 8 dB down, its loudest knocks as well
        y = shelf(np.pad(y, (0, size - len(y))), [(200, rock * 2), (900, rock), (1800, rock * .5), (2400, 0), (6000, 1), (12000, -4)])
        e = np.sqrt(smooth(y ** 2, .006))
        y = y * np.minimum(1, 1.6 * rms(y) / np.maximum(e, 1e-9)) ** .8
        y = even(y, .18, .45, False)
        out = out / rms(out) + real * y / rms(y) * curve([(0, .05), (.35, .12), (.8, .35), (1.2, .75), (1.6, 1.2), (1.68, .5), (1.75, 0), (1.8, 0)], long) ** 1.1
    loud = 1.3 * rms(out)
    for at in (.01, .15, .33, .52, .66, .83):                                        # the first grains are heard one by one
        put(out, patter(rng, n(.02), 0, 2000, 5000, .006) + np.pad(ring(rng, [(rng.uniform(2300, 4800), .8, 1), (rng.uniform(5000, 6500), .4, .6)], .015, .002, 1.2), (0, n(.02) - n(.015))), at, loud * rng.uniform(.9, 1.5))
    for at, f, g in ((1.08, 2100, .8), (1.27, 1750, .9), (1.43, 2500, 1), (1.55, 1550, 1.1)):
        for hop, h in ((0, 1), (.062, .5), (.103, .27), (.129, .14)):
            put(out, ring(rng, [(f * (1 + hop), 1, 1), (f * 2.3, .5, .6)], .02, .0028, .9), at + hop, ticks * g * h * loud * 2.2)
    out = hall(rng, out, .35, 500, 5000, .14)
    peak = np.sqrt(smooth(out ** 2, .004))
    out = out * np.minimum(1, (.45 * peak.max() / np.maximum(peak, 1e-9)) ** .5)
    return ends(level(np.tanh(1.2 * out / np.abs(out).max()), .78), .001, .06)


def sand_pour_loop(rng, rate=16000, body_=.55, air_=.25, tick_=.12, top=6500, real=0., which='SandPourLoop_9', spread=1., wet=.22):
    """A steady stream: thousands of grains a second that overlap, a soft body between 500 and 3000 Hz, now and then a tiny stone. It is made around the loop, so it has no seam."""
    size = frames(6.6)
    flow = drift(rng, size / RATE, .5, .93, 1.07)[:size]
    grains = patter(rng, size, rate * flow, 1800, top, .004, spread, .1, 40)
    body = patter(rng, size, rate * .4 * flow, 500, 3000, .009, .6, .1, 40)
    air = noise(rng, size, 700, 5000)
    out = grains / rms(grains) + body_ * body / rms(body) + air_ * air
    if real:                                                                         # a real stream without its swings lies in it, so that it is sand and not a radio
        x = even(shelf(take("takes/" + which), [(200, -20), (450, 0), (9000, 0)])[n(.1):], .12, .85)
        x = close(x, .4, size) if len(x) > size + n(.4) else np.tile(close(x, .15, len(x) - n(.15) - 1), 3)[:size]
        out = out / rms(out) + real * even(x, .12, .7) / rms(x)
    small = np.zeros(size)
    for _ in range(13):
        f, at = rng.uniform(1500, 3400), rng.uniform(0, size / RATE)
        for hop, g in ((0, 1), (.055, .4)):
            put(small, ring(rng, [(f * (1 + hop), 1, 1), (f * 2.4, .4, .6)], .02, .0025, .7), at + hop, g * rng.uniform(.5, 1), True)
    out = out / rms(out) + tick_ * small / rms(small) * .8
    out = hall(rng, out, .5, 300, 3500, wet, True)
    out = shelf(out, [(150, -24), (400, -3), (700, 0), (3500, 0), (7000, -5), (13000, -16)])
    return quiet_seam(np.tanh(.28 * out / rms(out)) * .6)


def scorpion_nest(rng, legs=30, shells=6, scrape=.06):
    """Claws of many animals on dry stone. Each runs in short uneven bursts of its own, shells knock, chitin scrapes. First a few, then all, then they scatter."""
    long = 2.1
    size, out = n(long), np.zeros(n(long))
    for k in range(legs):
        start = 0 if k < 2 else rng.uniform(.03, 1.05)
        stop = min(1.95, start + rng.uniform(.5, 1.0))
        tone, far, at = np.exp(rng.uniform(np.log(1500), np.log(5200))), rng.uniform(.35, 1), start
        while at < stop:
            for _ in range(rng.integers(3, 10)):
                wide = rng.uniform(.010, .026)
                f = tone * rng.uniform(.8, 1.25)
                g = ring(rng, [(f, .55, 1), (f * 1.73, .3, .6)], wide, wide / 7, 1.5)
                put(out, g * np.linspace(1, 0, len(g)), at, far * rng.lognormal(-.2, .5))
                at += rng.gamma(2.2, .0125) + .006
            at += rng.exponential(.06) + .02
    for _ in range(shells):                                                         # brittle, hollow, 700 to 1500 Hz
        f, at = rng.uniform(700, 1500), rng.uniform(.1, 1.7)
        put(out, ring(rng, [(f, 1, 1), (f * 1.9, .6, .6), (f * 3.4, .5, .4)], .03, .0045, 1.6), at, rng.uniform(.35, .9))
    for _ in range(11):                                                             # a scrape is a row of tiny slips, not a hiss
        wide, at, f = rng.uniform(.05, .13), rng.uniform(.15, 1.6), rng.uniform(1300, 2800)
        s = patter(rng, n(wide), rng.uniform(260, 480), f * .8, f * 1.6, .005, .4, .3, 8, False)
        put(out, s * np.sin(PI * time(wide) / wide), at, scrape * 5)
    out = hall(rng, out, .22, 400, 5000, .10)
    peak = np.sqrt(smooth(out ** 2, .003))
    out = out * np.minimum(1, (.4 * peak.max() / np.maximum(peak, 1e-9)) ** .6)
    return ends(level(np.tanh(1.4 * out / np.abs(out).max()), .75), .001, .12)


def room(rng, vent_=.5, hum_=.16, tick_=.008, far_=.35, real=1., which='Room_4', wide=.5, calm=1.):
    """An office at night: warm air from the vent, the mains far below it, a clock on the wall, once a second. No event at all. 20 seconds."""
    size = frames(20)
    long = size / RATE
    t = np.arange(size) / RATE
    x = vent_ * noise(rng, size, 150, 400) * drift(rng, long, 2.5, .88, 1.1)[:size]
    x += .32 * noise(rng, size, 400, 1400) + .10 * noise(rng, size, 1400, 4200)       # the grille
    x += far_ * noise(rng, size, 75, 170) * drift(rng, long, 4., .5, 1.2)[:size]      # the city behind the glass
    if real:                                                                         # the air of a real room without its events
        y = shelf(take("takes/" + which), [(60, -30), (90, -4), (150, 0), (9000, 0)])
        y = even(y[n(.3):len(y) - n(.3)], wide, 1.)
        small, slow = np.sqrt(smooth(y ** 2, .004)), np.sqrt(smooth(y ** 2, .3))      # crackles come down to the level of the air
        y = y * np.minimum(1, calm * slow / np.maximum(small, 1e-9))
        k = len(y) - n(1.5) - 1
        y = close(y, 1.5, k)
        y = np.tile(y, size // k + 2)
        x = x / rms(x) + real * close(y, 1.5, size) / rms(y)
    f = round(50 * long) / long
    x += hum_ * sum(a * np.sin(2 * PI * f * h * t + h) for h, a in ((1, .5), (2, 1), (4, .35), (6, .2)))
    clock = np.zeros(size)
    for k in range(20):
        hz = 2350 if k % 2 else 2050
        put(clock, ring(rng, [(hz, .5, 1), (hz * 1.9, .35, .6), (640, .2, 1.5)], .03, .0025, 1.6), (k + .5) * long / 20, 1 if k % 2 else .85, True)
    clock = hall(rng, clock / np.abs(clock).max(), .5, 250, 3500, .5, True)
    return quiet_seam(x / rms(x) * .1 + clock * tick_ * 4)


def room_graveyard(rng, howl_=-9., owl_=-28.5, broad_=.4, top=1100, real=False):
    """The same wind, wider and softer, its howl 6 dB down. An owl hoots twice, 0.6 s from one to the next, and the hill sends it back."""
    x = rework.room_graveyard(rng, real=0., owl=-90., calls=((5, 1, 1),), gusts=last.GUSTS, deep=.5)
    size = len(x)
    push = np.clip((swells(rng, size, last.GUSTS) + 6) / 8.2, 0, 1.1)
    m = last.howl(rng, size, push, 330, 560, 30) + .55 * last.howl(rng, size, np.roll(push, n(.7)), 610, 930, 40)
    wide = noise(rng, size, 160, top) * (.55 + .45 * push) * drift(rng, size / RATE, 1.2, .85, 1.15)[:size]
    x = x + broad_ * rms(x) * wide + m / rms(m) * db(-32 + howl_)
    owls = np.zeros(size)

    def hoot(at, points, wide_, gain):
        t = time(wide_)
        s = t / wide_
        hz = np.interp(s, *zip(*points)) * (1 + .003 * np.sin(2 * PI * 5.5 * t))
        ph = 2 * PI * np.cumsum(hz) / RATE
        breath = noise(rng, len(t), 350, 900)
        y = np.sin(ph) + .16 * np.sin(2 * ph + .4) + .06 * np.sin(3 * ph) + .07 * breath
        put(owls, y * np.interp(s, [0, .12, .3, .7, 1], [0, .75, 1, .8, 0]) ** 1.3, at, gain, True)
    for at, up, g in ((5.4, 1, 1), (17.1, 1.03, .7)):
        hoot(at, [(0, 400), (.25, 455), (1, 435)], .30, .8 * g * up)
        hoot(at + .60, [(0, 360), (.2, 395), (.6, 385), (1, 350)], .62, g)
    owls = band(owls, 250, 1300)
    owls = owls + .30 * np.roll(owls, n(.41)) + .16 * np.roll(owls, n(.83))            # from the wall and from the hill
    owls = shelf(hall(rng, owls, 1.8, 250, 1600, .7, True), [(600, 0), (1400, -6)])
    return quiet_seam(x + owls * db(owl_))


def problem_music(rng, lead=-1., bass_=-15.):
    """The take of 7.0 with its lead 3 dB lower and a round bass on its beat. Everything after the end runs on into the beginning."""
    x = rework.problem_music(rng, lead=lead, claps=1.25, deep=-2.)
    size, beat = len(x), 60 / 128
    # the strongest note of each half bar in the old bass, moved to where it is heard: 73 to 131 Hz
    low = band(x, 45, 260)
    line = np.zeros(size)
    for k in range(32):
        a = low[n(k * 2 * beat):n((k + 1) * 2 * beat)]
        s = np.abs(np.fft.rfft(a * np.hanning(len(a)), 1 << 17))
        f = np.fft.rfftfreq(1 << 17, 1 / RATE)
        best = max(range(-31, -19), key=lambda m: sum(s[int(round(440 * 2 ** (m / 12) * h / f[1]))] for h in (.5, 1, 2)))
        hz = 440 * 2 ** (best / 12)
        for at, wide, g in ((0, .8, 1), (1, .4, .75), (1.5, .4, .85)):
            t = time(wide * beat)
            y = np.sin(2 * PI * hz * t) + .35 * np.sin(4 * PI * hz * t) + .12 * np.sin(6 * PI * hz * t)
            put(line, y * np.minimum(1, t / .008) * np.exp(-t / .35) * np.minimum(1, (t[-1] - t) / .03), (2 * k + at) * beat, g, True)
    x = shelf(x, [(30, -4), (75, -2.5), (130, -1), (200, 0)]) + line / rms(line) * db(bass_)
    return np.tanh(x * 1.1) * .85


WORDS = {"takes/BrainrotSong_voice2": [(0, 0), (0, 1), (1, 0), (1, 1), (2, 0), (3, 0), (4, 0), (4, 0), (5, 0), (5, 1), (6, 0), (6, 1), (2, 0), (3, 0), (4, 0), (4, 0)],
         "t78/takes/BrainrotVoice": [(0, 0), (1, 0), (2, 0), (2, 1), (3, 0), (6, 0), (5, 0), (5, 1), (0, 0), (1, 0), (9, 0), (9, 1), (3, 0), (3, 0), (6, 0), (1, 0)]}


def brainrot_song(rng, voice_=1.3, box_=.6, bass_=.16, clap_=2., tune_=2., nose=2., wet=.10, who='t78/takes/BrainrotVoice'):
    """Every beat: the same dry clap to the sample, a nonsense word in front, a small accordion behind it, 150 ms of nothing."""
    BEAT, note = song.BEAT, song.note
    box, voice, hands, bass = (np.zeros(song.LONG) for _ in range(4))
    chords = [(-7, -3, 0), (-7, -3, 0), (-14, -10, -7), (-12, -8, -5), (-7, -3, 0), (-7, -3, 0), (-12, -8, -5), (-7, -3, 0)]
    tune = [-7, -3, 0, -3, 2, 2, 2, 0, 0, -3, -5, -3, -5, -5, -7, -7]
    said = song.words(AUDIO / f"{who}.mp3")
    order = WORDS[who]
    for i, (w, half) in enumerate(order):
        x = said[w]
        e = np.sqrt(smooth(x ** 2, .02))
        on = np.where(e > .16 * e.max())[0]
        x, e = x[on[0]:on[-1]], e[on[0]:on[-1]]
        if len(x) > n(.6):
            a, b = n(.30), min(n(.50), len(x) - n(.15))
            cut = a + int(np.argmin(e[a:b]))
            x = x[cut:] if half else x[:cut]
        step = (12 * np.log2(note(tune[i] - 12) / max(song.pitch(np.pad(x, 4096)), 60)) + 6) % 12 - 6
        x = bend(x, [(0, np.clip(step, -tune_, tune_)), (1, np.clip(step, -tune_, tune_))])[:n(.385)]
        song.put(voice, ends(x / rms(x), .003, .04), i * BEAT + n(.035))              # after the clap, so that both are heard
    k = n(.085)
    t = time(.085)
    c = sum(np.where(t >= s, np.exp(-np.maximum(t - s, 0) / d), 0) * g * rng.standard_normal(k) for s, g, d in ((0, 1, .0035), (.007, .55, .003), (.0135, .7, .016)))
    c = shelf(band(c, 700, 6000), [(700, -3), (1200, 4), (1900, 3), (3500, 0), (8000, -8)]) * np.minimum(1, (.085 - t) / .02)
    c = np.tanh(1.5 * c / np.abs(c).max())
    for i in range(16):
        song.put(hands, c, i * BEAT)
        for m in chords[i // 2]:
            song.put(box, bellows(rng, m, .31), i * BEAT + n(.10), .6)
        song.put(box, bellows(rng, tune[i] + 12, .31), i * BEAT + n(.10), .8)
        s = time(.22)
        hz = note(chords[i // 2][0] - 24 + (7 if i % 4 == 3 else 0))
        song.put(bass, sum(np.sin(2 * PI * hz * h * s) / h ** 1.6 for h in range(1, 7)) * np.minimum(1, s / .01) * np.minimum(1, (.22 - s) / .08), i * BEAT)
    voice = shelf(voice, [(120, -14), (260, -2), (600, 0), (900, nose), (1300, nose), (1800, 1), (2600, 4), (4000, 2), (9000, -2)])
    box = shelf(box, [(150, -10), (400, 0), (900, -5), (1500, -5), (3000, 1), (6000, 0)])  # it leaves room where the nose of the voice is
    back = box / rms(box) * box_ + bass / rms(bass) * bass_
    top = lambda v, k: float(np.median([np.sqrt(np.mean(v[i * BEAT + a:i * BEAT + a + n(.02)] ** 2)) for i in range(16) for a in k]))
    hands = hands / np.sqrt(np.mean(c[:n(.02)] ** 2)) * top(back, (n(.12), n(.17), n(.22), n(.3))) * db(4) * clap_     # 4 dB above what accompanies it
    mix = voice / rms(voice) * voice_ + back + hands
    if wet:
        mix = hall(rng, mix, .25, 300, 5000, wet, True)
    mix = mix / rms(mix) * db(-19.5)
    return np.tanh(mix / .8) * .8


# ---------------------------------------------------------------- throats

def throat_(rng, seconds, notes, mouths, rough=.3, breath=.05, sharp=.10, shake=.012, two=0.):
    """A voice from pulses. notes: (share, Hz). mouths: (share, [(formant, width, gain), ...]), the mouth moves from one to the next. two: a second voice, so many Hz higher."""
    size = n(seconds)
    s = np.arange(size) / size
    hz = np.interp(s, *zip(*notes)) * (1 + shake * drift(rng, seconds, .012, -1, 1)[:size])
    x = 0
    for extra, g in ((0, 1.),) + (((two, .8),) if two else ()):
        ph = np.cumsum(hz + extra) / RATE
        pulse = np.exp(-(ph % 1) / sharp) - sharp
        x = x + g * pulse * (1 + rough * np.where(ph.astype(int) % 2, 1, -1)) * (1 + rough * .5 * drift(rng, seconds, .008, -1, 1)[:size])
    air = rng.standard_normal(size)
    x = x / rms(x) + breath * air
    f = np.maximum(np.fft.rfftfreq(size, 1 / RATE), 1)
    spec, out = np.fft.rfft(x), np.zeros(size)
    at = [m[0] for m in mouths]
    for i, (_, shape) in enumerate(mouths):
        w = np.interp(s, at, np.eye(len(at))[i])
        out += w * np.fft.irfft(spec * (sum(g / (1 + ((f - c) / (b / 2)) ** 2) for c, b, g in shape) + .004), size)
    return out / rms(out)


def goose_honk(rng, rough=.45, two=20.):
    """Two sustained honks, 350 and 500 ms, 180 ms apart. The voice breaks upward, holds, and falls; a big chest under a nasal edge."""
    out = np.zeros(n(1.6))
    for at, wide, up, gain in ((.005, .35, 1, db(-2)), (.535, .50, 1.03, 1)):
        x = throat_(rng, wide, [(0, 250 * up), (.10, 420 * up), (.25, 455 * up), (.7, 430 * up), (.88, 370 * up), (1, 260 * up)],
                    [(0, [(700, 300, 1), (1500, 500, .4)]), (.15, [(480, 260, .5), (1250, 340, 1), (2300, 500, .55), (3700, 900, .22)]), (.75, [(480, 260, .5), (1120, 340, 1), (2200, 500, .5), (3600, 900, .2)]), (1, [(600, 300, 1), (1300, 500, .3)])],
                    rough, .10, .09, .016, two)
        low = band(x * (1 + .6 * np.sin(2 * PI * np.cumsum(np.full(len(x), 215.)) / RATE)), 170, 320)
        x = x + db(-9) * low / rms(low) + db(-12) * rasp(rng, x, 58, 900, 3500)
        x = np.tanh(.7 * x) * np.interp(np.arange(len(x)) / len(x), [0, .04, .15, .7, .9, 1], [0, .8, 1, .9, .5, 0])
        put(out, x, at, gain)
    return ends(level(hall(rng, out, .4, 300, 4000, .10), .85), .002, .12)


def goose_hiss(rng, top=6500, air_=1., croak_=-8., real=0.):
    """The beak clacks, then breath is forced through a narrow throat: uneven, wide, with a rattle under it. No thump."""
    long = .84
    t, size = time(long), n(long)
    push = curve([(0, 0), (.022, 0), (.035, 1.4), (.12, 1.1), (.3, .85), (.42, 1.), (.6, .6), (.75, .2), (.84, 0)], long) * drift(rng, long, .035, .7, 1.25)
    air = noise(rng, size, 1100, top) + .8 * noise(rng, size, 1500, 2600) * drift(rng, long, .02, .4, 1.6) + .35 * noise(rng, size, 3400, 5200)
    croak = throat_(rng, long, [(0, 95), (.3, 80), (1, 55)], [(0, [(650, 300, 1), (1300, 400, .8)]), (1, [(500, 300, 1), (1100, 400, .7)])], .5, .8, .08, .1)
    if real:                                                                         # the breath of a real bird in it
        y = shelf(take("t78/takes/Hiss_1"), [(200, -24), (450, -2), (900, 0), (9000, -4)])[n(.15):n(.90)]
        y = even(np.pad(y, (0, size - len(y))), .08, .8, False)
        air = air / rms(air) * air_ + real * y / rms(y)
    x = (air / rms(air) + db(croak_) * croak * drift(rng, long, .03, .3, 1.6)) * push
    put(x, ring(rng, [(1350, 1, 1), (2700, .7, .7), (900, .7, 1.2)], .03, .0035, 1.6), 0, 2.4), put(x, ring(rng, [(1200, 1, 1), (2500, .6, .7)], .02, .003, 1.4), .016, 1.4)
    return ends(level(np.tanh(.42 * x), .8), .0005, .08)


def penguin_honk(rng, down=0., second=-7., flutter=.35, body=-14., fall=-3., start=.12, push=.0):
    """The one real call that sounds like a big bird, left whole: a second voice beside it, a throat that flutters 6 to 9 times a second, and a fall over the last 200 ms."""
    x = take("t78/takes/Emperor_1")[n(start):]
    k = len(x) / RATE
    line = [(0, down), (max(.1, 1 - .22 / k), down), (1, down + fall)]
    y = bend(x, line)
    two = bend(x, [(a, v + 1.4) for a, v in line])
    size = min(len(y), len(two))
    y, two = y[:size], two[:size]
    y = y / rms(y)
    y = y + db(second) * two / rms(two) + db(body) * rasp(rng, y, 34, 300, 2600)
    beat = np.cumsum(7.5 * (1 + .2 * drift(rng, size / RATE, .13, -1, 1)[:size])) / RATE
    y = y * (1 - flutter * (.5 - .5 * np.cos(2 * PI * beat)))
    return ends(level(np.tanh(push * y) if push else y, .8), .006, .08)


VOWELS = {"a": (900, 1500, 2900), "i": (340, 2600, 3400), "o": (520, 980, 2800), "e": (560, 2100, 3000), "u": (360, 800, 2600)}


def shape(v, up=1., wide=1.):
    a, b, c = (f * up for f in VOWELS[v])
    return [(a, 110 * wide, 1), (b, 150 * wide, .7), (c, 260 * wide, .35)]


def alien_chatter(rng, up=1.32, base=250):
    """A small mouth: nine syllables of changing vowels with hard consonants, jumps of three to five half tones, a breath, a last word that slides away."""
    out, at = np.zeros(n(2.0)), .012
    said = [("oa", .13, 0, "k"), ("i", .085, 4, "t"), ("eu", .15, -1, "g"), None, ("ai", .11, 5, "k"), ("o", .075, 1, "p"), ("ie", .13, 6, "t"), ("ua", .10, 2, "k"), None, ("ei", .10, 5, "t"), ("oau", .30, 0, "g")]
    for word in said:
        if word is None:
            put(out, noise(rng, n(.075), 1500, 4200) * np.sin(PI * time(.075) / .075) ** 2, at + .02, .10)
            at += .12
            continue
        mouth, wide, semi, first = word
        hz = base * 2 ** (semi / 12)
        final = word is said[-1]
        burst = {"k": (1900, 3600), "t": (3800, 7000), "g": (1200, 2400), "p": (600, 1500)}[first]
        b = noise(rng, n(.022), *burst) * np.exp(-time(.022) / .006)
        put(out, b, at, .9)
        at += .026
        m = [(k / max(1, len(mouth) - 1), shape(v, up)) for k, v in enumerate(mouth)]
        m = m if len(m) > 1 else [(0, m[0][1]), (1, m[0][1])]
        notes = [(0, hz * .93), (.25, hz * 1.06), (1, hz * (.62 if final else 1.02))]
        x = throat_(rng, wide, notes, m, .12, .08, .07, .02)
        low = throat_(rng, wide, [(a, f * .507) for a, f in notes], m, .4, .1, .1, .03)
        x = x + db(-12) * low
        s = np.arange(len(x)) / len(x)
        put(out, x * np.interp(s, [0, .08, .6 if final else .8, 1], [0, 1, .8, 0]), at, .5 * rng.uniform(.85, 1.1))
        at += wide + rng.uniform(.012, .03)
    return ends(level(np.tanh(1.1 * hall(rng, out[:n(at + .1)], .25, 400, 5000, .10)), .8), .001, .08)


def double_giggle(rng, warm=3., odd=-15., bright=-5.):
    """A chest that chuckles, no cackle: one real chuckle, warm and dark. Only the last two breaths go up two half tones and get their double 35 ms late."""
    x = shelf(take("t78/takes/Chuckle_1"), [(70, -12), (130, 0), (220, warm), (700, warm), (1400, 0), (3000, bright), (9000, bright - 5)])[:n(1.75)]
    e = np.sqrt(smooth(x ** 2, .02))
    on = np.diff(np.r_[0, (e > .14 * e.max()).astype(int), 0])
    parts = [(a, b) for a, b in zip(np.where(on > 0)[0], np.where(on < 0)[0]) if b - a > n(.03)]
    first = max(0, parts[0][0] - n(.008))
    a = max(first + 1, parts[-2][0] - n(.01)) if len(parts) > 3 else first + int((len(x) - first) * .7)
    head, tail = x[first:a], bend(x[a:parts[-1][1] + n(.12)], [(0, 1.5), (.2, 2), (1, 2)])
    out = np.zeros(len(head) + len(tail) + n(.10))
    put(out, ends(head, .003, .008), 0)
    put(out, ends(tail, .006, .05), len(head) / RATE), put(out, ends(tail, .006, .05), len(head) / RATE + .035, db(odd))
    return ends(level(out, .75), .003, .07)


# what the files in use measure, because the game is mixed for them. Only the office was too quiet to hear and is 8 dB louder.
LIKE = {"ShopPowerCut": -25.4, "DustTrickle": -15.8, "SandPourLoop": -25.4, "ScorpionNest": -27, "Room": -39, "RoomGraveyard": -32.3, "ProblemMusic": -17.4, "BrainrotSong": -20.3, "AlienChatter": -21.2, "GooseHonk": -19.3,
        "GooseHiss": -24.1, "PenguinHonk": -14, "DoubleGiggle": -22.8}
MAKE = {"ShopPowerCut": shop_power_cut, "DustTrickle": dust_trickle, "SandPourLoop": sand_pour_loop, "ScorpionNest": scorpion_nest, "Room": room, "RoomGraveyard": room_graveyard, "ProblemMusic": problem_music, "BrainrotSong": brainrot_song,
        "AlienChatter": alien_chatter, "GooseHonk": goose_honk, "GooseHiss": goose_hiss, "PenguinHonk": penguin_honk, "DoubleGiggle": double_giggle}


def main(to, names):
    to.mkdir(parents=True, exist_ok=True)
    for name in names or MAKE:
        x = np.asarray(MAKE[name](np.random.default_rng(11)), float)
        if name in LIKE:
            x = x / rms(x) * db(LIKE[name])
            if np.abs(x).max() > .9:                                                 # only the few highest tips give way
                x = np.tanh(x / .9) * .9
        if name in LOOPS:
            x = np.roll(x, n(rework.EARLY.get(name, 0)), -1).copy()
            x[..., -n(.004):] *= np.linspace(1, 0, n(.004))
        (write_loop if name in LOOPS else write)(to / f"{name}.mp3", x)
        print(name, round(len(x) / RATE, 2), "s, peak", round(float(np.abs(x).max()), 2), "power", round(float(20 * np.log10(rms(x))), 1), "dB", flush=True)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(pathlib.Path(sys.argv[1]), sys.argv[2:])
