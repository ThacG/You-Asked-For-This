--!strict
-- The jellyfish of the sky. It hangs over the map like a big lamp and drifts wherever it pleases. Six long threads trail over the ground
-- under it, and turn slowly. Whoever touches one is lifted up to its bell, which does not hurt at all: from up there one sees everything,
-- and the whole crew sees it too. But now and then the lamp flickers, everything stands still, and then a spark runs down every thread.
-- Its threads also pick up furniture and whole houses, get tired of them, and let go over somebody's head.
-- The way to beat it: ride up right after a spark, take the cord that hangs out of its middle, and come down with it. It is on a leash
-- now, and the next spark runs down the cord into the ground instead. Stand back, and the lamp goes out.
-- In a building it lifts the roof off above somebody and lets its threads in. Pure rules in map space, see HugeHands.Jellyfish.
-- Modes: Drift, Charge (a spark is coming), Dim (out). In a building also Away and Peek.
local Common = require(script.Parent.Common)
local Huge = require(game:GetService("ReplicatedStorage").Run.Huge)
local Smash = require(script.Parent.Parent.Parent.Smash)

local Jellyfish = {}

Jellyfish.Far = 62 -- its middle stays this far from the capsule
Jellyfish.Speed = 6.5
Jellyfish.Spin = 0.16 -- how far the threads turn in a second
Jellyfish.Ring = { 9, 17 } -- how far from the middle they hang, and they breathe in and out
Jellyfish.Touch = 2.6 -- so close to one and up you go
Jellyfish.Ride = 11 -- most seconds up there
Jellyfish.Sparks = { 14, 19 } -- seconds between two of them
Jellyfish.Hurts = { Shock = 26, Cargo = 34, Hoist = 24 }
Jellyfish.Zap = 15 -- for whoever hangs on a thread then. Never the last of their health
Jellyfish.Shock = { thread = 5.5, middle = 7, cord = 10 } -- how wide each one is on the ground
Jellyfish.Hoists, Jellyfish.Carry = { 9, 14 }, { 4, 12 } -- seconds until it picks something up, and how long it carries it
Jellyfish.Late = 25 -- with fewer seconds left than this nobody is lifted
Jellyfish.Away, Jellyfish.Visit = { 7, 12 }, 42

export type Thread = { x: number, z: number, holds: any?, since: number, rest: number, cargo: string?, drop: number }
export type Mind = {
	x: number, z: number, yaw: number, mode: string, since: number, until_: number, strikes: { any }, tosses: { any }, boards: { any }, zaps: { any }, takes: { any }, random: any, field: Common.Field, been: { [number]: number },
	riders: { [any]: boolean }, threads: { Thread }, ring: number, goal: Common.Point?, goalAt: number, sparkAt: number, hoistAt: number, cord: Common.Point?, cordAt: number, lift: any, at: number, flinchAt: number, dims: number, sparks: number, company: boolean, hole: Common.Point?, way: number,
}

-- Fields that are times, for HugeService.Open.
Jellyfish.Clocks = { "goalAt", "sparkAt", "hoistAt" }

local function hang(mind: Mind)
	for i, thread in mind.threads do
		local turn = mind.yaw + (i - 1) * math.pi * 2 / Huge.Jelly.threads
		thread.x, thread.z = mind.x + math.sin(turn) * mind.ring, mind.z + math.cos(turn) * mind.ring
	end
end

function Jellyfish.new(field: Common.Field, seed: number, wait: number): Mind
	local random = Random.new(seed * 19 + 3)
	local threads = {}
	for i = 1, Huge.Jelly.threads do
		threads[i] = { x = 0, z = 0, holds = nil, since = 0, rest = 0, cargo = nil, drop = 0 }
	end
	local mind: Mind = {
		x = random:NextNumber(field.left + 30, field.right - 30), z = random:NextNumber(math.max(Jellyfish.Far + 20, field.far * 0.5), field.far - 24), yaw = random:NextNumber(0, 6), mode = if field.open then "Drift" else "Away", since = 0, until_ = wait,
		strikes = {}, tosses = {}, boards = {}, zaps = {}, takes = {}, random = random, field = field, been = {},
		riders = {}, threads = threads, ring = 12, goal = nil, goalAt = 0, sparkAt = wait + random:NextNumber(Jellyfish.Sparks[1], Jellyfish.Sparks[2]), hoistAt = wait + 4, cord = nil, cordAt = 0, lift = nil, at = 0, flinchAt = 0, dims = 0, sparks = 0, company = false, hole = nil, way = 0,
	}
	hang(mind)
	return mind
end

