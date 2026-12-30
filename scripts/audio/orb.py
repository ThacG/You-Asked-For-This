"""Makes the raw hum of the wizard's ball from pure tones, because no drawn take was steady enough. The game starts it again every 0.9 seconds, so it fades in and out.

    <ears python> scripts/audio/orb.py out.mp3"""
import pathlib
import sys

import lameenc
import numpy as np

RATE, BASE = 44100, 165
t = np.arange(3 * RATE) / RATE
tones = [(1, .6, 0, 2), (1.004, .5, 1, 2), (1.5, .6, 2, 3), (2, .7, 0, 4), (3, .35, 1, 5), (4.003, .25, 2, 3), (8.006, .09, 0, 7), (12, .04, 1, 8)]   # times the base, loudness, start, swell
y = sum(a * np.sin(2 * np.pi * round(m * BASE * 3) / 3 * t + p) * (1 + .25 * np.sin(2 * np.pi * k / 3 * t + p)) for m, a, p, k in tones)
y *= .4 / np.abs(y).max() * np.minimum(1, t / .25) * np.minimum(1, (3 - t) / .6)
lame = lameenc.Encoder()
lame.set_bit_rate(160)
lame.set_in_sample_rate(RATE)
lame.set_channels(1)
lame.set_quality(2)
pathlib.Path(sys.argv[1]).write_bytes(bytes(lame.encode((y * 32767).astype("<i2").tobytes()) + lame.flush()))
