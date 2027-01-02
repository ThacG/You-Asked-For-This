--!strict
-- What the effects of items and abilities share: one clock, one folder for everything of a use, and the pieces that come back again and
-- again, such as the floor that breaks, flying ink, the one inked frame and light that lands. The pictures are baked with Flare, see
-- vfx/GearStamp, GearOvertime and GearWrap. GearFxStamp, GearFxOvertime, GearFxWrap and GearFxStapler tell the stories in their BRIEF.md.
-- Every use is drawn from the time of the server, so that whoever hears of it late starts in the middle. Only looks.
local ContentProvider: ContentProvider? = nil
local Lighting: Lighting? = nil
pcall(function() -- neither exists on the pretend client of the tests
	ContentProvider, Lighting = game:GetService("ContentProvider"), game:GetService("Lighting")
end)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent
local Common = ReplicatedStorage:WaitForChild("Common")
local Art = require(Common:WaitForChild("Art"))
local Obey = require(Client:WaitForChild("Obey"))
local Settings = require(Common:WaitForChild("Settings"))
local Ui = require(Client:WaitForChild("Ui"))

local GearFx = {}

local V, S, N, K = Vector3.new, NumberSequence.new, NumberRange.new, NumberSequenceKeypoint.new
local FAR = 130 -- nothing is drawn past this many studs
local LATE = 0.25 -- a beat that is over for longer than this is not caught up
GearFx.VIOLET, GearFx.ORANGE, GearFx.IVORY, GearFx.INK, GearFx.CHAR = Color3.fromHex("6B3FD4"), Color3.fromHex("FF8A3C"), Color3.fromHex("FFF1D2"), Color3.fromHex("171024"), Color3.fromHex("1C1A20")
GearFx.Pictures = { "GearPrint", "GearPrintDry", "GearShade", "GearCracks", "GearJet", "GearDrops", "GearToner", "GearShock", "GearMarks", "OverLockA", "OverLockB", "OverLockC", "OverFlameA", "OverFlameB", "OverFlameC", "OverTrack", "OverWisp", "GearScrap", "GearLines", "GearFoil", "GearPop", "GearChain",
	"GlueString", "GlueTorn", "GlueDrops", "GlueRing", "GlueShade", "GluePrint", "GlueEdge",
	"PaperTurn", "PaperPuff", "PaperWind", "PaperOrbit", "PaperShadow", "PaperDoodle", "PaperEdge",
	"FanLine", "FanBlur", "FanSweep", "FanLeaf", "SwapStrip", "SwapStripDark", "SwapMarks", "SwapDent", "SwapPaws", "SwapPunch", "SwapWipe",
	"BossWords", "BossJet", "BossRing", "BossBang", "BossPuff", "OpenSeam", "OpenCut", "OpenSliver", "OpenSwing", "OpenLetter", "SlidePuff", "SlideStroke", "SlideBend", "SlideOh", "DoorsSpin", "DoorsDizzy", "LiftLight", "StaffHome", "StaffHall", "StaffLight", "NoteStrip", "NoteWipe", "NoteMark", "NoteScrap", "EspFlow", "EspStain", "UndoPath", "UndoWipe", "UndoRing", "MagnetField", "HitsPath", "HitsSplat", "PromoSole", "PromoCrack", "ClauseRing", "ClauseDown", "ClauseSign", "NoticePark", "NoticeWave", "NoticeInk", "NoticeSpot", "NoticeHalo", "NoticeShaft", "AwaySwirl", "AwayFlow", "AwayHole", "AwayRing", "AwayEdge", "AwayTail", "AwayHuh", "AwaySpark", "ConflictBall", "ConflictThreads", "ConflictRim", "ConflictOrb", "ConflictArc", "ConflictTrack", "ConflictMist", "ConflictMistB", "ConflictSpark", "LateGlow", "LateChar", "LateHot", "LateStrip", "LateBurst", "LateStamp", "DrillJet", "DrillRain", "DrillRipple", "DrillCrown",
	"HugeJet", "HugeJetL", "HugePour", "HugeClods", "HugeHole", "HugeDust", "HugeDustB", "HugeStreak", "HugeOuch", "HugeStar", "HugeLeaf", "HugeCloud", "HugeCurl", "HugeRing", "HugeHit",
	"HugeBird", "HugeBirdL", "HugeMoss", "HugeFlower", "HugeShine", "HugeFly", "HugePollen", "HugePetal",
	"HugeScrawl", "HugeRain", "HugeDrop", "HugeSnort", "HugeBurst", "HugeBolt", "HugeCrown", "HugeHalo", "HugeGlint", "HugeScorch", "HugeShoes", "HugeShoeBox", "HugeWink", "HugeTied", "HugeLava", "HugeLavaL", "HugeErupt", "HugeGlob", "HugeSplash", "HugeEmber", "HugeWind", "HugeAchoo", "HugePoof", "HugeHic" }

