--!strict
-- The strip below the clock that turns with the camera, for who bought a compass in the lobby. Level by level it shows the way to the
-- capsule, colleagues and whatever somebody pointed out, the task once the crew has found it, and side jobs, see Shop.Strip. What a client may know comes from the server, see CompassService. Every mark has a shape of its own
-- as well as a colour, and whatever is out of view waits at the end of the strip behind an arrow.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Compass = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Compass"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Kit = require(Client:WaitForChild("Kit"))
local Layer = require(Client:WaitForChild("Layer"))
local Settings = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Settings"))
local Shop = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Shop"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local CompassController = {}

local WIDE, HIGH = 480, 34 -- as wide as the clock above it
local LONG, ROW = WIDE - 18, 22 -- the window inside
local LAMP, ARROW, GAP = 20, 9, 3
local MATES = { Color3.fromHex("F2914A"), Color3.fromHex("D9A7C7"), Color3.fromHex("FFFDF6"), Color3.fromHex("B49BE8") } -- by seat. Mint, yellow, red and blue mean something else
local me = Players.LocalPlayer

type Point = { x: number, y: number, z: number }
type Mark = { base: Frame, head: Frame, words: TextLabel, floor: Frame, left: Frame, right: Frame, set: ((Color3, string?) -> ())?, at: number, wide: number, used: boolean, tell: string }

local board: Frame, glass: Frame, tape: Frame, band: Frame, query: TextLabel, rise: Frame
local marks: { [string]: Mark } = {}
local letters: { { words: TextLabel, x: number } } = {} -- the names of the directions on the tape
local shown: { [string]: Vector3 } = {} -- colleagues walk on between two messages
local goals: { Point } = {} -- where a task goes on that is being worked on

local function build(gui: ScreenGui)
	board = Ui.make("Frame", { Name = "Compass", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(WIDE, HIGH), BackgroundTransparency = 1, Visible = false }, gui)
	Kit.fit(gui, board)
	board:AddTag("HudBoard")
	Hardware.pane(board, 0, 2, WIDE, HIGH - 4, 15)
	glass = Ui.make("Frame", { Name = "Glass", Position = UDim2.fromOffset(9, 6), Size = UDim2.fromOffset(LONG, ROW), BackgroundTransparency = 1, ClipsDescendants = true }, board)
	-- One long tape with the directions. Only its place changes when somebody turns.
	local degree = LONG / 2 / Compass.View
	tape = Ui.make("Frame", { Name = "Tape", Size = UDim2.fromOffset(540 * degree, ROW), BackgroundTransparency = 1 }, glass)
	for angle = -90, 450, 15 do
		local name = Compass.Names[angle % 360]
		local x = (angle + 90) * degree
		if name then
			table.insert(letters, { words = Kit.text(tape, name, x - 10, 0, 20, ROW, 14, Kit.WHITE, Enum.TextXAlignment.Center), x = x })
		else
			Kit.box(tape, x - 1, ROW - (if angle % 45 == 0 then 10 else 6), 2, if angle % 45 == 0 then 10 else 6, Kit.EDGE).BackgroundTransparency = 0.5
		end
	end
	band = Kit.box(glass, 0, 0, 10, ROW, Kit.YELLOW)
	band.Name, band.BackgroundTransparency, band.Visible, band.ZIndex = "Zone", 0.62, false, 2
	Ui.make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) }) }, band)
	query = Kit.text(band, "?", 0, 0, 0, 0, 18, Kit.YELLOW, Enum.TextXAlignment.Center)
	query.Size, query.ZIndex = UDim2.fromScale(1, 1), 3
	rise = Hardware.icon(band, "Down", UDim2.new(0.5, 13, 0.5, 0), 11, Kit.YELLOW)
	rise.Visible = false
	-- The notch that says: this is where you look.
	local notch = Ui.make("Frame", { Name = "Notch", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(WIDE / 2, 4), Size = UDim2.fromOffset(9, 9), Rotation = 45, BackgroundColor3 = Kit.IVORY, ZIndex = 9 }, board)
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, notch)
end

