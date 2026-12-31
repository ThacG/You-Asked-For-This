"""Scatters the short knocks of takes into a swarm or a stream, because no drawn take was irregular enough. Always the same result for the same takes.

    <ears python> scripts/audio/grains.py out.mp3 seconds a_second shape take1.mp3 [take2.mp3 ...]

a_second: how many knocks a second. shape: swarm comes fast and scatters away, stream stays even and can be looped."""
import pathlib
import sys

import lameenc
import miniaudio
import numpy as np

RATE = 44100
out, seconds, often, shape, takes = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]), sys.argv[4], sys.argv[5:]
random = np.random.default_rng(31)
knocks = []
for take in takes:                                                 # the sharpest moments of every take, 10 to 40 ms long
    x = np.array(miniaudio.decode_file(take, output_format=miniaudio.SampleFormat.FLOAT32, nchannels=1, sample_rate=RATE).samples, "f8")
    step = RATE // 200
    loud = np.sqrt((x[:len(x) // step * step].reshape(-1, step) ** 2).mean(1))
    jump = loud / (np.convolve(loud, np.ones(20) / 20, "same") + loud.max() * .03)
    found = []
    for i in np.argsort(jump)[::-1]:
        if all(abs(i - j) > 8 for j in found):
            found.append(i)
        if len(found) == 40:
            break
    for i in found:
        knock = x[max(0, i * step - 60):i * step + int(RATE * random.uniform(.012, .04))].copy()
        if len(knock) > 300 and np.abs(knock).max() > 0:
            knock[:40] *= np.linspace(0, 1, 40)
            knock[-200:] *= np.linspace(1, 0, 200)
            knocks.append(knock / np.abs(knock).max())
y = np.zeros(int(seconds * RATE))
for _ in range(int(seconds * often)):
    at = random.uniform(0, seconds)
    if shape == "swarm":
        at = seconds * random.beta(1.6, 2.4)                       # they all come out at once, then fewer are left
    knock = knocks[random.integers(len(knocks))]
    speed = 2 ** (random.uniform(-7, 4) / 12)
    knock = np.interp(np.arange(0, len(knock) - 1, speed), np.arange(len(knock)), knock)
    gain = 10 ** (random.uniform(-18, 0) / 20)
    if shape == "swarm":
        gain *= min(1, .35 + at * 3) * min(1, (seconds - at) / (seconds * .5))
    a = int(at * RATE)
    for i in range(0, len(knock)):                                 # round the end, so a stream has no seam
        if shape != "stream" and a + i >= len(y):
            break
        y[(a + i) % len(y)] += knock[i] * gain
y *= .7 / np.abs(y).max()
lame = lameenc.Encoder()
lame.set_bit_rate(160)
lame.set_in_sample_rate(RATE)
lame.set_channels(1)
lame.set_quality(2)
pathlib.Path(out).write_bytes(bytes(lame.encode((y * 32767).astype("<i2").tobytes()) + lame.flush()))
