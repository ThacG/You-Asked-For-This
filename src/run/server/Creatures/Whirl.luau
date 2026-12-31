--!strict
-- The tornado. It hunts nobody and wanders, straight through whatever breaks. Whom it takes, where they come down and what it breaks on the
-- way: StormService does it and asks these rules. The numbers are in Kinds.Whirl, the way through the air is in Whirling. Pure rules in map space.
local Whirling = require(game:GetService("ReplicatedStorage").Run.Whirling)

local Brain = require(script.Parent.Brain)
local Homeward = require(script.Parent.Parent.Homeward)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Whirl = {}
local OUTDOORS = { Small = { 60, 66 }, Usual = { 66, 78 }, Big = { 78, 90 } } :: { [string]: { number } } -- how high, by the size word

-- How big it is. small: under a roof, where it fills the room and stands out of the hole that it makes.
function Whirl.shape(small: boolean, size: string?, random: any): Whirling.Shape
	local rules, share = Kinds.Whirl, random:NextNumber()
	local range = OUTDOORS[size or "Usual"] or OUTDOORS.Usual
	if small then
		return { high = 30 + 8 * share, base = 6, top = 22 + 4 * share, pull = rules.pullIn, core = rules.coreIn, small = true }
	end
	return { high = math.floor(range[1] + (range[2] - range[1]) * share), base = 9 + 2 * share, top = 37 + 6 * share, pull = rules.pull, core = rules.core, small = false }
end

-- May it take something from here at all? Never from around the capsule.
function Whirl.takes(at: Grid.Point): boolean
	return Homeward.away(at) >= Kinds.Whirl.home
end

-- May this land here? Not around the capsule, and never much further from it than it was.
function Whirl.fine(from: Grid.Point, to: Grid.Point): boolean
	return Whirl.takes(to) and Homeward.away(to) <= Homeward.away(from) + Kinds.Whirl.extra
end

-- Where it comes down: ground it could have walked to from where it was taken, so never behind a locked door, in a rock or off the map.
-- Without such a spot nothing is taken. floor: where whatever flies can stand.
function Whirl.land(floor: Grid.Floor, from: Grid.Point, random: any, small: boolean): Grid.Point?
	local throws = if small then Kinds.Whirl.throwsIn else Kinds.Whirl.throws
	local start = Grid.nearest(floor, from.x, from.z)
	if not start or Brain.away(Grid.at(floor, start), from) > 3.5 then -- it stands in a wall, and the nearest floor may be in another room
		return nil
	end
	local list, storey = {}, Grid.Storey(from.z)
	for _, id in Grid.search(floor, from, throws[2] * 1.5).reached do
		local at = Grid.at(floor, id)
		local far = Brain.away(at, from)
		if far >= throws[1] and far <= throws[2] and Grid.Storey(at.z) == storey and Whirl.fine(from, at) then
			table.insert(list, at)
		end
	end
	return if #list > 0 then list[random:NextInteger(1, #list)] else nil
end

-- What a landing costs. hurts: after the depth has had its say. It never takes the last of anybody.
function Whirl.hurt(health: number, hurts: number): number
	return math.clamp(math.min(hurts, Kinds.Whirl.most, health - Kinds.Whirl.least), 0, Kinds.Whirl.most)
end

-- What it breaks next on its way, or nothing: a little at a time, so the server keeps up. rips: what it did last, kept by StormService.
export type Rips = { next: number, turn: number, [string]: any }
local ORDER = { "Walls", "Things", "Roof" }
local STRIDE = { Walls = 4, Things = 3, Roof = 8 } :: { [string]: number } -- not twice in the same place
function Whirl.rip(rips: Rips, at: Grid.Point, now: number): string?
	if now < rips.next or not Whirl.takes(at) then
		return nil
	end
	for _ = 1, #ORDER do
		local what = ORDER[rips.turn % #ORDER + 1]
		rips.turn += 1
		local was = rips[what]
		if not was or Brain.away(was, at) >= STRIDE[what] then
			rips[what], rips.next = { x = at.x, z = at.z }, now + Kinds.Whirl.rips
			return what
		end
	end
	return nil
end

-- Can it go straight from a to b? Through a wall yes, through solid rock or off the map no, and never past the capsule.
-- bare: the map with nothing but its walls and what never breaks.
function Whirl.straight(bare: Grid.Floor, a: Grid.Point, b: Grid.Point): boolean
	local dx, dz = b.x - a.x, b.z - a.z
	local far = math.sqrt(dx * dx + dz * dz)
	if Grid.Storey(a.z) ~= Grid.Storey(b.z) then
		return false
	end
	local solid = 0
	for i = 0, math.ceil(far) do
		local t = i / math.max(far, 1)
		local x, z = a.x + dx * math.min(t, 1), a.z + dz * math.min(t, 1)
		solid = if Grid.open(bare, x, z) then 0 else solid + 1
		if solid > 4 or Homeward.away({ x = x, z = z }) < Kinds.Whirl.keeps then
			return false
		end
	end
	return true
end

local function clear(mind: any, way: { Grid.Point }): boolean
	local last = mind
	for _, point in way do
		local dx, dz = point.x - last.x, point.z - last.z
		local long = dx * dx + dz * dz
		local t = if long > 0 then math.clamp(-(last.x * dx + last.z * dz) / long, 0, 1) else 0
		if Grid.Storey(point.z) == Grid.Storey(last.z) and Homeward.away({ x = last.x + dx * t, z = last.z + dz * t }) < Kinds.Whirl.keeps then
			return false
		end
		last = point
	end
	return true
end

function Whirl.think(mind: any, world: any)
	if mind.lands and world.now < mind.lands then -- it is only announced
		Brain.stop(mind)
		Brain.become(mind, world.now, "Gone")
		return
	end
	Brain.become(mind, world.now, "Roam")
	if not Brain.arrived(mind) then
		return
	end
	for try = 1, 3 do
		local spot = world.rooms[mind.random:NextInteger(1, math.max(1, #world.rooms))]
		if not spot or Homeward.away(spot) < Kinds.Whirl.keeps or Brain.away(spot, mind) < 20 then
			continue
		end
		if mind.bare and Whirl.straight(mind.bare, mind, spot) then
			Brain.follow(mind, { { x = spot.x, z = spot.z } }, mind.kind.roam)
			return
		end
		local way = try == 3 and Grid.path(world.floor, mind, spot, { { x = 0, z = 0, near = Kinds.Whirl.keeps + 15 } })
		if way and clear(mind, way) then
			Brain.follow(mind, way, mind.kind.roam)
			return
		end
	end
end

function Whirl.move(mind: any, _: any, dt: number)
	if mind.mode ~= "Gone" then
		Brain.move(mind, dt)
	end
end

return Whirl
