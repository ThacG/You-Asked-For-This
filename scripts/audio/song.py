"""The brainrot song: python song.py out.mp3 voice.mp3 [another voice for the answers]

16 beats at exactly 100 a minute, 9.6 seconds, a loop. The voice says our own nonsense words, its words are cut
out, tuned and put on the beats. Accordion and claps are made here, so every clap sits on the beat to the sample.
At 48 kHz the loop is exactly 400 mp3 frames. It is encoded three times in a row and only the middle is kept, so the
file has no silence at either end and the beats do not drift from one round to the next.
"""
import pathlib
import sys

import lameenc
import miniaudio
import numpy as np

HZ, BEAT, BEATS = 48000, 28800, 16
LONG = BEAT * BEATS
FRAME = 1152
LATE = 1105
rng = np.random.default_rng(16)


def note(n):                                                     # half tones from A4
    return 440 * 2 ** (n / 12)


def put(track, x, at, gain=1.0):                                 # what runs over the end goes on at the start
    np.add.at(track, (np.arange(len(x)) + int(at)) % LONG, x * gain)


def reed(hz, seconds, soft=0.012):
    t = np.arange(int(seconds * HZ)) / HZ
    x = sum(np.sin(2 * np.pi * hz * d * k * t + k * d) * (1 if k % 2 else 0.6) / k ** 1.1
            for d in (0.996, 1.0, 1.005) for k in range(1, 15) if hz * k < 9000)
    return x / 3 * np.minimum(1, t / soft) * np.minimum(1, (seconds - t) / 0.05)


def clap():
    n = int(0.16 * HZ)
    t = np.arange(n) / HZ
    x = np.zeros(n)
    for start, gain in ((0, 0.45), (0.005, 0.6), (0.011, 1.0)):
        s = t - start
        x += np.where(s >= 0, np.exp(-np.maximum(s, 0) / (0.003 if gain < 1 else 0.024)), 0) * gain * rng.standard_normal(n)
    f = np.fft.rfftfreq(n, 1 / HZ)
    return np.fft.irfft(np.fft.rfft(x) * np.exp(-(np.log2(np.maximum(f, 1) / 1500) / 1.1) ** 2), n)


