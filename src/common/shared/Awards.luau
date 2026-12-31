--!strict
-- The funny awards on the result screen. Always friendly: whoever had a bad run gets one for something they were good at, and nobody is
-- ever told that they were the worst. Pure rules: the numbers of every player in, one or more awards for each of them out.
-- The numbers are those of Tally, see src/run/server/Tally.luau. Something that nobody counts is simply 0.
export type Numbers = { [string]: number }
export type Award = { id: string, name: string, line: string }
-- need: nobody gets it below this. usual: what an ordinary player has on one contract, so that very different numbers can be compared.
type Row = { id: string, name: string, line: string, of: string | ((Numbers) -> number), need: number, usual: number }

local Awards = {}

local function per(of: string, by: string): (Numbers) -> number
	return function(n)
		return (n[of] or 0) / math.max(1, n[by] or 0)
	end
end
-- The other way round: the less of it, the better, but only for somebody who took part.
local function little(of: string, from: number): (Numbers) -> number
	return function(n)
		return if (n.Time or 0) < 60 then 0 else from / (from + (n[of] or 0) * 60 / n.Time)
	end
end

Awards.List = {
	{ id = "Runner", name = "Marathon in Office Shoes", line = "Walked further than anybody.", of = "Walk", need = 1200, usual = 3500 },
	{ id = "Rescuer", name = "Human Alarm Clock", line = "Helped colleagues back on their feet.", of = "Rescue", need = 1, usual = 0.8 },
	{ id = "Napper", name = "Power Nap Champion", line = "Tested every floor for comfort.", of = "Down", need = 2, usual = 1.6 },
	{ id = "Standing", name = "Still Standing", line = "Did not lie down once.", of = function(n) return if (n.Down or 0) == 0 and (n.Time or 0) >= 60 then 1 else 0 end, need = 1, usual = 1.4 },
	{ id = "Breaker", name = "Interior Designer", line = "The place looks different now.", of = "Break", need = 4, usual = 8 },
	{ id = "Photographer", name = "Employee Paparazzi", line = "Everybody blinked.", of = "Photo", need = 2, usual = 3 },
	{ id = "Gadgets", name = "Gadget Goblin", line = "Read none of the manuals.", of = "Tool", need = 2, usual = 3 },
	{ id = "Collector", name = "Pockets of Steel", line = "Picked up everything that was not nailed down.", of = "Grab", need = 4, usual = 8 },
	{ id = "Donor", name = "Generous Heart", line = "Filled the crew cargo.", of = "Cargo", need = 2, usual = 4 },
	{ id = "Earner", name = "Best Friend of Accounting", line = "Brought home the biggest pile.", of = "Value", need = 60, usual = 220 },
	{ id = "Eye", name = "Eagle Eye", line = "Spotted the best thing out there.", of = "Best", need = 50, usual = 120 },
	{ id = "Butter", name = "Butterfingers", line = "Gravity says hello.", of = "Drop", need = 4, usual = 6 },
	{ id = "Snacker", name = "Snack Department", line = "It was evidence. It was delicious.", of = "Eat", need = 1, usual = 1.2 },
	{ id = "Jobs", name = "Overachiever", line = "Did the side jobs, too.", of = "Job", need = 1, usual = 1.2 },
	{ id = "Mover", name = "Forklift Certified", line = "Carried the heavy things.", of = "Heavy", need = 20, usual = 60 },
	{ id = "Courier", name = "Special Delivery", line = "Kept the objective company.", of = "Objective", need = 15, usual = 45 },
	{ id = "Explorer", name = "Out of Office", line = "Went further from the capsule than anybody.", of = "Far", need = 120, usual = 260 },
	{ id = "Homebody", name = "Capsule Decorator", line = "Kept the seats warm.", of = "Aboard", need = 45, usual = 90 },
	{ id = "First", name = "Early Bird", line = "First out of the door.", of = "FirstOut", need = 1, usual = 1.3 },
	{ id = "Last", name = "Fashionably Late", line = "Last one back in.", of = "LastIn", need = 1, usual = 1.3 },
	{ id = "Jumper", name = "Certified Kangaroo", line = "The stairs are also an option.", of = "Jump", need = 15, usual = 40 },
	{ id = "Statue", name = "Professional Statue", line = "Stood so still that a plant got jealous.", of = "Still", need = 60, usual = 110 },
	{ id = "Together", name = "Team Player", line = "Never far from a colleague.", of = "Near", need = 60, usual = 150 },
	{ id = "Alone", name = "Lone Wolf, Friendly", line = "Explored where nobody else went.", of = "Alone", need = 60, usual = 150 },
	{ id = "Magnet", name = "Monster Magnet", line = "They only wanted to say hello.", of = "Hurt", need = 40, usual = 90 },
	{ id = "Untouched", name = "Not a Scratch", line = "Nothing out there laid a finger on them.", of = function(n) return if (n.Hurt or 0) == 0 and (n.Time or 0) >= 60 then 1 else 0 end, need = 1, usual = 1.2 },
	{ id = "Bouncer", name = "Comes Back for More", line = "Took a beating and kept smiling.", of = function(n) return if (n.Down or 0) <= 1 then n.Hurt or 0 else 0 end, need = 60, usual = 110 },
	{ id = "Sprinter", name = "Late for a Meeting", line = "Did everything in a hurry.", of = per("Walk", "Time"), need = 9, usual = 9 },
	{ id = "Careful", name = "Handle With Care", line = "Broke next to nothing.", of = little("Break", 1), need = 0.9, usual = 1.6 },
	{ id = "Saver", name = "Energy Saver", line = "Not one step too many.", of = little("Walk", 300), need = 0.5, usual = 0.9 },
	{ id = "Swapper", name = "Trader of the Month", line = "Made a deal with a stone.", of = "Trade", need = 1, usual = 1 },
	{ id = "Finder", name = "Secret Keeper", line = "Found what nobody was meant to find.", of = "Find", need = 1, usual = 0.8 },
	{ id = "Lucky", name = "Odd Taste", line = "Has an eye for strange things.", of = "Odd", need = 1, usual = 1.4 },
} :: { Row }

