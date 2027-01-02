--!strict
-- The rules of active items and abilities that need neither parts nor players: uses, waiting, aiming, the way through the air and how fast
-- somebody runs. The server decides with them, the client uses the same ones to show at once what will happen. The numbers are in Gear.
local Gear = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Gear")) :: any

local Rules = {}

Rules.Slots = { "Item1", "Item2", "Skill1", "Skill2" }
Rules.Every = 0.15 -- seconds between two presses of one person, whatever they press
Rules.Door = 14 -- nothing large lands this close to the capsule, as for the giants
Rules.Late = 20 -- in the last seconds nobody is pulled away from the capsule

-- What somebody has used in this contract, and in the whole run. Kept by user, so that leaving and coming back fills nothing up.
export type Hand = { used: { [string]: number }, run: { [string]: number }, ready: { [string]: number }, asked: number }

function Rules.hand(): Hand
	return { used = {}, run = {}, ready = {}, asked = 0 }
end

-- The next contract: everything is full again but what counts for the whole run.
function Rules.refill(hand: Hand): Hand
	return { used = {}, run = hand.run, ready = {}, asked = 0 }
end

-- The attribute of a player that says how many uses a slot has left.
function Rules.leftName(slot: string): string
	return `{string.sub(slot, 1, -2)}Left{string.sub(slot, -1)}`
end

-- Uses left, or nil for what has none to run out of.
function Rules.left(hand: Hand, id: string, grade: number): number?
	local now = Gear.grade(id, grade)
	local left = if now and now.uses then now.uses - (hand.used[id] or 0) else math.huge
	left = if now and now.run then math.min(left, now.run - (hand.run[id] or 0)) else left
	return if left < math.huge then math.max(0, left) else nil
end

-- Why not now, or nil.
function Rules.refuse(hand: Hand, id: string, grade: number, clock: number): string?
	if Rules.left(hand, id, grade) == 0 then
		local now = Gear.grade(id, grade)
		return if now and now.run and (hand.run[id] or 0) >= now.run then "GearOver" else "GearEmpty"
	elseif clock < (hand.ready[id] or 0) then
		return "GearWait"
	end
	return nil
end

function Rules.spend(hand: Hand, id: string, grade: number, clock: number)
	hand.used[id] = (hand.used[id] or 0) + 1
	hand.run[id] = (hand.run[id] or 0) + 1
	hand.ready[id] = clock + Gear.wait(id, grade)
end

-- Where somebody looks, from two angles. nil for anything that is no angle.
function Rules.way(yaw: any, pitch: any): Vector3?
	if type(yaw) ~= "number" or type(pitch) ~= "number" or not (math.abs(yaw) <= 3.15) or not (math.abs(pitch) <= 1.58) then
		return nil
	end
	return Vector3.new(math.sin(yaw) * math.cos(pitch), math.sin(pitch), math.cos(yaw) * math.cos(pitch))
end

function Rules.angles(way: Vector3): (number, number)
	return math.atan2(way.X, way.Z), math.asin(math.clamp(way.Y, -1, 1))
end

-- Which of these somebody looks at. wide: how many degrees beside it still count. What is close is large, so there it may be more.
-- list: anything with a place. seen: is nothing in between? Only asked for the best ones.
function Rules.pick(list: { any }, from: Vector3, way: Vector3, reach: number, wide: number, seen: ((any) -> boolean)?): any
	local near = {}
	for _, one in list do
		local to = one.at - from
		local far = to.Magnitude
		if far <= reach and far > 0.1 then
			local off = math.deg(math.acos(math.clamp(to.Unit:Dot(way), -1, 1)))
			if off <= math.max(wide, math.deg(math.atan(2 / far))) then
				table.insert(near, { one = one, score = off + far * 0.1 })
			end
		end
	end
	table.sort(near, function(a, b)
		return a.score < b.score
	end)
	for _, entry in near do
		if not seen or seen(entry.one) then
			return entry.one
		end
	end
	return nil
end

-- A moment that Ctrl+Z has written down: when, where, with how much health and with what in the pockets.
export type Step = { when: number, at: CFrame, health: number, has: { number } }
-- The way that is undone, as at most so many places with the same distance between them, the newest first. index: the moment to go back to.
function Rules.steps(log: { Step }, index: number, most: number): { CFrame }
	local long, list = 0, {}
	for i = index + 1, #log do
		long += (log[i].at.Position - log[i - 1].at.Position).Magnitude
	end
	local gap = math.max(2.2, long / most)
	local gone = gap * 0.5
	for i = #log, index + 1, -1 do
		gone += (log[i].at.Position - log[i - 1].at.Position).Magnitude
		if gone >= gap and #list < most then
			gone = 0
			table.insert(list, log[i - 1].at)
		end
	end
	return list