-- kind: Lamp is round, Gem is the yellow diamond that also stands over the task itself.
local function mark(key: string, kind: "Lamp" | "Gem"): Mark
	local known = marks[key]
	if known then
		return known
	end
	local base = Ui.make("Frame", { Name = key, AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(LAMP, ROW), BackgroundTransparency = 1, ZIndex = 5 }, glass)
	local head, set = nil :: Frame?, nil
	if kind == "Lamp" then
		local lamp = Hardware.lamp(base, UDim2.fromOffset(0, ROW / 2), LAMP - 2)
		head, set = lamp.base, lamp.set
	else
		local gem = Ui.make("Frame", { Name = "Gem", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(13, 13), Rotation = 45, BackgroundColor3 = Kit.YELLOW, ZIndex = 4 }, base)
		Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 1.5 }, gem)
		head = gem
	end
	local words = Kit.text(base, "", 0, 0, 44, ROW, 13, Kit.IVORY, nil, Kit.BOLD)
	words.ZIndex, words.TextTruncate = 5, Enum.TextTruncate.None
	Ui.make("UIStroke", { Color = Hardware.INK, Thickness = 2 }, words)
	local function arrow(name: string): Frame
		local icon = Hardware.icon(base, name, UDim2.new(), ARROW, Kit.IVORY)
		icon.Visible = false
		return icon
	end
	local new: Mark = { base = base, head = head :: Frame, words = words, floor = arrow("Down"), left = arrow("Before"), right = arrow("After"), set = set, at = 0, wide = LAMP, used = true, tell = "" }
	marks[key] = new
	return new
end

-- Puts a mark where its place lies. text: what stands beside it, or nothing. level: 1 above, -1 below.
local function put(key: string, kind: "Lamp" | "Gem", turn: number, text: string, level: number): Mark
	local one = mark(key, kind)
	one.used = true
	local spot, side = Compass.spot(turn)
	local tell = `{text}|{level}|{side}`
	if tell ~= one.tell then
		one.tell = tell
		local x = 0
		one.left.Visible, one.right.Visible, one.floor.Visible = side < 0, side > 0, level ~= 0
		if side < 0 then
			one.left.Position = UDim2.fromOffset(ARROW / 2, ROW / 2)
			x += ARROW + 1
		end
		one.head.Position = UDim2.fromOffset(x + LAMP / 2, ROW / 2)
		x += LAMP
		if level ~= 0 then
			one.floor.Position, one.floor.Rotation = UDim2.fromOffset(x + ARROW / 2 + 1, ROW / 2), if level > 0 then 180 else 0
			x += ARROW + 2
		end
		one.words.Text = text
		if text ~= "" then
			one.words.Position = UDim2.fromOffset(x + 2, 0)
			x += 4 + #text * 7.5
		end
		if side > 0 then
			one.right.Position = UDim2.fromOffset(x + ARROW / 2 + 1, ROW / 2)
			x += ARROW + 2
		end
		one.wide = x
		one.base.Size = UDim2.fromOffset(x, ROW)
	end
	one.at = (spot + 1) / 2 * LONG
	return one
end

local function capsule(): BasePart?
	local model: any = workspace:FindFirstChild("Capsule")
	return model and model:FindFirstChild("Room") and model.Room:FindFirstChild("Floor") :: BasePart?
end

-- The closest place of a task that is being worked on, see ObjectiveService.
local function read()
	table.clear(goals)
	local text = me:GetAttribute("TaskGoals")
	for _, goal in if type(text) == "string" then HttpService:JSONDecode(text) else {} do
		table.insert(goals, goal)
	end
end

local function zone(facing: number)
	local text = me:GetAttribute("CompassZone")
	local parts = if type(text) == "string" then string.split(text, ",") else {}
	local way, half, level = tonumber(parts[1]), tonumber(parts[2]), tonumber(parts[3]) or 0
	band.Visible = false
	if not way or not half then
		return
	end
	local from, to = Compass.zone(Compass.turn(facing, way), half)
	if from and to then
		local low, high = (from + 1) / 2 * LONG, (to + 1) / 2 * LONG
		band.Visible = true
		band.Position, band.Size = UDim2.fromOffset(low, 0), UDim2.fromOffset(high - low, ROW)
		band.BackgroundTransparency = if Ui.calm() then 0.62 else 0.62 + math.sin(os.clock() * 2) * 0.08
		rise.Visible, rise.Rotation = level ~= 0, if level > 0 then 180 else 0
	else
		put("ZoneEnd", "Gem", Compass.turn(facing, way), "?", level)
	end
end