-- For somebody with nothing to show for it. As good as the others, and never the same one twice in a crew.
Awards.Kind = {
	{ id = "Present", name = "Perfect Attendance", line = "Was there. That is half the job." },
	{ id = "Spirit", name = "Team Spirit", line = "Good to have around." },
	{ id = "Mystery", name = "Mystery Colleague", line = "Nobody knows how they do it." },
	{ id = "Smile", name = "Employee of the Moment", line = "Smiled at the right time." },
} :: { Award }
Awards.Most = 2 -- for one player in a crew. Somebody alone gets up to three.

Awards.Rows = {} :: { [string]: Award }
for _, row in Awards.List do
	Awards.Rows[row.id] = { id = row.id, name = row.name, line = row.line }
end
for _, row in Awards.Kind do
	Awards.Rows[row.id] = row
end

local function score(row: Row, n: Numbers): number
	local value = if type(row.of) == "string" then n[row.of] or 0 else (row.of :: (Numbers) -> number)(n)
	return if value ~= value or value < row.need then 0 else value / row.usual
end

-- crew: player -> numbers, by whatever names the caller uses. seed: decides between equals, so the same run always gives the same awards.
function Awards.give(crew: { [string]: Numbers }, seed: number): { [string]: { string } }
	local names, given = {}, {} :: { [string]: { string } }
	for name in crew do
		table.insert(names, name)
		given[name] = {}
	end
	table.sort(names)
	local random = Random.new(seed)
	local luck: { [string]: number } = {}
	for _, row in Awards.List do
		luck[row.id] = random:NextNumber(0.9, 1.1) -- a little, so that the same crew does not always hear the same three
	end
	-- The best at each thing, and how clearly.
	local offers: { { id: string, name: string, by: number } } = {}
	for _, row in Awards.List do
		local best, most, second = nil, 0, 0
		for _, name in names do
			local now = score(row, crew[name])
			if now > most then
				best, most, second = name, now, most
			elseif now > second then
				second = now
			end
		end
		if best then
			local clear = if #names > 1 then 1 + 0.5 * (1 - second / most) else 1
			table.insert(offers, { id = row.id, name = best, by = math.min(most, 4) * clear * luck[row.id] })
		end
	end
	table.sort(offers, function(a, b)
		return if a.by ~= b.by then a.by > b.by else a.id < b.id
	end)
	local taken: { [string]: boolean } = {}
	-- Everybody gets their first before anybody gets a second.
	for round = 1, if #names == 1 then 3 else Awards.Most do
		for _, offer in offers do
			if not taken[offer.id] and #given[offer.name] == round - 1 then
				taken[offer.id] = true
				table.insert(given[offer.name], offer.id)
			end
		end
		if round == 1 then
			local left = table.clone(Awards.Kind)
			random:Shuffle(left)
			for _, name in names do
				if #given[name] == 0 then
					-- Something they did well enough, although somebody else did it better, and else a kind word.
					local id, most = nil, 0
					for _, row in Awards.List do
						local now = if taken[row.id] then 0 else score(row, crew[name])
						if now > most then
							id, most = row.id, now
						end
					end
					id = id or (table.remove(left) or Awards.Kind[1]).id
					taken[id :: string] = true
					table.insert(given[name], id :: string)
				end
			end
		end
	end
	return given
end

return Awards
