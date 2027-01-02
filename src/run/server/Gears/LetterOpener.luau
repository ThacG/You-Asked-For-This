--!strict
-- One swing of the letter opener. A crescent of torn paper flies through the room the way you look, and everything that paper or a wall is
-- made of opens along one clean line, like an envelope. It opens, it does not hurt: small monsters are blown over, large ones lose their
-- step, people are pushed aside by its wind. What it has opened only comes apart when the blade is back in its sheath.
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local InflatableBoss = require(script.Parent.InflatableBoss)
local Reach = require(script.Parent.Reach)
local SmashService = require(script.Parent.Parent.Services.SmashService)

local LetterOpener = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local LOUD = 60
local WALLS = 3 -- it opens this many, the next one it only marks
local POWER = 3 -- as strong as what runs through inner walls. Outer walls and houses stay
local HOLE = 8 -- studs of a wall that come apart
local AFTER, APART = 0.5, 0.05 -- seconds from the hit until the first thing comes apart, and from one to the next
local SHORT = 6 -- nobody swings at a wall right in front of them, or towards the door

type Cut = { at: Vector3, far: number, wall: boolean }
type Cast = {
	player: Player, at: Vector3, face: Vector3, hit: number, long: number, grade: any, level: number,
	cuts: { Cut }?, ends: number, front: number, met: { [any]: boolean }, opens: number,
}
local casts: { Cast } = {}

local function flinch(at: Vector3, radius: number)
	local x, z = Floor.map(at)
	GiantService.Flinch(x, z, radius, 0.5)
end

function LetterOpener.use(ask: Reach.Ask): string?
	local flat = ask.way * FLAT
	if flat.Magnitude < 0.05 then
		return "GearFar"
	end
	local face = flat.Unit
	local at = ask.root.Position
	if not Reach.safe(at + face * SHORT, ask.grade.wide / 2) then
		return "GearHome"
	end
	local hit = ask.now + ask.grade.begins
	table.insert(casts, { player = ask.player, at = at, face = face, hit = hit, long = ask.grade.long, grade = ask.grade, level = ask.level, cuts = nil, ends = ask.grade.long, front = 0, met = {}, opens = 1 })
	Reach.tell("LetterOpener", "Cast", ask.player, at, hit, ask.level, { from = ask.now, face = face })
	return nil
end

local function opens(x: number, z: number): boolean
	for _, thing in SmashService.Near(x, z, 2) do
		if thing.need <= POWER then
			return true
		end
	end
	return false
end

-- How far it gets from here, and what it opens on its way: known at the swing, so that every screen can draw the whole of it.
local function plan(one: Cast): { Cut }
	local cuts, walls, grade = {}, 0, one.grade
	local x0, z0 = Floor.map(one.at)
	local x1, z1 = Floor.map(one.at + one.face)
	local dx, dz = x1 - x0, z1 - z0
	local far, ends = 0, grade.long
	while far < ends do
		local from = one.at + one.face * far
		local ahead = Reach.cast(from, one.face * (ends - far))
		if not ahead then
			break
		end
		local gap = far + math.max(0, (ahead.Position - from):Dot(one.face))
		local x, z = Floor.map(one.at + one.face * gap)
		local wall = SmashService.Ahead(x - dx, z - dz, dx, dz, 3) ~= nil
		if ahead.Instance.Transparency >= 1 and not ahead.Instance.CanQuery then -- the edge of the world
			ends = gap
		elseif wall and walls >= WALLS then
			ends = gap
		elseif not wall and not opens(x, z) then -- an outer wall, a rock, a pillar: it only leaves a mark
			ends = gap
		else
			walls += if wall then 1 else 0
			table.insert(cuts, { at = one.at + one.face * gap, far = gap, wall = wall })
		end
		far = gap + 3
	end
	for d = 2, ends, 2 do -- never up to the door
		if not Reach.safe(one.at + one.face * d, grade.wide / 2) then
			ends = d - 2
			break
		end
	end
	local list = {}
	for _, cut in cuts do
		if cut.far <= ends then
			table.insert(list, cut)
		end
	end
	one.ends = ends
	return list
