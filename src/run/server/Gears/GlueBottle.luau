--!strict
-- A puddle of office glue where you look. Whatever walks in with feet on the ground stands still: a small monster for long, a large one and
-- the target shortly, people for a moment and without any harm. Each of them only once, until it has been out of the glue for a while, so
-- nobody is held for ever. Giants carry the puddle away on a sole. Never at the capsule.
local Body = require(script.Parent.Parent.Body)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)

local GlueBottle = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local LOUD = 30 -- how far the slap is heard. Whoever comes to look steps in
local CREEPS = 0.7 -- seconds until the puddle is as wide as it gets, from half of it
local DRY = 3 -- this long out of the glue, and it holds them again
local STEP = 1.2 -- how much the floor may rise or fall under it
local GONE = { Air = true, Gone = true, Vanish = true, Smoke = true, Pile = true, Melted = true } :: { [string]: boolean } -- no feet on the ground

type Puddle = { player: Player, at: Vector3, lands: number, stops: number, radius: number, grade: any, level: number, part: Part, met: { [any]: number }, wet: boolean }
local puddles: { Puddle } = {}
local stuck: { [Player]: { till: number, humanoid: Humanoid, puddle: Puddle } } = {}

local function free(player: Player)
	local one = stuck[player]
	if one then
		stuck[player] = nil
		Body.free(one.humanoid, "Bottle")
		player:SetAttribute("Stuck", nil)
	end
end

local function away(i: number)
	local one = table.remove(puddles, i) :: Puddle
	one.part:Destroy()
	for player, held in stuck do
		if held.puddle == one then
			free(player)
		end
	end
end

-- As wide as the floor allows: it does not hang over an edge. What stands in its way it simply runs against.
local function room(at: Vector3, radius: number): number
	for _, share in { 1, 0.8, 0.6 } do
		local far, whole = radius * share * 0.9, true
		for i = 0, 7 do
			local turn = i * math.pi / 4
			local to = at + Vector3.new(math.sin(turn), 0, math.cos(turn)) * far
			if Reach.clear(at + UP * 2, to + UP * 2) then
				local floor = Reach.ground(to + UP * 2, 2 + STEP + far * 0.6)
				whole = whole and floor ~= nil
			end
		end
		if whole then
			return radius * share
		end
	end
	return 0
end

function GlueBottle.use(ask: Reach.Ask): string?
	local grade = ask.grade
	local at = Reach.spot(ask.from, ask.way, grade.range)
	if not at then
		return "GearFar"
	elseif not Reach.safe(at, grade.radius) then
		return "GearHome"
	end
	local radius = room(at, grade.radius)
	if radius == 0 then
		return "GearEdge"
	end
	local lands, hit = ask.now + grade.lands, Reach.cast(at + UP, UP * -2)
	local normal = if hit then hit.Normal else UP
	local part = Reach.lay("Glue", CFrame.new(at), { Lands = lands, Until = lands + grade.lasts, Radius = radius, By = ask.player.UserId, Normal = normal })
	table.insert(puddles, { player = ask.player, at = at, lands = lands, stops = lands + grade.lasts, radius = radius, grade = grade, level = ask.level, part = part, met = {}, wet = false })
	Reach.tell("GlueBottle", "Cast", ask.player, at, lands, ask.level, { from = ask.now, radius = radius, normal = normal })
	return nil
end

-- In this puddle, at this moment? feet: where they touch the ground.
local function inside(one: Puddle, feet: Vector3, now: number, low: number, high: number): boolean
	local way = feet - one.at
	local wide = one.radius * math.min(1, 0.5 + 0.5 * (now - one.lands) / CREEPS)
	return (way * FLAT).Magnitude <= wide and way.Y > low and way.Y < high and Reach.clear(one.at + UP * 1.5, Vector3.new(feet.X, one.at.Y + 1.5, feet.Z))
end

-- Is it new to this puddle? It stays known as long as it stands in there, and for a while after.
local function new(one: Puddle, who: any, now: number): boolean
	local known = one.met[who]
	one.met[who] = math.max(known or 0, now + DRY)
	return not known or known < now
end

local function walks(mind: any): boolean
	local kind = mind.kind
	return not GONE[mind.mode] and not mind.lockedAway and (mind.over or 0) <= 1 and not (kind and (kind.walls or kind.under or kind.own == "Whirl"))
end

local function catch(one: Puddle, now: number, beasts: { any })
	for _, beast in beasts do
		if walks(beast.beast.mind) and inside(one, beast.at, now, -3, 9) and new(one, beast.beast, now) then
			local seconds = if beast.prey then math.min(one.grade.hold, 2) elseif beast.power >= 3 then one.grade.hold * 0.4 else one.grade.hold
			seconds = math.min(seconds, math.max(0.5, one.stops - now))
			one.met[beast.beast] = now + seconds + DRY
			CreatureService.Stick(beast.beast, seconds)
			Reach.tell("GlueBottle", "Hold", one.player, one.at, now, one.level, { body = beast.beast.model, stops = now + seconds, radius = one.radius })
		end
	end
	if Reach.Left and Reach.Left(now) < Rules.Late then -- nobody misses the capsule because of glue
		return
	end
	for _, mate in Reach.mates(nil, now) do -- whoever threw it, too
		local humanoid = Body.humanoid(mate.player)
		if humanoid and humanoid.FloorMaterial ~= Enum.Material.Air and inside(one, mate.at - UP * 3, now, -2, 2) and new(one, mate.player, now) and not stuck[mate.player] then
			local till = math.min(now + one.grade.mate, one.stops)
			one.met[mate.player] = till + DRY
			stuck[mate.player] = { till = till, humanoid = humanoid, puddle = one }
			Body.hold(humanoid, "Bottle")
			mate.player:SetAttribute("Stuck", till)
			Reach.tell("GlueBottle", "Hold", one.player, one.at, now, one.level, { who = mate.player.UserId, stops = till, radius = one.radius })
		end
	end
end

function GlueBottle.step(now: number)
	for player, one in stuck do
		if now >= one.till or not Body.root(player) or Rules.held(player, now) then -- a staple pulls them out of it
			free(player)
		end
	end
	local beasts = if #puddles > 0 then Reach.beasts() else {}
	for i = #puddles, 1, -1 do
		local one = puddles[i]
		if now >= one.stops then
			away(i)
		elseif now >= one.lands then
			if not one.wet then
				one.wet = true
				CreatureService.Noise("Clatter", one.at, LOUD)
			end
			local x, z = Floor.map(one.at)
			if GiantService.Flinch(x, z, one.radius * 0.8, 0.6) then
				Reach.tell("GlueBottle", "Giant", one.player, one.at, now, one.level, { radius = one.radius })
				away(i)
			else
				catch(one, now, beasts)
			end
		end
	end
end

-- Does something lie in the glue here? Then no wind moves it.
function GlueBottle.sticks(at: Vector3): boolean
	for _, one in puddles do
		if one.wet and ((at - one.at) * FLAT).Magnitude < one.radius and math.abs(at.Y - one.at.Y) < 4 then
			return true
		end
	end
	return false
end

-- Whoever goes down gets free. What they have poured out stays, only a blob that still flies goes with them.
function GlueBottle.drop(player: Player, now: number)
	free(player)
	for i = #puddles, 1, -1 do
		if puddles[i].player == player and now < puddles[i].lands then
			Reach.tell("GlueBottle", "Off", player, puddles[i].at, now, puddles[i].level)
			away(i)
		end
	end
end

function GlueBottle.clear()
	for i = #puddles, 1, -1 do
		away(i)
	end
	for player in stuck do
		free(player)
	end
end

return GlueBottle