-- It comes in the middle of a contract: not over somebody's head.
function Jellyfish.apart(mind: Mind, crew: { Common.Point })
	local field, list = mind.field, {}
	if field.open then
		for x = field.left + 26, field.right - 26, 16 do
			for z = 26, field.far - 22, 16 do
				if x * x + z * z > (Jellyfish.Far + 4) ^ 2 then
					table.insert(list, { x = x, z = z })
				end
			end
		end
		local spot = Common.lonely(list, crew)
		if spot then
			mind.x, mind.z = spot.x, spot.z
			hang(mind)
		end
	end
end

local function become(mind: Mind, now: number, mode: string)
	mind.mode, mind.since = mode, now
end

local function later(mind: Mind, now: number, span: { number }): number
	return now + mind.random:NextNumber(span[1], span[2])
end

-- Somebody floats down again, under the thread they hang on.
local function down(mind: Mind, thread: Thread, now: number, avoid: { Common.Point }?): Common.Point?
	local id = thread.holds
	if id == nil then
		return nil
	end
	thread.holds, thread.rest = nil, now + 4
	if not mind.riders[id] then
		return nil
	end
	mind.riders[id] = nil
	local to = Common.landing(mind.field, mind.random, thread, 3, 18, avoid, 8) or Common.anywhere(mind.field, thread, 3) or { x = 0, z = 30 }
	if avoid then
		table.insert(avoid, to)
	end
	table.insert(mind.tosses, { id = id, x = to.x, z = to.z })
	return to
end

local function all(mind: Mind, now: number)
	local avoid = {}
	for _, thread in mind.threads do
		down(mind, thread, now, avoid)
	end
end

-- Whoever hangs up there has had enough.
function Jellyfish.off(mind: Mind, now: number, id: any)
	for _, thread in mind.threads do
		if thread.holds == id then
			down(mind, thread, now)
		end
	end
end

-- Takes the cord out of the middle and goes down with it. Whether that was possible.
function Jellyfish.pull(mind: Mind, now: number, id: any): boolean
	if not mind.riders[id] or mind.cord or (mind.mode ~= "Drift" and mind.mode ~= "Charge") then
		return false
	end
	for _, thread in mind.threads do
		if thread.holds == id and now >= thread.since + Huge.Jelly.rise then
			local to = down(mind, thread, now)
			if to then
				local gap = math.sqrt(to.x * to.x + to.z * to.z) -- the cord itself never lies beside the capsule
				local least = Smash.Keep + Jellyfish.Shock.cord + 1
				mind.cord = if gap < least then { x = to.x / math.max(1, gap) * least, z = to.z / math.max(1, gap) * least } else { x = to.x, z = to.z }
				mind.cordAt = now
				-- There is time to leave before it sparks, and never long to wait.
				if mind.mode == "Drift" then
					mind.sparkAt = math.clamp(mind.sparkAt, now + Huge.Fly + 1, now + 7)
				end
				return true
			end
		end
	end
	return false
end

-- Whatever it still carries comes down, over there.
local function let(mind: Mind, thread: Thread, now: number, at: Common.Point?)
	local what = thread.cargo
	if not what then
		return
	end
	thread.cargo, thread.rest = nil, now + 3
	local radius = if what == "House" then 9.5 else 6.5
	local x, z = if at then at.x else thread.x, if at then at.z else thread.z
	if not Common.inside(mind.field, x, z, 2) or not Common.clear(x, z, radius) then
		return
	end
	table.insert(mind.strikes, { kind = "Cargo", x = x, z = z, radius = radius, lands = now + 2, hurts = Jellyfish.Hurts.Cargo, why = "JellyCargo", fromX = thread.x, fromZ = thread.z, foot = table.find(mind.threads, thread), holds = what })
end

local function spark(mind: Mind, now: number, pace: number)
	become(mind, now, "Charge")
	local lands = now + math.max(2.2, Huge.Jelly.charge / pace)
	mind.until_ = lands
	mind.sparks += 1
	local function shock(x: number, z: number, radius: number, foot: number)
		if Common.clear(x, z, radius) and Common.inside(mind.field, x, z, 0) then
			table.insert(mind.strikes, { kind = "Shock", x = x, z = z, radius = radius, lands = lands, hurts = Jellyfish.Hurts.Shock, why = "JellyShock", foot = foot })
		end
	end
	local cord = mind.cord
	if cord then -- all of it goes that way
		shock(cord.x, cord.z, Jellyfish.Shock.cord, 0)
		return
	end
	shock(mind.x, mind.z, Jellyfish.Shock.middle, 0)
	for i, thread in mind.threads do
		if not thread.cargo then
			shock(thread.x, thread.z, Jellyfish.Shock.thread, i)
		end
	end
end