end

Rules.Note = { Reach = 16, Near = 9, Wide = 7 } -- studs: how far away a note can be stuck on something, and up to where looking at one takes it back. Wide: degrees beside it that still count
-- What the one button of the sticky note does now. notes: the own ones that hang somewhere, with their place. spot: one could be stuck here.
-- Looking at one jumps to it, also through walls. With nothing to stick one on, or none left, it is the one closest to the view.
function Rules.note(notes: { any }, from: Vector3, way: Vector3, spot: boolean): (any, string?)
	local one = Rules.pick(notes, from, way, math.huge, Rules.Note.Wide)
	if one then
		return one, if (one.at - from).Magnitude <= Rules.Note.Near then "Take" else "Jump"
	elseif spot then
		return nil, "Stick"
	end
	local best, off = nil :: any, math.huge
	for _, other in notes do
		local to = other.at - from
		local angle = if to.Magnitude > Rules.Note.Near then math.acos(math.clamp(to.Unit:Dot(way), -1, 1)) else math.huge
		if angle < off then
			best, off = other, angle
		end
	end
	return best, if best then "Jump" else nil
end

-- The way through the air -------------------------------------------------------------------------------------------------------------

-- How long a way of several points is.
function Rules.long(points: { Vector3 }): number
	local far = 0
	for i = 2, #points do
		far += (points[i] - points[i - 1]).Magnitude
	end
	return far
end

