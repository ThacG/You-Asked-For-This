"""The round after the averages: each sound follows the last advice of its judge, from the best take there was.

    assets/.local/Tools/ears/venv/Scripts/python.exe scripts/audio/last.py <folder> [names] [again]

Nothing in use is touched."""
import pathlib
import sys

import numpy as np

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import rework  # noqa: E402
import song  # noqa: E402
from natural import HERE, dry  # noqa: E402
from rework import (AUDIO, LOOPS, PI, RATE, band, bend, close, curve, db, ends, even, frames, hall, level, n, one, pitch, put, rasp, ring, rms, shelf, smooth, squeeze, take, tick, time,  # noqa: E402,F401
                    tuned, write, write_loop)


def quiet_seam(x, wide=.06):
    """Turns a loop so that its join lies where it is softest. A decoder fades the first 12 ms in, and there nobody hears it."""
    e = smooth(np.concatenate([x[-n(wide):], x, x[:n(wide)]]) ** 2, wide)[n(wide):-n(wide)]
    return np.roll(x, -int(np.argmin(e)))


GUSTS = [(0, -5), (.08, 1.5), (.17, -3), (.25, -6), (.41, 1.5), (.47, 0), (.52, 1), (.63, -5), (.70, -6), (.79, 2), (.85, 0), (.94, -5)]


def howl(rng, size, push, low, high, wide=14):
    """Wind that moans in bare branches: a narrow band of noise whose height follows the gusts."""
    f = low + (high - low) * push
    turns = np.cumsum(f) / RATE
    turns *= round(turns[-1]) / turns[-1]                                                # whole turns, so that the loop closes
    z = np.fft.irfft(np.fft.rfft(rng.standard_normal(size)) * (np.fft.rfftfreq(size, 1 / RATE) < wide), size)
    q = np.fft.irfft(np.fft.rfft(rng.standard_normal(size)) * (np.fft.rfftfreq(size, 1 / RATE) < wide), size)
    x = z * np.cos(2 * PI * turns) + q * np.sin(2 * PI * turns)
    return x / rms(x) * (.15 + push ** 1.5)


def room_graveyard(rng, deep=.55, moan=-4., owl=-32., real=0.):
    """A clear pair of hoots, twice and far away. The gusts are shallower and unequal, and the wind moans in the branches, so that it is wind and not surf."""
    x = rework.room_graveyard(rng, real=real, owl=owl, calls=((5.2, 1, 1), (17.6, 1.05, .7)), gusts=GUSTS, deep=deep)
    push = (rework.swells(rng, len(x), GUSTS) + 6) / 8.2
    push = np.clip(push * rework.drift(rng, len(x) / RATE, .9, .75, 1.15)[:len(x)], 0, 1.1)
    m = howl(rng, len(x), push, 330, 560) + .55 * howl(rng, len(x), np.roll(push, n(.7)), 610, 930) + .3 * howl(rng, len(x), np.roll(push, n(-.5)), 210, 330)
    return quiet_seam(x + m / rms(m) * db(-32 + moan))


DROPS = {"a": ("round3/takes/RoomCavern_2", 16.50), "b": ("takes/RoomCavern_2", 12.49), "c": ("round3/takes/RoomCavern_1", 5.28), "d": ("round3/takes/RoomCavern_1", 8.45), "e": ("takes/RoomCavern_2", 5.27),
         "f": ("round3/takes/RoomCavern_1", 13.94)}


def room_cavern(rng, drop=-12., wet=.5, low=900, air=-2.5):
    """The same slow air, but every drop is now a real one with the echo of its own cave. They fall 1.6 to 4.3 seconds apart."""
    x = rework.room_cavern(rng, body=0, splash=0, wet=0) * db(air)
    drops = np.zeros(len(x))
    for which, at, up, gain in (("a", 1.2, 0, 1), ("c", 3.4, 0, .7), ("b", 6.9, 0, .9), ("d", 8.5, 2, .5), ("c", 12.3, 3, .8), ("a", 14.6, 4, .75), ("e", 17.2, 1, .7), ("b", 18.8, -2, .9), ("d", 21.1, 0, .5)):
        name, t = DROPS[which]
        y = band(take(name)[n(t - .03):n(t + 1.5)], low, 12000, .25)
        y = ends(y, .004, 1.0)
        put(drops, bend(y / np.abs(y).max(), [(0, up), (1, up)]), at, gain, True)
    drops = hall(rng, drops, 2.0, 700, 5000, wet, True)
    return quiet_seam(x + drops * db(drop))


