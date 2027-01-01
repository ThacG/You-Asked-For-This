--!strict
-- The hungry plant. Its pot stands in one spot and never moves. What moves is the rest: vines grow out of it, through furniture and walls,
-- until they lie in the whole map, and there is a flower on every other piece. Flowers see: whoever walks by one gets grabbed by the vine
-- underneath, dangles for a moment and is thrown away. The head in the pot snaps at whoever comes too close, and now and then a vine
-- squeezes a house until nothing is left of it. Flowers need light. Somebody who sneaks up can close one with their own hands, and where
-- it is dark they all sleep, except for those that a torch shines on. Three closed at once, and the whole plant nods off.
-- Nobody can bump into a vine, so it never blocks a way. In a building the pot stands outside, and the vines come in through the wall.
-- Pure rules in map space, see HugeHands.Flytrap. Modes: Seed (it only grows), Awake, Droop (asleep). Grabs, bites and growing go on
-- side by side, so they are no modes.
local Common = require(script.Parent.Common)
local Huge = require(game:GetService("ReplicatedStorage").Run.Huge)

local Flytrap = {}

Flytrap.Clocks = { "growAt", "snapAt", "squeezeAt" }
Flytrap.Far = 70 -- the pot is this far from the capsule
Flytrap.Most = 46 -- pieces of vine
Flytrap.Grow = { 2.4, 3.6 } -- seconds between two pieces
Flytrap.Long = { 16, 25 } -- how long a piece is
Flytrap.Apart = 13 -- no closer to each other than this
Flytrap.See = 19 -- how far a flower sees
Flytrap.Sure = { Walk = 0.8, Sneak = 2.8, Still = 2.4 } -- seconds until it is sure
Flytrap.Led = 0.35 -- how far ahead of somebody it grabs, in seconds
Flytrap.Rest = 9 -- seconds a flower looks at nothing after a grab
Flytrap.Pace = 4.2 -- seconds between two grabs anywhere
Flytrap.Dangle = 5 -- seconds somebody hangs there
Flytrap.Kicks = 5 -- jumps until they are free
Flytrap.Throw = { 16, 34 }
Flytrap.Hurts = { Sprout = 12, Snatch = 12, Snap = 34, Squeeze = 30 }
Flytrap.Reach, Flytrap.Chew = 28, 3.6 -- how far from its pot the head comes, and seconds between two bites
Flytrap.Late = 15
Flytrap.Beam = 24 -- a torch wakes a flower from this far

export type Vine = { id: number, x: number, z: number, fromX: number, fromZ: number, up: number?, flower: boolean, asleep: number, rest: number, sure: { [any]: number }, holds: any, holdsTill: number, open: boolean, leaves: number }
export type Mind = {
	x: number, z: number, yaw: number, mode: string, since: number, until_: number, strikes: { any }, tosses: { any }, random: any, field: Common.Field,
	vines: { Vine }, count: number, growAt: number, snapAt: number, squeezeAt: number, grabAt: number, flinchAt: number, droops: number, closed: number, side: Common.Side?, at: number, noise: Common.Point?, heardAt: number, look: number, ate: number,
}

local function add(mind: Mind, x: number, z: number, from: Common.Point, up: number?, flower: boolean, now: number): Vine
	mind.count += 1
	local new: Vine = { id = mind.count, x = x, z = z, fromX = from.x, fromZ = from.z, up = up, flower = flower, asleep = 0, rest = now + 3, sure = {}, holds = nil, holdsTill = 0, open = false, leaves = 0 }
	table.insert(mind.vines, new)
	return new
end

local function root(mind: Mind, at: Common.Point)
	mind.x, mind.z = at.x, at.z
	mind.yaw = mind.random:NextNumber(0, math.pi * 2)
end

