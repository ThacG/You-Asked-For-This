--!strict
-- A magnet that means business. It hums for a second, then everything loose in the room comes flying to whoever holds it up, along the same
-- curves that iron filings show. Robots and suits of armour are dragged along on their heels and lie dizzy at the feet of whoever called
-- them. Those who only carry iron come half the way. Things behind a wall stay, and nothing ever lands where nobody could fetch it.
local Blow = require(script.Parent.Blow)
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local Furniture = require(game:GetService("ReplicatedStorage").Run.Furniture)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local GlueBottle = require(script.Parent.GlueBottle)
local Pulling = require(game:GetService("ReplicatedStorage").Run.Pulling)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)
local SmashService = require(script.Parent.Parent.Services.SmashService)
local StorageService = require(script.Parent.Parent.Services.StorageService)

local CompanyMagnet = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local LOUD = 85
local MOST, LOOSE = 24, 8 -- pieces of loot and pieces of furniture for one pull
local OVER = 9 -- what has a shelf in its way comes over the top
local LEVEL = 14 -- so far above and below it is felt
local STOPS = 7 -- studs from the magnet where those are let go that were dragged
local DRAGS = 1.1 -- seconds
local HEAVY = 0.5 -- the share of the way that a piece for two comes
local CALLS = 18 -- colleagues wear helmets
local LASTS = 1.9 -- seconds from the pull until it is switched off

type Cast = { player: Player, from: number, hit: number, grade: any, level: number, done: boolean }
type Toss = { id: number, from: Vector3, to: Vector3, side: Vector3, high: number, at: number, ends: number }
type Drag = { beast: any, root: BasePart, way: Vector3, left: number, pace: number, last: number }
local casts: { Cast } = {}
local tosses: { Toss } = {}
local drags: { Drag } = {}

local function rootOf(player: Player): BasePart?
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

function CompanyMagnet.use(ask: Reach.Ask): string?
	local hit = ask.now + ask.grade.begins
	table.insert(casts, { player = ask.player, from = ask.now, hit = hit, grade = ask.grade, level = ask.level, done = false })
	Reach.tell("CompanyMagnet", "Cast", ask.player, ask.root.Position, hit, ask.level, { from = ask.now, radius = ask.grade.radius, stops = hit + LASTS })
	return nil
end

-- Is it in the same room? Straight, or over the top of what stands between.
local function shared(at: Vector3, middle: Vector3): boolean
	local eye, over = at + UP, UP * math.min(OVER, math.max(0, Reach.high(at) - 1.5))
	return Reach.clear(eye, middle) or (Reach.clear(eye, at + over) and Reach.clear(at + over, middle + over) and Reach.clear(middle + over, middle))
end

local function loot(one: Cast, middle: Vector3, feet: Vector3, now: number): { any }
	local near = {}
	for _, item in StorageService.Lying() do
		local far = ((item.position - feet) * FLAT).Magnitude
		if far > 4 and far <= one.grade.radius and math.abs(item.position.Y - feet.Y) < LEVEL and not StorageService.Weight(item.id) and not GlueBottle.sticks(item.position) then
			table.insert(near, { item = item, far = far })
		end
	end
	table.sort(near, function(a, b)
		return a.far < b.far
	end)
	local told = {}
	for i, row in near do
		if #told >= MOST then
			break
		end
		local item = row.item
		if not shared(item.position, middle) then
			continue
		end
		local foot = item.position - UP * (StorageService.High(item.id) / 2)
		local to: Vector3?
		if item.heavy then -- along the floor, and only a part of the way
			local way = (feet - foot) * FLAT
			to = Reach.ground(foot + way * HEAVY + UP * 3, 8)
			if to and not Reach.clear(foot + UP, to + UP) then
				to = nil
			end
		else
			to = Rules.ring(feet, #told, function(spot)
				local ground = Reach.ground(spot + UP * 2, 6)
				return if ground and Reach.clear(middle, ground + UP * 1.2) and not CapsuleService.Contains(ground + UP) then ground else nil
			end)
		end
		if not to or not Reach.home(to) then
			continue
		end
		local way = (to - foot) * FLAT
		local side = UP:Cross(if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis) * (if i % 2 == 0 then 1 else -1)
		local wait, takes = row.far / one.grade.radius * 0.5, 0.45 + row.far / one.grade.radius * 0.4
		local high = if item.heavy then 0.4 elseif Reach.clear(item.position + UP, middle) then 1.5 + row.far * 0.12 else OVER
		local toss: Toss = { id = item.id, from = foot, to = to, side = side * (if item.heavy then 0 else row.far * 0.22), high = high, at = now + wait, ends = now + wait + takes }
		table.insert(tosses, toss)
		table.insert(told, { from = foot, to = to, side = toss.side, high = high, at = toss.at, ends = toss.ends })
	end
	return told
