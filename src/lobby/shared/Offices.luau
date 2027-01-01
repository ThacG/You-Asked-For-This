--!strict
-- The sixteen offices: who has which one, what stands where, how the lifts move and what is near enough to be shown. Pure rules, so that
-- they are tested without Studio. OfficeService keeps them on the server, OfficeHallController draws. The model: docs/maps/OfficeHall.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Common = ReplicatedStorage:WaitForChild("Common")
local Levels = require(Common:WaitForChild("Levels")) :: any
local Shop = require(Common:WaitForChild("Shop")) :: any

local Offices = {}

Offices.Count = 16 -- as many as there are places on a server
Offices.Stands = 24 -- stand there in the model. How many of them somebody has depends on the rank
Offices.Near, Offices.Far = 60, 70 -- studs from the camera: shown from here on, hidden from there on
Offices.Ambient = Color3.fromRGB(88, 70, 116)
Offices.Ride = 3.2 -- seconds from floor to floor
Offices.Home = Vector3.new(3000, 0, 0) -- where the model stands, far from the plaza

-- Is this spot in the hall? With some room around it, and some below for somebody who falls.
function Offices.inside(at: Vector3): boolean
	local way = at - Offices.Home
	return math.abs(way.X) <= 90 and way.Y > -40 and way.Y < 60 and way.Z > -150 and way.Z < 40
end

-- Who has which office ----------------------------------------------------------------------------------------------------------------
export type Plan = { owner: { [number]: number }, last: { [number]: number }, queue: { number } } -- last: who had it before, by office

function Offices.new(): Plan
	return { owner = {}, last = {}, queue = {} }
end

function Offices.of(plan: Plan, id: number): number?
	for n, owner in plan.owner do
		if owner == id then
			return n
		end
	end
	return nil
end

-- The office they had before when it is still free, else the first free one that nobody else may come back to, else any free one.
-- nil: all are taken, and they get the next one that becomes free.
function Offices.join(plan: Plan, id: number): number?
	local free: number?, kept: number? = nil, nil
	local has = Offices.of(plan, id)
	if has then
		return has
	end
	for n = 1, Offices.Count do
		if not plan.owner[n] then
			if plan.last[n] == id then
				free = n
				break
			elseif plan.last[n] then
				kept = kept or n
			else
				free = free or n
			end
		end
	end
	local n = free or kept
	if not n then
		if not table.find(plan.queue, id) then
			table.insert(plan.queue, id)
		end
		return nil
	end
	for other, before in plan.last do -- one office to come back to is enough
		if before == id then
			plan.last[other] = nil
		end
	end
	plan.owner[n], plan.last[n] = id, id
	return n
end

-- Returns the office that became free, and who moves into it from the queue.
function Offices.leave(plan: Plan, id: number): (number?, number?)
	local at = table.find(plan.queue, id)
	if at then
		table.remove(plan.queue, at)
	end
	local n = Offices.of(plan, id)
	if not n then
		return nil, nil
	end
	plan.owner[n] = nil
	local next_ = table.remove(plan.queue, 1)
	if next_ then
		plan.owner[n], plan.last[n] = next_, next_
	end
	return n, next_
end

-- What stands in them -------------------------------------------------------------------------------------------------------------------
export type Shown = { s: number, k: string, v: number, m: { string }? }

function Offices.stands(level: any): number
	return math.min(Offices.Stands, Levels.stands(if type(level) == "number" and level == level then math.clamp(level, 1, Levels.Most) else 1))
end

-- By stand. Whatever is broken, has no stand or comes second on the same one is left out.
function Offices.place(list: any, stands: number): { [number]: Shown }
	local places = {}
	for _, one in if type(list) == "table" then list else {} do
		if type(one) == "table" and type(one.s) == "number" and one.s % 1 == 0 and one.s >= 1 and one.s <= stands and not places[one.s] and type(one.k) == "string" and type(one.v) == "number" then
			places[one.s] = { s = one.s, k = one.k, v = one.v, m = if type(one.m) == "table" then one.m else nil }
		end
	end
	return places
end

-- How much smaller something has to be to fit on its stand. Never larger: what is small stays small, a giant stays as large as the room allows.
-- Stands 9 and 10 have a shelf above them.
function Offices.fit(size: Vector3, stand: number): number
	return math.min(1, 3.6 / math.max(size.X, size.Z, 0.01), (if stand == 9 or stand == 10 then 2.7 else 3.6) / math.max(size.Y, 0.01))
end

-- The chosen thing of the shop for this slot, or nil for what the office came with.
function Offices.look(slot: string, id: any): any
	local item = Shop.get(id)
	return if item and item.slot == slot then item else nil
end

-- Lifts ---------------------------------------------------------------------------------------------------------------------------------
-- How high the car is, 0 below and 1 above. up: where it goes or stands. since: when it set off.
function Offices.ride(up: boolean, since: number, now: number): number
	local t = math.clamp((now - since) / Offices.Ride, 0, 1)
	local way = t * t * (3 - 2 * t)
	return if up then way else 1 - way
end

return Offices
