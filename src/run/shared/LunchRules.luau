--!strict
local Lunch = { Reach = 32, Touch = 7, Hit = 1.5 }

function Lunch.caught(at: Vector3, point: Vector3): boolean
	return (point - at).Magnitude <= Lunch.Reach
end

function Lunch.refuse(door: number, left: number, gap: number): string?
	if door <= 16 then return "GearHome" end
	if left <= 20 then return "GearLate" end
	if gap <= Lunch.Reach * 2 then return "GearLunch" end
	return nil
end

-- Brains share the scene clock. Move their deadlines and the start of each interval together.
local TIMES: { [string]: boolean } = {
	again = true, bounced = true, bowed = true, bumped = true, chasing = true, detour = true, fed = true,
	full = true, gone = true, leave = true, ping = true, pushing = true, quiet = true, rest = true, saw = true,
	serves = true, shoved = true, still = true, till = true, wary = true, calledTill = true, calledPin = true,
	since = true, until_ = true, landed = true, lands = true, pinned = true, floats = true,
	netted = true, slipped = true, deaf = true, pause = true, rubTill = true, tick = true, hurt = true,
	wake = true, missed = true, helped = true, nextSignal = true, servedAt = true, at = true,
}

function Lunch.shift(state: any, dt: number)
	for key, value in state do
		if type(value) == "number" and type(key) == "string" and (TIMES[key] or key:match("At$") or key:match("Until$")) then
			state[key] += dt
		end
	end
end

function Lunch.delay(mind: any, dt: number)
	Lunch.shift(mind, dt)
	for _, field in { "bored", "broke", "been", "hugged", "judged", "naughty", "robbed", "skip", "visited" } do
		local times = mind[field]
		if type(times) == "table" then
			for key, time in times do
				if type(time) == "number" then times[key] += dt end
			end
		end
	end
	for _, field in { "lost", "haul", "legs", "shun" } do
		if type(mind[field]) == "table" then Lunch.shift(mind[field], dt) end
	end
	for _, deed in mind.deeds or {} do Lunch.shift(deed, dt) end
	for _, memory in if type(mind.known) == "table" then mind.known else {} do
		if type(memory) == "table" and memory.at then memory.at += dt end
	end
	if type(mind.known) == "table" and type(mind.known.at) == "number" then mind.known.at += dt end
end

function Lunch.skip(beast: any, dt: number): boolean
	if not beast.lunch then return false end
	beast.lunch = (beast.lunch + 1) % 4
	if beast.lunch == 0 then return false end
	Lunch.delay(beast.mind, dt)
	return true
end

return Lunch
