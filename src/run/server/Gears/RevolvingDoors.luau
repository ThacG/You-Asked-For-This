--!strict
-- Two doors for two walls. One stands where somebody looks, the other in the nearest wall beside them, and whoever walks into the one comes out
-- of the other. Small monsters too, only those are dizzy for a moment, and whatever is chasing somebody runs after them through the door.
-- Large ones do not fit in. A giant's sole ends both. Nobody ever comes out at the capsule or where there is no way home, and nobody is moved
-- who does not walk in. A new pair takes the place of the one somebody had before.
local Body = require(script.Parent.Parent.Body)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Reach = require(script.Parent.Reach)
local Sight = require(game:GetService("ReplicatedStorage").Run.GearSight)

local RevolvingDoors = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local INSIDE = 3 -- this close to its middle somebody is in the door
local OUT = Sight.Doors.Out
local HIPS, HIGH = 3, 9
local AGAIN = 1.2 -- seconds until the same one can go through again
local PATIENCE = 5 -- seconds in which a monster tries to get to the door behind somebody
local NEAR = 4 -- a monster may come out this far beside the spot when it is too wide for it
local LOUD = 26
local GONE = { Air = true, Gone = true, Vanish = true, Smoke = true, Pile = true, Melted = true } :: { [string]: boolean }

type Door = { at: Vector3, face: Vector3 }
type Pair = { player: Player, doors: { Door }, begins: number, stops: number, last: number, grade: any, level: number, mark: Part, went: { [any]: number }, after: { [any]: { door: number, till: number } } }
local pairs_: { Pair } = {}

local function way(door: Door): Vector3 -- the feet of whoever comes out
	return door.at + door.face * OUT
end

local function shut(one: Pair, now: number, flat: boolean)
	local i = table.find(pairs_, one)
	if i then
		table.remove(pairs_, i)
		one.mark:Destroy()
		Reach.tell("RevolvingDoors", "Off", one.player, one.doors[1].at, now, one.level, { to = one.doors[2].at, flat = flat })
	end
end

function RevolvingDoors.use(ask: Reach.Ask): string?
	local grade = ask.grade
	local first, second, why = Reach.doors(ask.root.Position, ask.way, grade.range)
	if why or not first or not second then
		return why or "GearFar"
	end
	for _, door in { first, second } do
		if not Reach.safe(door.at, grade.radius) or not Reach.safe(way(door), 1) then
			return "GearHome"
		end
		local feet = Reach.ground(way(door) + UP * 1.5, 3)
		if not feet or not Reach.free(feet + UP * HIPS) or not Reach.home(feet) or not Reach.roomy(door.at + door.face * 1.9, 2.6, HIGH) then
			return "GearRoom"
		end
		for _, other in pairs_ do
			for _, there in if other.player == ask.player then {} else other.doors do
				if (there.at - door.at).Magnitude < 2 * grade.radius + 1 then
					return "GearRoom"
				end
			end
		end
	end
	for _, other in table.clone(pairs_) do
		if other.player == ask.player then
			shut(other, ask.now, false)
		end
	end
	local begins = ask.now + grade.begins
	local stops = begins + grade.lasts
	local mark = Reach.lay("Doors", CFrame.lookAlong(first.at, first.face), { From = ask.now, Begins = begins, Until = stops, To = second.at, Turn = second.face, By = ask.player.UserId, Level = ask.level })
	table.insert(pairs_, { player = ask.player, doors = { first, second }, begins = begins, stops = stops, last = begins, grade = grade, level = ask.level, mark = mark, went = {}, after = {} })
	Reach.tell("RevolvingDoors", "Cast", ask.player, first.at, begins, ask.level, { from = ask.now, stops = stops, face = first.face, to = second.at, turn = second.face })
	return nil
end

local function inside(door: Door, feet: Vector3, more: number): boolean
	return ((feet - door.at) * FLAT).Magnitude <= INSIDE + more and math.abs(feet.Y - door.at.Y) < 5
end

local function tell(one: Pair, i: number, now: number, more: { [string]: any })
	more.to, more.face, more.turn = one.doors[3 - i].at, one.doors[i].face, one.doors[3 - i].face
	Reach.tell("RevolvingDoors", "Through", one.player, one.doors[i].at, now, one.level, more)
	CreatureService.Noise("Clatter", one.doors[3 - i].at, LOUD)
end