def problem_music(rng):
    return rework.problem_music(rng, lead=2., claps=1.25, deep=-2.)


def sand_pour_loop(rng, fine_=-16., stone_=-36., heap_=-60., third=0., flat=.2):
    """The same sand two deep and evened, few fine grains and faint ones on stone. A third layer sounded like a rocket, more grains like a fire."""
    long = frames(6.6)
    x = even(shelf(take(HERE + "Sand_1"), [(150, -15), (300, 0), (9000, 0)]), .25, .45)
    x = x / rms(x)
    x = close(x + .6 * np.roll(x, n(2.63)) + third * np.roll(x, n(4.87)), .15, long)
    x = even(x / rms(x), .35, flat)
    fine, stone = dry(rng, long, 300), dry(rng, long, 14, 1200, 4500)
    heap = band(rng.standard_normal(long), 300, 600)
    heap = heap / rms(heap) * (.6 + .4 * np.sqrt(smooth(np.concatenate([x, x, x]) ** 2, .08))[long:2 * long])
    x = x + db(fine_) * fine / rms(fine) + db(stone_) * hall(rng, stone / rms(stone), .3, 500, 4000, .3, True) + db(heap_) * heap
    x = np.tanh(.22 * x / rms(x))
    return quiet_seam(x / np.abs(x).max() * .55)


def alien_chatter(rng, up=1.2, low=-18, clicks=.5):
    """The strange speech with a mouth 15 percent smaller. Two long stretches are cut into syllables by dry clicks, a second throat is just there."""
    x = shelf(take(HERE + "Alien_2"), [(150, -15), (300, 0), (3000, 0), (9000, -3)])
    x = bend(one(even(x, .12, .55, False)), [(0, up), (1, up)])
    e = np.sqrt(smooth(x ** 2, .015))
    second = bend(x, [(0, -7), (1, -7)])
    second = np.interp(np.arange(len(x)) * (len(second) - 1) / len(x), np.arange(len(second)), second) if len(second) < len(x) else second[:len(x)]
    second = band(second, 180, 2200)
    out = x + db(low) * second / rms(second) * e / e.max() * 1.2
    for at in (.46, .83, 1.07, 1.31):                                                    # the softest place near each of these is a stop of the tongue
        a = n(at - .06) + int(np.argmin(e[n(at - .06):n(at + .06)]))
        k = n(.03)
        out[a - k:a + k] *= 1 - .9 * np.hanning(2 * k)
        put(out, ring(rng, [(1500 + 500 * at, 1, 1), (3300, .6, .5)], .018, .0025, 1.2), a / RATE, .30 * clicks)
    return ends(level(np.tanh(1.3 * out), .8), .004, .1)


def bellows(rng, m, seconds):
    """Free reeds in a wooden box: three bright pulses, two of them 20 cents apart so that they wheeze, and the air of the bellows."""
    t, hz, x = time(seconds), 440 * 2 ** (m / 12), 0
    for off, gain in ((1, 1), (1.012, .8), (.5, .5)):
        ph = np.cumsum(hz * off * (1 + .0015 * np.sin(2 * PI * 5 * t))) / RATE % 1
        x = x + gain * (np.exp(-((ph - .5) / .07) ** 2) - .12)
    x = shelf(x, [(100, -10), (300, 0), (700, 3), (1400, 2), (2500, 4), (6000, -3), (12000, -22)])
    air = band(rng.standard_normal(len(t)), 1200, 5000)
    return (x / rms(x) + .08 * air / rms(air)) * np.minimum(1, t / .025) * np.minimum(1, (seconds - t) / .05)


