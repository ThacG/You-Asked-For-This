--!strict
-- Going up: a lift comes out of the floor under whoever presses its button, with everybody and everything that stands there on its roof. Up
-- there nothing small can reach them. It stands for some seconds and sinks again. Claws and giants bring it down sooner, and it shakes for a
-- moment before it gives in. Every client moves its own body with the deck, see GearController. Here are the time, the loot that rides along,
-- whoever gets pushed aside, and a wall for the monsters, so that they wait beside it.
local Blow = require(script.Parent.Blow)
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)
local SmashService = require(script.Parent.Parent.Services.SmashService)
local StorageService = require(script.Parent.Parent.Services.StorageService)

local GoingUp = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local HALF = Rules.Lift.Half
local LEAST, SMALL = 6, 0.62 -- studs up, and how much smaller it may be in a narrow place. Less than that is no lift
local HEAD = 6.5 -- what somebody needs over the deck
local OVER = 9.5 -- shelves are lower than this, and it goes through them
local LOUD = 38
local SHAKES = 1.6 -- seconds from the first blow until it gives in

type Lift = {
	player: Player, at: Vector3, face: Vector3, half: number, high: number, begins: number, stops: number, level: number, mark: Part, rect: any,
	riders: { [number]: Vector3 }, out: boolean, walled: boolean, solid: { BasePart }, hit: number?, quick: boolean, down: boolean,
}
local lifts: { Lift } = {}

local function height(one: Lift, now: number): number
	return Rules.lift(now - one.begins, one.high, now - one.stops, one.quick)
end

local function walls(one: Lift, closed: boolean)
	if one.walled ~= closed then
		one.walled = closed
		SmashService.Wall(one.rect, closed)
	end
end

local function unsolid(one: Lift)
	for _, part in one.solid do
		part:Destroy()
	end
	table.clear(one.solid)
end

local function away(i: number)
	local one = table.remove(lifts, i) :: Lift
	walls(one, false)
	unsolid(one)
	one.mark:Destroy()
	for id, off in one.riders do -- nothing stays in the air
		if StorageService.At(id) then
			StorageService.Float(id, one.at + off)
		end
	end
end

-- The middle between the walls round here, and how much room there is from side to side.
local function between(at: Vector3, free: number): (Vector3, number)
	local eye = at + UP * (if free > OVER + 1.5 then OVER else 1.5)
	local middle, room = at, 1
	for _, way in { Vector3.xAxis, Vector3.zAxis } do
		local one, other = Reach.cast(eye, way * 9), Reach.cast(eye, way * -9)
		local a, b = if one then (one.Position - eye).Magnitude else 9, if other then (other.Position - eye).Magnitude else 9
		room = math.min(room, (a + b - 0.4) / 2 / HALF)
		local need = math.min(HALF, (a + b - 0.4) / 2) + 0.2
		middle += way * (if a < need then a - need elseif b < need then need - b else 0)
	end
	return middle, room
end

function GoingUp.use(ask: Reach.Ask): string?
	local grade = ask.grade
	local feet = Reach.ground(ask.root.Position, 14)
	if not feet then
		return "GearFar"
	end
	local at, size = between(feet, Reach.high(feet))
	if size < SMALL then
		return "GearRoom"
	end
	local half = HALF * size
	if not Reach.safe(at, half + 0.5) or CapsuleService.Contains(at + UP * 3) then
		return "GearHome"
	end
	for _, one in lifts do
		if ((one.at - at) * FLAT).Magnitude < one.half + half + 1.5 and math.abs(one.at.Y - at.Y) < 30 then
			return "GearRoom"
		end
	end
	local free = Reach.high(feet)
	local from = math.min(math.max(free - 2, 0), OVER)
	for _, way in { Vector3.new(1, 0, 1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, 1), Vector3.new(-1, 0, -1) } do
		local hit = Reach.cast(at + way * half * 0.8 + UP * from, UP * (60 - from))
		if hit then
			free = math.min(free, hit.Position.Y - at.Y)
		end
	end
	local high = math.min(grade.high, free - HEAD)
	if high < LEAST then
		return "GearRoom"
	end
	local flat = ask.way * FLAT -- square to the building, its open side towards where they look
	local face = if math.abs(flat.X) > math.abs(flat.Z) then Vector3.xAxis * math.sign(flat.X) else Vector3.zAxis * (if flat.Z < 0 then -1 else 1)
	local begins = ask.now + grade.begins
	local mark = Reach.lay("Lift", CFrame.lookAlong(at, face), { From = ask.now, Begins = begins, Until = begins + grade.lasts, High = high, Size = size, By = ask.player.UserId, Level = ask.level })
	local x, z = Floor.map(at)
	table.insert(lifts, {
		player = ask.player, at = at, face = face, half = half, high = high, begins = begins, stops = begins + grade.lasts, level = ask.level, mark = mark,
		rect = { x = x, z = z, w = half * 2, d = half * 2 }, riders = {}, out = false, walled = false, solid = {}, hit = nil, quick = false, down = false,
	})
	Reach.tell("GoingUp", "Cast", ask.player, at, begins, ask.level, { from = ask.now, stops = begins + grade.lasts })
	return nil
