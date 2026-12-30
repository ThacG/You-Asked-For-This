"""Shows how much Codex usage is left, without spending any. Run it before handing a job to Codex.

    python scripts/codex_usage.py
    python scripts/codex_usage.py left       only the number for the 5 hours, for scripts

It asks the installed Codex program, which is signed in already. Prints no account details.
"""
import datetime, json, shutil, subprocess, sys, threading

program = shutil.which("codex")
if not program:
    sys.exit("codex is not installed")
server = subprocess.Popen([program, "app-server"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True, encoding="utf-8")
timer = threading.Timer(40, server.kill)
timer.start()


def send(message):
    server.stdin.write(json.dumps(message) + "\n")
    server.stdin.flush()


def answer(number):
    for line in server.stdout:
        message = json.loads(line)
        if message.get("id") == number:
            if "error" in message:
                sys.exit("Codex says: " + str(message["error"].get("message")))
            return message["result"]
    sys.exit("no answer from Codex")


try:
    send({"id": 1, "method": "initialize", "params": {"clientInfo": {"name": "usage-check", "version": "1"}}})
    answer(1)
    send({"method": "initialized"})
    send({"id": 2, "method": "account/rateLimits/read"})
    limits = answer(2)["rateLimits"]
finally:
    timer.cancel()
    server.kill()

if sys.argv[1:] == ["left"]:
    print(100 - (limits.get("primary") or {}).get("usedPercent", 100))
    sys.exit()
found = False
for key in ("primary", "secondary"):
    window = limits.get(key)
    if window:
        found = True
        minutes = window.get("windowDurationMins") or 0
        name = "%d hours" % (minutes // 60) if minutes < 24 * 60 else "%d days" % (minutes // 1440)
        reset = window.get("resetsAt")
        when = datetime.datetime.fromtimestamp(reset).strftime("%d %B %H:%M") if reset else "unknown"
        print("%s: %d%% left, resets %s" % (name, 100 - window["usedPercent"], when))
if not found:
    print("Codex gives no numbers:", limits.get("rateLimitReachedType") or "unknown")