def pitch(x):
    best = (0, 0)
    for i in range(len(x) // 6, len(x) - 4096, 1024):
        c = x[i:i + 4096]
        r = np.correlate(c, c, "full")[4095:]
        k = int(np.argmax(r[110:500])) + 110                     # 96 to 436 Hz
        best = max(best, (r[k], HZ / k))
    return best[1]


def words(path):
    x = np.array(miniaudio.decode_file(str(path), nchannels=1, sample_rate=HZ).samples) / 32768
    h = 480
    e = np.sqrt(np.mean(x[:len(x) // h * h].reshape(-1, h) ** 2, 1))
    out, start, last = [], None, 0
    for i, on in enumerate([*(e > 0.02), *[False] * 14]):
        if on:
            start, last = i if start is None else start, i
        elif start is not None and i - last > 9:
            if last - start > 8:
                out.append(x[max(0, start - 1) * h:(last + 3) * h])
            start = None
    return out


def sing(x, target, room):
    """Tunes a word by up to three half tones and shortens it to the beats it has."""
    step = np.clip(12 * np.log2(target / pitch(x)), -14, 14)
    step = (step + 6) % 12 - 6                                   # the nearest octave
    x = np.interp(np.arange(0, len(x) - 1, 2 ** (np.clip(step, -3, 3) / 12)), np.arange(len(x)), x)[:int(room * BEAT)]
    e = np.convolve(np.abs(x), np.ones(240) / 240, "same")
    x = x[max(0, int(np.argmax(e > 0.25 * e.max())) - 240):]     # the vowel lands on the beat
    k = min(1200, len(x) // 4)
    x[-k:] *= np.linspace(1, 0, k)
    x[:96] *= np.linspace(0, 1, 96)
    return x / np.sqrt(np.mean(x ** 2))


def write(out, x):
    """A loop as mp3 without silence at its ends, and what a decoder makes of it."""
    enc = lameenc.Encoder()
    enc.set_bit_rate(128), enc.set_in_sample_rate(HZ), enc.set_channels(1), enc.set_quality(2)
    enc.silence()
    long = np.tile(np.roll(x, -LATE), 3)                         # the encoder and the decoder come this much late
    data = bytes(enc.encode((long * 32767).astype("<i2").tobytes()) + enc.flush())
    # An mp3 frame may keep part of its sound in the frames before it. The first frame would miss that part, so
    # every frame is packed again into a bigger one that holds all of its own sound.
    small, big, head, count = 384, 960, 21, LONG // FRAME        # bytes at 128 and 320 kbit, header with side data
    room, frames = b"", []
    for i in range(0, len(data) - small + 1, small):
        f = data[i:i + small]
        assert f[0] == 0xFF and f[1] & 1 and f[2] >> 4 == 9, "not a plain 128 kbit frame"
        side = int.from_bytes(f[4:head], "big")
        bits = [side >> (136 - 18 - 59 * g - 12) & 0xFFF for g in (0, 1)]
        back = side >> 127
        room = room[-back:] if back else b""
        sound = (room + f[head:])[:(sum(bits) + 7) // 8] if len(room) == back else b""
        room = (room + f[head:])[-600:]
        side &= (1 << 127) - 1                                   # nothing is kept in the frames before
        new = f[:2] + bytes([0xE0 | f[2] & 0x0F, f[3]]) + side.to_bytes(17, "big") + sound
        assert len(new) <= big
        frames.append(new.ljust(big, b"\0"))
    pathlib.Path(out).write_bytes(b"".join(frames[count:2 * count]))
    return np.array(miniaudio.decode_file(str(out), nchannels=1, sample_rate=HZ).samples) / 32768


def main(out, *voices):
    band, voice, hands = (np.zeros(LONG) for _ in range(3))
    chords = [(-7, -3, 0), (-7, -3, 0), (-14, -10, -7), (-12, -8, -5)] * 2       # D D G A, two beats each
    chords[6:] = [(-12, -8, -5), (-7, -3, 0)]
    for i, c in enumerate(chords):
        put(band, reed(note(c[0] - 24), 0.45), 2 * i * BEAT, 0.9)
        for n in c:
            put(band, reed(note(n), 0.26), (2 * i + 1) * BEAT, 0.42)
            put(band, reed(note(n), 0.13), (2 * i + 1.5) * BEAT, 0.26)
    tune = [-7, -3, 0, -3, 2, 2, 2, 0, 0, -3, -5, -3, -5, -5, -7, -7]
    for i, n in enumerate(tune):
        put(band, reed(note(n), 0.4 if i % 4 == 3 else 0.28), i * BEAT, 0.5)
        if i % 4 == 1:
            put(band, reed(note(n + 2), 0.2), (i + 0.5) * BEAT, 0.35)
    said = words(voices[0])
    print("words found", [round(len(w) / HZ, 2) for w in said])
    # crumbini, stompini, cro cro cro, pastrombolo, wobbolino, cro cro cro
    spots = [(0, 0, 1.9), (1, 2, 1.9), (2, 4, 0.9), (3, 5, 0.9), (4, 6, 1.4), (5, 8, 1.9), (6, 10, 1.9), (2, 12, 0.9), (3, 13, 0.9), (4, 14, 1.4)]
    for w, at, room in spots:
        put(voice, sing(said[w], note(tune[at] - 12 if tune[at] > 0 else tune[at]), room), at * BEAT)
    one = clap()
    for i in range(BEATS):
        put(hands, one, i * BEAT)
    mix = band / np.sqrt(np.mean(band ** 2)) * 0.5 + voice * 0.95 + hands / np.abs(hands).max() * 5.5
    mix = np.tanh(mix / np.sqrt(np.mean(mix ** 2)) * 0.184) * 0.6                # as loud as the other music
    got = write(out, mix)
    # where the claps really are, found by comparing the finished file with one clap
    f = lambda x: np.diff(x, 2)
    late = []
    for i in range(BEATS):
        piece = np.take(got, np.arange(i * BEAT - 960, i * BEAT + 960 + len(one)), mode="wrap")
        late.append(int(np.argmax(np.correlate(f(piece), f(one), "valid"))) - 960)
    print(f"{len(got) / HZ:.4f} s, claps off the beat by (samples)", late, "peak", round(np.abs(got).max(), 2))


if __name__ == "__main__":
    main(*sys.argv[1:])