-- Where on it somebody is. share: 0 at the start, 1 at the end.
function Rules.along(points: { Vector3 }, share: number): Vector3
	local left = Rules.long(points) * math.clamp(share, 0, 1)
	for i = 2, #points do
		local leg = points[i] - points[i - 1]
		if left <= leg.Magnitude then
			return if leg.Magnitude > 0 then points[i - 1] + leg * (left / leg.Magnitude) else points[i]
		end
		left -= leg.Magnitude
	end
	return points[#points]
end

-- Seconds for it. Never so short that nobody sees it.
function Rules.flight(points: { Vector3 }, speed: number): number
	return math.max(0.25, Rules.long(points) / speed)
end

-- The lift ----------------------------------------------------------------------------------------------------------------------------

Rules.Lift = { Half = 4.5, Rise = 0.9, Sink = 1, Falls = 0.45 } -- half as wide as the deck, and seconds up, down, and down when it is knocked over
-- How high the deck is above the floor. t: seconds since it came out of the floor. down: seconds since it began to sink, or nil. quick: it was knocked over.
function Rules.lift(t: number, high: number, down: number?, quick: boolean?): number
	if t <= 0 then
		return 0
	elseif down and down > 0 then
		if quick then
			local u = math.min(1, down / Rules.Lift.Falls)
			return high * (1 - u * u)
		end
		local u = math.min(1, down / Rules.Lift.Sink) -- it jerks once on the way
		local share = if u < 0.42 then 0.46 * (u / 0.42) ^ 1.6 elseif u < 0.56 then 0.46 else 0.46 + 0.54 * ((u - 0.56) / 0.44) ^ 1.5
		return high * (1 - share)
	elseif t < Rules.Lift.Rise then
		return high * (1 - (1 - t / Rules.Lift.Rise) ^ 1.9)
	end
	local after = t - Rules.Lift.Rise -- it stops too hard and sways on its springs
	return high - 0.35 * math.sin(math.min(1, after / 0.5) * math.pi * 2) * (1 - math.min(1, after / 0.5))
end

-- Overtime and the triple espresso ---------------------------------------------------------------------------------------------------------

local RUNS = { { "ClauseFrom", "ClauseTill", "ClausePaid", "ClauseFast", "ClauseSlow" }, { "OverFrom", "OverUntil", "PantUntil", "OverFast", "OverSlow" }, { "EspFrom", "EspUntil", "YawnUntil", "EspFast", "EspSlow" } }
-- What they do to every speed right now: the faster one counts, and as long as one of them runs the other sends no bill. The times are
-- attributes of the player, in the time of the server.
function Rules.legs(player: Player, clock: number): number
	local fast, slow = 1, 1
	for _, names in RUNS do
		local from = player:GetAttribute(names[1]) :: number?
		if from and clock >= from then
			if clock < (player:GetAttribute(names[2]) :: number? or 0) then
				fast = math.max(fast, player:GetAttribute(names[4]) :: number? or 1)
			elseif clock < (player:GetAttribute(names[3]) :: number? or 0) then
				slow = math.min(slow, player:GetAttribute(names[5]) :: number? or 1)
			end
		end
	end
	return if fast > 1 then fast else slow
end

-- After the coffee nobody runs, and there is no breath left to do it with.
function Rules.drowsy(player: Player, clock: number): boolean
	return clock < (player:GetAttribute("YawnUntil") :: number? or 0) and clock >= (player:GetAttribute("EspUntil") :: number? or math.huge) and not Rules.running(player, clock)
end

-- Nobody gets tired while it lasts. The bill comes afterwards.
function Rules.running(player: Player, clock: number): boolean
	return Rules.legs(player, clock) > 1
end

-- How hard a desk fan blows at a place, 0 to 1. from: its foot. face: the way it looks. long: how many studs it reaches. wide: degrees to either side.
function Rules.blown(from: Vector3, face: Vector3, long: number, wide: number, at: Vector3): number
	local way = at - from
	local far = way:Dot(face)
	if far < 0.5 or far > long then
		return 0
	end
	local side = way - face * far
	local half = 2 + far * math.tan(math.rad(wide))
	if Vector3.new(side.X, 0, side.Z).Magnitude > half or side.Y < -3 or side.Y > 5 + far * 0.35 then
		return 0
	end
	return 1 - 0.65 * far / long
end

-- Where somebody is beside the line between two points: how far off it on the ground plan, and how high over it. Off is endless beyond its ends.
function Rules.beside(from: Vector3, to: Vector3, feet: Vector3): (number, number, number)
	local go = (to - from) * Vector3.new(1, 0, 1)
	local long = go.Magnitude
	local way = (feet - from) * Vector3.new(1, 0, 1)
	local along = way:Dot(go.Unit)
	if along < -0.5 or along > long + 0.5 then
		return math.huge, 0, 0
	end
	local share = math.clamp(along / long, 0, 1)
	return (way - go.Unit * along).Magnitude, feet.Y - (from.Y + (to.Y - from.Y) * share), share
end

-- Spots round somebody for things that come to them: eight to a ring, each a little farther on than the last. ok: gives the ground of a spot, or
-- nothing when it will not do. n: how many lie there already.
function Rules.ring(feet: Vector3, n: number, ok: (Vector3) -> Vector3?): Vector3?
	for try = 0, 5 do
		local turn, far = n * 2.39996 + try * 1.1, 4.6 + (n // 8) * 2.3 + (try % 2) * 0.8
		local spot = ok(feet + Vector3.new(math.sin(turn) * far, 0, math.cos(turn) * far))
		if spot then
			return spot
		end
	end
	return nil
end

-- Where something is that a magnet pulls, t from 0 to 1: it comes loose slowly and arrives fast, and bulges to one side as iron filings do.
function Rules.pulled(from: Vector3, to: Vector3, side: Vector3, high: number, t: number): Vector3
	local u = t ^ 1.7
	return from:Lerp(to, u) + side * math.sin(u * math.pi) + Vector3.yAxis * high * 4 * u * (1 - u)
end

-- Is this person inside a paper storm right now? Then nothing that hunts sees them.
function Rules.papered(player: Player, clock: number): boolean
	local from, till = player:GetAttribute("PaperFrom") :: number?, player:GetAttribute("PaperUntil") :: number?
	return from ~= nil and till ~= nil and clock >= from and clock < till
end

-- Anything that keeps somebody from using their hands and head. Shared, so that the client does not ask for nothing.
local HELD = { "AwayTill", "LunchBy", "Swallowed", "Frozen", "Hidden", "Flight", "Whirled", "Turtle", "Detention", "Bubble", "Frog", "Vine", "Slide", "Balloon", "Ride", "Pulled" }
function Rules.held(player: Player, clock: number): boolean
	for _, name in HELD do
		local value = player:GetAttribute(name)
		if value ~= nil and value ~= false and (type(value) ~= "number" or name ~= "Pulled" or value > clock) then
			return true
		end
	end
	for _, name in { "Pinned", "Hugged", "Clammed", "Fallen" } do -- until then
		if (tonumber(player:GetAttribute(name)) or 0) > clock then
			return true
		end
	end
	return false
end

return Rules
