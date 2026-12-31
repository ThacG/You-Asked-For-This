"""Sound design on this computer: layers takes, makes them bigger and brings them to the same loudness. Runs in the environment of scripts/quality/ears.py.

    python scripts/audio/mix.py out.mp3 "roar1.mp3 pitch=-3" "roar2.mp3 pitch=-7 gain=-4 low=900 at=0.05" sub=0.5 hall=0.3 loud=-14
    python scripts/audio/mix.py out.mp3 "in.mp3" loud=-20              only the loudness
    python scripts/audio/mix.py music assets/.local/Music [names] loud=-20     every track of a folder in stereo: silence cut off both ends, all equally loud

For one layer: pitch in semitones, slower when lower. glide moves the pitch by so many more semitones until the end. trem makes it rattle, so many times a second. above and by make all
above above Hz louder or quieter by by dB. gain in dB, at in seconds, low and high cut in Hz, from and to in seconds, fade in seconds.
For everything: sub adds a bass one octave below, hall an echo, drive roughness, loud the loudness in dB, floor the lowest tone in Hz, long the length in seconds. For a loop, seam
blends the last seconds into the first ones, with fade=0 on the layers. A file that exists is only replaced with replace=1, and the old one goes into a folder called before."""
import pathlib
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
PYTHON = ROOT / "assets/.local/Tools/ears/venv/Scripts/python.exe"
RATE = 44100