-- It reaches the ground.
local function flash(mind: Mind, now: number)
	if mind.cord then
		become(mind, now, "Dim")
		mind.until_ = now + Huge.Jelly.dim
		mind.dims += 1
		mind.cord, mind.lift = nil, nil
		all(mind, now)
		for _, thread in mind.threads do -- it lets everything go at once, right under itself
			let(mind, thread, now)
		end
		return
	end
	local avoid = {}
	for _, thread in mind.threads do
		if thread.holds ~= nil then
			table.insert(mind.zaps, thread.holds)
			down(mind, thread, now, avoid)
		end
	end
	become(mind, now, "Drift")
	mind.sparkAt = later(mind, now, Jellyfish.Sparks)
end

-- The nearest one who is no safer than anybody else.
local function nearest(mind: Mind, world: Common.World, at: Common.Point, reach: number): Common.Person?
	local best, near = nil :: Common.Person?, reach
	for _, person in world.people do
		local gap = Common.far(person, at)
		if not person.safe and person.z < 380 and gap < near and math.sqrt(person.x ^ 2 + person.z ^ 2) >= Common.Near then
			best, near = person, gap
		end
	end
	return best
end

local function drift(mind: Mind, world: Common.World, dt: number)
	local now, open = world.now, mind.field.open
	mind.yaw += Jellyfish.Spin * dt
	local wide = if open then Jellyfish.Ring else { 7, 11 }
	mind.ring = (wide[1] + wide[2]) / 2 + math.sin(now * 0.35) * (wide[2] - wide[1]) / 2
	if open and not mind.cord then -- on a leash it stays where it is
		local goal = mind.goal
		if not goal or now >= mind.goalAt or Common.far(goal, mind) < 6 then
			mind.company = not mind.company
			local friend = if mind.company then nearest(mind, world, mind, 400) else nil -- every other time it would like some company
			goal = if friend then { x = friend.x, z = friend.z } else Common.somewhere(mind.field, mind.been, now, mind.random, mind, Jellyfish.Far + 4, 20)
			mind.goal, mind.goalAt = goal, now + 26
		end
		local to = goal :: Common.Point
		local want = math.atan2(to.x - mind.x, to.z - mind.z)
		mind.way += math.clamp(Common.wrap(want - mind.way), -1.2 * dt, 1.2 * dt)
		local x, z, way = Common.go(mind.field, mind, mind.way, want, Jellyfish.Speed * Common.pace(world) * dt, Jellyfish.Far, 16)
		if x == mind.x and z == mind.z then
			mind.goalAt = 0
		end
		mind.x, mind.z, mind.way = x, z, way
		mind.been[Common.cell(mind.field, x, z)] = now
	end
	hang(mind)
end

