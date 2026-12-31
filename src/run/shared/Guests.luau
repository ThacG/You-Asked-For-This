--!strict
-- The guest rooms of the hotel: which key opens which, what is in them, and in which one somebody still lives. Rules only.
local Guests = {}

Guests.Marks = { "Bird", "Fish", "Moon", "Star", "Tree", "Crown" } -- on the door and on the key, so nobody has to read
Guests.Knock = 1 -- seconds until you know
Guests.Good = 1 / 3 -- how often the good thing in a room is epic or better
Guests.Loud = 130 -- how far an angry guest is heard
Guests.Down = 2 -- seconds you lie on the floor with a pillow in your face
Guests.Heals, Guests.Price = 30, 12 -- the minibar, and what it costs the whole crew on the first level

export type Room = { mark: string, taken: boolean, open: boolean, knocked: boolean, rank: number }
export type House = { rooms: { Room }, keys: { [string]: number }, bars: { [number]: boolean } } -- keys: whose pocket each one is in, by user id. 0: lies somewhere

-- count: how many rooms the map has. Somebody lives in one of them, unless there are only two or fewer.
function Guests.new(count: number, seed: number): House
	local random = Random.new(seed)
	local marks = table.clone(Guests.Marks)
	random:Shuffle(marks)
	local house: House = { rooms = {}, keys = {}, bars = {} }
	local lives = if count > 2 then random:NextInteger(1, math.min(count, #marks)) else 0
	for i = 1, math.min(count, #marks) do
		local rank = if random:NextNumber() < Guests.Good then random:NextInteger(4, 5) else 3
		house.rooms[i] = { mark = marks[i], taken = i == lives, open = false, knocked = false, rank = rank }
		house.keys[marks[i]] = 0
	end
	return house
end

function Guests.take(house: House, mark: string, id: number): boolean
	if house.keys[mark] ~= 0 then
		return false
	end
	house.keys[mark] = id
	return true
end

-- Whoever leaves or is put down by a monster loses the keys. Gives back which ones lie on the floor now.
function Guests.drop(house: House, id: number): { string }
	local list = {}
	for mark, owner in house.keys do
		if owner == id then
			house.keys[mark] = 0
			table.insert(list, mark)
		end
	end
	table.sort(list)
	return list
end

function Guests.knock(house: House, index: number): string?
	local room = house.rooms[index]
	if not room or room.open then
		return nil
	end
	room.knocked = true
	return if room.taken then "KnockCough" else "KnockQuiet"
end

-- Pillow: somebody lives there. The door shuts again, the key is gone, and nobody gets it a second time.
function Guests.open(house: House, index: number, id: number): "Open" | "Locked" | "Pillow" | "Already"
	local room = house.rooms[index]
	if not room or room.open then
		return "Already"
	elseif house.keys[room.mark] ~= id or id == 0 then
		return "Locked"
	end
	house.keys[room.mark] = nil
	if room.taken then
		return "Pillow"
	end
	room.open = true
	return "Open"
end

-- What a minibar takes from the pay. The deeper, the dearer, as everywhere.
function Guests.price(depth: number): number
	return math.floor(Guests.Price * (1 + 0.35 * (math.max(1, depth) - 1)) + 0.5)
end

function Guests.snack(house: House, bar: number): boolean -- each one is emptied once
	if house.bars[bar] then
		return false
	end
	house.bars[bar] = true
	return true
end

return Guests
