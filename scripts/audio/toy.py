"""Two small sounds that have to be exact, so they are made here instead of drawn: the three notes of being tagged and the capybara's nose whistle.

    <ears python> scripts/audio/toy.py tag out.mp3
    <ears python> scripts/audio/toy.py nose out.mp3"""
import pathlib
import sys

import lameenc
import numpy as np

RATE = 44100
what, out = sys.argv[1], sys.argv[2]
if what == "tag":                                                  # high, low, higher, like a toy xylophone
    y = np.zeros(int(.95 * RATE))
    for at, hz in ((0, 988.), (.17, 784.), (.36, 1319.)):
        t = np.arange(int(.55 * RATE)) / RATE
        note = sum(g * np.sin(2 * np.pi * hz * k * t) * np.exp(-t * d) for k, g, d in ((1, 1, 8), (3.93, .35, 22), (9.2, .12, 45)))
        note[:90] *= np.linspace(0, 1, 90)
        a = int(at * RATE)
        y[a:a + len(note)] += note[:len(y) - a]
else:                                                              # a soft whistle that goes up a little and wobbles
    t = np.arange(int(.38 * RATE)) / RATE
    hz = 1250 + 450 * (t / .38) + 25 * np.sin(2 * np.pi * 11 * t)
    air = np.random.default_rng(3).standard_normal(len(t))
    y = (np.sin(2 * np.pi * np.cumsum(hz) / RATE) + .06 * np.convolve(air, np.ones(6) / 6, "same")) * np.sin(np.pi * t / .38) ** 1.5
y *= .7 / np.abs(y).max()
lame = lameenc.Encoder()
lame.set_bit_rate(160)
lame.set_in_sample_rate(RATE)
lame.set_channels(1)
lame.set_quality(2)
pathlib.Path(out).write_bytes(bytes(lame.encode((y * 32767).astype("<i2").tobytes()) + lame.flush()))