local function draw(dt: number)
	local camera = workspace.CurrentCamera
	local root = me.Character and me.Character.PrimaryPart
	local rank = me:GetAttribute("PerkCompass") or 0
	local on = State.get("Phase") == "Contract" and rank >= Shop.Strip.Home and root ~= nil and camera ~= nil and camera.CameraType ~= Enum.CameraType.Scriptable
		and me:GetAttribute("Sheltered") ~= true and me:GetAttribute("Watching") == nil and not me:GetAttribute("Zoom") and Settings.of(me, "Compass") ~= false
	board.Visible = on
	if not on or not root then
		table.clear(shown)
		return
	end
	local look, from = camera.CFrame.LookVector, root.Position
	local facing = Compass.bearing(look.X, look.Z)
	local degree = LONG / 2 / Compass.View
	tape.Position = UDim2.fromOffset(LONG / 2 - (facing + 90) * degree, 0)
	for _, one in marks do
		one.used = false
	end
	local function aim(to: Vector3): (number, number, number)
		local way = to - from
		return Compass.turn(facing, Compass.bearing(way.X, way.Z)), Vector3.new(way.X, 0, way.Z).Magnitude, Compass.level(way.Y)
	end
	local known = State.list("Compass") or {}

	local home = capsule()
	local mine = State.me()
	if home and not (mine and mine.aboard) then
		local turn, far, level = aim(home.Position)
		local one = put("Home", "Lamp", turn, Compass.far(far), level);
		(one.set :: any)(Kit.MINT, "House")
	end
	local knows = rank >= Shop.Strip.Task
	local task_, unsure = if knows then known.task else nil, known.task ~= nil and not known.task.sure
	if knows and not task_ then -- the closest place of the job
		local least = math.huge
		for _, goal in goals do
			local _, far = aim(Vector3.new(goal.x, goal.y, goal.z))
			if far < least then
				task_, least = goal, far
			end
		end
	end
	if task_ then
		local turn, far, level = aim(Vector3.new(task_.x, task_.y, task_.z))
		put("Task", "Gem", turn, Compass.far(far) .. (if unsure then "?" else ""), level) -- ?: that is where it was last seen
		band.Visible = false
	else
		zone(facing)
	end
	for _, mate in known.crew or {} do
		if mate.id ~= me.UserId and (mate.d or rank >= Shop.Strip.Crew) then -- who is down is on every compass
			local key, at = `Mate{mate.id}`, Vector3.new(mate.x, mate.y, mate.z)
			local was = shown[key]
			if was and (was - at).Magnitude < 30 then
				at = was:Lerp(at, math.min(1, dt * 6))
			end
			shown[key] = at
			local player = Players:GetPlayerByUserId(mate.id)
			local seat = if player then player:GetAttribute("Seat") :: number? else nil
			local turn, far, level = aim(at)
			local one = put(key, "Lamp", turn, if mate.d then Compass.far(far) elseif player then string.upper(utf8.char(utf8.codepoint(player.DisplayName, 1))) else "", level);
			(one.set :: any)(if mate.d then Kit.RED else MATES[((seat or 1) - 1) % #MATES + 1], if mate.d then "Bang" else "Person")
		end
	end
	local job = me:GetAttribute("CompassJob") -- only on the best compass
	local spot = if type(job) == "string" then string.split(job, ",") else {}
	local x, y, z = tonumber(spot[1]), tonumber(spot[2]), tonumber(spot[3])
	if x and y and z then
		local turn, far, level = aim(Vector3.new(x, y, z))
		local one = put("Job", "Lamp", turn, Compass.far(far), level);
		(one.set :: any)(Kit.YELLOW, "Tick")
	end
	local now = workspace:GetServerTimeNow()
	for i, ping in if rank >= Shop.Strip.Crew then known.pings or {} else {} do
		if ping.e > now then
			local turn, _, level = aim(Vector3.new(ping.x, ping.y, ping.z))
			local one = put(`Ping{i}`, "Lamp", turn, "", level);
			(one.set :: any)(Kit.BLUE, "Info")
		end
	end

	local list: { any } = {}
	for key, one in marks do
		if one.used then
			table.insert(list, one)
		else
			one.base:Destroy()
			marks[key] = nil
			shown[key] = nil
		end
	end
	Compass.spread(list, LONG, GAP)
	for _, one in list do
		one.base.Position = UDim2.fromOffset(one.at, 0)
	end
	for _, letter in letters do -- whatever stands on the tape covers the letter behind it
		local x, free = tape.Position.X.Offset + letter.x, true
		for _, one in list do
			free = free and math.abs(x - one.at) > one.wide / 2 + 8
		end
		letter.words.Visible = free and not (band.Visible and math.abs(x - band.Position.X.Offset - band.Size.X.Offset / 2) < 18)
	end
end

-- The HUD calls this before its first Step.
function CompassController.Attach(gui: ScreenGui)
	build(gui)
	me:GetAttributeChangedSignal("TaskGoals"):Connect(read)
	read()
	RunService.PreRender:Connect(draw)
end

-- Called by the HUD. top: the lower edge of the clock, in pixels.
function CompassController.Step(top: number)
	local at = UDim2.new(Layer.across(board), UDim.new(0, top))
	if board.Position ~= at then
		board.Position = at
	end
end

-- So many pixels of the screen it takes right now. Whatever hangs below moves down by that.
function CompassController.Takes(): number
	return if board and board.Visible then board.AbsoluteSize.Y * 1.19 + 2 else 0
end

return CompassController