end

-- Loot that lies on the deck right now.
local function aboard(one: Lift, level: number)
	for _, item in StorageService.Lying() do
		local off = item.position - one.at
		if math.abs(off.X) < one.half and math.abs(off.Z) < one.half and math.abs(off.Y - level) < 2 and not one.riders[item.id] then
			one.riders[item.id] = off * FLAT
		end
	end
end

local function carry(one: Lift, level: number)
	for id, off in one.riders do
		local at = StorageService.At(id)
		if not at or ((at - one.at - off) * FLAT).Magnitude > 2 then -- picked up, or thrown somewhere else
			one.riders[id] = nil
		else
			StorageService.Float(id, one.at + off + UP * level)
		end
	end
end

-- It comes out: whoever stands on the spot is pushed off it, and light furniture gives way.
local function comes(one: Lift, now: number)
	one.out = true
	local x, z = Floor.map(one.at)
	aboard(one, 0)
	SmashService.Crush(x, z, one.half + 0.5, 2)
	for _, beast in Reach.beasts() do
		local off = beast.at - one.at
		if Blow.solid(beast) and math.max(math.abs(off.X), math.abs(off.Z)) < one.half + 1.2 and math.abs(off.Y) < 8 then
			local out = off * FLAT
			out = if out.Magnitude > 0.3 then out.Unit else -one.face
			Blow.beast(beast, out, one.half + 5 - math.min(one.half, (off * FLAT).Magnitude), one.player, "GoingUp", if beast.prey then 0.6 else 1.2, one.level, now)
		end
	end
	GiantService.Flinch(x, z, one.half, 0.8)
	CreatureService.Noise("Clatter", one.at, LOUD)
	if not Floor.up(one.at + UP * 2) then
		walls(one, true)
	end
end

-- It has arrived: now it is solid for everything, also for what somebody puts down up there.
local function stands(one: Lift)
	local wide = one.half * 2
	for i, row in { { Vector3.new(wide, 0.6, wide), one.high - 0.3 }, { Vector3.new(wide * 0.72, one.high - 1.8, wide * 0.68), (one.high - 1.8) / 2 } } do
		local part = Instance.new("Part")
		part.Name, part.Size = if i == 1 then "LiftFloor" else "LiftCage", row[1] :: Vector3
		part.CFrame = one.mark.CFrame + UP * (row[2] :: number)
		part.Transparency, part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = 1, true, true, false, false, false
		part.Parent = one.mark.Parent
		table.insert(one.solid, part)
	end
end

-- Something large leans on it.
local function struck(one: Lift): boolean
	for _, beast in Reach.beasts() do
		local off = beast.at - one.at
		if beast.power >= 3 and not beast.prey and math.max(math.abs(off.X), math.abs(off.Z)) < one.half + 3.5 and off.Y < one.high then
			return true
		end
	end
	local x, z = Floor.map(one.at)
	return GiantService.Flinch(x, z, one.half, 0.4)
end

-- From here on it sinks. quick: it was knocked over.
local function sinks(one: Lift, now: number, quick: boolean)
	one.stops, one.quick, one.down = now, quick, true
	one.mark:SetAttribute("Until", now)
	one.mark:SetAttribute("Quick", quick or nil)
	aboard(one, one.high)
	unsolid(one)
	Reach.tell("GoingUp", "Down", one.player, one.at, now, one.level, { quick = quick })
end

function GoingUp.step(now: number)
	for i = #lifts, 1, -1 do
		local one = lifts[i]
		if now < one.begins then
			continue
		end
		if not one.out then
			comes(one, now)
		end
		local since = now - one.begins
		if not one.down then
			if since > Rules.Lift.Rise + 0.1 and #one.solid == 0 then
				stands(one)
			end
			if not one.hit and since > Rules.Lift.Rise and struck(one) then
				one.hit = now
				Reach.tell("GoingUp", "Shake", one.player, one.at, now, one.level, { seconds = SHAKES })
			end
			if now >= one.stops then
				sinks(one, now, false)
			elseif one.hit and now >= one.hit + SHAKES then
				sinks(one, now, true)
			end
		end
		if since < Rules.Lift.Rise + 0.6 or one.down then
			carry(one, height(one, now))
		end
		if one.down and now >= one.stops + (if one.quick then Rules.Lift.Falls else Rules.Lift.Sink) + 0.1 then
			away(i)
		end
	end
	Blow.step(now)
end

-- It stays when whoever called it goes down. Only one that is still on its way turns round.
function GoingUp.drop(player: Player, now: number)
	for i = #lifts, 1, -1 do
		local one = lifts[i]
		if one.player == player and now < one.begins then
			away(i)
			Reach.tell("GoingUp", "Off", player, one.at, now, one.level)
		end
	end
end

function GoingUp.clear()
	for i = #lifts, 1, -1 do
		away(i)
	end
	Blow.clear()
end

return GoingUp
