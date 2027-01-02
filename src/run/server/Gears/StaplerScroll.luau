--!strict
-- The forbidden stapler scroll. It unrolls round the feet of whoever slaps it down, and a moment later staples as large as doors rain from
-- above. Each monster near by is nailed to the floor by its shadow. It is not hurt and sees everything, it just does not get away. Large
-- ones tear themselves off sooner, giants only lose their step. Staples never come down on people, loot or the capsule.
local Blow = require(script.Parent.Blow)
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local Reach = require(script.Parent.Reach)
local SmashService = require(script.Parent.Parent.Services.SmashService)
local StorageService = require(script.Parent.Parent.Services.StorageService)

local StaplerScroll = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local LOUD = 90
local LEVEL = 12 -- so far above and below it holds somebody
local LEAD = 0.3 -- seconds a shadow is pulled long before the staple is there
local LARGE, GIANT, PREY = 0.5, 2, 3 -- the share of the time for large ones, and seconds for giants and for the target
local SHADOW = 6 -- studs from the feet to the staple
local PEOPLE, LOOT, APART = 5, 2.5, 4.5 -- no staple so close to somebody, to a piece of loot, and to another one
local BREAKS = 6 -- light furniture that may be hit

type Spot = { at: Vector3, turn: number, late: number, size: number }
type Nail = { beast: any, one: any, at: number, seconds: number }
type Cast = { player: Player, at: Vector3, hit: number, grade: any, level: number, spots: { Spot }, nailed: boolean, loud: boolean, broken: number, left: { Spot } }
local casts: { Cast } = {}
local nails: { Nail } = {}

-- Where staples come down that hold nobody: free floor in the same room, and nobody there.
local function rain(at: Vector3, radius: number, count: number): { Spot }
	local list: { Spot } = {}
	local people, lying = Reach.mates(nil, workspace:GetServerTimeNow()), StorageService.Lying()
	local random = Random.new()
	for try = 1, count * 5 do
		if #list >= count then
			break
		end
		local turn, far = try * 2.39996 + random:NextNumber(-0.3, 0.3), radius * math.sqrt(random:NextNumber(0.10, 0.95))
		local to = at + Vector3.new(math.sin(turn), 0, math.cos(turn)) * far
		if not Reach.clear(at + UP * 4, to + UP * 4) then
			continue
		end
		local foot = Reach.ground(to + UP * 4, 8)
		local free = foot ~= nil and math.abs(foot.Y - at.Y) < 3 and not CapsuleService.Contains(foot + UP) and Reach.high(foot) > 7
		for _, mate in people do
			free = free and ((mate.at - to) * FLAT).Magnitude > PEOPLE
		end
		for _, item in lying do
			free = free and ((item.position - to) * FLAT).Magnitude > LOOT
		end
		for _, other in list do
			free = free and ((other.at - to) * FLAT).Magnitude > APART
		end
		if free then
			table.insert(list, { at = foot :: Vector3, turn = random:NextNumber(0, 3.14), late = #list * 1.1 / count + random:NextNumber(0, 0.12), size = random:NextNumber(0.75, 1.15) })
		end
	end
	return list
end

function StaplerScroll.use(ask: Reach.Ask): string?
	local at = Reach.ground(ask.root.Position, 8)
	if not at then
		return "GearEdge"
	end
	local hit = ask.now + ask.grade.begins
	local spots = rain(at, ask.grade.radius, ask.grade.staples)
	table.insert(casts, { player = ask.player, at = at, hit = hit, grade = ask.grade, level = ask.level, spots = spots, nailed = false, loud = false, broken = 0, left = table.clone(spots) })
	Reach.tell("StaplerScroll", "Cast", ask.player, at, hit, ask.level, { from = ask.now, radius = ask.grade.radius, spots = spots })
	return nil
end

-- Its shadow falls away from the scroll, or wherever else there is floor for it.
local function falls(beast: any, middle: Vector3, feet: Vector3): Vector3
	local way = (beast.at - middle) * FLAT
	way = if way.Magnitude > 0.5 then way.Unit else Vector3.zAxis
	for _, turn in { 0, 50, -50, 100, -100, 180 } do
		local to = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(way)
		local foot = Reach.ground(feet + to * SHADOW + UP * 3, 6)
		if foot and math.abs(foot.Y - feet.Y) < 1.2 and Reach.clear(feet + UP * 2, feet + to * (SHADOW + 1) + UP * 2) then
			return to
		end
	end
	return way
end

local function nail(one: Cast, now: number)
	local count = 0
	for _, beast in Reach.beasts() do
		local feet = Reach.ground(beast.at, 16)
		if feet and ((beast.at - one.at) * FLAT).Magnitude <= one.grade.radius and math.abs(feet.Y - one.at.Y) < LEVEL and Blow.solid(beast) and Reach.clear(one.at + UP * 4, feet + UP * 4) then
			count += 1
			local large = beast.power >= 3
			local seconds = if beast.prey then math.min(PREY, one.grade.hold) elseif large then one.grade.hold * LARGE else one.grade.hold
			local at = one.hit + math.min(count - 1, 5) * 0.07
			table.insert(nails, { beast = beast.beast, one = one, at = at, seconds = seconds })
			Reach.tell("StaplerScroll", "Nail", one.player, feet, at, one.level, { body = beast.beast.model, from = now, way = falls(beast, one.at, feet), far = SHADOW, stops = at + seconds, large = large })
		end
	end
end

function StaplerScroll.step(now: number)
	for i = #casts, 1, -1 do
		local one = casts[i]
		if not one.nailed and now >= one.hit - LEAD then
			one.nailed = true
			nail(one, now)
		end
		for k = #one.left, 1, -1 do -- what stood just there
			local spot = one.left[k]
			if now >= one.hit + spot.late then
				table.remove(one.left, k)
				local x, z = Floor.map(spot.at)
				for _, thing in SmashService.Near(x, z, 2.2) do
					if one.broken < BREAKS and thing.class == "Light" then
						one.broken += 1
						local turn = Vector3.new(thing.x - x, 0, thing.z - z)
						SmashService.Knock(thing.index, if turn.Magnitude > 0.1 then turn.X else 1, turn.Z, one.player)
					end
				end
			end
		end
		if now >= one.hit and not one.loud then
			one.loud = true
			local x, z = Floor.map(one.at)
			GiantService.Flinch(x, z, one.grade.radius, GIANT)
			CreatureService.Noise("Clatter", one.at, LOUD)
		end
		if now >= one.hit and #one.left == 0 then
			table.remove(casts, i)
		end
	end
	for i = #nails, 1, -1 do
		local one = nails[i]
		if now >= one.at then
			table.remove(nails, i)
			CreatureService.Stick(one.beast, one.seconds)
		end
	end
end

-- Whoever goes down before the ink is dry: nothing comes.
function StaplerScroll.drop(player: Player, now: number)
	for i = #casts, 1, -1 do
		local one = casts[i]
		if one.player == player and now < one.hit - LEAD then
			Reach.tell("StaplerScroll", "Off", player, one.at, now, one.level)
			table.remove(casts, i)
		end
	end
end

function StaplerScroll.clear()
	table.clear(casts)
	table.clear(nails)
end

return StaplerScroll
