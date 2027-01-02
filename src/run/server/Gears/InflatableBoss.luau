--!strict
-- The boss, made of rubber. He blows himself up where you look, and whatever hunts and hears him leaves what it was doing, comes over and
-- tells him what it thinks. Nobody is hunted by it meanwhile. Every one of them makes him fuller, so the more there are the sooner he bursts.
-- The bang pushes, it hurts nobody: small monsters fly and stumble, large ones lose their step, people sail through the air.
-- Giants do not talk to rubber. Their foot ends him, as the letter opener, a stamp, and the bang of another boss do.
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local Reach = require(script.Parent.Reach)
local SmashService = require(script.Parent.Parent.Services.SmashService)

local InflatableBoss = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local SIZES = { { high = 15, wide = 6 }, { high = 11, wide = 4.4 }, { high = 8, wide = 3.2 } } -- as large as the room allows. wide: from his middle
local LOUD, BANG = 34, 60
local FULL = 1.2 -- seconds in which everybody can see that it is over soon. Nothing makes that shorter but something sharp
local SOONER, LEAST = 0.5, 3 -- seconds that each of them takes away, and how long he stands there at least
local AWAY = 6 -- studs between his skin and whoever talks to him
local MOST = 6 -- who have room around him
local TELL = 0.9 -- seconds between two words about the same monster
-- What it does may be left at once. Whoever sleeps, flies, digs, or has somebody in its arms or its belly does not hear him
local FREE = { Roam = true, Wander = true, Chase = true, Follow = true, Investigate = true, Search = true, Listen = true, Notice = true, Stalk = true, Track = true, March = true, Creep = true, Lure = true, Leave = true } :: { [string]: boolean }

type Boss = {
	player: Player, at: Vector3, begins: number, burst: number, grade: any, level: number, part: Part, high: number, wide: number, last: number, hums: number,
	crowd: { [any]: { from: number, told: number, there: boolean } }, count: number,
}
local bosses: { Boss } = {}

local function away(i: number)
	(table.remove(bosses, i) :: Boss).part:Destroy()
end

function InflatableBoss.use(ask: Reach.Ask): string?
	local grade = ask.grade
	local at = Reach.spot(ask.from, ask.way, grade.range)
	if not at or not Reach.clear(ask.from, at + UP * 2) then
		return "GearFar"
	elseif not Reach.safe(at, 4) then
		return "GearHome"
	end
	local size: { high: number, wide: number }? = nil
	for _, one in SIZES do
		if Reach.high(at) >= one.high and Reach.roomy(at, one.wide, one.high) then
			size = one
			break
		end
	end
	if not size then
		return "GearRoom"
	end
	for _, other in bosses do
		if (other.at - at).Magnitude < other.wide + size.wide + 2 then
			return "GearRoom"
		end
	end
	local flat = (ask.from - at) * FLAT
	local face = if flat.Magnitude > 0.1 then flat.Unit else Vector3.zAxis -- he looks at whoever called him
	local begins = ask.now + grade.begins
	local burst = begins + grade.lasts
	local part = Reach.lay("Boss", CFrame.lookAlong(at, face), { From = ask.now, Begins = begins, Until = burst, High = size.high, By = ask.player.UserId, Level = ask.level })
	table.insert(bosses, { player = ask.player, at = at, begins = begins, burst = burst, grade = grade, level = ask.level, part = part, high = size.high, wide = size.wide, last = begins, hums = begins, crowd = {}, count = 0 })
	Reach.tell("InflatableBoss", "Cast", ask.player, at, begins, ask.level, { from = ask.now, stops = burst, face = face, high = size.high })
	return nil
end

-- Would this one come over?
local function hears(one: Boss, beast: any): boolean
	local mind = beast.beast.mind
	local kind = mind.kind
	return not beast.prey and FREE[mind.mode or "Roam"] == true and not mind.haul and not mind.full and (mind.over or 0) <= 1
		and not beast.beast.model:GetAttribute("Driver") -- a colleague plays it and may laugh about him
		and not (type(kind) == "table" and (kind.walls or kind.under or kind.own == "Whirl" or kind.lies))
		and (beast.at - one.at).Magnitude <= one.grade.hears and math.abs(beast.at.Y - one.at.Y) < 12
end