-- Easing ----------------------------------------------------------------------------------------------------------------------------------

-- Where t is between two moments, 0 to 1.
function GearFx.span(t: number, from: number, to: number): number
	return math.clamp((t - from) / (to - from), 0, 1)
end
function GearFx.out(t: number, power: number?): number -- quick, then gently to its place
	return 1 - (1 - math.clamp(t, 0, 1)) ^ (power or 3)
end
function GearFx.soft(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
-- There, past it, back, and still. much: how far past it.
function GearFx.over(t: number, much: number): number
	t = math.clamp(t, 0, 1) - 1
	return 1 + (much + 1) * t ^ 3 + much * t ^ 2
end
-- A line through points { time, value, time, value, ... }, for everything that does not move at one steady speed.
function GearFx.keys(t: number, list: { number }): number
	if t <= list[1] then
		return list[2]
	end
	for i = 3, #list, 2 do
		if t < list[i] then
			return list[i - 1] + (list[i + 1] - list[i - 1]) * (t - list[i - 2]) / (list[i] - list[i - 2])
		end
	end
	return list[#list]
end
-- A number from 0 to 1 that is always the same for the same two: every screen shows the same piece flying the same way.
function GearFx.roll(seed: number, which: number): number
	local wild = math.sin(seed * 12.9898 + which * 78.233) * 43758.5453
	return wild - math.floor(wild)
end

-- What this player wants to see ----------------------------------------------------------------------------------------------------------------

function GearFx.calm(): boolean
	return Ui.calm()
end
function GearFx.flashes(): boolean
	local me = Players.LocalPlayer
	return not Ui.calm() and not (me and Settings.of(me, "NoFlash"))
end
-- Are these the own eyes? Then nothing of it may hang in front of them.
function GearFx.own(player: Player?): boolean
	local head = player and player.Character and player.Character:FindFirstChild("Head") :: BasePart?
	local camera = workspace.CurrentCamera
	if player == nil or player ~= Players.LocalPlayer then
		return false
	elseif camera and camera.CameraType ~= Enum.CameraType.Scriptable and player.CameraMode == Enum.CameraMode.LockFirstPerson then
		return true -- after a jump or at high speed the camera lags behind, so its distance says nothing
	end
	return not head or not camera or (head.Position - camera.CFrame.Position).Magnitude < 1.6
end

-- One use ---------------------------------------------------------------------------------------------------------------------------------------

export type Cast = {
	name: string, when: number, ends: number, draw: (number, number) -> (), folder: Folder, anchor: Part,
	done: { [string]: boolean }, undo: { () -> () }, gone: boolean, last: number, seed: number,
}
local casts: { [string]: Cast } = {}
local frame: RBXScriptConnection?
local view = { wide = 0, back = 0 } -- what the view adds this frame, see GearFx.push
local wrote: number?, was = nil :: number?, 0 -- of the lens

local function phase(): string?
	local state = ReplicatedStorage:FindFirstChild("RunState")
	return state and state:GetAttribute("Phase") :: string?
end

function GearFx.stop(name: string)
	local cast = casts[name]
	if not cast then
		return
	end
	casts[name] = nil
	cast.gone = true
	for i = #cast.undo, 1, -1 do
		cast.undo[i]()
	end
	cast.folder:Destroy()
end

-- A number for one body, because two monsters may have the same name.
local ids, lastId = setmetatable({}, { __mode = "k" }) :: { [Instance]: number }, 0
function GearFx.id(body: Instance): number
	if not ids[body] then
		lastId += 1
		ids[body] = lastId
	end
	return ids[body]
end

function GearFx.get(name: string): Cast?
	return casts[name]
end

local function lens() -- the camera controller sets its own width again every frame, this only adds to it
	local camera = workspace.CurrentCamera
	if not camera or not camera.FieldOfView then
		return
	end
	if camera.FieldOfView ~= wrote then
		was = camera.FieldOfView
	end
	if view.wide ~= 0 or view.back ~= 0 then
		camera.FieldOfView = was + view.wide
		wrote = camera.FieldOfView
		camera.CFrame *= CFrame.new(0, 0, view.back)
	elseif wrote then
		if camera.FieldOfView == wrote then
			camera.FieldOfView = was
		end
		wrote = nil
	end
end

function GearFx.step(dt: number)
	local clock = workspace:GetServerTimeNow()
	local now = phase()
	view.wide, view.back = 0, 0
	for name, cast in casts do
		local t = clock - cast.when
		if t > cast.ends or not cast.folder.Parent or (now ~= nil and now ~= "Contract") then
			GearFx.stop(name)
		else
			local ok, why = pcall(cast.draw, t, math.min(dt, 0.1))
			cast.last = t
			if not ok then -- one broken effect may not take the others along
				GearFx.stop(name)
				warn(`GearFx {name}: {why}`)
			end
		end
	end
	lens()
	if not next(casts) and frame then
		frame:Disconnect()
		frame = nil
	end
end

-- name: whose and what, the same name takes the place of the older one. when: moment 0 of draw in the time of the server. ends: seconds
-- after it. draw gets the seconds since moment 0, which begin below it, and the seconds since the frame before.
function GearFx.start(name: string, when: number, ends: number, draw: (number, number) -> ()): Cast
	GearFx.stop(name)
	local folder, anchor = Instance.new("Folder"), Instance.new("Part")
	folder.Name, folder.Parent = "GearFx", workspace
	anchor.Name, anchor.Size, anchor.Transparency, anchor.Material = "Anchor", Vector3.one * 0.2, 1, Enum.Material.Neon
	anchor.Anchored, anchor.CanCollide, anchor.CanTouch, anchor.CanQuery, anchor.CastShadow = true, false, false, false, false
	anchor.CFrame, anchor.Parent = CFrame.new(), folder
	local cast: Cast = { name = name, when = when, ends = ends, draw = draw, folder = folder, anchor = anchor, done = {}, undo = {}, gone = false, last = -math.huge, seed = when % 97 }
	casts[name] = cast
	if not frame then
		frame = RunService.PreRender:Connect(GearFx.step)
	end
	return cast
end

-- A beat that happens once. Not for somebody who comes long after it.
function GearFx.beat(cast: Cast, t: number, at: number, name: string, act: () -> ())
	if t >= at and not cast.done[name] then
		cast.done[name] = true
		if t - at < LATE then
			act()
		end
	end
end

-- The view for this frame: wider by so many degrees, and back by so many studs. Never for somebody who wants less movement.
function GearFx.push(wide: number, back: number)
	if not Ui.calm() then
		view.wide, view.back = math.clamp(wide, -6, 6), back
	end
end

-- Is there a contract, so that something may begin?
function GearFx.on(): boolean
	local now = phase()
	return now == nil or now == "Contract"
end

-- Where a picture of ours is.
function GearFx.art(name: string): string
	return Art.of(`Fx{name}.png`)
end

-- Pieces ----------------------------------------------------------------------------------------------------------------------------------------

function GearFx.far(at: Vector3): boolean
	local camera = workspace.CurrentCamera
	return camera ~= nil and (camera.CFrame.Position - at).Magnitude > FAR
end

function GearFx.part(cast: Cast, name: string, size: Vector3, color: Color3, material: Enum.Material?, class: string?): BasePart
	local part = Instance.new((class or "Part") :: any) :: BasePart
	part.Name, part.Size, part.Color, part.Material = name, size, color, material or Enum.Material.SmoothPlastic
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Parent = cast.folder
	return part
end

-- One of the finished models, when it is there. Every piece remembers where it belongs: see GearFx.pose.
export type Model = { pieces: { { part: BasePart, at: Vector3, size: Vector3, turn: CFrame?, centre: Vector3? } }, size: Vector3 } -- centre: from its own origin
function GearFx.model(cast: Cast, name: string): Model?
	local set, pieces = ReplicatedStorage:FindFirstChild("GearPieces"), {}
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, ready in if set then set:GetChildren() else {} do
		if ready.Name == name then
			local part = ready:Clone() :: BasePart
			local at = (ready:GetAttribute("Centre") or Vector3.zero) :: Vector3
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
			part.Parent = cast.folder
			table.insert(pieces, { part = part, at = at, size = part.Size, turn = nil, centre = at })
			low, high = low:Min(at - part.Size / 2), high:Max(at + part.Size / 2)
		end
	end
	if #pieces == 0 then
		return nil
	end
	local foot = V((low.X + high.X) / 2, low.Y, (low.Z + high.Z) / 2)
	for _, piece in pieces do
		piece.at -= foot
	end
	return { pieces = pieces :: any, size = high - low }
end

-- Gives broken floor and dust the picture in the colour that is nearest to this floor. Nobody can colour a picture on a mesh in the game.
function GearFx.tint(model: Model, color: Color3)
	local set = ReplicatedStorage:FindFirstChild("GearPieces")
	for _, piece in model.pieces do
		local part, best, close = piece.part, nil :: string?, math.huge
		local sheet = part:GetAttribute("Sheet")
		for _, tone in if set and sheet then set:GetChildren() else {} do
			if tone.Name == "Tone" and tone:GetAttribute("Sheet") == sheet then
				local is = (tone :: Decal).Color3
				local gap = (is.R - color.R) ^ 2 + (is.G - color.G) ^ 2 + (is.B - color.B) ^ 2
				if gap < close then
					best, close = (tone :: Decal).Texture, gap
				end
			end
		end
		if best then
			(part :: any).TextureID = best
		else
			part.Color = color
		end
	end
end

-- The same from plain parts, for as long as the model is not there. list: { name, size, place, colour, shape, material }
function GearFx.plain(cast: Cast, list: { { any } }, size: Vector3): Model
	local pieces = {}
	for _, row in list do
		local part = GearFx.part(cast, row[1], row[2], row[4], row[6]) :: any
		if row[5] then
			part.Shape = row[5]
		end
		table.insert(pieces, { part = part, at = row[3], size = row[2], turn = if row[5] == Enum.PartType.Cylinder then CFrame.Angles(0, 0, math.pi / 2) else nil })
	end
	return { pieces = pieces :: any, size = size }
end

-- Puts a model down, as wide and as high as it has to be right now. Its foot is at `at`.
function GearFx.pose(model: Model, at: CFrame, wide: number, high: number, clear: number?)
	local scale = V(wide, high, wide)
	for _, piece in model.pieces do
		piece.part.Size = if piece.turn then V(piece.size.X * high, piece.size.Y * wide, piece.size.Z * wide) else piece.size * scale
		piece.part.CFrame = at * CFrame.new(piece.at * scale) * (piece.turn or CFrame.identity)
		piece.part.Transparency = clear or 0
	end
end

-- The same round its own origin, for pieces that fit together, hang on a body or turn.
function GearFx.set(model: Model, at: CFrame, scale: Vector3, clear: number?)
	scale = scale:Max(Vector3.one * 0.01)
	for _, piece in model.pieces do
		piece.part.Size = if piece.turn then V(piece.size.X * scale.Y, piece.size.Y * scale.X, piece.size.Z * scale.Z) else piece.size * scale
		piece.part.CFrame = at * CFrame.new((piece.centre or piece.at) * scale) * (piece.turn or CFrame.identity)
		piece.part.Transparency = clear or 0
	end
end
function GearFx.hide(model: Model)
	for _, piece in model.pieces do
		piece.part.Transparency = 1
	end
end

-- A picture on a thin plate. Several may lie on one plate, and the later ones are on top.
function GearFx.picture(on: BasePart, art: string, face: Enum.NormalId, color: Color3?): Decal
	local decal = Instance.new("Decal")
	decal.Name, decal.Texture, decal.Face, decal.Color3, decal.Transparency = art, Art.of(`Fx{art}.png`), face, color or Color3.new(1, 1, 1), 1
	decal.ZIndex = #on:GetChildren() + 1
	decal.Parent = on
	return decal
end

-- Cells of the sheet of marks: x, y, wide, high, in quarters of the sheet.
GearFx.Marks = { Splash = { 0, 0, 2, 2 }, Staple = { 2, 0, 2, 2 }, Sole = { 0, 2, 1, 1 }, Skid = { 1, 2, 3, 1 }, Tick = { 0, 3, 1, 1 } } :: { [string]: { number } }
-- One of them on a plate. across, down: how large the plate is on that face.
function GearFx.mark(on: BasePart, name: string, face: Enum.NormalId, across: number, down: number, color: Color3?): Texture
	local cell, texture = GearFx.Marks[name], Instance.new("Texture")
	texture.Name, texture.Texture, texture.Face, texture.Color3, texture.Transparency = name, Art.of("FxGearMarks.png"), face, color or Color3.new(1, 1, 1), 1
	local tileU, tileV = across * 4 / cell[3], down * 4 / cell[4]
	texture.StudsPerTileU, texture.StudsPerTileV = tileU, tileV
	texture.OffsetStudsU, texture.OffsetStudsV = tileU * cell[1] / 4, tileV * cell[2] / 4
	texture.ZIndex = #on:GetChildren() + 1
	texture.Parent = on
	return texture
end

-- One spot on the cast. All of them sit on one part.
function GearFx.spot(cast: Cast, at: CFrame): Attachment
	local spot = Instance.new("Attachment")
	spot.Parent = cast.anchor
	spot.WorldCFrame = at
	return spot
end

-- Particles that are thrown at once. props as in Studio, numbers and colours may be plain.
local LAYOUT = { NoticeInk = Enum.ParticleFlipbookLayout.Grid2x2, ClauseDown = Enum.ParticleFlipbookLayout.Grid2x2, SlidePuff = Enum.ParticleFlipbookLayout.Grid2x2, OpenLetter = Enum.ParticleFlipbookLayout.Grid2x2, OpenSliver = Enum.ParticleFlipbookLayout.Grid2x2, BossPuff = Enum.ParticleFlipbookLayout.Grid2x2, BossBang = Enum.ParticleFlipbookLayout.Grid2x2, BossWords = Enum.ParticleFlipbookLayout.Grid2x2, GearToner = Enum.ParticleFlipbookLayout.Grid4x4, GearScrap = Enum.ParticleFlipbookLayout.Grid4x4, GearDrops = Enum.ParticleFlipbookLayout.Grid2x2, GearPop = Enum.ParticleFlipbookLayout.Grid2x2, GlueDrops = Enum.ParticleFlipbookLayout.Grid2x2, PaperTurn = Enum.ParticleFlipbookLayout.Grid4x4, PaperPuff = Enum.ParticleFlipbookLayout.Grid2x2, FanLeaf = Enum.ParticleFlipbookLayout.Grid2x2, SwapPunch = Enum.ParticleFlipbookLayout.Grid2x2, NoteScrap = Enum.ParticleFlipbookLayout.Grid2x2, HugeClods = Enum.ParticleFlipbookLayout.Grid2x2, HugeCloud = Enum.ParticleFlipbookLayout.Grid2x2, HugeDust = Enum.ParticleFlipbookLayout.Grid4x4, HugeDustB = Enum.ParticleFlipbookLayout.Grid4x4, HugeLeaf = Enum.ParticleFlipbookLayout.Grid4x4, HugeBird = Enum.ParticleFlipbookLayout.Grid2x2, HugeBirdL = Enum.ParticleFlipbookLayout.Grid2x2, HugeMoss = Enum.ParticleFlipbookLayout.Grid2x2, HugePetal = Enum.ParticleFlipbookLayout.Grid2x2, HugeSnort = Enum.ParticleFlipbookLayout.Grid2x2, HugeCrown = Enum.ParticleFlipbookLayout.Grid2x2, HugeShoeBox = Enum.ParticleFlipbookLayout.Grid2x2, HugeSplash = Enum.ParticleFlipbookLayout.Grid2x2, DrillCrown = Enum.ParticleFlipbookLayout.Grid2x2 } :: { [string]: Enum.ParticleFlipbookLayout }
function GearFx.emitter(on: Instance, art: string, props: { [string]: any }): ParticleEmitter
	local item = Instance.new("ParticleEmitter") :: any
	item.Name, item.Texture, item.Enabled, item.Rate = art, Art.of(`Fx{art}.png`), false, 0
	item.LightInfluence, item.Speed, item.ZOffset = 0.7, N(0), 0.6
	if LAYOUT[art] then
		item.FlipbookLayout = LAYOUT[art]
	end
	if art == "GearToner" or art == "HugeDust" or art == "HugeDustB" or art == "BossBang" then -- it is drawn from its birth until it is gone
		item.FlipbookMode, item.Rotation = Enum.ParticleFlipbookMode.OneShot, N(-30, 30)
	elseif art == "GearScrap" or art == "PaperTurn" or art == "HugeLeaf" then
		item.FlipbookMode, item.FlipbookFramerate, item.FlipbookStartRandom = Enum.ParticleFlipbookMode.Loop, N(9, 17), true
		item.Rotation, item.RotSpeed = N(0, 360), N(-90, 90)
	elseif art == "HugeBird" or art == "HugeBirdL" then -- it flaps
		item.FlipbookMode, item.FlipbookFramerate, item.FlipbookStartRandom = Enum.ParticleFlipbookMode.Loop, N(10, 13), true
	elseif art == "HugeCrown" or art == "HugeSplash" or art == "DrillCrown" then -- it jumps up, stands, sinks and breaks
		item.FlipbookMode, item.Rotation = Enum.ParticleFlipbookMode.OneShot, N(0)
	elseif art == "HugePetal" then -- it turns over as it falls
		item.FlipbookMode, item.FlipbookFramerate, item.FlipbookStartRandom = Enum.ParticleFlipbookMode.Loop, N(4, 7), true
	elseif LAYOUT[art] then -- four different ones, each stays as it is
		item.FlipbookMode, item.FlipbookFramerate, item.FlipbookStartRandom = Enum.ParticleFlipbookMode.Loop, N(0), true
	end
	for key, value in props do
		if (key == "Color") and typeof(value) == "Color3" then
			value = ColorSequence.new(value)
		elseif (key == "Size" or key == "Transparency" or key == "Squash") and type(value) == "number" then
			value = S(value)
		elseif (key == "Lifetime" or key == "Speed" or key == "Rotation") and type(value) == "number" then
			value = N(value)
		end
		item[key] = value
	end
	item.Parent = on
	return item
end
-- Half for whoever wants less movement, and as many as the graphics of this device allow.
function GearFx.few(count: number): number
	return math.ceil((if Ui.calm() then count / 2 else count) * Obey.look().particles)
end
function GearFx.throw(on: Instance, art: string, count: number, props: { [string]: any }): ParticleEmitter
	local item = GearFx.emitter(on, art, props)
	item:Emit(GearFx.few(count))
	return item
end
-- A size that grows and goes: at its birth, its largest, at the end.
function GearFx.swell(first: number, full: number, last: number, vary: number?): NumberSequence
	local more = vary or 0
	return NumberSequence.new({ K(0, first, first * more), K(0.3, full, full * more), K(1, last, last * more) })
end
function GearFx.fade(clear: number, from: number): NumberSequence
	return NumberSequence.new({ K(0, clear), K(from, clear), K(1, 1) })
end

function GearFx.beam(cast: Cast, art: string, from: Attachment, to: Attachment, props: { [string]: any }): Beam
	local beam = Instance.new("Beam") :: any
	beam.Name, beam.Texture, beam.Attachment0, beam.Attachment1 = art, Art.of(`Fx{art}.png`), from, to
	beam.TextureMode, beam.TextureLength, beam.TextureSpeed, beam.Segments, beam.FaceCamera = Enum.TextureMode.Stretch, 1, 0, 14, true
	beam.LightInfluence, beam.LightEmission, beam.Transparency = 0.6, 0, S(0)
	for key, value in props do
		beam[key] = value
	end
	beam.Parent = cast.folder
	return beam
end

-- Light that lands: it jumps and dies in steps, as if somebody had drawn it frame by frame. Without flashes it swells and sinks instead.
-- steps: { from when, how bright, ... }
function GearFx.light(cast: Cast, color: Color3, range: number): PointLight
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = color, math.min(range, 60), 0, false, cast.anchor
	return light
end
-- How much a light that burns for long is needed: all of it in a hall, hardly any under the sun, where it would bleach the whole floor.
function GearFx.dim(): number
	return 0.12 + 0.88 * math.clamp((1.2 - (if Lighting then Lighting.Brightness or 0 else 0)) / 0.8, 0, 1)
end
function GearFx.knock(light: PointLight, t: number, steps: { number })
	local bright = 0
	if GearFx.flashes() then
		for i = 1, #steps, 2 do
			if t >= steps[i] then
				bright = steps[i + 1]
			end
		end
	else
		local top, last = steps[4] or steps[2], steps[#steps - 1]
		bright = top * 0.45 * math.sin(math.pi * GearFx.span(t, steps[1], last))
	end
	light.Brightness, light.Enabled = bright, bright > 0.01
end

-- The one inked frame. Only for the eyes of whoever did it, once in a cast and never twice within a second. Without flashes the edge of the
-- view gets dark for a moment instead. at: what the wedges point at.
local inked = -9
function GearFx.ink(cast: Cast, at: Vector3)
	local me, camera = Players.LocalPlayer, workspace.CurrentCamera
	local home = me and me:FindFirstChild("PlayerGui")
	if not home or not camera or os.clock() - inked < 1 then
		return
	end
	inked = os.clock()
	local hard = GearFx.flashes()
	local gui, image = Instance.new("ScreenGui"), Instance.new("ImageLabel")
	gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "GearInk", true, 3, false
	local x, y = 0.5, 0.5
	local seen, there = pcall(function()
		return camera:WorldToViewportPoint(at)
	end)
	if seen and there and there.Z > 0 then
		x, y = math.clamp(there.X / camera.ViewportSize.X, 0.25, 0.75), math.clamp(there.Y / camera.ViewportSize.Y, 0.25, 0.75)
	end
	image.BackgroundTransparency, image.Image, image.AnchorPoint = 1, Art.of("FxGearShock.png"), Vector2.new(0.5, 0.5)
	image.Position, image.Size, image.ImageTransparency = UDim2.fromScale(x, y), UDim2.fromScale(1.9, 1.9), if hard then 0 else 0.45
	image.Parent, gui.Parent = gui, home
	local tint: ColorCorrectionEffect?
	if hard and Lighting then
		local new = Instance.new("ColorCorrectionEffect")
		new.Name, new.Saturation, new.Contrast, new.Brightness, new.TintColor = "GearInk", -1, 0.85, -0.08, Color3.fromHex("E8DEFF")
		new.Parent, tint = Lighting, new
	end
	local over = false
	local function away()
		if not over then
			over = true
			gui:Destroy()
			if tint then
				tint:Destroy()
			end
		end
	end
	table.insert(cast.undo, away)
	task.delay(if hard then 0.055 else 0.16, away)
end

-- The floor --------------------------------------------------------------------------------------------------------------------------------------

local function ray(from: Vector3, way: Vector3): any
	local list: { Instance } = {}
	for _, player in Players:GetPlayers() do
		table.insert(list, player.Character :: Instance)
	end
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances, params.RespectCanCollide, params.IgnoreWater = Enum.RaycastFilterType.Exclude, list, true, true
	return workspace:Raycast(from, way, params)
end
GearFx.ray = ray

-- The colour of a place that is terrain. Its soils are slots, so the material alone does not say which one it is: Soils writes the colour of
-- each slot onto the terrain, and the voxel under the spot says its slot.
function GearFx.soil(at: Vector3, material: Enum.Material): Color3?
	local terrain = workspace.Terrain :: any
	local good, color = pcall(function(): Color3?
		local corner = Vector3.new(math.floor(at.X / 4) * 4, math.floor((at.Y - 1) / 4) * 4 - 4, math.floor(at.Z / 4) * 4)
		local read = terrain:ReadVoxelChannels(Region3.new(corner, corner + Vector3.new(4, 12, 4)), 4, { "SolidMaterialIndex" })
		for _, y in { 2, 3, 1 } do -- its surface can be a voxel higher or lower than the spot
			local found = terrain:GetAttribute(`Soil{read.SolidMaterialIndex[1][y][1]}`)
			if found then
				return found
			end
		end
		return nil
	end)
	if good and color then
		return color
	end
	local fine, tint = pcall(function(): Color3
		return terrain:GetMaterialColor(material)
	end)
	-- without a slot the engine only knows its own pale sand, and its olive stones
	return if material == Enum.Material.Sand or material == Enum.Material.Sandstone then Color3.fromHex("DDA56A") else terrain:GetAttribute("SoilRest") or (if fine then tint else nil)
end

-- What the floor is made of here, so that broken pieces look like it. Also its pictures.
export type Ground = { color: Color3, material: Enum.Material, pictures: { Texture } }
function GearFx.ground(at: Vector3): Ground
	local hit = ray(at + Vector3.yAxis, Vector3.yAxis * -3)
	local found: Ground = { color = Color3.fromHex("B9B0A0"), material = Enum.Material.Concrete, pictures = {} }
	local part = hit and hit.Instance
	if part then
		local terrain = part.ClassName == "Terrain"
		found.color = (if terrain then GearFx.soil(hit.Position, hit.Material) else part.Color) or found.color
		found.material = hit.Material or part.Material or found.material
		if found.material == Enum.Material.Glass then
			found.material = Enum.Material.SmoothPlastic
		end
		for _, item in part:GetChildren() do
			if item:IsA("Texture") and item.Face == Enum.NormalId.Top then
				table.insert(found.pictures, item)
			end
		end
	end
	return found
end

-- Pieces of it that are pushed up round a spot, each its own size, its own lean and its own time. A wedge ends in a point, so their
-- outline is ragged. Put with GearFx.heave.
export type Slab = { part: BasePart, turn: number, far: number, lean: number, roll: number, high: number, wide: number, late: number, back: number }
function GearFx.slabs(cast: Cast, ground: Ground, count: number, half: number, toward: number): { Slab }
	local list = {}
	for i = 1, count do
		local a, b, c = GearFx.roll(cast.seed, i), GearFx.roll(cast.seed, i + 20), GearFx.roll(cast.seed, i + 40)
		local turn = (i + a * 0.55) / count * math.pi * 2
		local ahead = 0.5 + 0.5 * math.cos(turn - toward) -- higher on the far side, where the blow goes, and low in front of whoever did it, so that they can read the print
		local size = ({ 1, 0.5, 0.78, 0.36, 0.9, 0.56, 0.7, 0.42 })[(i - 1) % 8 + 1]
		local high, wide = half * (0.2 + 0.85 * size * (0.15 + 1.05 * ahead)), half * (0.38 + 0.52 * size)
		local wedge = i % 8 ~= 2 and i % 8 ~= 5
		local part = GearFx.part(cast, "Slab", if wedge then V(half * 0.19, high, wide) else V(wide, high, half * 0.19), ground.color, ground.material, if wedge then "WedgePart" else "Part")
		part.CastShadow = true
		for _, picture in ground.pictures do
			for _, face in if wedge then { Enum.NormalId.Left, Enum.NormalId.Right } else { Enum.NormalId.Front, Enum.NormalId.Back } do
				local copy = picture:Clone()
				copy.Face, copy.Parent = face, part
			end
		end
		local side = 1 / math.max(math.abs(math.cos(turn)), math.abs(math.sin(turn))) -- they stand round a square
		table.insert(list, { part = part, turn = turn, far = half * math.min(side, 1.27) * (1.0 + 0.10 * b), lean = math.rad(16 + 34 * c), roll = (b - 0.5) * 0.7, high = high, wide = wide, late = 0.03 * a, back = b, wedge = wedge } :: any)
	end
	return list
end
-- up: how far each one is out of the floor, 0 to 1 and a little more. twist: turns all of them round the middle.
function GearFx.heave(list: { Slab }, middle: CFrame, up: (Slab) -> number, twist: number)
	for _, one in list do
		local out = up(one)
		local stands = CFrame.Angles(0, one.turn + twist, 0) * CFrame.new(0, 0, one.far) * CFrame.Angles(one.lean * math.min(out, 1.2), 0, one.roll)
		one.part.CFrame = middle * stands * CFrame.new(0, one.high * (out * 0.94 - 0.5) - 0.1, 0) * (if (one :: any).wedge then CFrame.Angles(0, math.pi / 2, 0) else CFrame.identity)
	end
end

-- The wall that stands nearest, for what is thrown against it.
function GearFx.wall(at: Vector3, reach: number): any
	local best: any
	for i = 0, 7 do
		local way = V(math.sin(i * math.pi / 4), 0, math.cos(i * math.pi / 4))
		local hit = ray(at, way * reach)
		if hit and math.abs(hit.Normal.Y) < 0.3 and (not best or (hit.Position - at).Magnitude < (best.Position - at).Magnitude) then
			best = hit
		end
	end
	return best
end

-- A little mint tick in the air that nods and goes. In the whole game mint says: this is fine.
function GearFx.tick(cast: Cast, at: Vector3): (number) -> ()
	local gui, image = Instance.new("BillboardGui"), Instance.new("ImageLabel")
	gui.Name, gui.Adornee, gui.LightInfluence, gui.MaxDistance = "Tick", GearFx.spot(cast, CFrame.new(at)), 0.2, FAR
	local cell = GearFx.Marks.Tick
	image.BackgroundTransparency, image.Image, image.Size, image.AnchorPoint, image.Position = 1, Art.of("FxGearMarks.png"), UDim2.fromScale(1, 1), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	image.ImageRectOffset, image.ImageRectSize = Vector2.new(cell[1] * 256, cell[2] * 256), Vector2.new(cell[3] * 256, cell[4] * 256)
	image.Parent, gui.Parent = gui, cast.folder
	return function(t: number) -- seconds since it came
		local size = 2.3 * (if t < 0.3 then GearFx.over(t / 0.3, 2.6) else 1 - GearFx.soft((t - 0.95) / 0.16))
		gui.Enabled = t >= 0 and size > 0.02
		gui.Size = UDim2.fromScale(size, size)
		image.Rotation = GearFx.keys(t, { 0, -18, 0.3, 6, 0.42, 0, 0.6, 0, 0.7, 14, 0.82, 0 })
	end
end

-- Giants ------------------------------------------------------------------------------------------------------------------------------------------

-- How far a giant leans while it loses its step: a sharp dip to one side, and two smaller sways until it has found its feet again. Its part
-- carries until when, in Flinch. KaijuController turns the whole body by this.
local stumbles: { [BasePart]: { till: number, from: number, side: number } } = setmetatable({}, { __mode = "k" }) :: any
function GearFx.stagger(part: BasePart): (CFrame, number)
	local till, clock = part:GetAttribute("Flinch") :: number?, workspace:GetServerTimeNow()
	if not till or till <= clock then
		stumbles[part] = nil
		return CFrame.identity, 0
	end
	local now = stumbles[part]
	if not now or now.till ~= till then
		now = { till = till, from = clock, side = if math.floor(till * 10) % 2 == 0 then 1 else -1 }
		stumbles[part] = now
	end
	local t = (clock - now.from) / math.max(0.4, till - now.from)
	local lean = GearFx.keys(t, { 0, 0, 0.1, 1, 0.2, 0.86, 0.45, -0.5, 0.68, 0.22, 0.85, -0.07, 1, 0 })
	if Ui.calm() then
		lean *= 0.4
	end
	return CFrame.Angles(math.abs(lean) * 0.10, 0, lean * 0.20 * now.side) * CFrame.new(0, -math.abs(lean) * 1.6, 0), math.abs(lean)
end

-- How a monster is pulled about right now: a turn in the world round its feet, and a way. CreatureController adds it to where it stands.
GearFx.Tugs = setmetatable({}, { __mode = "k" }) :: { [Model]: CFrame? }

-- A monster as a cut-out of one colour: how much of the colour, 0 to 1, how much of its pale edge, and whether it is not to be seen at all.
-- CreatureController reads it, because only it knows the pieces.
GearFx.Shown = setmetatable({}, { __mode = "k" }) :: { [Model]: { fill: Color3, share: number, line: number, hide: boolean, still: boolean? }? } -- still: in the blue of stopped time, see Still

-- All pictures once, or the first hit of the evening has none.
-- How high a monster stands over its feet and how broad it is, as it is drawn right now. Its unseen body is often much smaller. Set by
-- CreatureController. nil: nothing of it is drawn here.
GearFx.Measure = function(_: Model): (number?, number?)
	return nil, nil
end

function GearFx.ready()
	local list = {}
	for _, name in GearFx.Pictures do
		local decal = Instance.new("Decal")
		decal.Texture = Art.of(`Fx{name}.png`)
		table.insert(list, decal)
	end
	if ContentProvider then
		pcall(function()
			(ContentProvider :: ContentProvider):PreloadAsync(list)
		end)
	end
end

return GearFx