def brainrot_song(rng, loud=1.45, box_=.6, clap_=1.15, low_=.1, tune_=3., after=.18, wet=.12, lead=1.2, swell=0.):
    """Every beat is 600 ms: a dry clap exactly on it, a piece of a nonsense word in a nasal voice, a wheezing accordion under it, and 170 ms of nothing."""
    BEAT, note = song.BEAT, song.note
    box, voice, hands, bass = (np.zeros(song.LONG) for _ in range(4))
    chords = [(-7, -3, 0), (-7, -3, 0), (-14, -10, -7), (-12, -8, -5)] * 2
    chords[6:] = [(-12, -8, -5), (-7, -3, 0)]
    tune = [-7, -3, 0, -3, 2, 2, 2, 0, 0, -3, -5, -3, -5, -5, -7, -7]
    said = song.words(AUDIO / "takes/BrainrotSong_voice2.mp3")
    # crumbini, stompini, cro cro cro, pastrombolo, wobbolino, cro cro cro. A long word takes two beats, cut where it is softest
    order = [(0, 0), (0, 1), (1, 0), (1, 1), (2, 0), (3, 0), (4, 0), (4, 0), (5, 0), (5, 1), (6, 0), (6, 1), (2, 0), (3, 0), (4, 0), (4, 0)]
    for i, (w, half) in enumerate(order):
        x = said[w]
        e = np.sqrt(smooth(x ** 2, .02))
        on = np.where(e > .16 * e.max())[0]
        x, e = x[on[0]:on[-1]], e[on[0]:on[-1]]
        if len(x) > n(.6):
            a, b = n(.30), min(n(.50), len(x) - n(.15))
            cut = a + int(np.argmin(e[a:b]))
            x = x[cut:] if half else x[:cut]
        f = song.pitch(np.pad(x, 4096))
        want = note(tune[i] - 12)
        step = (12 * np.log2(want / max(f, 60)) + 6) % 12 - 6
        x = bend(x, [(0, np.clip(step, -tune_, tune_))] * 1 + [(1, np.clip(step, -tune_, tune_))])[:n(.42)]
        song.put(voice, ends(x / rms(x), .003, .05), i * BEAT)
    for i in range(16):
        c = chords[i // 2]
        for j, m in enumerate(c):
            song.put(box, bellows(rng, m, .40 - after), i * BEAT + n(after), .6)
        song.put(box, bellows(rng, tune[i] + 12, .40 - after), i * BEAT + n(after), lead)
        t = time(.24)
        hz = note(c[0] - 24 + (7 if i % 4 == 3 else 0))
        song.put(bass, sum(np.sin(2 * PI * hz * h * t) / h ** 1.6 for h in range(1, 7)) * np.minimum(1, t / .01) * np.minimum(1, (.24 - t) / .08), i * BEAT)
        k = n(.065)
        c = pitch(song.clap()[n(.011):], rng.uniform(-.7, .7))[:k]                         # the clap starts with its main hit, 65 ms long
        song.put(hands, c / np.abs(c).max() * np.minimum(1, (k - np.arange(len(c))) / n(.015)), i * BEAT)
    wheeze = 1 + swell * np.sin(2 * PI * 7 * np.arange(song.LONG) / RATE)                    # the reeds beat against each other
    box = shelf(box * wheeze, [(150, -8), (400, 0), (1200, -3), (2200, -3), (6000, 0)])
    voice = shelf(voice, [(120, -10), (250, 0), (1000, 2), (1800, 4), (3500, 3), (9000, 0)])
    mix = voice / rms(voice) * loud + box / rms(box) * box_ + bass / rms(bass) * low_
    mix = np.tanh(mix / rms(mix) * .5) * .6 + hands * clap_ * .8
    if wet:
        mix = hall(rng, mix, .35, 300, 5000, wet, True)
    return np.tanh(mix) * .9


def goose_honk(rng, low=-6., rough=-12., lift=.25):
    """The two honks as they were recorded, which the listener takes for a goose, with only as much throat under them as that allows."""
    out = np.zeros(n(1.6))
    for name, a, b, at, gain in (("Honk_1", .33, .86, 0, .85), ("Honk_2", 1.25, 1.76, .70, 1.)):
        x = one(even(take(HERE + name)[n(a):n(b)], .10, lift, False))
        deep = bend(x, [(0, -12), (1, -12)])[:len(x)]
        e = np.sqrt(smooth(x ** 2, .02))
        deep = band(deep, 160, 420)
        deep = deep / np.sqrt(smooth(deep ** 2, .03) + 1e-9) * e
        x = x + db(low) * 1.4 * deep + db(rough) * e / rms(e) * rms(x) * rasp(rng, x, 45, 250, 1200)
        put(out, ends(x, .008, .05), at, gain)
    slap = band(out, 300, 2500)
    put(out, slap[:-n(.12)], .11, db(-17))
    return ends(level(np.tanh(1.3 * out), .88), .002, .12)


def goose_hiss(rng, throat_=-8., bright=0., snap=.0, shape=.5):
    """The real hiss, which strikes at once and then lets go, with an uneven throat under it."""
    x = shelf(take(HERE + "Hiss_1"), [(150, -15), (300, 0), (4000, 0), (7000, bright), (12000, bright - 2)])[n(.12):n(.96)]
    e = np.sqrt(smooth(x ** 2, .1)) + 1e-6
    x = x / e ** shape * curve([(0, 0), (.03, 1.), (.12, .85), (.35, .75), (.6, .55), (.84, .1)], .84)[:len(x)] ** max(shape, .3)
    low = rasp(rng, x, 34, 350, 900)
    x = x / rms(x) + db(throat_) * low * np.linspace(1, .3, len(x))
    if snap:
        put(x, ring(rng, [(1250, 1, 1), (2700, .8, .7)], .03, .0025, 1.2), .03, snap)
    return ends(level(x, .7), .002, .1)


def double_giggle(rng, warm=2., second=-13., up=2.):
    """The chuckle that is in use, warmer at the start. Its last two breaths go up two half tones and get a double 35 ms late."""
    x = take("t78/before/DoubleGiggle")
    x = shelf(x, [(70, -6), (130, 0), (300, warm), (900, warm), (2000, 0), (5000, -2)])
    e = np.sqrt(smooth(x ** 2, .02))
    on = np.diff(np.r_[0, (e > .12 * e.max()).astype(int), 0])
    parts = [(a, b) for a, b in zip(np.where(on > 0)[0], np.where(on < 0)[0]) if b - a > n(.03)]
    a = max(0, parts[-2][0] - n(.01))
    head, tail = x[:a], x[a:]
    y = bend(tail, [(0, up * .5), (.4, up), (1, up)])
    out = np.concatenate([ends(head, .002, .01), np.zeros(len(tail) + n(.12))])
    put(out, ends(y, .008, .03), a / RATE), put(out, ends(y, .008, .03), a / RATE + .035, db(second))
    return ends(level(out, .75), .003, .08)


def dust_trickle(rng, hiss=-5., grit=.15, chips=.9):
    """The trickle that was in use: its hiss 5 dB lower, dry grains that come faster and faster, three small stones at the end."""
    x = take("t78/best/DustTrickle")[:n(1.8)]
    x = shelf(x, [(400, 0), (1500, 0), (4000, hiss * .6), (6500, hiss), (12000, hiss - 2)])
    size, r = len(x), rms(x)
    x = x * curve([(0, 1.3), (.5, 1.2), (.9, 1), (1.72, 1), (1.76, 0), (1.8, 0)], size / RATE)[:size]
    g, t = np.zeros(size), .05
    while t < 1.68:                                                                      # one grain: 12 to 30 ms of dry noise, no ring
        w = n(rng.uniform(.012, .030))
        f = np.exp(rng.uniform(np.log(1200), np.log(4200)))
        z = band(rng.standard_normal(w + 300), f * .7, f * 1.5)[:w] * np.exp(-np.arange(w) / (w / 5))
        put(g, z / np.abs(z).max(), t, rng.uniform(.4, 1))
        t += rng.uniform(.5, 1.5) * np.interp(t, [0, 1., 1.7], [.16, .10, .028])
    for t, f in ((1.18, 1400), (1.42, 1000), (1.60, 700)):
        w = n(.05)
        z = band(rng.standard_normal(w + 300), f * .75, f * 1.35)[:w] * np.exp(-np.arange(w) / RATE / .009)
        put(g, z / np.abs(z).max(), t, 2.2 * chips), put(g, z / np.abs(z).max(), t + .055, .8 * chips)
    return ends(level(np.tanh((x / r + g * grit * 8) * .22), .78), .003, .03)


def penguin_honk(rng, two=-10., beat_=.25, fall_=3., rough=-16.):
    """The whole real call with its broken start, which is what makes it a penguin. A second voice beside it, a slow uneven pulse of the throat, a fall in the last 200 ms."""
    x = shelf(take(HERE + "Emperor_1"), [(120, -20), (300, 0), (3000, 0), (9000, -3)])[:n(1.62)]
    fall = [(0, 0), (.87, 0), (1, -fall_)]
    y, z = bend(x, fall), bend(x, [(p, v + 1.3) for p, v in fall])
    z = np.interp(np.linspace(0, len(z) - 1, len(y)), np.arange(len(z)), z)
    beat = np.cumsum(7.5 * (1 + .3 * np.interp(np.arange(len(y)), np.linspace(0, len(y), 13), rng.uniform(-1, 1, 13)))) / RATE
    y = y + db(two) * z + db(rough) * rasp(rng, y, 30, 350, 2500) * np.sqrt(smooth(y ** 2, .03))
    y = y * (1 - beat_ * (.5 + .5 * np.cos(2 * PI * beat)))
    return ends(level(y, .8), .004, .1)


def shop_power_cut(rng, hard=-6., hum=1.):
    """The version with the mains hum and five relays. Its blows are shorter and softer, the hum of the hall stands clearly before the first one."""
    x = take("t78/best/ShopPowerCut")
    fast, slow = np.sqrt(smooth(x ** 2, .008)), np.sqrt(smooth(x ** 2, .25)) + 1e-6
    over = np.clip(fast / (1.8 * slow), 1, None)
    x = x * np.maximum(over ** -.7, db(hard))
    t = np.arange(len(x)) / RATE
    cuts = (.95, 1.40, 1.95, 2.30, 2.85)
    g = np.interp(t, [0, .08], [0, 1])
    for c in cuts:
        g = g * (1 - (1 - db(-4)) * np.clip((t - c) / .05, 0, 1))
    g = g * np.interp(t, [3.0, 3.25], [1, 0])
    tone = sum(a * np.sin(2 * PI * 50 * h * t + h * h) for h, a in ((1, .5), (2, 1), (3, .3), (4, .5), (6, .3), (8, .15), (10, .1)))
    return ends(level(np.tanh(1.1 * (one(x) + .10 * hum * tone * g)), .85), .003, .5)


def room(rng, ticks=.6, fan=-8., creak=-19., body=1.):
    """The recorded office: ticks 6 dB softer, less noise, the hum of a fan at 120 Hz and two creaks of a desk."""
    x = take(HERE + "Office_1")[:frames(9)]
    x = np.pad(x, (0, frames(9) - len(x)), mode="wrap")
    high = band(x, 1200, 16000)
    x = x - high
    e = np.sqrt(smooth(np.concatenate([high, high, high]) ** 2, .012))[len(high):2 * len(high)]
    high = high * np.minimum(1, np.median(e) * 1.4 / e) ** (1 - ticks) * db(-4)
    x = shelf(x, [(40, -24), (80, -10), (130, -2), (300, 0), (700, -3), (1200, -4)]) * body + high
    x = x / rms(x)
    t = np.arange(len(x)) / RATE
    q = lambda f: round(f * 9) / 9
    tone = sum(a * np.sin(2 * PI * q(f) * t + p) * (1 + .15 * np.sin(2 * PI * q(w) * t + p)) for f, a, p, w in ((120, 1, 0, .22), (240, .5, 1, .33), (360, .25, 2, .44), (187, .2, 3, .11)))
    x = x + db(fan) * tone / rms(tone)
    for at, f, wide in ((3.45, 250, .26), (6.6, 190, .34)):
        w = time(wide)
        c = rasp(rng, np.sin(2 * PI * np.cumsum(f * (1 + .2 * w / wide)) / RATE) + .35 * rng.standard_normal(len(w)), 30, 180, 1400) * np.sin(PI * w / wide) ** 1.4
        put(x, c / rms(c), at, db(creak), True)
    return x / rms(x) * .022


def scorpion_nest(rng, rustle=-10., scrape=-10.):
    """Taps only: every hard click of the two takes, played by seven groups of legs at their own height and pace. The rustle lies far below."""
    a = take(HERE + "Insects_2")
    a = shelf(a, [(600, -30), (1500, 0), (9000, 0)])
    e = smooth(np.abs(a), .002)
    spots, last = [], 0
    for i in np.argsort(-e)[:60000:40]:                                                  # the loudest clicks that are 12 ms apart
        if all(abs(i - j) > n(.012) for j in spots) and n(.01) < i < len(a) - n(.03):
            spots.append(int(i))
        if len(spots) > 23:
            break
    clicks = [one(a[i - n(.003):i + n(.016)]) for i in spots]
    out = np.zeros(n(2.1))
    for g in range(7):
        t, stop, up, pace = .02 + .13 * g, 1.5 + .08 * g, rng.uniform(-4, 6), rng.uniform(.020, .034)
        while t < stop:
            for j in range(rng.integers(4, 9)):
                c = bend(clicks[rng.integers(len(clicks))], [(0, up), (1, up)])
                put(out, ends(c, .0005, .006), t, rng.uniform(.45, 1) * (1 if j % 2 else .7))
                t += pace * rng.uniform(.8, 1.25)
            t += rng.uniform(.05, .16)
    bed = shelf(take(HERE + "Insects_1"), [(300, -24), (1200, -3), (9000, -3)])[n(.3):]
    bed = np.pad(bed, (0, max(0, len(out) - len(bed))))[:len(out)]
    r = rms(out)
    out = out + db(rustle) * r * bed / rms(bed)
    for t in (.35, .8, 1.2, 1.55):
        w = rng.uniform(.05, .1)
        s = rasp(rng, rng.standard_normal(n(w)), 120, 2200, 6000)
        put(out, s * np.sin(PI * time(w) / w), t, db(scrape) * r * 3)
    return ends(level(np.tanh(out / rms(out) * .16), .72), .004, .2)


def power_cut_lamps(rng, lamp=.35, thump=.8, buzz_=-3.):
    """The take in use once more: the buzz lower, five lamps that click off one after another and further away, and a breaker of 65 Hz at the end."""
    x = one(take("t100/ShopPowerCut"))
    size = len(x) / RATE
    x = x - band(x, 90, 1400) * (1 - db(buzz_))
    out = np.pad(x, (0, n(.35)))
    far = np.zeros(len(out))
    for i, at in enumerate((.42, .86, 1.21, 1.68, 2.05)):                                 # a dry click without a pitch. One that rings is a laser
        w = n(.03)
        c = band(rng.standard_normal(w + 300), 900, 5200)[:w] * np.exp(-np.arange(w) / RATE / .004)
        c = c / np.abs(c).max()
        put(out, c, at, lamp * db(-2 * i)), put(out, c, at + .03, .4 * lamp * db(-2 * i)), put(far, c, at, lamp)
    out = out + .5 * hall(rng, far, .9, 400, 4000, .8)[:len(out)]
    t = time(.6)
    blow = np.sin(2 * PI * np.cumsum(65 + 40 * np.exp(-t / .02)) / RATE) * np.exp(-t / .1) + .3 * band(rng.standard_normal(len(t)), 200, 1500) * np.exp(-t / .015)
    put(out, blow / np.abs(blow).max(), size - .75, thump)
    return ends(level(np.tanh(1.1 * out), .88), .003, .3)


def giggle_friend(rng, second=-10.):
    """The friendly chuckle left alone. Only the last breath but one gets a lower double, 35 ms late."""
    x = take("t78/before/DoubleGiggle")
    x = shelf(x, [(70, -6), (130, 0), (300, 3), (900, 2), (2000, 0), (5000, -4)])
    e = np.sqrt(smooth(x ** 2, .02))
    on = np.diff(np.r_[0, (e > .12 * e.max()).astype(int), 0])
    parts = [(a, b) for a, b in zip(np.where(on > 0)[0], np.where(on < 0)[0]) if b - a > n(.03)]
    a, b = parts[-2]
    out = np.pad(x, (0, n(.35)))
    put(out, ends(bend(x[a:b], [(0, -1.5), (1, -1.5)]), .006, .02), a / RATE + .035, db(second) * 1.4)
    t = time(.28)
    air = band(rng.standard_normal(len(t)), 500, 3500) * np.sin(PI * t / .28) ** 1.5
    put(out, air / rms(air) * rms(x) * .16, len(x) / RATE + .02)
    return ends(level(out, .75), .003, .06)


def song_voice(rng):
    return brainrot_song(rng, loud=2.3, box_=.6, clap_=1.6, lead=.7)


def party_lead(rng):
    x = rework.problem_music(rng, lead=4., claps=1.4, deep=-2.)
    return x - band(x, 80, 120) * (1 - db(-3))


def graveyard_plain(rng):
    """Without the moan of the branches, which was taken for a wolf. Only wind and two soft hoots."""
    return room_graveyard(rng, moan=-60., owl=-30., deep=.6)


LIKE = {"BrainrotSong": -19., "ProblemMusic": -17., "SandPourLoop": -25., "Room": -37., "RoomCavern": -31.5, "RoomGraveyard": -31.5}      # near the loudness of the files in use, which the game is mixed for
MAKE = {"RoomGraveyard": room_graveyard, "RoomCavern": room_cavern, "ProblemMusic": problem_music, "SandPourLoop": sand_pour_loop, "AlienChatter": alien_chatter, "BrainrotSong": brainrot_song, "GooseHonk": goose_honk, "GooseHiss": goose_hiss,
        "DoubleGiggle": double_giggle, "DustTrickle": dust_trickle, "PenguinHonk": penguin_honk, "ShopPowerCut": shop_power_cut, "Room": room, "ScorpionNest": scorpion_nest}
AGAIN = {"ShopPowerCut": power_cut_lamps, "DoubleGiggle": giggle_friend, "BrainrotSong": song_voice, "ProblemMusic": party_lead, "RoomGraveyard": graveyard_plain}      # the last round on 31 December


def main(to, names, again=False):
    to.mkdir(parents=True, exist_ok=True)
    for name in names or (AGAIN if again else MAKE):
        x = np.asarray((AGAIN if again else MAKE)[name](np.random.default_rng(11)), float)
        if name in LIKE:
            x = x / rms(x) * db(LIKE[name])
        if name in LOOPS:
            x = np.roll(x, n(rework.EARLY.get(name, 0)), -1).copy()
            x[..., -n(.004):] *= np.linspace(1, 0, n(.004))
        (write_loop if name in LOOPS else write)(to / f"{name}.mp3", x)
        print(name, round(len(x) / RATE, 2), "s, peak", round(float(np.abs(x).max()), 2), "power", round(float(20 * np.log10(rms(x))), 1), "dB", flush=True)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(pathlib.Path(sys.argv[1]), [a for a in sys.argv[2:] if a != "again"], "again" in sys.argv)
