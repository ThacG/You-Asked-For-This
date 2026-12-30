--!strict
-- The cavern listens. Whoever runs, breaks things, comes down from high up or weighs as much as a bus fills a meter, and when it is full
-- stones come loose over whoever was loudest. Sneaking and walking are never heard. Pure rules in map space. PlaceActs runs them,
-- SightsController shows them.
local Ceiling = {}

export type Source = { x: number, z: number, loud: number } -- loud: what they did lately
export type State = { level: number, sources: { [string]: Source }, heard: number, falls: number } -- heard: seconds since the last noise. falls: how often it came down
type Rect = { x: number, z: number, w: number, d: number }

Ceiling.Full = 100
Ceiling.Stages = { { name = "ASLEEP", from = 0 }, { name = "RESTLESS", from = 40 }, { name = "CRACKING", from = 75 } }
-- For a second of running, for a second of steps with the treasure of this place, for every small and every big thing that breaks, for a
-- second of a big hunter walking.
Ceiling.Gain = { Sprint = 12, Rumble = 7, Light = 6, Heavy = 12, Stomp = 9 }
Ceiling.Big = 9 -- a hunter this tall, in studs, shakes the ground
Ceiling.Jump = 8.5 -- nobody hears whoever lands from no higher than an ordinary jump
Ceiling.Calm = { wait = 0.8, drain = 8 } -- after this many quiet seconds it goes down by this much a second
Ceiling.Left = 15 -- where it starts again after a fall
Ceiling.Warn = 1.8 -- seconds between the dust and the first stone
Ceiling.Gap = 0.25 -- and between two stones
Ceiling.Radius = 4
Ceiling.Hurts = 22
Ceiling.Clear = 26 -- no stone comes down this close to the capsule doors
Ceiling.Most = 14 -- so much rubble lies about at most
Ceiling.Block = { w = 6, d = 5, h = 3.4 } -- StoneRubble

function Ceiling.new(): State
	return { level = 0, sources = {}, heard = math.huge, falls = 0 }
end

function Ceiling.stage(level: number): number
	local best = 1
	for i, stage in Ceiling.Stages do
		if level >= stage.from then
			best = i
		end
	end
	return best
end

-- How much louder a landing is than it is deep.
function Ceiling.landing(high: number): number
	return if high <= Ceiling.Jump then 0 else math.min(24, 6 + (high - Ceiling.Jump) * 0.8)
end

-- Four people make more noise than one, but the cavern is no four times harder for them.
function Ceiling.share(crew: number): number
	return 1 / (1 + 0.4 * (math.max(1, crew) - 1))
end

function Ceiling.hear(state: State, who: string, x: number, z: number, loud: number)
	if loud <= 0 then
		return
	end
	local one = state.sources[who] or { x = x, z = z, loud = 0 }
	one.x, one.z, one.loud = x, z, one.loud + loud
	state.sources[who] = one
	state.level = math.min(Ceiling.Full, state.level + loud)
	state.heard = 0
end

-- True when it is time for stones.
function Ceiling.step(state: State, dt: number): boolean
	state.heard += dt
	if state.heard > Ceiling.Calm.wait then
		state.level = math.max(0, state.level - Ceiling.Calm.drain * dt)
	end
	for who, one in state.sources do
		one.loud *= math.exp(-0.25 * dt)
		if one.loud < 0.01 then
			state.sources[who] = nil
		end
	end
	return state.level >= Ceiling.Full
end

-- Everybody it heard, the loudest first.
function Ceiling.loudest(state: State): { Source }
	local names, list = {}, {}
	for who in state.sources do
		table.insert(names, who)
	end
	table.sort(names, function(a, b)
		local one, two = state.sources[a], state.sources[b]
		return if one.loud ~= two.loud then one.loud > two.loud else a < b
	end)
	for i, who in names do
		list[i] = state.sources[who]
	end
	return list
end

function Ceiling.fell(state: State)
	state.level, state.falls = Ceiling.Left, state.falls + 1
	table.clear(state.sources)
end

function Ceiling.stones(depth: number): number
	return math.min(7, 2 + math.floor((math.max(1, depth) - 1) / 2))
end

function Ceiling.safe(x: number, z: number): boolean
	return z > Ceiling.Radius and math.sqrt(x * x + z * z) >= Ceiling.Clear + Ceiling.Radius
end

-- Where they come down: the first one on the loudest, the others around it. open: can somebody stand here? sources: the loudest first.
-- Nothing at all when everybody loud is at the capsule.
function Ceiling.spots(sources: { Source }, count: number, random: any, open: (number, number) -> boolean): { { x: number, z: number } }
	for _, source in sources do
		local list = {}
		if not Ceiling.safe(source.x, source.z) then
			continue
		elseif open(source.x, source.z) then -- not when they lean against a wall. Then it only comes down around them.
			table.insert(list, { x = source.x, z = source.z })
		end
		for _ = 1, count * 12 do
			if #list >= count then
				break
			end
			local turn, far = random:NextNumber(0, math.pi * 2), random:NextNumber(8.5, 18)
			local x, z = source.x + math.sin(turn) * far, source.z + math.cos(turn) * far
			local good = Ceiling.safe(x, z) and open(x, z)
			for _, other in list do
				good = good and (other.x - x) ^ 2 + (other.z - z) ^ 2 >= (Ceiling.Radius * 2 + 0.4) ^ 2
			end
			if good then
				table.insert(list, { x = x, z = z })
			end
		end
		if #list > 0 then
			return list
		end
	end
	return {}
end

-- May the rubble stay here? Only if everybody can still walk between all places around it. solid: what stands nearby and in the way.
local STEP, REACH = 2, 7 -- a window of 15 by 15 points around it
function Ceiling.stays(x: number, z: number, solid: { Rect }, body: number): boolean
	local wide = REACH * 2 + 1
	local before, after = table.create(wide * wide, false), table.create(wide * wide, false)
	local midX, midZ = math.round(x / STEP) * STEP, math.round(z / STEP) * STEP -- the same points on which the map thinks
	local edge = body - 0.01
	for row = 0, wide - 1 do
		for column = 0, wide - 1 do
			local px, pz = midX + (column - REACH) * STEP, midZ + (row - REACH) * STEP
			local free = true
			for _, one in solid do
				if math.abs(px - one.x) <= one.w / 2 + edge and math.abs(pz - one.z) <= one.d / 2 + edge then
					free = false
					break
				end
			end
			local id = row * wide + column + 1
			before[id] = free
			after[id] = free and not (math.abs(px - x) <= Ceiling.Block.w / 2 + edge and math.abs(pz - z) <= Ceiling.Block.d / 2 + edge)
		end
	end
	local function parts(free: { boolean }): { number }
		local part, count = table.create(wide * wide, 0), 0
		for first = 1, wide * wide do
			if free[first] and part[first] == 0 then
				count += 1
				local queue, head = { first }, 1
				part[first] = count
				while head <= #queue do
					local id = queue[head]
					head += 1
					local column = (id - 1) % wide
					for _, to in { if column > 0 then id - 1 else 0, if column < wide - 1 then id + 1 else 0, id - wide, id + wide } do
						if to >= 1 and to <= wide * wide and free[to] and part[to] == 0 then
							part[to] = count
							table.insert(queue, to)
						end
					end
				end
			end
		end
		return part
	end
	local old, new, belongs = parts(before), parts(after), {} :: { [number]: number }
	for id = 1, wide * wide do
		if after[id] then
			local was = old[id]
			if belongs[was] and belongs[was] ~= new[id] then
				return false
			end
			belongs[was] = new[id]
		end
	end
	return true
end

return Ceiling
