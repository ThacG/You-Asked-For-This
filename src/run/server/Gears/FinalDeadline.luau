--!strict
-- Every late form in the room, gathered between two hands until it glows. The first press starts it, and whoever charges walks slowly. The
-- second press lets go, or it lets go by itself. The longer the charge, the wider the beam and the further everything flies. Nobody is hurt.
-- It goes through walls and roofs, but never near the capsule.
local Blow = require(script.Parent.Blow)
local Body = require(script.Parent.Parent.Body)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local InflatableBoss = require(script.Parent.InflatableBoss)
local Reach = require(script.Parent.Reach)
local SmashService = require(script.Parent.Parent.Services.SmashService)
local StateService = require(script.Parent.Parent.Services.StateService)

type Cast = { player: Player, from: number, grade: any, level: number, way: Vector3?, tried: number, hit: number?, at: Vector3, face: Vector3, stage: number, long: number, struck: boolean, next: number, seen: { [any]: boolean }, human: Humanoid? }
local casts: { [Player]: Cast } = {}

local FinalDeadline = { early = true } -- it may be pressed while it waits: the second press lets go

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local ID = "FinalDeadline"
local SLOW = 0.45 -- of the usual pace while it charges
local LONGEST = 3.25 -- by then it lets go by itself. The device of whoever charges asks a little earlier, and then it goes where they look
local HITS, LASTS, AGAIN = 0.45, 1.2, 0.3 -- seconds from letting go to the beam, how long it stands, and how often it looks who walks in
local AFTER = 0.5 -- so long after it nobody can touch them, or the film would end badly
local STEP = 6 -- studs between two looks at what is in the way
local HIGH, LOW = 0.55, 0 -- how steep it can go, as the Y of its direction. Downwards it would only meet the floor
local WALLS = 8 -- holes that the screens are told about
local LOUD = 140

-- Which of the three sizes it has after so many seconds, or 0 when it cannot go yet.
function FinalDeadline.stage(grade: any, charged: number): number
	local stage = 0
	for i, at in grade.steps do
		if charged >= at then
			stage = i
		end
	end
	return stage
end

-- Is this one in the middle of it? Then a press is never refused for having none left.
function FinalDeadline.holds(player: Player): boolean
	local one = casts[player]
	return one ~= nil and one.hit == nil
end

function FinalDeadline.use(ask: Reach.Ask, waits: boolean?): (string?, boolean?)
	local one = casts[ask.player]
	if one then
		if one.hit then
			return "GearWait"
		end
		one.way = ask.way
		return nil, true
	elseif waits then
		return "GearWait"
	elseif ask.player:GetAttribute("Carrying") and not ask.player:GetAttribute("Light") then
		return "GearArms"
	end
	casts[ask.player] = { player = ask.player, from = ask.now, grade = ask.grade, level = ask.level, way = nil, tried = 0, hit = nil, at = ask.root.Position, face = ask.way, stage = 0, long = 0, struck = false, next = 0, seen = {}, human = nil }
	ask.player:SetAttribute("Deadline", SLOW)
	Reach.tell(ID, "Cast", ask.player, ask.root.Position, ask.now + LONGEST, ask.level, { from = ask.now, steps = ask.grade.steps, widths = ask.grade.width })
	return nil
end

local function free(one: Cast)
	one.player:SetAttribute("Deadline", nil)
	if one.human then
		Body.free(one.human, ID)
		one.human = nil
		one.player:SetAttribute("FormsStill", nil)
		one.player:SetAttribute("AwayTill", nil)
	end
end

local function level(way: Vector3): Vector3
	local flat = way * FLAT
	if flat.Magnitude < 0.05 then
		return Vector3.zero
	end
	local y = math.clamp(way.Y, LOW, HIGH)
	return (flat.Unit * math.sqrt(1 - y * y) + UP * y).Unit
end

-- Lets go, when there is room for it. Near the capsule it holds on and says so.
local function loose(one: Cast, root: BasePart, now: number)
	local charged = now - one.from
	local way = level(one.way or root.CFrame.LookVector)
	local stage = math.max(1, FinalDeadline.stage(one.grade, charged))
	local at = root.Position + UP * 0.3
	if way.Magnitude < 0.5 or not Reach.safe(at + way * 8, one.grade.width[stage] / 2) then
		one.way = nil
		if charged >= LONGEST then -- it cannot be held any longer: it goes out, and did not count
			casts[one.player] = nil
			free(one)
			Reach.tell(ID, "Off", one.player, at, now, one.level, { fizz = true })
			if Reach.Again then
				Reach.Again(one.player, ID)
			end
		elseif now - one.tried > 1 then
			one.tried = now
			StateService.Tell(one.player, "GearHome")
		end
		return
	end
	one.hit, one.at, one.face, one.stage = now + HITS, at, way, stage
	one.player:SetAttribute("Deadline", nil)
	one.human = Body.humanoid(one.player)
	if one.human then
		Body.hold(one.human, ID)
		one.player:SetAttribute("FormsStill", true)
		one.player:SetAttribute("AwayTill", one.hit :: number + LASTS + AFTER)
	end
	Reach.tell(ID, "Loose", one.player, at, one.hit :: number, one.level, { from = now, began = one.from, way = way, stage = stage, width = one.grade.width[stage], range = one.grade.range, stops = one.hit :: number + LASTS })
