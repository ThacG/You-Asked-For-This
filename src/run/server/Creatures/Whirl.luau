--!strict
-- The tornado. It hunts nobody and only wanders. What it picks up, drops somewhere else: that part is done by CurseService, which asks
-- these rules. Indoors it is small and takes only small things. Hunter runs this, the numbers are in Kinds.Whirl. Pure rules in map space.
local Brain = require(script.Parent.Brain)
local Grid = require(script.Parent.Grid)
local Kinds = require(script.Parent.Kinds)

local Whirl = {}
local CAPSULE = { x = 0, z = 0 }

-- May it take something from here at all? Never from around the capsule.
function Whirl.takes(at: Grid.Point): boolean
	return Brain.away(at, CAPSULE) >= Kinds.Whirl.home
end

-- May the thing to catch land here? Not around the capsule, and never much further from it than it was.
function Whirl.fine(from: Grid.Point, to: Grid.Point): boolean
	return Whirl.takes(to) and Brain.away(to, CAPSULE) <= Brain.away(from, CAPSULE) + Kinds.Whirl.extra
end

-- Where something is put down: one of the places it knows, well away from the capsule and from where it was. fits: a further wish.
function Whirl.spot(rooms: { Grid.Point }, from: Grid.Point, random: any, fits: ((Grid.Point) -> boolean)?): Grid.Point?
	local list = {}
	for _, room in rooms do
		if Whirl.takes(room) and Brain.away(room, from) > Kinds.Whirl.apart and (not fits or fits(room)) then
			table.insert(list, room)
		end
	end
	return if #list > 0 then list[random:NextInteger(1, #list)] else nil
end

function Whirl.think(mind: any, world: any)
	Brain.become(mind, world.now, "Roam")
	if not Brain.arrived(mind) then
		return
	end
	local spot = Whirl.spot(world.rooms, mind, mind.random)
	if spot then
		Brain.follow(mind, Grid.path(world.floor, mind, spot), mind.kind.roam)
	end
end

function Whirl.move(mind: any, _: any, dt: number)
	Brain.move(mind, dt)
end

return Whirl