end

local function pull(one: Cast, root: BasePart, now: number)
	local middle = root.Position
	local feet = Reach.ground(middle, 12) or middle - UP * 3
	Reach.tell("CompanyMagnet", "Pull", one.player, feet, now, one.level, { radius = one.grade.radius, loot = loot(one, middle, feet, now), stops = now + LASTS })
	for _, beast in Reach.beasts() do
		local way = (feet - beast.at) * FLAT
		local share = Pulling.iron(beast.beast.name or beast.beast.model.Name)
		local far = way.Magnitude
		if share > 0 and far <= one.grade.radius and math.abs(beast.at.Y - feet.Y) < LEVEL and Blow.solid(beast) and shared(beast.at, middle) then
			local go = math.max(0, far - STOPS) * share * (if beast.power >= 3 then 0.35 else 1)
			local lies = if beast.prey then 1.2 else one.grade.daze * (if share < 1 then 0.5 else 1)
			if go > 0.5 and not GlueBottle.sticks(beast.at) then
				table.insert(drags, { beast = beast.beast, root = root, way = way.Unit, left = go, pace = go / DRAGS, last = now })
			end
			Reach.stun(beast, one.player, "CompanyMagnet", DRAGS + lies)
			Reach.tell("CompanyMagnet", "Drag", one.player, beast.at, now, one.level, { body = beast.beast.model, way = way.Unit, far = go, takes = DRAGS, lies = lies, all = share >= 1 })
		end
	end
	for _, mate in Reach.mates(one.player, now) do -- helmets are made of steel
		local way = (feet - mate.at) * FLAT
		if way.Magnitude > 5 and way.Magnitude <= CALLS and math.abs(mate.at.Y - feet.Y) < 8 and Reach.clear(mate.at, middle) then
			Reach.tell("CompanyMagnet", "Bounce", one.player, mate.at, now, one.level, { who = mate.player.UserId, push = UP * 24 + way.Unit * (8 + way.Magnitude * 1.1) })
		end
	end
	local x, z = Floor.map(feet)
	local broken = 0
	for _, thing in SmashService.Near(x, z, one.grade.radius * 0.6) do
		local row = Furniture.List[thing.kind]
		if broken < LOOSE and row and row.made == "Metal" and (thing.class == "Light" or Pulling.Armour[thing.kind]) then
			broken += 1
			SmashService.Knock(thing.index, x - thing.x, z - thing.z, one.player)
		end
	end
	GiantService.Flinch(x, z, one.grade.radius * 0.5, 0.8)
	CreatureService.Noise("Clatter", feet, LOUD)
end

function CompanyMagnet.step(now: number)
	for i = #casts, 1, -1 do
		local one = casts[i]
		if now >= one.hit then
			table.remove(casts, i)
			local root = rootOf(one.player)
			if root then
				pull(one, root, now)
			end
		end
	end
	for i = #drags, 1, -1 do
		local one = drags[i]
		local go = math.min(one.left, one.pace * math.clamp(now - one.last, 0, 0.25))
		one.last, one.left = now, one.left - go
		local model = one.beast.model :: Model
		if model.Parent then
			local at = model:GetPivot().Position
			local x, z = Floor.map(at)
			local toX, toZ = Floor.map(at + one.way)
			while go > 0.01 do -- a stud at a time, so that nobody ends up in a wall
				local much = math.min(1, go)
				CreatureService.Drift(one.beast, (toX - x) * much, (toZ - z) * much)
				go -= much
			end
		end
		if one.left <= 0.01 or not model.Parent then
			table.remove(drags, i)
		end
	end
	for i = #tosses, 1, -1 do
		local one = tosses[i]
		if not StorageService.At(one.id) then -- somebody caught it on the way
			table.remove(tosses, i)
		elseif now >= one.at then
			local t = math.clamp((now - one.at) / (one.ends - one.at), 0, 1)
			StorageService.Float(one.id, Rules.pulled(one.from, one.to, one.side, one.high, t))
			if t >= 1 then
				table.remove(tosses, i)
			end
		end
	end
end

-- Whoever goes down before it pulls lets go of it. What is in the air still arrives.
function CompanyMagnet.drop(player: Player, now: number)
	for i = #casts, 1, -1 do
		if casts[i].player == player then
			local root = rootOf(player)
			Reach.tell("CompanyMagnet", "Off", player, if root then root.Position else Vector3.zero, now, casts[i].level)
			table.remove(casts, i)
		end
	end
end

function CompanyMagnet.clear()
	for _, one in tosses do
		if StorageService.At(one.id) then
			StorageService.Float(one.id, one.to)
		end
	end
	table.clear(tosses)
	table.clear(casts)
	table.clear(drags)
end

return CompanyMagnet
