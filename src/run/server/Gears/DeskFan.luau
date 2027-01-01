--!strict
-- A desk fan that stands where you put it and blows the way you look. Light loot slides over clear ground, never into a wall and never to
-- where nobody could fetch it. Small monsters are pushed away, middle ones get on slowly, large ones only squint, and kick it over when they
-- are there. People feel it only while they are in the air: their own screen moves them, see GearController. A giant's foot ends it.
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local GlueBottle = require(script.Parent.GlueBottle)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)
local StorageService = require(script.Parent.Parent.Services.StorageService)

local DeskFan = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local LOUD, HUM = 26, 4 -- how far it is heard, and every how many seconds
local KICK = 4 -- a large one this close kicks it over
local SLIDES = 0.8 -- loot against small monsters
local MOST = 12 -- pieces of loot on the move for each fan
local STEP = 1.2 -- how much the floor may rise or fall from one look to the next
local TOLD = 0.4 -- seconds between two words about the same monster
local GONE = { Air = true, Gone = true, Vanish = true, Smoke = true, Pile = true, Melted = true } :: { [string]: boolean } -- no body to push

type Fan = {
	player: Player, at: Vector3, face: Vector3, begins: number, stops: number, last: number, grade: any, level: number, part: Part, hums: number,
	slides: { [number]: { safe: number, done: boolean } }, told: { [any]: number },
}
local fans: { Fan } = {}

local function away(i: number)
	(table.remove(fans, i) :: Fan).part:Destroy()
end

function DeskFan.use(ask: Reach.Ask): string?
	local grade, flat = ask.grade, ask.way * FLAT
	local at = Reach.spot(ask.from, ask.way, grade.range)
	if not at or flat.Magnitude < 0.02 then
		return "GearFar"
	elseif not Reach.safe(at, 2) then
		return "GearHome"
	end
	local face = flat.Unit
	if not Reach.clear(ask.from, at + UP * 2) or not Reach.clear(at + UP * 2, at + UP * 2 + face * 7) then
		return "GearWind"
	end
	local begins = ask.now + grade.begins
	local stops = begins + grade.lasts
	local part = Reach.lay("Fan", CFrame.lookAlong(at, face), { From = ask.now, Begins = begins, Until = stops, Long = grade.long, Wide = grade.wide, Push = grade.push, By = ask.player.UserId })
	table.insert(fans, { player = ask.player, at = at, face = face, begins = begins, stops = stops, last = begins, grade = grade, level = ask.level, part = part, hums = begins, slides = {}, told = {} })
	Reach.tell("DeskFan", "Cast", ask.player, at, begins, ask.level, { from = ask.now, stops = stops, face = face, long = grade.long, wide = grade.wide })
	return nil
end

-- How hard it blows here, 0 to 1, and whether nothing is in the way.
local function felt(one: Fan, at: Vector3): number
	local share = Rules.blown(one.at, one.face, one.grade.long, one.grade.wide, at)
	return if share > 0 and Reach.clear(one.at + UP * 2, at + UP * math.max(0, one.at.Y + 1.5 - at.Y)) then share else 0
end

-- What the wind does to one monster or the target: 1 pushed, 0.5 slowly, 0 it only squints. nil: it has nothing to push.
local function gives(beast: any): number?
	local mind = beast.beast.mind
	local kind = mind.kind
	if GONE[mind.mode] or mind.lockedAway or (mind.over or 0) > 1 or (type(kind) == "table" and (kind.walls or kind.under or kind.own == "Whirl")) then
		return nil
	elseif beast.power >= 3 or (mind.pinned or 0) > CreatureService.Clock() then -- what stands in glue leans, too
		return 0
	end
	return if beast.prey or beast.power > 1 then 0.5 else 1
end

-- The same way in the map, where monsters walk.
local function drift(one: Fan, at: Vector3, far: number): (number, number)
	local x, z = Floor.map(at)
	local toX, toZ = Floor.map(at + one.face * far)
	return toX - x, toZ - z
end

local function beasts(one: Fan, list: { any }, now: number, dt: number): boolean
	for _, beast in list do
		local near = (beast.at - one.at) * FLAT
		if beast.power >= 3 and not beast.prey and near.Magnitude < KICK and math.abs(beast.at.Y - one.at.Y) < 8 and not GONE[beast.beast.mind.mode] then
			local way = if near.Magnitude > 0.2 then -near.Unit else one.face
			Reach.tell("DeskFan", "Over", one.player, one.at, now, one.level, { way = way, face = one.face })
			return true
		end
		local share = felt(one, beast.at)
		local much = if share > 0 then gives(beast) else nil
		if much then
			if much > 0 then
				CreatureService.Drift(beast.beast, drift(one, beast.at, one.grade.push * share * much * dt))
			end
			if now >= (one.told[beast.beast] or 0) then
				one.told[beast.beast] = now + TOLD
				Reach.tell("DeskFan", "Push", one.player, beast.at, now, one.level, { body = beast.beast.model, face = one.face, much = share * (0.4 + 0.6 * much) })
			end
		end
	end
	return false
end

local function loot(one: Fan, lying: { any }, dt: number)
	local moving = 0
	for _, item in lying do
		local row = one.slides[item.id]
		if moving >= MOST then
			return
		elseif item.heavy or (row and row.done) or StorageService.Weight(item.id) or GlueBottle.sticks(item.position) then
			continue
		end
		local share = felt(one, item.position)
		if share <= 0 then
			continue
		end
		moving += 1
		row = row or { safe = 0, done = false }
		one.slides[item.id] = row
		local foot = item.position - UP * (StorageService.High(item.id) / 2)
		local go = one.grade.push * SLIDES * share * dt
		local to = Reach.ground(foot + one.face * go + UP * 2, 2 + STEP)
		if not to or math.abs(to.Y - foot.Y) > STEP or not Reach.clear(foot + UP * 0.8, to + UP * 0.8 + one.face * 0.8) or CapsuleService.Contains(to + UP) then
			continue -- there it lies for now, in front of whatever is in its way
		end
		row.safe -= go
		if row.safe <= 0 then -- every few studs: can somebody still come and get it?
			row.safe, row.done = 3, not Reach.home(to)
			if row.done then
				continue
			end
		end
		StorageService.Float(item.id, to)
	end
end

function DeskFan.step(now: number)
	local list = if #fans > 0 then Reach.beasts() else {}
	for i = #fans, 1, -1 do
		local one = fans[i]
		local x, z = Floor.map(one.at)
		if now >= one.stops then
			away(i)
		elseif now >= one.begins then
			local dt = math.clamp(now - one.last, 0, 0.25)
			one.last = now
			if now >= one.hums then
				one.hums = now + HUM
				CreatureService.Noise("Clatter", one.at, LOUD)
			end
			if GiantService.Flinch(x, z, 1.5, 0.4) then -- a plug under the sole
				Reach.tell("DeskFan", "Flat", one.player, one.at, now, one.level, { face = one.face })
				away(i)
			elseif beasts(one, list, now, dt) then
				away(i)
			else
				loot(one, StorageService.Lying(), dt)
			end
		end
	end
end

-- It stays when whoever put it there goes down. Only one that has not begun yet goes with them.
function DeskFan.drop(player: Player, now: number)
	for i = #fans, 1, -1 do
		if fans[i].player == player and now < fans[i].begins then
			Reach.tell("DeskFan", "Off", player, fans[i].at, now, fans[i].level)
			away(i)
		end
	end
end

function DeskFan.clear()
	for i = #fans, 1, -1 do
		away(i)
	end
end

return DeskFan
