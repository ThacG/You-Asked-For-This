--!strict
local Jobs = require(game:GetService("ReplicatedStorage").Run.Jobs)
local Print = {}
-- These never run after anybody in a way that a picture could show.
local CALM = { Statue = true, Shark = true, Loafer = true, Tornado = true, Rat = true, Grandma = true, Baby = true, Elephant = true, Troll = true, Bat = true, Noob = true } :: { [string]: boolean }

function Print.fits(id: string, c: any): boolean
	if c.task and Jobs.Same[id] == c.task then
		return false
	end
	if id == "Evidence" then
		return c.camera and c.monster ~= nil and not CALM[c.monster]
	end
	if id == "Feeding" then
		return Jobs.Snacks[c.monster] ~= nil
	end
	if id == "Intern" then
		return c.grid and c.crew >= 1
	end
	if id == "Maintenance" then
		return c.place ~= "ThemePark" and c.place ~= "Forest" and c.place ~= "Desert" and c.place ~= "Beach" and c.place ~= "Graveyard" and c.place ~= "City" and c.place ~= "Farm" and c.place ~= "Castle" and c.place ~= "Arctic" and c.place ~= "Candyland" and c.place ~= "Circus" and c.place ~= "Volcano" and c.place ~= "Underwater" and c.place ~= "Moon" and c.place ~= "Jungle" and c.place ~= "Zoo"
	end
	if id == "Fragile" then
		return not c.slippery
	end
	if id == "Early" then
		return c.seconds >= 150
	end
	return Jobs.List[id] ~= nil
end

local function sites(id: string, crew: number): number
	if id == "Safe" then
		return Jobs.count(id, crew) + 1
	end
	if id == "Fragile" then
		return 2
	end
	if id == "Early" or id == "Clean" or id == "Evidence" then
		return 0
	end
	return Jobs.count(id, crew)
end

-- count: how many there should be. It gives fewer when the map has no room for them. previous: what the last contract had.
function Print.plan(seed: number, c: any, count: number, previous: string?, force: string?): any
	local rng = Random.new(seed + 165)
	local pool = table.clone(Jobs.Order)
	rng:Shuffle(pool)
	local picks = {}
	for id in string.gmatch(force or "", "%a+") do
		if Print.fits(id, c) and not table.find(picks, id) and #picks < Jobs.Most then
			table.insert(picks, id)
		end
	end
	local forced = #picks
	count = math.min(math.max(count, forced), Jobs.Most)
	local function key(): string
		local copy = table.clone(picks)
		table.sort(copy)
		return table.concat(copy, ",")
	end
	local function choose(index: number, remaining: number): boolean
		if remaining < 0 then
			return false
		end
		if #picks == count then
			return count == 0 or forced == count or key() ~= previous
		end
		for i = index, #pool do
			local id = pool[i]
			if not table.find(picks, id) and Print.fits(id, c) then
				table.insert(picks, id)
				if choose(i + 1, remaining - sites(id, c.crew)) then
					return true
				end
				table.remove(picks)
			end
		end
		return false
	end
	local available = c.sites or math.huge
	for _, id in picks do
		available -= sites(id, c.crew)
	end
	if not choose(1, available) then
		if previous or forced > 0 then
			return Print.plan(seed, c, count, nil, nil)
		end
		return Print.plan(seed, c, count - 1, nil, nil)
	end
	local list, byId = {}, {}
	for _, id in picks do
		local row = { id = id, have = 0, need = Jobs.count(id, c.crew), pay = Jobs.List[id].pay, failed = false }
		table.insert(list, row)
		byId[id] = row
	end
	return { key = key(), list = list, byId = byId }
end

function Print.add(s: any, id: string, fail: boolean?): boolean
	local row = s.byId[id]
	if not row or row.failed or row.have == row.need then
		return false
	end
	if fail then
		row.failed = true
	else
		row.have += 1
	end
	return true
end

-- In points, see Jobs.Share.
function Print.finish(s: any, won: boolean, all: boolean, left: number): number
	Print.add(s, "Clean", not won)
	Print.add(s, "Early", not won or not all or left < Jobs.Early)
	local paid, count = 0, 0
	for _, row in s.list do
		if row.have == row.need and won then
			paid += row.pay
			count += 1
		else
			row.failed = true
		end
	end
	return paid + (if count >= 2 and count == #s.list then Jobs.Bonus else 0)
end

function Print.code(seed: number, count: number): { number }
	local rng = Random.new(seed)
	local digits = {}
	for _ = 1, count do
		table.insert(digits, rng:NextInteger(1, 3))
	end
	return digits
end
return Print
