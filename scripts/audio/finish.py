"""Turns takes that were judged good into finished files: the volume of the file in use, clean ends, loops without a gap.

    assets/.local/Tools/ears/venv/Scripts/python.exe scripts/audio/finish.py <list.json> <folder>

list.json: {"Name": "take.mp3 or .wav"}. Writes <folder>/Name_f.mp3, ready for hearing.py try. Nothing in the game changes."""
import json
import pathlib
import sys

import miniaudio
import numpy as np

HERE = pathlib.Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent / "quality")]
import sounds  # noqa: E402
from rework import RATE, frames, write_loop  # noqa: E402
from workshop import ends, n, write  # noqa: E402

FRAME = 1152


def load(at):
    return np.array(miniaudio.decode_file(str(at), output_format=miniaudio.SampleFormat.FLOAT32, nchannels=1, sample_rate=RATE).samples, float)


def loudest(x, whole):
    """How loud it feels: everything for a loop, the loudest 0.4 s for the rest."""
    if whole or len(x) < n(.4):
        return np.sqrt(np.mean(x ** 2)) + 1e-9
    total = np.concatenate([[0], np.cumsum(x ** 2)])
    part = (total[n(.4):] - total[:-n(.4)]) / n(.4)
    return np.sqrt(part.max()) + 1e-9


def tight(x, most=.92):
    """Turns single peaks down softly, so that the rest can be loud enough."""
    over = np.abs(x) > most * .7
    y = x.copy()
    y[over] = np.sign(x[over]) * most * (.7 + .3 * np.tanh((np.abs(x[over]) / most - .7) / .3))
    return y


def close(x, seam=.6):
    """A loop: the end fades into the beginning."""
    k = n(seam)
    long = frames((len(x) - k) / RATE - .02)
    out, up = x[:long].copy(), np.linspace(0, 1, k)
    out[:k] = np.sqrt(up) * out[:k] + np.sqrt(1 - up) * x[long:long + k]
    return out


def finish(name, take, out):
    row = sounds.book()[name]
    loop, x, now = row["kind"] != "sound", load(take), load(sounds.find(name) or sounds.find(row["like"]))  # like: a sound as loud as a new one should be
    gain = loudest(now, loop) / loudest(x, loop)
    if loop:
        x = x if len(x) % FRAME == 0 else close(x)
    else:
        on = np.flatnonzero(np.abs(x) > np.abs(x).max() * .004)
        x = ends(x[max(0, on[0] - n(.004)):on[-1] + n(.03)], .002, .06)
    if row["kind"] == "sound":                                             # the gate wants 0.2 of 1 at the loudest, or it is lost in the game
        gain = max(gain, .24 / np.abs(x).max())
    if row["kind"] == "room":                                              # a quiet background, but not lost
        gain = max(gain, .11 / np.abs(x).max())
    x = x * gain
    x = tight(x) if np.abs(x).max() > .7 else x
    (write_loop if loop else write)(out / f"{name}_f.mp3", x)
    return f"{name:<18} {len(now) / RATE:5.2f} -> {len(x) / RATE:5.2f} s, peak {np.abs(x).max():.2f}, volume {20 * np.log10(loudest(x, loop) / loudest(now, loop)):+.1f} dB, loudest at {np.abs(x).argmax() / RATE:.2f} s"


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    folder = pathlib.Path(sys.argv[2])
    folder.mkdir(parents=True, exist_ok=True)
    for key, at in json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")).items():
        try:
            print(finish(key, at, folder))
        except Exception as e:                                             # one bad file must not stop the rest
            print(key, "FAILED", repr(e))
