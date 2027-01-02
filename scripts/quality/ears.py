"""A listener that runs on this computer, free and without a limit. It is CLAP, an open model that knows which words go with which sound.

    python scripts/quality/ears.py setup                                      once: fetches the model into assets/.local/Tools/ears
    python scripts/quality/ears.py hear a.mp3 b.mp3 ...                       what each one sounds like, without knowing its name
    python scripts/quality/ears.py pick "a giant T. rex roaring" 1.mp3 2.mp3  which take fits the words best

fits: how sure it is that the words belong to the sound, against 90 other things it could be. deep: share of the power below 120 Hz.
size and film compare opposites: huge and frightening against small and cute, a film recording against a cheap toy."""
import json
import pathlib
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
HOME = ROOT / "assets/.local/Tools/ears"
if not HOME.exists():                                               # a worktree has no assets/.local, the model is in the main folder
    HOME = pathlib.Path(subprocess.run(["git", "rev-parse", "--path-format=absolute", "--git-common-dir"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()).parent / "assets/.local/Tools/ears"
PYTHON = HOME / "venv/Scripts/python.exe"
MODEL = "Xenova/larger_clap_general"
RATE = 48000
OTHER = """a car engine revving|a motorcycle|a truck driving|ocean waves|wind blowing|rain|thunder|rustling paper|plastic bag crinkling|a small metal click|keys jingling|a bell ringing|a synthesizer chord
a piano|a drum hit|a bass drum|a gong|an electric guitar|a violin|a flute|a trombone|a person talking|a man shouting|a woman laughing|a child laughing|a person coughing|a person snoring|a crowd cheering
a cow mooing|a dog barking|a cat meowing|a pig grunting|a horse neighing|a sheep bleating|a rooster crowing|a duck quacking|a small bird chirping|a frog croaking|a snake hissing|an insect buzzing|crickets
a lion roaring|a tiger growling|a bear growling|an elephant trumpeting|a monkey screaming|a wolf howling|a crocodile hissing|a whale singing|a huge dinosaur roaring|a dragon roaring|a zombie groaning|a ghost wailing
an evil laugh|a witch cackling|heavy footsteps|light footsteps|a door slamming|a door creaking|a chain rattling|glass breaking|wood breaking|metal crashing|rocks falling|a building collapsing|an explosion|a gunshot|a cannon
fire crackling|a flamethrower|steam hissing|water splashing|water dripping|water pouring|bubbles|a toilet flushing|a siren|an alarm beeping|a telephone ringing|a car horn|a whistle|a robot beeping|an electric zap|a laser
a machine humming|a fan|a helicopter|a rocket launch|a train|a clock ticking|a heartbeat|a balloon popping|a whoosh|a slap|a sword|biting and chewing|slime squishing|digging in sand|static noise""".replace("\n", "|").split("|")
SIZE = ("the sound of a huge terrifying monster", "the sound of a small cute animal")
FILM = ("a loud detailed sound effect from a cinema film", "a cheap toy sound from an old video game")


def setup():
    if not PYTHON.exists():
        subprocess.run([sys.executable, "-m", "venv", str(HOME / "venv")], check=True)
    subprocess.run([str(PYTHON), "-m", "pip", "install", "-q", "--disable-pip-version-check", "onnxruntime", "tokenizers<1", "huggingface_hub", "numpy", "miniaudio", "lameenc"], check=True)
    get = f"from huggingface_hub import hf_hub_download as g\nfor f in ('tokenizer.json','preprocessor_config.json','onnx/audio_model_quantized.onnx','onnx/text_model_quantized.onnx'): print(g('{MODEL}', f, local_dir=r'{HOME / 'clap'}'))"
    subprocess.run([str(PYTHON), "-c", get], check=True)


class Ears:
    """Only inside the environment that setup made."""

    def __init__(self):
        import numpy as np
        import onnxruntime as ort
        from tokenizers import Tokenizer
        self.np = np
        few = ort.SessionOptions()
        few.intra_op_num_threads = 4
        self.audio, self.text = (ort.InferenceSession(str(HOME / f"clap/onnx/{n}_model_quantized.onnx"), few, providers=["CPUExecutionProvider"]) for n in ("audio", "text"))
        self.tok = Tokenizer.from_file(str(HOME / "clap/tokenizer.json"))
        f = np.linspace(0, RATE / 2, 513)                            # 64 bands from 50 to 14,000 Hz, the way the model learned them
        hz2 = lambda h: np.where(h >= 1000, 15 + np.log(np.maximum(h, 1e-9) / 1000) * 27 / np.log(6.4), h * 3 / 200)
        mel2 = lambda m: np.where(m >= 15, 1000 * np.exp(np.log(6.4) / 27 * (m - 15)), m * 200 / 3)
        edge = mel2(np.linspace(hz2(np.array(50.)), hz2(np.array(14000.)), 66))
        up, down = (f[:, None] - edge[:-2]) / (edge[1:-1] - edge[:-2]), (edge[2:] - f[:, None]) / (edge[2:] - edge[1:-1])
        self.bands = np.maximum(0, np.minimum(up, down)) * 2 / (edge[2:] - edge[:-2])
        self.window = .5 - .5 * np.cos(2 * np.pi * np.arange(1024) / 1024)

    def load(self, at):
        import miniaudio
        d = miniaudio.decode_file(str(at), output_format=miniaudio.SampleFormat.FLOAT32, nchannels=1, sample_rate=RATE)
        return self.np.array(d.samples, "f4")

    def power(self, x):
        np = self.np
        y = np.pad(x, 512, mode="reflect")
        cut = np.lib.stride_tricks.sliding_window_view(y, 1024)[::480] * self.window
        return np.abs(np.fft.rfft(cut, axis=1)) ** 2

    def words(self, list_):
        np = self.np
        got = [self.tok.encode(w).ids[:77] for w in list_]
        wide = max(map(len, got))
        feed = {"input_ids": np.array([g + [1] * (wide - len(g)) for g in got], "i8"), "attention_mask": np.array([[1] * len(g) + [0] * (wide - len(g)) for g in got], "i8")}
        v = self.text.run(None, {i.name: feed[i.name] for i in self.text.get_inputs()})[0]
        return v / np.linalg.norm(v, axis=1, keepdims=True)

    def sound(self, x):
        np = self.np
        long = RATE * 10
        if len(x) < long:                                           # short ones are repeated, the rest is silence
            x = np.concatenate([np.tile(x, long // len(x)), np.zeros(long % len(x), "f4")])
        parts = [x[:long]] if len(x) < long * 2 else [x[i:i + long] for i in range(0, len(x) - long + 1, long)]
        out = []
        for p in parts:
            m = 10 * np.log10(np.maximum(self.power(p) @ self.bands, 1e-10))
            out.append(self.audio.run(None, {self.audio.get_inputs()[0].name: m[None, None].astype("f4")})[0][0])
        v = np.mean(out, 0)
        return v / np.linalg.norm(v)

    def facts(self, x):
        np = self.np
        p, f = self.power(x).sum(0), np.linspace(0, RATE / 2, 513)
        peak = float(np.abs(x).max()) or 1e-9
        env = np.sqrt(np.convolve(x ** 2, np.ones(480) / 480, "same"))
        return {"seconds": round(len(x) / RATE, 2), "deep": round(float(p[f < 120].sum() / p.sum()), 2), "peak": round(peak, 2),
                "cut": bool(env[-960:-480].mean() > .25 * env.max()), "clips": int((np.abs(x) > .999).sum())}

    def judge(self, at, words=None, rivals=None):
        np = self.np
        x = self.load(at)
        v = self.sound(x)
        soft = lambda s: np.exp(s * 100 - (s * 100).max()) / np.exp(s * 100 - (s * 100).max()).sum()
        if not hasattr(self, "known"):
            self.known, self.pairs = self.words([f"this is the sound of {o}" for o in OTHER]), self.words(SIZE + FILM)
        s = self.known @ v
        best = np.argsort(-s)[:4]
        out = {"file": pathlib.Path(at).stem, "like": [f"{OTHER[i]} {soft(s)[i]:.0%}" for i in best], **self.facts(x)}
        out["size"], out["film"] = (round(float(soft(self.pairs[i:i + 2] @ v)[0]), 2) for i in (0, 2))
        if words:
            own = self.words([f"this is the sound of {words}"])
            mine, same = own @ v, (self.known @ own[0]) > .8         # other names for the same thing are no rivals
            if rivals:                                              # music is told apart from other music, not from a dog
                own = self.words([words])
                other = self.words([r for r in rivals if r != words])
                mine, s, same = own @ v, other @ v, (other @ own[0]) > .9
            out["rank"] = int((s > mine[0]).sum()) + 1
            out["close"] = round(float(mine[0]), 3)
            out["fits"] = round(float(soft(np.concatenate([mine, s[~same]]))[0]), 2)
        return out


def run(todo, *rest):
    """From any Python: the answers of judge as a list."""
    done = subprocess.run([str(PYTHON), str(pathlib.Path(__file__).resolve()), "--json", todo, *map(str, rest)], capture_output=True, text=True, encoding="utf-8")
    if done.returncode:
        raise SystemExit(done.stderr[-900:] + "\npython scripts/quality/ears.py setup")
    return json.loads(done.stdout)


if __name__ == "__main__":
    args = sys.argv[1:]
    if not args:
        sys.exit(__doc__)
    if args[0] == "setup":
        setup()
    elif args[0] == "--json":
        sys.stdout.reconfigure(encoding="utf-8")
        ears = Ears()
        if args[1] == "many":                                       # a file with [[path, words, rivals if there are any], ...]
            print(json.dumps([ears.judge(*job) for job in json.loads(pathlib.Path(args[2]).read_text(encoding="utf-8"))]))
        else:
            words, files = (args[2], args[3:]) if args[1] == "pick" else (None, args[2:])
            print(json.dumps([ears.judge(a, words) for a in files]))
    else:
        rows = run(*args)
        for r in sorted(rows, key=lambda r: -r.get("close", 0)):
            extra = f"fits {r['fits']:.0%} ({r['close']})  " if "fits" in r else ""
            print(f"{r['file']:<20}{extra}{r['seconds']}s deep {r['deep']:.0%} size {r['size']:.0%} film {r['film']:.0%} peak {r['peak']}{' CUT OFF' if r['cut'] else ''}  like: {', '.join(r['like'])}")