def main(out, layers, all_):
    import lameenc
    import miniaudio
    import numpy as np

    def load(at):
        return np.array(miniaudio.decode_file(at, output_format=miniaudio.SampleFormat.FLOAT32, nchannels=1, sample_rate=RATE).samples, "f8")

    def cut(x, low=None, high=None):                              # soft edges, so nothing rings
        f, X = np.fft.rfftfreq(len(x), 1 / RATE), np.fft.rfft(x)
        if low:
            X *= 1 / np.sqrt(1 + (f / low) ** 6)
        if high:
            X *= 1 / np.sqrt(1 + (high / np.maximum(f, 1e-3)) ** 6)
        return np.fft.irfft(X, len(x))

    def level(x):                                                 # loudness of the loud part, not of the silence around it
        e = np.convolve(x ** 2, np.ones(4410) / 4410, "same")
        return 10 * np.log10(max(np.mean(e[e >= e.max() * .1]), 1e-12))
    parts = []
    for layer in layers:
        name, *how = layer.split(" ") if "=" in layer else [layer]
        k = {a.split("=")[0]: float(a.split("=")[1]) for a in how}
        x = load(name)
        x = x[int(k.get("from", 0) * RATE):int(k["to"] * RATE) if "to" in k else None]
        speed = 2 ** (k.get("pitch", 0) / 12)
        if k.get("glide"):
            where = np.cumsum(speed * 2 ** (np.linspace(0, k["glide"], int(len(x) / speed * 1.6)) / 12))
            x = np.interp(where[where < len(x) - 1], np.arange(len(x)), x)
        else:
            x = np.interp(np.arange(0, len(x) - 1, speed), np.arange(len(x)), x)
        if k.get("above"):
            low = cut(x, high=k["above"])
            x = low + (x - low) * 10 ** (k.get("by", 0) / 20)
        if k.get("trem"):
            x = x * (.55 + .45 * np.sin(2 * np.pi * k["trem"] * np.arange(len(x)) / RATE))
        x = cut(x, k.get("low"), k.get("high"))
        n = min(int(k.get("fade", .02) * RATE), len(x) // 2)
        if n:
            x[-n:] *= np.linspace(1, 0, n) ** 2
        x *= 10 ** ((k.get("gain", 0) - 18 - level(x)) / 20)       # every layer starts equally loud
        parts.append((int(k.get("at", 0) * RATE), x))
    long = int(all_["long"] * RATE) if "long" in all_ else max(a + len(x) for a, x in parts)
    tail = int(1.4 * RATE) if all_.get("hall") and "long" not in all_ else 0
    y = np.zeros(long + tail)
    for a, x in parts:
        n = min(len(x), len(y) - a)
        y[a:a + n] += x[:n]
    if all_.get("sub"):                                           # the loudness of the voice moves a deep tone below it
        env = cut(np.abs(y), 12)
        t = np.arange(len(y)) / RATE
        deep = np.sin(2 * np.pi * np.cumsum(38 + 10 * np.exp(-t * 1.5)) / RATE) * np.maximum(env, 0)
        y += all_["sub"] * (2.2 * deep + 1.6 * cut(np.tanh(y * 6) * np.maximum(env, 0) * 3, 90))
    if all_.get("drive"):
        y = np.tanh(y * (1 + 5 * all_["drive"])) / (1 + 2 * all_["drive"])
    if all_.get("hall"):
        r = np.random.default_rng(3)
        t = np.arange(int(1.5 * RATE)) / RATE
        room = cut(r.standard_normal(len(t)) * np.exp(-t * 4.2), 3800, 120)
        room[:int(.018 * RATE)] = 0
        n = len(y) + len(room)
        wet = np.fft.irfft(np.fft.rfft(y, n) * np.fft.rfft(room, n), n)[:len(y)]
        y += wet * all_["hall"] * np.sqrt(np.mean(y ** 2) / np.mean(wet ** 2))
        m = min(int(.25 * RATE), len(y))
        y[-m:] *= np.linspace(1, 0, m)
    if all_.get("seam"):                                          # a loop: the last moment is blended into the first one
        m = min(int(all_["seam"] * RATE), len(y) // 3)
        x = np.linspace(0, np.pi / 2, m)
        y[:m] = y[:m] * np.sin(x) + y[-m:] * np.cos(x)
        y = y[:-m]
    elif not all_.get("loop"):
        k = int(.004 * RATE)
        y[:k] *= np.linspace(0, 1, k)
        y[-k:] *= np.linspace(1, 0, k)
    if all_.get("floor"):                                         # what small speakers cannot play only eats loudness
        y = cut(y, high=all_["floor"])
    y *= 10 ** ((all_.get("loud", -14) - level(y)) / 20)
    y = np.where(np.abs(y) > .8, np.sign(y) * (.8 + .17 * np.tanh((np.abs(y) - .8) / .17)), y)   # peaks bend, they do not break
    at = pathlib.Path(out)
    if at.exists():
        if not all_.get("replace"):
            raise SystemExit(f"{at} is already there, replace=1 keeps the old one in {at.parent / 'before'}")
        (at.parent / "before").mkdir(exist_ok=True)
        old = at.parent / "before" / at.name
        if not old.exists():
            shutil.copy(at, old)
    lame = lameenc.Encoder()
    lame.set_bit_rate(160)
    lame.set_in_sample_rate(RATE)
    lame.set_channels(1)
    lame.set_quality(2)
    at.write_bytes(bytes(lame.encode((y * 32767).astype("<i2").tobytes()) + lame.flush()))
    print(f"{at.name}: {len(y) / RATE:.2f} s, peak {np.abs(y).max():.2f}")


def track(at, loud):
    import lameenc
    import miniaudio
    import numpy as np
    old = at.parent / "before" / at.name
    if not old.exists():
        shutil.copy(at, old)
    y = np.array(miniaudio.decode_file(str(old), output_format=miniaudio.SampleFormat.FLOAT32, nchannels=2, sample_rate=RATE).samples, "f8").reshape(-1, 2)
    block = RATE // 20
    rms = np.sqrt((y[:len(y) // block * block] ** 2).mean(1).reshape(-1, block).mean(1))
    if not at.stem.startswith("Film"):                               # a film score keeps its timing
        there = np.nonzero(rms > max(rms.max() * .02, 1e-4))[0]
        y = y[there[0] * block:(there[-1] + 1) * block]
    was = np.sqrt((np.sort(rms)[len(rms) // 2:] ** 2).mean())        # the louder half, so pauses do not count
    y = y * 10 ** (loud / 20) / was
    y = np.where(np.abs(y) > .8, np.sign(y) * (.8 + .17 * np.tanh((np.abs(y) - .8) / .17)), y)
    y[:441] *= np.linspace(0, 1, 441)[:, None]
    y[-2205:] *= np.linspace(1, 0, 2205)[:, None]
    lame = lameenc.Encoder()
    lame.set_bit_rate(192)
    lame.set_in_sample_rate(RATE)
    lame.set_channels(2)
    lame.set_quality(2)
    at.write_bytes(bytes(lame.encode((y * 32767).astype("<i2").tobytes()) + lame.flush()))
    return f"{at.name}: {len(y) / RATE:.1f} s, was {20 * np.log10(was):.1f} dB, peak {np.abs(y).max():.2f}"


def music(folder, loud, names):
    """The old files stay in the folder called before, and are always the source, so running it twice loses nothing."""
    from concurrent.futures import ProcessPoolExecutor
    folder = pathlib.Path(folder)
    (folder / "before").mkdir(exist_ok=True)
    files = [f for f in sorted(folder.glob("*.mp3")) if not names or f.stem in names]
    with ProcessPoolExecutor(4) as pool:
        for line in pool.map(track, files, [loud] * len(files)):
            print(line)


if __name__ == "__main__":
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    if pathlib.Path(sys.executable).resolve().parent != PYTHON.resolve().parent and not sys.argv[-1] == "--in":
        sys.exit(subprocess.run([str(PYTHON), *sys.argv, "--in"]).returncode)
    given = [a for a in sys.argv[2:] if a != "--in"]
    whole = {a.split("=")[0]: float(a.split("=")[1]) for a in given if "=" in a and ".mp3" not in a}
    if sys.argv[1] == "music":
        music(sys.argv[2], whole.get("loud", -20), [a for a in given[1:] if "=" not in a])
        sys.exit()
    main(sys.argv[1], [a for a in given if ".mp3" in a], whole)
