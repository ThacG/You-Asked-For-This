--!strict
-- Two trade places: whoever presses, and the colleague, the monster or the target they look at. Between the press and the swap lie a few
-- tenths of a second in which everybody can see it coming. Then everything is checked once more, and if it does not fit any more, nobody
-- moves and the ability is ready again at once. Nobody lands in a wall, where there is no way home, or at the door with a monster.
-- Giants are houses, and what lives below the floor or on walls has no place that a person could stand on.
local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local Grid = require(script.Parent.Parent.Creatures.Grid)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)

local SwapShift = {}

local UP = Vector3.yAxis
local HIPS = 3
local DEEP = 14 -- somebody in the air comes down as far as this
local MORE = 12 -- studs they may have got further apart since the press
local NEAR = 4 -- a monster may stand this far beside the exact spot when it is too wide for it
local LOUD = 30
local GONE = { Air = true, Gone = true, Vanish = true, Smoke = true, Pile = true, Melted = true } :: { [string]: boolean } -- no body to take along

type Cast = { player: Player, mate: Player?, beast: any?, hit: number, grade: any, level: number }
type Plan = { mine: Vector3, theirs: Vector3, x: number, z: number } -- the feet of both, and where the monster goes on the map
local casts: { Cast } = {}

local function standing(root: BasePart): Vector3?
	return Reach.ground(root.Position, DEEP)
end

-- How high the middle of this body is over its feet.
local function tall(player: Player, root: BasePart): number
	local humanoid = Body.humanoid(player)
	local hip = humanoid and humanoid.HipHeight or 0
	return if hip > 0.5 then hip + root.Size.Y / 2 else HIPS
end

local function movable(beast: any): boolean
	local mind = beast.mind
	local kind = mind.kind
	return not GONE[mind.mode] and not mind.lockedAway and (mind.over or 0) <= 1 and not (type(kind) == "table" and (kind.walls or kind.under or kind.own == "Whirl"))
end

-- Can these two trade places right now? Gives how, or why not.
local function fits(player: Player, mate: Player?, beast: any?, now: number, reach: number): (Plan?, string?)
	local root = Body.root(player)
	local mine = root and standing(root)
	if not root or not mine then
		return nil, "GearRoom"
	end
	if mate then
		local other = Body.root(mate)
		local theirs = other and Reach.able(mate, now) and standing(other)
		if not other or not theirs or (other.Position - root.Position).Magnitude > reach then
			return nil, "GearFar"
		elseif not Reach.free(theirs + UP * HIPS) or not Reach.free(mine + UP * HIPS) or not Reach.home(theirs) or not Reach.home(mine) then
			return nil, "GearRoom"
		end
		-- Nobody is taken away from the way home
		local door = CapsuleService.Threshold.Position
		local before, after = (theirs - door).Magnitude, (mine - door).Magnitude
		if after > before + 2 and (before < 25 or (Reach.Left and Reach.Left(now) < Rules.Late)) then
			return nil, "GearHome"
		end
		return { mine = mine, theirs = theirs, x = 0, z = 0 }, nil
	end
	local one = beast :: any
	if not one.model.Parent or not movable(one) then
		return nil, "GearFar"
	end
	local at = one.model:GetPivot().Position
	local theirs = Reach.ground(at + UP, DEEP)
	if (at - root.Position).Magnitude > reach then
		return nil, "GearFar"
	elseif not theirs or not Reach.free(theirs + UP * HIPS) or not Reach.home(theirs) then
		return nil, "GearRoom"
	elseif not Reach.safe(mine, 2) then
		return nil, "GearHome"
	end
	-- Its own floor knows how wide it is
	local x, z = Floor.map(mine)
	local id = Grid.nearest(one.world.floor, x, z)
	local spot = if id then Grid.at(one.world.floor, id) else nil
	if not spot or (spot.x - x) ^ 2 + (spot.z - z) ^ 2 > NEAR ^ 2 then
		return nil, "GearRoom"
	end
	return { mine = mine, theirs = theirs, x = spot.x, z = spot.z }, nil
end

function SwapShift.use(ask: Reach.Ask): string?
	local grade, list = ask.grade, {} :: { any }
	for _, one in Reach.mates(ask.player, ask.now) do
		table.insert(list, { at = one.at, mate = one.player })
	end
	for _, one in Reach.beasts() do
		if movable(one.beast) then
			table.insert(list, { at = one.at, beast = one.beast })
		end
	end
	local one = Rules.pick(list, ask.from, ask.way, grade.range, 3, function(what)
		return Reach.clear(ask.from, what.at + UP * 0.5)
	end)
	if not one then
		return "GearFar"
	end
	local plan, why = fits(ask.player, one.mate, one.beast, ask.now, grade.range + 3)
	if not plan then
		return why
	end
	local hit = ask.now + grade.begins
	table.insert(casts, { player = ask.player, mate = one.mate, beast = one.beast, hit = hit, grade = grade, level = ask.level })
	Reach.tell("SwapShift", "Cast", ask.player, plan.mine, hit, ask.level, { from = ask.now, to = plan.theirs, who = one.mate and one.mate.UserId, body = one.beast and one.beast.model })
	return nil
end

local function put(player: Player, feet: Vector3)
	local root, character = Body.root(player), player.Character
	if root and character then
		local high = tall(player, root)
		Body.unseat(character)
		character:PivotTo(CFrame.new(feet + UP * high) * root.CFrame.Rotation)
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

local function fails(one: Cast, now: number, back: boolean)
	local root = Body.root(one.player)
	if back and Reach.Again then
		Reach.Again(one.player, "SwapShift")
	end
	Reach.tell("SwapShift", "Off", one.player, if root then root.Position else Vector3.zero, now, one.level, { who = one.mate and one.mate.UserId, body = one.beast and one.beast.model })
end

local function trade(one: Cast, now: number)
	local plan = if Reach.able(one.player, now) then (fits(one.player, one.mate, one.beast, now, one.grade.range + MORE)) else nil
	if not plan then
		fails(one, now, true)
		return
	end
	put(one.player, plan.theirs)
	if one.mate then
		put(one.mate, plan.mine)
	elseif one.beast == CreatureService.Prey() then
		CreatureService.Move(plan.x, plan.z)
	else
		CreatureService.Dunk(one.beast, plan.x, plan.z, if one.beast.mind.big then one.grade.daze / 2 else one.grade.daze)
	end
	Reach.tell("SwapShift", "Swap", one.player, plan.mine, now, one.level, { to = plan.theirs, who = one.mate and one.mate.UserId, body = one.beast and one.beast.model })
	CreatureService.Noise("Clatter", plan.mine, LOUD)
	CreatureService.Noise("Clatter", plan.theirs, LOUD)
end

function SwapShift.step(now: number)
	for i = #casts, 1, -1 do
		local one = casts[i]
		if one and now >= one.hit then
			table.remove(casts, i)
			trade(one, now)
		end
	end
end

-- Whoever goes down or leaves swaps with nobody any more, and nobody with them.
function SwapShift.drop(player: Player, now: number)
	for i = #casts, 1, -1 do
		local one = casts[i]
		if one.player == player or one.mate == player then
			table.remove(casts, i)
			fails(one, now, one.player ~= player)
		end
	end
end

function SwapShift.clear()
	table.clear(casts)
end

return SwapShift
