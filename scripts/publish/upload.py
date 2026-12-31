"""Uploads staged models and pictures to Roblox, once each, and keeps their numbers in assets/published.json.

Thac approved uploading the game's own models, pictures and sounds on 30 December 2026. Stage first (see the stage scripts), because only
what is staged goes up. The book goes by content, so nothing is ever uploaded twice and a changed file gets a new number.

    python scripts/publish/upload.py plan            what is new, and the line that starts the upload in Studio, in Edit
    python scripts/publish/upload.py take <file>     enters what Studio gave back (the text that the second printed line returns)
    python scripts/publish/upload.py check           what the game needs and has no number yet

Sounds go another way, see sounds.py in this folder."""
import hashlib
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
BOOK = ROOT / "assets/published.json"
sys.path[:0] = [str(ROOT / "maps/BossDeskLobby"), str(ROOT / "scripts")]
from studio_folder import textures

FOLDERS = ("doubleg_run", "doubleg_bossdesk", "flare/CapsuleLaunch", "flare/DeskLife", "doubleg_loading")
SKIP = re.compile(r"^(Pbr_|Test|TintTest)")                          # tests that nothing in the game uses
HOLD = re.compile(r"(Town|Graveyard|Cavern|Farm)Pieces-|Sheet[-_](Town|City|Graveyard|Cavern|Farm|Museum)_|SurfacePainting|Office|Ground|Fx(Foam|Surf|Gleam)|SkyDusk|SkyHarvest|SurfaceCavern|MuseumPieces-")  # no yes from Thac for these yet, see "Waiting for Thac" in the plan
LUAU = """local A, Http = game:GetService("AssetService"), game:GetService("HttpService")
local TODO = Http:JSONDecode([==[__DATA__]==])
return function()
	local run = { done = {}, bad = {}, all = #TODO, at = 0 }
	shared.Upload = run
	for _ = 1, 8 do
		task.spawn(function()
			while run.at < run.all and not run.stop do
				run.at += 1
				local v = TODO[run.at]
				for try = 1, 6 do
					local ok, answer = pcall(function()
						local mesh = v.kind == "Mesh"
						local thing = if mesh then A:CreateEditableMeshAsync(Content.fromUri(v.uri), { FixedSize = true }) else A:CreateEditableImageAsync(Content.fromUri(v.uri))
						local made, url = pcall(A.CreatePlatformContentAsync, A, thing, Enum.AssetType[v.kind], { Name = v.name, Description = "Made for You Asked For This!" })
						thing:Destroy()
						if not made then
							error(url, 0)
						end
						return url.Uri
					end)
					if ok then
						run.done[v.sha] = string.match(answer, "%d+")
						break
					end
					local code = if type(answer) == "table" then answer.Code else tostring(answer)
					if code == "RateLimited" then
						run.waits = (run.waits or 0) + 1
						task.wait((answer.RetryAfter or 30) + 1)
					elseif code == "UploadFailed" and answer.Retryable then
						task.wait(4)
					else -- it may have arrived, so it is never sent again on its own
						run.bad[v.name] = code .. " " .. (if type(answer) == "table" then tostring(answer.Message) else "")
						break
					end
				end
			end
			run.over = (run.over or 0) + 1
		end)
	end
	return run.all .. " started"
end"""


def book():
    return json.loads(BOOK.read_text(encoding="utf-8")) if BOOK.exists() else {}


def save(rows):
    BOOK.write_text(json.dumps(dict(sorted(rows.items(), key=lambda r: (r[1]["kind"], r[1]["name"], r[0]))), indent=1) + "\n", encoding="utf-8")


def sha(path):
    return hashlib.sha1(path.read_bytes()).hexdigest()[:16]


def label(path):
    words = re.sub(r"^[A-Za-z]+Pieces-", "", path.stem)
    return re.sub(r"[-_]\d{5,}$", "", words).replace("-", " ").replace("_", " ")


def staged():
    """Every model and picture in Studio's folder: path, kind and how Studio calls it."""
    for folder in FOLDERS:
        for f in sorted(textures(folder).glob("*")):
            kind = {".mesh": "Mesh", ".png": "Image", ".jpg": "Image"}.get(f.suffix)
            if kind and not SKIP.match(f.name) and not HOLD.search(f.name):
                yield f, kind, f"rbxasset://textures/{folder}/{f.name}"


def plan():
    from dress import item
    rows, todo = book(), {}
    for f, kind, uri in staged():
        s = sha(f)
        if s not in rows:
            todo.setdefault(s, {"sha": s, "kind": kind, "uri": uri, "name": label(f)})
    print(len(todo), "to upload:", {k: sum(v["kind"] == k for v in todo.values()) for k in ("Mesh", "Image")})
    if todo:
        home = textures("doubleg_run")
        n = 1 + max([int(f.stem[6:]) for f in home.glob("Upload*.rbxmx")] or [0])
        for f in home.glob("Upload*.rbxmx"):
            f.unlink()
        (home / f"Upload{n}.rbxmx").write_text(f'<roblox version="4">{item("Upload", text=LUAU.replace("__DATA__", json.dumps(list(todo.values()))))}</roblox>', encoding="utf-8")
        (ROOT / "assets/.local/upload_plan.json").write_text(json.dumps(todo), encoding="utf-8")
        print(f'return require(game:GetObjects("rbxasset://textures/doubleg_run/Upload{n}.rbxmx")[1])()')
        print('then, until over is 8:  local r = shared.Upload return game:GetService("HttpService"):JSONEncode(r)')


def take(path):
    text = pathlib.Path(path).read_text(encoding="utf-8")
    got = json.loads(text[text.index("{"):text.rindex("}") + 1])
    todo, rows = json.loads((ROOT / "assets/.local/upload_plan.json").read_text(encoding="utf-8")), book()
    for s, number in got["done"].items():
        rows[s] = {"id": int(number), "kind": todo[s]["kind"], "name": todo[s]["name"]}
    save(rows)
    print(len(got["done"]), "entered,", len(got["bad"]) if got["bad"] else 0, "refused", got["bad"])


def check():
    rows = book()
    missing = [f.name for f, _, _ in staged() if sha(f) not in rows]
    print("Everything staged has a number." if not missing else f"{len(missing)} without a number: {missing[:12]}")
    return not missing


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] not in ("plan", "take", "check"):
        sys.exit(__doc__)
    sys.exit({"plan": plan, "take": take, "check": lambda: 0 if check() else 1}[sys.argv[1]](*sys.argv[2:]))
