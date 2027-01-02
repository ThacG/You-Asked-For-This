--!strict
-- Head office's paper desk: turns what the crew wrote into a job that exists. Pure rules, the caller brings the modules.
-- A word the game knows is printed and delivered. One it does not know is printed too, and replaced. A missing one is picked by the dice.
-- What does not fit into the place is made to fit, see Fit. What has to be done with the thing is head office's idea, see Objectives.
local Daily = require(game:GetService("ReplicatedStorage").Common.Daily)
local Difficulty = require(game:GetService("ReplicatedStorage").Run.Difficulty)
local Objectives = require(game:GetService("ReplicatedStorage").Run.Objectives)
local Sizes = require(script.Parent.Creatures.Sizes)

local Meets = require(game:GetService("ReplicatedStorage").Run.Meets)
local Desk = {}

export type Word = { word: string, id: string?, by: string?, near: boolean?, size: string? } -- as checked by the server. No id: nothing real goes by that name. near: the id is only the closest thing, see GuessService. size: how big they asked for it, see Sizes
export type Line = { blank: string, word: string?, by: string?, id: string, swap: boolean?, near: boolean?, fit: string?, task: string?, size: string?, hard: number?, clash: string? } -- blank "Office": a problem head office added, "Company": another monster. task: on the first line, what to do with it. fit: how it was made to fit.

function Desk.new(Contract: any, Config: any, Blanks: any, Fit: any): any
	local desk = {}
	desk.share = Blanks.deal
	-- fixed: what to do with it, when that is not up to the dice
	function desk.compose(seed: number, depth: number, crew: number, words: { [string]: Word }, fixed: string?): any
		local random = Random.new(seed * 31 + depth)
		local lines: { Line }, real = {}, {}
		for _, blank in Blanks.Order do
			local wrote = words[blank]
			local word, id = Blanks.dice(blank, random)
			real[blank] = if wrote and wrote.id then wrote.id else id
			table.insert(lines, {
				blank = blank, id = real[blank], word = string.upper(if wrote then wrote.word else word),
				by = if wrote then wrote.by else nil, swap = if wrote and not wrote.id then true else nil, near = if wrote then wrote.near else nil,
			})
		end
		local monster, target = Fit.monster(real.Place, real.Monster), Fit.target(real.Place, real.Target)
		for blank, result in { Monster = monster, Target = target } do
			if result.form ~= "Whole" and not (result.form == "Outside" and Fit.Rows.Places[real.Place].has.Sky) then -- without a roof nothing is too tall
				local line = lines[table.find(Blanks.Order, blank) :: number]
				line.id, line.fit = result.id, result.form
			end
		end
		local twist = real.Twist
		local function fits(id: string, others: { string }): boolean
			return Fit.problem(real.Place, id, others)
		end
		if not fits(twist, {}) then -- the first problem that can happen here, starting anywhere
			local from = random:NextInteger(1, #Contract.twists)
			for i = 0, #Contract.twists - 1 do
				local other = Contract.twists[(from + i) % #Contract.twists + 1]
				if fits(other, {}) then
					twist = other
					break
				end
			end
			local line = lines[#Blanks.Order]
			line.id, line.fit = twist, "Swap"
		end
		local task = fixed or Objectives.pick(seed, depth)
		local sheet = Contract.sheet(Config, seed, depth, crew, { target = target.id, location = real.Place, twist = twist, fits = fits, task = task })
		local sized = Sizes.roll(monster, real.Place, depth, seed, if words.Monster then words.Monster.size else nil)
		sheet.monster, sheet.size = sized, target.scale
		local about = lines[table.find(Blanks.Order, "Monster") :: number]
		about.size = sized.size
		if sized.form == "Outside" and not Fit.Rows.Places[real.Place].has.Sky then
			about.fit = "Outside"
		end
		lines[table.find(Blanks.Order, "Target") :: number].task = task
		-- How hard every word is, and what that does to the pay.
		local function grade(line: Line, kind: Difficulty.Blank)
			if kind == "Twist" then
				local row = Meets.get(line.id, real.Place)
				line.clash = if row then row.line else nil
				line.hard = Difficulty.problem(real.Place, line.id)
			else
				line.hard = Difficulty.of(kind, line.id, line.size)
			end
		end
		for _, line in lines do
			grade(line, line.blank :: any)
		end
		local extra = {}
		local function add(blank: string, id: string, kind: Difficulty.Blank)
			local line: Line = { blank = blank, id = id }
			grade(line, kind)
			table.insert(lines, line)
			table.insert(extra, line.hard :: number)
		end
		for i = 2, #sheet.twists do
			add("Office", sheet.twists[i], "Twist")
		end
		sheet.company = Fit.company(real.Place, monster.id, Config.depth(depth).company or 0, seed)
		for _, id in sheet.company do
			add("Company", id, "Monster")
		end
		local sum = Difficulty.sum({ Place = real.Place, Monster = monster.id, Twist = twist, Task = task, Target = target.id }, sized.size, extra)
		sheet.hard, sheet.pay = sum.of, math.floor(sheet.pay * sum.pay + 0.5)
		sheet.lines = lines
		return sheet
	end
	-- The contract of the day. Everything on it is one of our own words.
	function desk.daily(day: number, crew: number): any
		local of = Daily.sheet(day)
		local words: { [string]: Word } = {}
		for blank, id in { Target = of.target, Place = of.place, Monster = of.monster, Twist = of.twist } do
			words[blank] = { word = string.gsub(id, "(%l)(%u)", "%1 %2"), id = id } :: any
		end
		local sheet = desk.compose(of.seed, Daily.Depth, crew, words, of.task)
		sheet.seed, sheet.daily = of.seed, day
		return sheet
	end
	return desk
end

-- Checks one form. known: words the game has. new: the others, which have to go through Roblox's text filter before anyone sees them.
-- refused: how many are not for all ages, see Ages.
function Desk.read(Blanks: any, asks: { [string]: any }, id: any, raw: any): ({ [string]: Word }, { { blank: string, word: string } }, number)
	local known, new, refused = {}, {}, 0
	if type(raw) ~= "table" then
		return known, new, refused
	end
	for _, blank in Blanks.Order do
		if asks[blank] == id then
			local word, size = Blanks.clean(raw[blank], blank), nil
			if blank == "Monster" then
				word, size = Blanks.sized(word)
			end
			local thing, ours, near = Blanks.match(blank, word)
			if not Blanks.allowed(word) then
				refused += 1
			elseif word ~= "" and thing then
				known[blank] = { word = ours, id = thing, near = near, size = size } -- in our spelling, so it is never text a player made up
			elseif word ~= "" then
				table.insert(new, { blank = blank, word = word })
			end
		end
	end
	return known, new, refused
end

return Desk