function Flytrap.new(field: Common.Field, seed: number, wait: number, avoid: { Common.Point }?): Mind
	local random = Random.new(seed * 17 + 1)
	local mind: Mind = {
		x = 0, z = field.far * 0.5, yaw = 0, mode = "Seed", since = 0, until_ = wait, strikes = {}, tosses = {}, random = random, field = field,
		vines = {}, count = 0, growAt = wait, snapAt = wait + 8, squeezeAt = wait + random:NextNumber(50, 80), grabAt = 0, flinchAt = 0, droops = 0, closed = 0, side = nil, at = 0, noise = nil, heardAt = 0, look = 0, ate = 0,
	}
	if field.open then
		local spots = Common.spots(field, 8, Flytrap.Far, avoid)
		local middle = { x = (field.left + field.right) / 2, z = field.far * 0.55 }
		local best, bestScore = middle, math.huge
		for _, spot in spots do -- from the middle it gets everywhere
			local score = Common.far(spot, middle) + random:NextNumber(0, 50)
			if score < bestScore then
				best, bestScore = spot, score
			end
		end
		root(mind, best)
	elseif #field.sides > 0 then
		local side = field.sides[random:NextInteger(1, #field.sides)]
		mind.side = side
		mind.x, mind.z = side.x + side.outX * 11, side.z + side.outZ * 11
		mind.yaw = math.atan2(-side.outX, -side.outZ)
	end
	return mind
end

-- It comes in the middle of a contract: not where somebody stands.
function Flytrap.apart(mind: Mind, crew: { Common.Point })
	if mind.field.open then
		local spot = Common.lonely(Common.spots(mind.field, 8, Flytrap.Far), crew)
		if spot then
			root(mind, spot)
		end
	elseif #mind.field.sides > 1 then -- through another wall than the first one
		local best, most = mind.side, -1
		for _, side in mind.field.sides do
			local near = math.huge
			for _, one in crew do
				near = math.min(near, Common.far(one, side))
			end
			if near > most then
				best, most = side, near
			end
		end
		local side = best :: Common.Side
		mind.side = side
		mind.x, mind.z = side.x + side.outX * 11, side.z + side.outZ * 11
		mind.yaw = math.atan2(-side.outX, -side.outZ)
	end
end

local function become(mind: Mind, now: number, mode: string)
	mind.mode, mind.since = mode, now
end

-- Where a vine can lie: anywhere somebody could walk to, away from the capsule and not in rock.
local function fits(mind: Mind, x: number, z: number): boolean
	return Common.clear(x, z, 10) and Common.inside(mind.field, x, z, 4) and Common.stand(mind.field, x, z) and not Common.firm(mind.field, x, z, 2)
end

-- The next piece: at the end of whichever one leads to where nothing of it lies yet, and rather towards a noise.
local function grow(mind: Mind, world: Common.World): boolean
	local now, random = world.now, mind.random
	if #mind.vines == 0 then
		local side = mind.side
		if side then -- through the wall first
			local x, z = side.x - side.outX * 5, side.z - side.outZ * 5
			table.insert(mind.strikes, { kind = "Lean", x = side.x, z = side.z, radius = 7, lands = now + 2, hurts = Flytrap.Hurts.Squeeze, why = "Sprouted" })
			add(mind, x, z, mind, nil, true, now + 2)
			return true
		end
	end
	local busy = {}
	for _, vine in mind.vines do
		local cell = Common.cell(mind.field, vine.x, vine.z)
		busy[cell] = (busy[cell] or 0) + 1
	end
	local best, bestScore = nil :: any, -math.huge
	for _ = 1, 70 do
		local from: any = if #mind.vines == 0 or (not mind.side and random:NextNumber() < 0.08) then mind else mind.vines[random:NextInteger(1, #mind.vines)]
		if from.leaves and from.leaves >= 3 then
			continue
		end
		local turn, long = random:NextNumber(0, math.pi * 2), random:NextNumber(Flytrap.Long[1], Flytrap.Long[2])
		local x, z = math.round((from.x + math.sin(turn) * long) / 2) * 2, math.round((from.z + math.cos(turn) * long) / 2) * 2
		if not fits(mind, x, z) or Common.firm(mind.field, (x + from.x) / 2, (z + from.z) / 2, 2) then
			continue
		end
		local near = Common.far(mind, { x = x, z = z })
		for _, other in mind.vines do
			near = math.min(near, Common.far(other, { x = x, z = z }))
		end
		if near < Flytrap.Apart then
			continue
		end
		local score = near * 0.6 + random:NextNumber(0, 6) - (busy[Common.cell(mind.field, x, z)] or 0) * 9 + math.abs(z - mind.z) * 0.1 + math.abs(x - mind.x) * 0.1
		if mind.noise then
			score -= Common.far(mind.noise, { x = x, z = z }) * 0.1
		end
		if score > bestScore then
			best, bestScore = { x = x, z = z, from = from }, score
		end
	end
	if not best then
		return false
	end
	local from = best.from
	local up: number? = if from == mind then nil else from.id
	if up then
		from.leaves += 1
	end
	add(mind, best.x, best.z, from, up, mind.count % 2 == 1, now + 1.5)
	table.insert(mind.strikes, { kind = "Sprout", x = best.x, z = best.z, radius = 4.5, lands = now + 1.5, hurts = Flytrap.Hurts.Sprout, why = "Sprouted", fromX = from.x, fromZ = from.z })
	return true
end

-- Is there light on this flower? Where it is dark only torches count, and only one that is pointed at it.
function Flytrap.lit(world: Common.World, vine: Vine): boolean
	if not world.dark then
		return true
	end
	for _, person in world.people do
		if person.lamp and not person.safe then
			local gap = Common.far(person, vine)
			if gap < 7 or (gap < Flytrap.Beam and person.face and math.abs(Common.wrap(math.atan2(vine.x - person.x, vine.z - person.z) - person.face)) < math.rad(24)) then
				return true
			end
		end
	end
	return false
end

function Flytrap.awake(mind: Mind, world: Common.World, vine: Vine): boolean
	return vine.flower and mind.mode ~= "Droop" and world.now >= vine.asleep and Flytrap.lit(world, vine)
end

local function let(mind: Mind, vine: Vine, now: number)
	if vine.holds == nil then
		return
	end
	local to = Common.landing(mind.field, mind.random, vine, Flytrap.Throw[1], Flytrap.Throw[2], { mind :: any }, 40) or Common.anywhere(mind.field, vine, 8) or { x = 0, z = 30 }
	table.insert(mind.tosses, { id = vine.holds, x = to.x, z = to.z, vine = vine.id })
	vine.holds, vine.rest, vine.sure = nil, now + Flytrap.Rest, {}
end

-- A strike of this vine hit somebody. Whether it can keep them.
function Flytrap.grab(mind: Mind, now: number, id: any, x: number, z: number, left: number?): Vine?
	if mind.mode == "Droop" or (left and left < Flytrap.Late) then
		return nil
	end
	local best, near = nil :: Vine?, Flytrap.See + 8
	for _, vine in mind.vines do
		local gap = Common.far(vine, { x = x, z = z })
		if vine.flower and vine.holds == nil and now >= vine.asleep and gap < near then
			best, near = vine, gap
		end
	end
	if best then
		best.holds, best.holdsTill = id, now + Flytrap.Dangle
	end
	return best
end

-- They got free by themselves.
function Flytrap.free(mind: Mind, now: number, id: any)
	for _, vine in mind.vines do
		if vine.holds == id then
			let(mind, vine, now)
		end
	end
end

local function droop(mind: Mind, now: number)
	become(mind, now, "Droop")
	mind.until_ = now + Huge.Plant.droop
	mind.droops += 1
	for _, vine in mind.vines do
		let(mind, vine, now)
	end
end

-- Somebody closes the flower of this piece. Who may do that is for the hand to say. Gives how many are closed right now.
function Flytrap.cover(mind: Mind, now: number, id: number): number?
	local found, count = nil :: Vine?, 0
	for _, vine in mind.vines do
		if vine.id == id and vine.flower and now >= vine.asleep and mind.mode ~= "Droop" then
			found = vine
		end
	end
	if not found then
		return nil
	end
	let(mind, found, now)
	found.asleep, found.sure = now + Huge.Plant.nap, {}
	for _, vine in mind.vines do
		count += if vine.flower and now < vine.asleep then 1 else 0
	end
	mind.closed += 1
	if count >= Huge.Plant.need then
		droop(mind, now)
	end
	return count
end

function Flytrap.step(mind: Mind, world: Common.World)
	local now, random = world.now, mind.random
	local dt = math.clamp(now - mind.at, 0, 0.25)
	mind.at = now
	local late = world.left ~= nil and world.left < Flytrap.Late - 5
	for _, vine in mind.vines do
		if vine.holds ~= nil then
			local here = false
			for _, person in world.people do
				here = here or person.id == vine.holds
			end
			if not here then -- they left the game
				vine.holds = nil
			elseif now >= vine.holdsTill or late or (world.dark and not Flytrap.lit(world, vine)) then
				let(mind, vine, now)
			end
		end
	end
	if mind.mode == "Seed" then
		if now >= mind.until_ then
			become(mind, now, "Awake")
		end
	elseif mind.mode == "Droop" then
		if now >= mind.until_ then -- refreshed, and half of it has withered
			for i = #mind.vines, 1, -1 do
				if i > math.max(4, Flytrap.Most // 2) then
					local up = mind.vines[i].up
					for _, other in mind.vines do
						if other.id == up then
							other.leaves -= 1
						end
					end
					table.remove(mind.vines, i)
				else
					mind.vines[i].asleep, mind.vines[i].rest = 0, now + 3
				end
			end
			become(mind, now, "Awake")
			mind.growAt, mind.snapAt = now + 4, now + 4
		end
		return
	end
	local spot = Common.hear(world, mind, mind.heardAt)
	if spot then
		mind.noise, mind.heardAt = spot, now
	end
	if now >= mind.growAt and (mind.side or mind.field.open) then
		local pace = Common.pace(world)
		mind.growAt = now + random:NextNumber(Flytrap.Grow[1], Flytrap.Grow[2]) / pace
		if #mind.vines < Flytrap.Most then
			grow(mind, world)
		elseif random:NextNumber() < 0.5 then -- the end of one dries up, and another one comes elsewhere
			for try = 1, 20 do
				local i = random:NextInteger(2, #mind.vines)
				local vine = mind.vines[i]
				if vine.leaves == 0 and vine.holds == nil and now >= vine.asleep then
					for _, other in mind.vines do
						if other.id == vine.up then
							other.leaves -= 1
						end
					end
					table.remove(mind.vines, i)
					break
				end
			end
		end
	end
	-- The flowers
	local busiest: any, most = nil, 0
	for _, vine in mind.vines do
		vine.open = Flytrap.awake(mind, world, vine)
		if not vine.open or vine.holds ~= nil or now < vine.rest then
			table.clear(vine.sure)
			continue
		end
		for _, person in world.people do
			local sure = vine.sure[person.id] or 0
			if person.safe or person.z >= 380 or Common.far(person, vine) > Flytrap.See then
				sure = math.max(0, sure - dt)
			else
				local still = person.vx ^ 2 + person.vz ^ 2 < 9
				sure += dt / (if person.sneaks then Flytrap.Sure.Sneak elseif still then Flytrap.Sure.Still else Flytrap.Sure.Walk) * Common.pace(world)
			end
			vine.sure[person.id] = math.min(sure, 1.2)
			if sure >= 1 and sure > most then
				busiest, most = { vine = vine, person = person }, sure
			end
		end
	end
	if busiest and now >= mind.grabAt and not late then
		local vine, person = busiest.vine, busiest.person
		local lead = Flytrap.Led * random:NextNumber(0.4, 1.6)
		local x, z = person.x + person.vx * lead, person.z + person.vz * lead
		local off = Common.far(vine, { x = x, z = z })
		if off > Flytrap.See then -- as far as it reaches
			x, z = vine.x + (x - vine.x) * Flytrap.See / off, vine.z + (z - vine.z) * Flytrap.See / off
		end
		vine.rest, mind.grabAt = now + Flytrap.Rest * 0.6, now + Flytrap.Pace / Common.pace(world)
		table.clear(vine.sure)
		if Common.clear(x, z, 6) then
			table.insert(mind.strikes, { kind = "Snatch", x = x, z = z, radius = 5.5, lands = now + 1.4 / Common.pace(world) ^ 0.5, hurts = Flytrap.Hurts.Snatch, why = "Vined", fromX = vine.x, fromZ = vine.z, foot = vine.id })
		end
	end
	-- The head. In a building it comes in through the hole
	local side = mind.side
	local mouth: Common.Point = if side then { x = side.x - side.outX * 4, z = side.z - side.outZ * 4 } else mind
	local prey, near = nil :: Common.Person?, Flytrap.Reach
	for _, person in world.people do
		local gap = Common.far(person, mouth)
		if not person.safe and person.z < 380 and gap < near and not (world.dark and not person.lamp) then
			prey, near = person, gap
		end
	end
	if prey then
		mind.look = math.atan2(prey.x - mind.x, prey.z - mind.z)
		if now >= mind.snapAt then
			mind.snapAt = now + Flytrap.Chew / Common.pace(world)
			local x, z = prey.x + prey.vx * 0.4, prey.z + prey.vz * 0.4
			if Common.clear(x, z, 7.5) then
				table.insert(mind.strikes, { kind = "Snap", x = x, z = z, radius = 7, lands = now + 1.7, hurts = Flytrap.Hurts.Snap, why = "Chomped" })
			end
		end
	end
	if now >= mind.squeezeAt and world.stands and mind.field.plan.homes then
		mind.squeezeAt = now + random:NextNumber(40, 65)
		local up = 0
		for i in mind.field.plan.homes do
			up += if world.stands(i) then 1 else 0
		end
		for i, home in if up > 1 then mind.field.plan.homes else {} do
			local held = false
			for _, vine in mind.vines do
				held = held or Common.far(vine, home) < 24
			end
			if held and world.stands(i) and Common.clear(home.x, home.z, 18) and not Common.crowd(world, home.x, home.z, 30) then
				table.insert(mind.strikes, { kind = "Squeeze", x = home.x, z = home.z, radius = 15, lands = now + 3, hurts = Flytrap.Hurts.Squeeze, why = "Squeezed" })
				mind.ate += 1
				break
			end
		end
	end
end

-- Something heavy came down on a vine. It lets go of everybody, and the flowers around there shut their eyes.
Flytrap.Flinch = 4
function Flytrap.flinch(mind: Mind, now: number, x: number, z: number, radius: number, seconds: number): boolean
	if mind.mode == "Droop" or now < mind.flinchAt then
		return false
	end
	local felt = false
	for _, vine in mind.vines do
		if Common.far(vine, { x = x, z = z }) < radius + 8 then
			felt = true
			let(mind, vine, now)
			vine.rest = math.max(vine.rest, now + seconds + 6)
		end
	end
	if Common.far(mind, { x = x, z = z }) < radius + 9 then
		felt = true
		mind.snapAt = math.max(mind.snapAt, now + seconds + 3)
	end
	if felt then
		mind.flinchAt = now + Flytrap.Flinch
	end
	return felt
end

return Flytrap