local function person(one: Pair, i: number, mate: any, now: number): boolean
	local door = one.doors[3 - i]
	local character, humanoid = mate.player.Character, Body.humanoid(mate.player)
	local feet = Reach.ground(way(door) + UP * 1.5, 3)
	if not character or not humanoid or not feet or not Reach.free(feet + UP * HIPS) then
		return false -- something has fallen in front of it
	end
	local high = if (humanoid.HipHeight or 0) > 0.5 then humanoid.HipHeight + mate.root.Size.Y / 2 else HIPS
	character:PivotTo(CFrame.lookAlong(feet + UP * high, door.face))
	mate.root.AssemblyLinearVelocity = Vector3.zero
	local push = if Reach.clear(feet + UP * HIPS, feet + UP * HIPS + door.face * 6) then door.face * 18 + UP * 12 else nil
	tell(one, i, now, { who = mate.player.UserId, stands = feet + UP * high, push = push })
	return true
end

-- Would it fit in at all?
local function small(beast: any): boolean
	local mind = beast.beast.mind
	local kind = mind.kind
	return beast.power < 3 and not GONE[mind.mode] and not mind.lockedAway and not mind.haul and (mind.over or 0) <= 1 and not beast.beast.model:GetAttribute("Driver")
		and not (type(kind) == "table" and (kind.walls or kind.under or kind.own == "Whirl" or kind.lies))
end

local function monster(one: Pair, i: number, beast: any, now: number): boolean
	local x, z = Floor.map(way(one.doors[3 - i]))
	local floor = beast.beast.world.floor
	local id = Grid.nearest(floor, x, z)
	local spot = if id then Grid.at(floor, id) else nil
	if not spot or (spot.x - x) ^ 2 + (spot.z - z) ^ 2 > NEAR ^ 2 then
		return false
	end
	if beast.prey then
		CreatureService.Move(spot.x, spot.z)
	else
		CreatureService.Dunk(beast.beast, spot.x, spot.z, one.grade.daze)
	end
	tell(one, i, now, { body = beast.beast.model })
	return true
end

local function turn(one: Pair, now: number, dt: number)
	local beasts = Reach.beasts()
	for _, mate in Reach.mates(nil, now) do
		for i, door in one.doors do
			if now >= (one.went[mate.player] or 0) and inside(door, mate.at - UP * HIPS, 0) and person(one, i, mate, now) then
				one.went[mate.player] = now + AGAIN
				for _, beast in beasts do -- whoever was after them comes along
					if not beast.prey and beast.beast.mind.mode == "Chase" and small(beast) and (beast.at - door.at).Magnitude <= one.grade.after then
						one.after[beast.beast] = { door = i, till = now + PATIENCE }
					end
				end
				break
			end
		end
	end
	for _, beast in beasts do
		if now < (one.went[beast.beast] or 0) or not small(beast) then
			continue
		end
		local hunt = one.after[beast.beast]
		if hunt then
			local door = one.doors[hunt.door]
			local x, z = Floor.map(door.at + door.face * 3)
			if now >= hunt.till or CreatureService.Call(beast.beast, x, z, 2, dt) == nil then
				one.after[beast.beast] = nil
			end
		end
		for i, door in one.doors do
			if inside(door, beast.at - UP * HIPS, 1.5) and monster(one, i, beast, now) then
				one.went[beast.beast], one.after[beast.beast] = now + AGAIN + one.grade.daze, nil
				break
			end
		end
	end
end

function RevolvingDoors.step(now: number)
	for _, one in table.clone(pairs_) do
		if now >= one.stops then
			shut(one, now, false)
		elseif now >= one.begins then
			local trod = false
			for _, door in one.doors do
				local x, z = Floor.map(door.at)
				trod = trod or GiantService.Flinch(x, z, 3, 0.4)
			end
			if trod then
				shut(one, now, true)
			else
				local dt = math.clamp(now - one.last, 0, 0.25)
				one.last = now
				turn(one, now, dt)
			end
		end
	end
end

-- They stay when whoever put them there goes down. Only a pair that does not turn yet goes with them.
function RevolvingDoors.drop(player: Player, now: number)
	for _, one in table.clone(pairs_) do
		if one.player == player and now < one.begins then
			shut(one, now, false)
		end
	end
end

function RevolvingDoors.clear()
	for _, one in pairs_ do
		one.mark:Destroy()
	end
	table.clear(pairs_)
end

return RevolvingDoors