-- Furniture and houses, one at a time. It takes hold, and a moment later the thing is in the air.
local function hoist(mind: Mind, world: Common.World)
	local now, lift = world.now, mind.lift
	if lift then
		if now >= lift.at then
			mind.lift = nil
			local thread = mind.threads[lift.thread]
			table.insert(mind.takes, lift.meal)
			if thread.holds == nil then
				thread.cargo, thread.drop = if lift.meal.house then "House" else "Thing", later(mind, now, Jellyfish.Carry)
			end
		end
		return
	elseif now < mind.hoistAt or mind.cord then
		return
	end
	mind.hoistAt = now + 2
	local i = mind.random:NextInteger(1, #mind.threads)
	local thread = mind.threads[i]
	if thread.holds ~= nil or thread.cargo or now < thread.rest then
		return
	end
	local meal = Common.prize(mind.field, world, mind.random, thread, 16, 16, 14, mind.field.open)
	if meal then
		mind.lift = { at = now + 2, thread = i, meal = meal }
		mind.hoistAt = later(mind, now, Jellyfish.Hoists)
		table.insert(mind.strikes, { kind = "Hoist", x = meal.x, z = meal.z, radius = if meal.house then 13 else 6, lands = now + 2, hurts = Jellyfish.Hurts.Hoist, why = "JellyHoist", foot = i })
	end
end

local function touch(mind: Mind, world: Common.World)
	local now = world.now
	if (world.left and world.left < Jellyfish.Late) or mind.sparkAt - now < 0.5 then
		return
	end
	for _, person in world.people do
		if person.safe or mind.riders[person.id] or person.z >= 380 or (not mind.field.open and not person.open) or math.sqrt(person.x ^ 2 + person.z ^ 2) < Common.Near then
			continue
		end
		for _, thread in mind.threads do
			if thread.holds == nil and not thread.cargo and now >= thread.rest and Common.far(thread, person) < Jellyfish.Touch and not (mind.lift and mind.threads[mind.lift.thread] == thread) then
				thread.holds, thread.since = person.id, now
				mind.riders[person.id] = true
				table.insert(mind.boards, person.id)
				break
			end
		end
	end
end

local function away(mind: Mind, now: number)
	all(mind, now)
	for _, thread in mind.threads do
		let(mind, thread, now)
	end
	become(mind, now, "Away")
	mind.until_ = later(mind, now, Jellyfish.Away)
	mind.hole, mind.cord, mind.lift = nil, nil, nil
end

-- Over which head to lift the roof off.
local function above(mind: Mind, world: Common.World): Common.Point?
	local person = nearest(mind, world, mind, 400)
	local from: Common.Point = person or { x = (mind.field.left + mind.field.right) / 2, z = mind.field.far * 0.6 }
	for try = 1, 6 do
		local spot = Common.landing(mind.field, mind.random, from, if person then 4 else 0, 14 + try * 6)
		if spot and math.sqrt(spot.x ^ 2 + spot.z ^ 2) >= Common.Near + 14 then
			return spot
		end
	end
	return nil
end

function Jellyfish.step(mind: Mind, world: Common.World)
	local now, mode, open = world.now, mind.mode, mind.field.open
	local dt = math.clamp(now - mind.at, 0, 0.25)
	mind.at = now
	for _, thread in mind.threads do -- somebody left the game, or could not be lifted after all
		local id = thread.holds
		if id ~= nil then
			local here = false
			for _, person in world.people do
				here = here or person.id == id
			end
			if not here or not mind.riders[id] then
				thread.holds, mind.riders[id] = nil, nil
			end
		end
	end
	if world.left and world.left < Jellyfish.Late - 8 then
		all(mind, now)
	end
	if mode == "Away" then
		if now < mind.until_ or #world.people == 0 then
			return
		end
		local spot = above(mind, world)
		if not spot then
			mind.until_ = now + 5
			return
		end
		mind.x, mind.z, mind.hole = spot.x, spot.z, spot
		hang(mind)
		table.insert(mind.strikes, { kind = "Peek", x = spot.x, z = spot.z, radius = 14, lands = now + 2.4, hurts = 0, why = "", lasts = Jellyfish.Visit - 2.4 })
		become(mind, now, "Peek")
		mind.until_ = now + 2.4
		return
	elseif mode == "Peek" then
		if now >= mind.until_ then
			become(mind, now, "Drift")
			mind.sparkAt, mind.hoistAt, mind.goalAt = now + mind.random:NextNumber(10, 13), now + 4, now + Jellyfish.Visit -- goalAt: when it leaves again
		end
		return
	elseif mode == "Dim" then
		if now >= mind.until_ then
			if open then
				become(mind, now, "Drift")
				mind.sparkAt, mind.hoistAt = later(mind, now, Jellyfish.Sparks), later(mind, now, Jellyfish.Hoists)
			else
				away(mind, now)
			end
		end
		return
	elseif mode == "Charge" then -- everything stands still
		if now >= mind.until_ then
			flash(mind, now)
		end
		return
	end
	if now < mind.until_ and mind.sparks == 0 and mind.dims == 0 and open then
		return -- it is not here yet
	end
	drift(mind, world, dt)
	for _, thread in mind.threads do
		if thread.holds ~= nil and now >= thread.since + Jellyfish.Ride then
			down(mind, thread, now)
		elseif thread.cargo then -- over somebody, or when it has had enough of it
			local below = nearest(mind, world, thread, 15)
			if (below and now >= thread.drop - 6) or now >= thread.drop then
				let(mind, thread, now, if below then { x = below.x + below.vx * 0.4, z = below.z + below.vz * 0.4 } else nil)
			end
		end
	end
	if not open and now >= mind.goalAt and next(mind.riders) == nil and not mind.cord and not mind.lift then
		away(mind, now)
		return
	end
	if now >= mind.sparkAt then
		spark(mind, now, Common.pace(world) ^ 0.5)
		return
	end
	hoist(mind, world)
	touch(mind, world)
end

-- Something heavy came down on a thread. It lets go of whatever it has, and the next spark takes longer.
Jellyfish.Flinch = 6
function Jellyfish.flinch(mind: Mind, now: number, x: number, z: number, radius: number, seconds: number): boolean
	if mind.mode ~= "Drift" or now < mind.flinchAt then
		return false
	end
	local felt = false
	for _, thread in mind.threads do
		if Common.far(thread, { x = x, z = z }) < radius + 4 then
			felt = true
			down(mind, thread, now)
			let(mind, thread, now)
			thread.rest = math.max(thread.rest, now + seconds + 4)
		end
	end
	if felt then
		mind.flinchAt = now + seconds + Jellyfish.Flinch
		mind.sparkAt = math.max(mind.sparkAt, now + seconds + 4)
	end
	return felt
end

return Jellyfish