end

-- Breaks its way through, and gives how far it gets and the holes it leaves.
local function bore(one: Cast): (number, { any })
	local wide = one.grade.width[one.stage]
	local half, far, here, walls = wide / 2, 0, one.at, {}
	while far < one.grade.range do
		local to = math.min(one.grade.range, far + STEP)
		local there, middle = one.at + one.face * to, one.at + one.face * (to - STEP / 2)
		if not Reach.safe(there, half) or not Reach.inside(there) then
			break
		end
		local meets = Reach.cast(here, there - here)
		if meets and #walls < WALLS then
			table.insert(walls, { at = meets.Position, face = meets.Normal, far = (meets.Position - one.at).Magnitude })
		end
		local x, z = Floor.map(middle)
		local foot = Reach.ground(middle, 60)
		if not foot or middle.Y - foot.Y < 9 + half then -- over the roofs it meets nothing
			SmashService.Breach(x, z, wide, 3)
			SmashService.Crush(x, z, half * 1.2, one.stage + 1)
			SmashService.Clear(x, z, half)
		end
		if one.face.Y > 0.08 and meets then
			SmashService.Roof(x, z, wide)
		end
		GiantService.Flinch(x, z, half + 2, one.grade.giant)
		InflatableBoss.prick(middle, half, one.hit :: number)
		local holds = if meets then Reach.cast(here, there - here) else nil
		if holds then
			return (holds.Position - one.at).Magnitude, walls
		end
		here, far = there, to
	end
	return far, walls
end

local function sweep(one: Cast, now: number)
	local half, face, grade = one.grade.width[one.stage] / 2, one.face, one.grade
	local flat = (face * FLAT).Unit
	local side = flat:Cross(UP)
	local throws, lies = grade.throws[one.stage], grade.daze * (0.5 + 0.25 * one.stage)
	local function touches(at: Vector3, more: number): (boolean, number, number)
		local go = at - one.at
		local along = math.clamp(go:Dot(face), 0, one.long)
		local off = go - face * along
		return off.Magnitude <= half + more, along, off:Dot(side)
	end
	for _, beast in Reach.beasts() do
		local hit, along, off = touches(beast.at + UP * 3, if beast.power >= 3 then 4 else 2)
		if hit and along > 0.5 and not one.seen[beast.beast] and Blow.solid(beast) then
			one.seen[beast.beast] = true
			local way = (flat + side * (if off >= 0 then 0.3 else -0.3)).Unit
			Blow.beast(beast, way, math.min(throws, one.long - along + 6) * (if beast.prey then 0.6 else 1), one.player, ID, if beast.prey then 1.5 else lies, one.level, now)
		end
	end
	for _, mate in Reach.mates(one.player, now) do
		local hit, along, off = touches(mate.at, 1)
		if hit and along > 0.5 and not one.seen[mate.player] then
			one.seen[mate.player] = true
			Blow.mate(ID, one.player, mate, (flat * 0.6 + side * (if off >= 0 then 1 else -1)).Unit, one.level, now)
		end
	end
	if not one.struck then
		Blow.loot(now, function(at)
			local hit, along, off = touches(at + UP * 2, 1.5)
			if not hit or along < 0.5 then
				return nil, 0
			end
			return (flat + side * (if off >= 0 then 0.4 else -0.4)).Unit, math.min(throws, math.max(5, one.long - along))
		end)
	end
end

function FinalDeadline.step(now: number)
	Blow.step(now)
	for player, one in casts do
		local root = Body.root(player)
		if not one.hit then
			if not root or not Reach.able(player, now) then
				FinalDeadline.drop(player, now)
				continue
			end
			one.at = root.Position
			if now - one.from >= LONGEST or one.way and FinalDeadline.stage(one.grade, now - one.from) > 0 then
				loose(one, root, now)
			end
		elseif now >= one.hit then
			if not one.struck then
				local walls
				one.long, walls = bore(one)
				Reach.tell(ID, "Beam", player, one.at, one.hit, one.level, { way = one.face, long = one.long, width = one.grade.width[one.stage], stage = one.stage, stops = one.hit + LASTS, walls = walls })
				CreatureService.Noise("Clatter", one.at, LOUD)
				sweep(one, now)
				one.struck, one.next = true, now + AGAIN
			elseif now >= one.hit + LASTS + AFTER then
				casts[player] = nil
				free(one)
			elseif now >= one.next and now < one.hit + LASTS then
				one.next = now + AGAIN
				sweep(one, now)
			end
		end
	end
end

function FinalDeadline.drop(player: Player, now: number)
	local one = casts[player]
	if one then
		casts[player] = nil
		free(one)
		Reach.tell(ID, "Off", player, one.at, now, one.level)
	end
end

function FinalDeadline.clear()
	for _, one in casts do
		free(one)
	end
	table.clear(casts)
	Blow.clear()
end

return FinalDeadline