local function listen(one: Boss, list: { any }, taken: { [any]: boolean }, now: number, dt: number)
	local x, z = Floor.map(one.at)
	for _, beast in list do
		local row = one.crowd[beast.beast]
		if taken[beast.beast] or not (row or (one.count < MOST and hears(one, beast))) then
			continue
		end
		if not row then
			row = { from = now, told = 0, there = false }
			one.crowd[beast.beast] = row
			one.count += 1
		end
		local patience = if beast.power >= 3 then one.grade.lasts / 2 else math.huge -- the large ones have said all they have to say sooner
		if row.from == -math.huge or now - row.from > patience or not FREE[beast.beast.mind.mode or "Roam"] then
			continue
		end
		local there = CreatureService.Call(beast.beast, x, z, one.wide + AWAY, dt)
		if there == nil then -- no way to him
			row.from = -math.huge
			return -- looking everywhere for a way in vain is the longest of all, so the next one looks in the next step
		end
		taken[beast.beast] = true
		if there and not row.there then
			row.there = true
			local soonest = math.max(now + FULL, one.begins + LEAST)
			one.burst = math.max(math.min(one.burst, soonest), one.burst - SOONER)
			one.part:SetAttribute("Until", one.burst)
		end
		if there and now >= row.told then
			row.told = now + TELL
			Reach.tell("InflatableBoss", "Argue", one.player, one.at, now, one.level, { body = beast.beast.model })
		end
	end
end

local function bang(one: Boss, now: number, flat: boolean?)
	local push = one.grade.push
	for _, beast in Reach.beasts() do
		local go = (beast.at - one.at) * FLAT
		local far = go.Magnitude
		local kind = beast.beast.mind.kind
		if far <= push + 2 and math.abs(beast.at.Y - one.at.Y) < one.high and not (type(kind) == "table" and kind.under) then
			local way, share = if far > 0.5 then go.Unit else Vector3.zAxis, 1 - 0.5 * far / push
			if beast.power < 3 then
				local x, z = Floor.map(beast.at)
				local toX, toZ = Floor.map(beast.at + way)
				for _ = 1, math.ceil(12 * share * (if beast.prey then 0.6 else 1)) do -- a step at a time, so that nobody ends up in a wall
					CreatureService.Drift(beast.beast, toX - x, toZ - z)
				end
			end
			Reach.stun(beast, one.player, "Boss", if beast.prey then 1 else one.grade.daze)
		end
	end
	for _, mate in Reach.mates(nil, now) do -- whoever put him there, too
		local go = (mate.at - one.at) * FLAT
		if go.Magnitude <= push and math.abs(mate.at.Y - one.at.Y) < one.high then
			local way = if go.Magnitude > 0.5 then go.Unit else Vector3.zAxis
			if not Reach.safe(mate.at, 0) then
				way = Vector3.zero -- only up, and not away from the door
			end
			local share = 1 - 0.5 * go.Magnitude / push
			Reach.tell("InflatableBoss", "Bounce", one.player, mate.at, now, one.level, { who = mate.player.UserId, push = UP * (26 + 22 * share) + way * 34 * share })
		end
	end
	local x, z = Floor.map(one.at)
	SmashService.Crush(x, z, one.wide + 2)
	CreatureService.Noise("Clatter", one.at, BANG)
	Reach.tell("InflatableBoss", "Bang", one.player, one.at, now, one.level, { high = one.high, flat = flat == true, wide = push })
end

-- Something sharp or heavy came down here.
function InflatableBoss.prick(at: Vector3, radius: number, now: number, flat: boolean?)
	for i = #bosses, 1, -1 do
		local one = bosses[i]
		if one and ((one.at - at) * FLAT).Magnitude <= radius + one.wide and math.abs(one.at.Y - at.Y) < one.high then
			away(i) -- first, or two of them would burst each other for ever
			if now >= one.begins then
				bang(one, now, flat)
				InflatableBoss.prick(one.at, one.grade.push / 2, now)
			else
				Reach.tell("InflatableBoss", "Off", one.player, one.at, now, one.level)
			end
			return InflatableBoss.prick(at, radius, now, flat)
		end
	end
end

function InflatableBoss.step(now: number)
	if #bosses == 0 then
		return
	end
	local list, taken = Reach.beasts(), {}
	for _, one in table.clone(bosses) do
		if now < one.begins or not table.find(bosses, one) then
			continue
		end
		local x, z = Floor.map(one.at)
		if now >= one.burst then
			InflatableBoss.prick(one.at, 0, now)
		elseif GiantService.Flinch(x, z, one.wide, 0.4) then
			InflatableBoss.prick(one.at, 0, now, true)
		else
			local dt = math.clamp(now - one.last, 0, 0.25)
			one.last = now
			if now >= one.hums then
				one.hums = now + 2
				CreatureService.Noise("Clatter", one.at, LOUD)
			end
			listen(one, list, taken, now, dt)
		end
	end
end

-- He stays when whoever put him there goes down. Only one that is still flat goes with them.
function InflatableBoss.drop(player: Player, now: number)
	for i = #bosses, 1, -1 do
		if bosses[i].player == player and now < bosses[i].begins then
			Reach.tell("InflatableBoss", "Off", player, bosses[i].at, now, bosses[i].level)
			away(i)
		end
	end
end

function InflatableBoss.clear()
	for i = #bosses, 1, -1 do
		away(i)
	end
end

return InflatableBoss
