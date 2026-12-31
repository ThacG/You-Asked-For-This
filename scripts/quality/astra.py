"""Astra (gpt-6.3-astra) hears a file through Codex, without ElevenLabs. `codex exec` drops audio, the app server of Codex takes it.
Only Codex 0.180 or newer sends the sound on, older ones leave it out without a word. The VS Code extension brings a new one along.

    python scripts/quality/astra.py <ask.txt> <sound.wav> [more.wav]      prints the answer

Uses the five hours of Codex. One run at a time, like every Codex job."""
import json
import os
import pathlib
import queue
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time

MODEL = "gpt-6.3-astra"
OFF = ("apps", "plugins", "browser_use", "browser_use_external", "computer_use")


def program():
    """The newest Codex on this computer that can send sound."""
    known = [os.environ.get("CODEX_AUDIO"), shutil.which("codex"), *map(str, (pathlib.Path.home() / ".vscode/extensions").glob("openai.chatgpt-*/bin/*/codex.exe"))]
    best = max(((tuple(map(int, re.search(r"(\d+)\.(\d+)\.(\d+)", subprocess.run([p, "--version"], capture_output=True, text=True).stdout).groups())), p) for p in known if p), default=((0,), ""))
    if best[0] < (0, 180, 0):
        sys.exit("No Codex that can hear. It needs 0.180 or newer.")
    return best[1]


class Session:
    """A conversation that can be sent sound. home: a folder it may write in and run programs in. Without one it can only listen."""

    def __init__(self, home=None, effort="low"):
        self.home, self.effort, self.count = home, effort, 0
        self.room = tempfile.mkdtemp(prefix="astra")                       # an empty folder, so that a listener knows nothing about the files
        line = [program(), "app-server", "-c", f'model_reasoning_effort="{effort}"', "-c", 'service_tier="default"']
        for f in OFF:
            line += ["--disable", f]
        for f in ("Roblox_Studio", "blender", "penui", "forge-mcp", "node_repl"):
            line += ["-c", f"mcp_servers.{f}.enabled=false"]
        self.p = subprocess.Popen(line, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, encoding="utf-8", cwd=home or self.room)
        self.inbox = queue.Queue()
        threading.Thread(target=lambda: [self.inbox.put(x) for x in self.p.stdout] and None, daemon=True).start()
        self.end = time.time() + 60
        self.send("initialize", {"clientInfo": {"name": "sound-check", "version": "1"}})
        self.send("initialized", {}, False)
        self.thread = self.send("thread/start", {"model": MODEL, "cwd": str(home or self.room), "sandbox": "workspace-write" if home else "read-only", "approvalPolicy": "never",
                                                 "ephemeral": True})["thread"]["id"]

    def send(self, method, params, answer=True):
        body = {"method": method, "params": params}
        if answer:
            self.count += 1
            body["id"] = self.count
        self.p.stdin.write(json.dumps(body) + "\n")
        self.p.stdin.flush()
        while answer:
            got = self.hear()
            if got.get("id") == body["id"] and "method" not in got:
                if "error" in got:
                    raise RuntimeError(f"{method}: {got['error']}")
                return got["result"]

    def hear(self):
        try:
            return json.loads(self.inbox.get(timeout=max(.1, self.end - time.time())))
        except queue.Empty:
            raise RuntimeError("no answer in time") from None

    def turn(self, text, files=(), wait=300):
        self.end = time.time() + wait
        self.send("turn/start", {"threadId": self.thread, "effort": self.effort,
                                 "input": [{"type": "text", "text": text}, *({"type": "localAudio", "path": os.path.abspath(f)} for f in files)]})
        said, told = [], []
        while True:
            got = self.hear()
            m, q = got.get("method"), got.get("params", {})
            if m == "item/completed":
                told.append(q["item"].get("type"))
                if q["item"].get("type") == "agentMessage":
                    said.append(q["item"]["text"])
            elif m in ("error", "warning"):
                print(m, json.dumps(q)[:400], file=sys.stderr)
            elif m == "turn/completed":
                if q["turn"]["status"] != "completed":
                    raise RuntimeError(json.dumps(q["turn"].get("error")))
                if not self.home and "commandExecution" in told:
                    raise RuntimeError("it used a tool instead of only listening")
                return "\n".join(said)

    def close(self):
        self.p.kill()
        shutil.rmtree(self.room, ignore_errors=True)


def ask(text, files, effort="low", wait=300):
    """The answer of Astra to a question about sound files."""
    one = Session(effort=effort)
    try:
        return one.turn(text, files, wait)
    finally:
        one.close()


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    print(ask(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"), sys.argv[2:]))
