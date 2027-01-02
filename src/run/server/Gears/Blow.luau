--!strict
-- A blow that throws things: monsters, the target and loose loot fly for a moment and then lie there. Shared by Personal space and Firm
-- handshake. Nobody ends up in a wall, and loot only lands where somebody can still fetch it.
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GlueBottle = require(script.Parent.GlueBottle)
local Reach = require(script.Parent.Reach)
local StorageService = require(script.Parent.Parent.Services.StorageService)

local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)

local Blow = {}

local UP = Vector3.yAxis
local FLIES = 0.6 -- seconds in the air
local LOOT = 14 -- pieces of loot that fly from one blow
local DOOR = 16 -- studs: nobody is thrown any closer to the capsule than this
local GONE = { Air = true, Gone = true, Vanish = true, Smoke = true, Pile = true, Melted = true } :: { [string]: boolean }

type Flight = { beast: any, way: Vector3, left: number, pace: number, last: number }
type Toss = { id: number, from: Vector3, to: Vector3, high: number, at: number }
local flights: { Flight } = {}
local tosses: { Toss } = {}

-- Can this one be thrown at all? Not what is under the floor, in a wall or has no body right now.
function Blow.solid(beast: any): boolean
	local mind = beast.beast.mind
	local kind = mind.kind
	return not (GONE[mind.mode] or mind.lockedAway or (type(kind) == "table" and (kind.under or kind.walls or kind.own == "Whirl")))
end

-- Throws one of them this far. Large ones only slide a third of it, and lie for a shorter time, see Reach.stun. more: for the screens.
function Blow.beast(beast: any, way: Vector3, far: number, by: Player, kind: string, seconds: number, level: number, now: number, more: { [string]: any }?)
	local go = if beast.power >= 3 then far * 0.35 else far
	if not GlueBottle.sticks(beast.at) then
		table.insert(flights, { beast = beast.beast, way = way, left = go, pace = go / FLIES, last = now })
	end
	Reach.stun(beast, by, kind, seconds + FLIES)
	local event: { [string]: any } = { body = beast.beast.model, way = way, far = go, heavy = beast.power >= 3, flies = FLIES, lies = seconds }
	for key, value in more or {} do
		event[key] = value
	end
	Reach.tell(kind, "Fly", by, beast.at, now, level, event)
end

-- A sideways shove becomes a hop when the door is about to shut.
function Blow.mate(kind: string, by: Player, mate: { player: Player, at: Vector3 }, way: Vector3, level: number, now: number)
	local left = Reach.Left
	local hop = (left and left(now) <= Rules.Late) or not Reach.safe(mate.at + way * 6, 0)
	Reach.tell(kind, "Bounce", by, mate.at, now, level, { who = mate.player.UserId, push = UP * 32 + (if hop then Vector3.zero else way * 36) })
end

-- The farthest spot this way where loot can land, a stud off the wall.
local function lands(from: Vector3, way: Vector3, far: number): Vector3?
	local eye = from + UP * 1.2
	local hit = Reach.cast(eye, way * (far + 1))
	local free = if hit then math.max(0, (hit.Position - eye):Dot(way) - 1.5) else far
	while free > 2 do
		local foot = Reach.ground(from + way * free + UP * 2, 14)
		if foot and Reach.home(foot) and not CapsuleService.Contains(foot + UP) then
			return foot
		end
		free -= 4
	end
	return nil
end

-- Throws loose loot. way: which way and how far for something that lies here, or nil when it stays.
function Blow.loot(now: number, way: (Vector3) -> (Vector3?, number))
	local count = 0
	for _, item in StorageService.Lying() do
		if count >= LOOT then
			return
		elseif item.heavy or StorageService.Weight(item.id) or GlueBottle.sticks(item.position) then
			continue
		end
		local dir, far = way(item.position)
		local foot = item.position - UP * (StorageService.High(item.id) / 2)
		local to = if dir then lands(foot, dir, far) else nil
		if to then
			count += 1
			table.insert(tosses, { id = item.id, from = foot, to = to, high = 2 + far * 0.14, at = now })
		end
	end
end

function Blow.step(now: number)
	for i = #flights, 1, -1 do
		local one = flights[i]
		local go = math.min(one.left, one.pace * math.clamp(now - one.last, 0, 0.25))
		one.last, one.left = now, one.left - go
		local model = one.beast.model :: Model
		if model.Parent then
			local at = model:GetPivot().Position
			local x, z = Floor.map(at)
			local toX, toZ = Floor.map(at + one.way)
			while go > 0.01 do -- a stud at a time, so that nobody ends up in a wall
				local much = math.min(1, go)
				local nextX, nextZ = x + (toX - x) * much, z + (toZ - z) * much
				if nextX * nextX + nextZ * nextZ < math.min(DOOR ^ 2, x * x + z * z) then
					one.left = 0
					break
				end
				toX, toZ, x, z = toX + nextX - x, toZ + nextZ - z, nextX, nextZ
				CreatureService.Drift(one.beast, (toX - x) * much, (toZ - z) * much)
				go -= much
			end
		end
		if one.left <= 0.01 or not model.Parent then
			table.remove(flights, i)
		end
	end
	for i = #tosses, 1, -1 do
		local one = tosses[i]
		local t = math.clamp((now - one.at) / (FLIES + 0.15), 0, 1)
		if not StorageService.At(one.id) then -- somebody caught it
			table.remove(tosses, i)
			continue
		end
		StorageService.Float(one.id, one.from:Lerp(one.to, t) + UP * one.high * 4 * t * (1 - t))
		if t >= 1 then
			table.remove(tosses, i)
		end
	end
end

-- What is in the air comes down where it was going.
function Blow.clear()
	for _, one in tosses do
		if StorageService.At(one.id) then
			StorageService.Float(one.id, one.to)
		end
	end
	table.clear(tosses)
	table.clear(flights)
end

return Blow
