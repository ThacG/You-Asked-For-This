--!strict
-- One straight punch, and the air does the rest: a tunnel of wind that takes along whatever is in it. The first body in front of the fist
-- takes all of it and flies to the end. Nobody is hurt, but everything that can break does.
local Blow = require(script.Parent.Blow)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local InflatableBoss = require(script.Parent.InflatableBoss)
local Reach = require(script.Parent.Reach)
local SmashService = require(script.Parent.Parent.Services.SmashService)

local FirmHandshake = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local LOUD = 130
local STEP = 7 -- studs between two looks at what is in the way
local SHORT = 10 -- nobody punches the door, and so far in front of the fist is the one who takes all of it
local HIPS = 4 -- studs over the ground at which it looks ahead
local LEAST = 12 -- a wall that holds may not be closer than this, or it is no tunnel
local BLOWN = 20 -- studs that the others fly

type Cast = { player: Player, at: Vector3, face: Vector3, hit: number, grade: any, level: number }
local casts: { Cast } = {}

function FirmHandshake.use(ask: Reach.Ask): string?
	local flat = ask.way * FLAT
	if flat.Magnitude < 0.05 then
		return "GearFar"
	end
	local face, at = flat.Unit, ask.root.Position
	if not Reach.safe(at + face * SHORT, ask.grade.wide / 2) then
		return "GearHome"
	end
	local hit = ask.now + ask.grade.begins
	table.insert(casts, { player = ask.player, at = at, face = face, hit = hit, grade = ask.grade, level = ask.level })
	Reach.tell("FirmHandshake", "Cast", ask.player, at, hit, ask.level, { from = ask.now, face = face, long = ask.grade.long, wide = ask.grade.wide })
	return nil
end

-- Breaks its way through and gives how far it gets. It follows the ground up and down a slope. Only what nothing in this game breaks stops
-- it, and the surroundings of the door.
local function bore(one: Cast): number
	local half, far, here = one.grade.wide / 2, 0, one.at + UP
	while far < one.grade.long do
		local to = math.min(one.grade.long, far + STEP)
		local middle = one.at + one.face * (to - STEP / 2)
		if not Reach.safe(middle, half) then
			break
		end
		local x, z = Floor.map(middle)
		SmashService.Breach(x, z, one.grade.wide)
		SmashService.Crush(x, z, half * 1.2, 3)
		SmashService.Clear(x, z, half)
		local foot = Reach.ground(here + one.face * (to - far) + UP * 3, 12)
		local there = Vector3.new(0, (if foot then foot.Y + HIPS else here.Y), 0) + (here + one.face * (to - far)) * FLAT
		local holds = Reach.cast(here, there - here)
		if holds then
			far += math.max(0, (holds.Position - here):Dot(one.face))
			break
		end
		here, far = there, to
	end
	return far
end

local function punch(one: Cast, now: number)
	local side, half, grade = one.face:Cross(UP), one.grade.wide / 2, one.grade
	-- Who is there has to be known before the walls go, and what flies needs the way free
	local ends = math.max(LEAST, bore(one))
	local met, first, close = {}, nil :: any, SHORT + 6
	for _, beast in Reach.beasts() do
		local go = beast.at - one.at
		local along, off = go:Dot(one.face), go:Dot(side)
		local more = if beast.power >= 3 then 3 else 1
		if along > -2 and along <= ends and math.abs(off) <= half + more and math.abs(go.Y) < 12 and Blow.solid(beast) then
			table.insert(met, { beast = beast, along = along, off = off })
			if math.abs(off) < 5 and along < close then
				first, close = beast, along
			end
		end
	end
	Reach.tell("FirmHandshake", "Punch", one.player, one.at, now, one.level, { face = one.face, long = ends, wide = grade.wide, full = grade.long, hit = if first then first.beast.model else nil })
	for _, row in met do
		local all = row.beast == first
		local way = if all then one.face else (one.face + side * (if row.off >= 0 then 0.35 else -0.35)).Unit
		local far = if all then math.max(8, ends - row.along - 3) else math.min(BLOWN, math.max(8, ends - row.along))
		Blow.beast(row.beast, way, if row.beast.prey then math.min(far, 24) else far, one.player, "FirmHandshake", if row.beast.prey then 1.5 elseif all then grade.daze else 2, one.level, now, { all = all })
	end
	for _, mate in Reach.mates(one.player, now) do
		local go = mate.at - one.at
		local along, off = go:Dot(one.face), go:Dot(side)
		if along > 0 and along <= ends and math.abs(off) <= half + 1 and math.abs(go.Y) < 10 then
			Reach.tell("FirmHandshake", "Bounce", one.player, mate.at, now, one.level, { who = mate.player.UserId, push = UP * 34 + one.face * 62 + side * (if off >= 0 then 12 else -12) })
		end
	end
	Blow.loot(now, function(at)
		local go = at - one.at
		local along, off = go:Dot(one.face), go:Dot(side)
		if along < 0 or along > ends or math.abs(off) > half or math.abs(go.Y) > 10 then
			return nil, 0
		end
		return (one.face + side * (if off >= 0 then 0.3 else -0.3)).Unit, math.min(18, math.max(5, ends - along))
	end)
	for far = 0, ends, half do
		local at = one.at + one.face * far
		local x, z = Floor.map(at)
		GiantService.Flinch(x, z, half, grade.giant)
		InflatableBoss.prick(at, half, now)
	end
	CreatureService.Noise("Clatter", one.at, LOUD)
end

function FirmHandshake.step(now: number)
	Blow.step(now)
	for i = #casts, 1, -1 do
		local one = casts[i]
		local root = one.player.Character and one.player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if now < one.hit and root then
			one.at = root.Position
		elseif now >= one.hit then
			table.remove(casts, i)
			punch(one, now)
		end
	end
end

function FirmHandshake.drop(player: Player, now: number)
	for i = #casts, 1, -1 do
		if casts[i].player == player then
			Reach.tell("FirmHandshake", "Off", player, casts[i].at, now, casts[i].level)
			table.remove(casts, i)
		end
	end
end

function FirmHandshake.clear()
	table.clear(casts)
	Blow.clear()
end

return FirmHandshake