end

-- Everything that its edge has passed since the last time. near, far: studs from the swing.
local function pass(one: Cast, near: number, far: number, now: number)
	local half = one.grade.wide / 2
	local side = one.face:Cross(UP)
	local function touched(at: Vector3, more: number): number? -- on which side of the middle
		local go = at - one.at
		local along, off = go:Dot(one.face), go:Dot(side)
		return if along > near - 1 and along <= far + 1 and math.abs(off) <= half + more and math.abs(go.Y) < 8 then off else nil
	end
	for _, beast in Reach.beasts() do
		local mind = beast.beast.mind
		local kind = mind.kind
		if one.met[beast.beast] or not touched(beast.at, if beast.power >= 3 then 2.5 else 1) or (type(kind) == "table" and kind.under) or mind.lockedAway then
			continue
		end
		one.met[beast.beast] = true
		if beast.power < 3 then
			local x, z = Floor.map(beast.at)
			local toX, toZ = Floor.map(beast.at + one.face)
			for _ = 1, if beast.prey then 4 else 9 do
				CreatureService.Drift(beast.beast, toX - x, toZ - z)
			end
		end
		Reach.stun(beast, one.player, "Opener", if beast.prey then 1.2 else one.grade.daze)
		Reach.tell("LetterOpener", "Blow", one.player, beast.at, now, one.level, { body = beast.beast.model, face = one.face })
	end
	for _, mate in Reach.mates(one.player, now) do
		local off = if one.met[mate.player] then nil else touched(mate.at, 1)
		if off then
			one.met[mate.player] = true
			Reach.tell("LetterOpener", "Bounce", one.player, mate.at, now, one.level, { who = mate.player.UserId, push = UP * 24 + side * (if off >= 0 then 18 else -18) })
		end
	end
	local middle = one.at + one.face * (near + far) / 2
	InflatableBoss.prick(middle, math.max(1, (far - near) / 2), now)
	flinch(middle, half)
end

-- And now it comes apart.
local function open(one: Cast, cut: Cut)
	local x, z = Floor.map(cut.at)
	if cut.wall then
		SmashService.Breach(x, z, HOLE, POWER)
	else
		SmashService.Crush(x, z, 3, POWER)
	end
end

function LetterOpener.step(now: number)
	for i = #casts, 1, -1 do
		local one = casts[i]
		if now < one.hit then
			continue
		end
		if not one.cuts then
			local cuts = plan(one)
			one.cuts = cuts
			local list = {}
			for k, cut in cuts do
				list[k] = { at = cut.at, far = cut.far, wall = cut.wall }
			end
			Reach.tell("LetterOpener", "Swing", one.player, one.at, one.hit, one.level, { face = one.face, long = one.ends, wide = one.grade.wide, flies = one.grade.flies, full = one.long, cuts = list })
			CreatureService.Noise("Clatter", one.at, LOUD)
		end
		local front = math.min(one.ends, (now - one.hit) / one.grade.flies * one.long)
		if front > one.front then
			pass(one, one.front, front, now)
			one.front = front
		end
		local cuts = one.cuts :: { Cut }
		while cuts[one.opens] and now >= one.hit + AFTER + APART * (one.opens - 1) do
			open(one, cuts[one.opens])
			one.opens += 1
		end
		if front >= one.ends and not cuts[one.opens] then
			table.remove(casts, i)
		end
	end
end

-- Whoever goes down before the swing does not swing. What flies already flies on.
function LetterOpener.drop(player: Player, now: number)
	for i = #casts, 1, -1 do
		if casts[i].player == player and now < casts[i].hit then
			Reach.tell("LetterOpener", "Off", player, casts[i].at, now, casts[i].level)
			table.remove(casts, i)
		end
	end
end

function LetterOpener.clear()
	table.clear(casts)
end

return LetterOpener
