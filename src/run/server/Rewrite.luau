--!strict
-- What the red pen does to a contract: the same sheet with another monster, problem or target, made to fit like a word on the form and
-- paid by how hard the new word is. Pure rules. The sheet itself changes only when print() is called, so a word may still be refused.
local Meets = require(game:GetService("ReplicatedStorage").Run.Meets)
local Difficulty = require(game:GetService("ReplicatedStorage").Run.Difficulty)
local Fit = require(game:GetService("ReplicatedStorage").Run.Fit)
local Sizes = require(script.Parent.Creatures.Sizes)

local Rewrite = {}

export type Word = { word: string, id: string?, by: string?, near: boolean?, size: string? } -- as on the form, see Desk
export type Plan = {
	blank: string, line: any, was: string, -- was: the id that goes
	monster: any?, size: number?, hard: number, pay: number, base: number,
	target: string?, twists: { string }?, overtime: boolean?, over: boolean?, -- overtime: the new problem is Overtime, over: the old one was
}

local function lineOf(sheet: any, blank: string): (any, number)
	for i, line in sheet.lines do
		if line.blank == blank then
			return line, i
		end
	end
	error(`no line {blank}`)
end
Rewrite.line = lineOf

-- Everything the contract has right now, as Difficulty wants it. other: what one of the lines is about to be.
local function sum(sheet: any, other: { [string]: string }, size: string?): Difficulty.Sum
	local real = { Place = sheet.spec.location, Monster = other.Monster or lineOf(sheet, "Monster").id, Twist = other.Twist or lineOf(sheet, "Twist").id, Task = sheet.task or "Catch", Target = other.Target or sheet.spec.target }
	local extra = {}
	for _, line in sheet.lines do
		if line.blank == "Office" or line.blank == "Company" then
			table.insert(extra, line.hard or Difficulty.of(if line.blank == "Office" then "Twist" else "Monster", line.id))
		end
	end
	return Difficulty.sum(real :: any, size, extra)
end

-- config: RunConfig, for what Overtime pays. problems: Contract.twists, in case the new one cannot happen here. dice: Blanks.dice. floors: how many storeys
-- this very building has. times: how many words of this contract were rewritten before.
-- Gives the plan, or nothing and the name of a notice.
function Rewrite.plan(sheet: any, blank: string, word: Word, config: any, problems: { string }, dice: (string, Random) -> (string, string), floors: number, times: number): (Plan?, string?)
	local place, old = sheet.spec.location, lineOf(sheet, blank)
	local random = Random.new(sheet.seed * 41 + times * 1009 + #blank)
	local id, fit, size, monster, scale, twists = word.id, nil :: string?, old.size :: string?, nil :: any, nil :: number?, nil :: { string }?
	if not id then -- nothing goes by that name, so head office picks one, as on the form
		for _ = 1, 30 do
			id = select(2, dice(blank, random))
			if id ~= old.id then
				break
			end
		end
	end
	local real = id :: string
	if blank == "Target" then
		local result = Fit.target(place, real)
		real, scale = result.id, result.scale
		fit = if result.form == "Whole" then nil else result.form
	elseif blank == "Monster" then
		local result = Fit.monster(place, real)
		real = result.id
		local new = Sizes.roll(result :: any, place, sheet.depth, sheet.seed + 131 * (times + 1), word.size)
		if floors > 1 and (new.form == "Outside" or Sizes.power((Fit.Rows.Monsters[real] :: any).power or 2, new.size) >= 4) then
			if result.form == "Outside" then -- there are people upstairs, so nothing comes through this ceiling
				return nil, "PenTooBig"
			end
			new = Sizes.make(result :: any, place, "Usual", random)
		end
		monster, size = new, new.size
		fit = if (result.form == "Whole" and new.form ~= "Outside") or (new.form == "Outside" and Fit.Rows.Places[place].has.Sky) then nil elseif new.form == "Outside" then "Outside" else result.form
	elseif blank == "Twist" then
		local others = {}
		for i = 2, #sheet.twists do
			table.insert(others, sheet.twists[i])
		end
		if not Fit.problem(place, real, others) then
			local from, found = random:NextInteger(1, #problems), nil :: string?
			for i = 0, #problems - 1 do
				local other = problems[(from + i) % #problems + 1]
				if other ~= old.id and Fit.problem(place, other, others) then
					found = other
					break
				end
			end
			if not found then
				return nil, "PenNot"
			end
			real, fit = found, "Swap"
		end
		twists = { real, table.unpack(others) }
	else
		return nil, "PenRent"
	end
	if real == old.id and (blank ~= "Monster" or size == old.size or not word.size) then -- a giant one instead of a small one is another monster
		return nil, "PenSame"
	end
	local before = sum(sheet, {}, lineOf(sheet, "Monster").size)
	local after = sum(sheet, { [blank] = real }, if blank == "Monster" then size else lineOf(sheet, "Monster").size)
	local was, now = table.find(sheet.twists, "Overtime") ~= nil, table.find(twists or sheet.twists, "Overtime") ~= nil
	local base = (sheet.penBase or sheet.pay / before.pay) * (if was == now then 1 elseif now then config.OvertimePay else 1 / config.OvertimePay)
	return {
		blank = blank, was = old.id, monster = monster, size = scale, target = if blank == "Target" then real else nil, twists = twists,
		overtime = now and not was, over = was and not now, hard = after.of, pay = math.max(1, math.floor(base * after.pay + 0.5)), base = base,
		line = {
			blank = blank, id = real, word = string.upper(word.word), by = word.by, swap = if word.id then nil else true, near = word.near, fit = fit, size = if blank == "Monster" then size else nil,
			clash = if blank == "Twist" and Meets.get(real, place) then Meets.Rows[real][place].line else nil,
			task = old.task, hard = if blank == "Twist" then Difficulty.problem(place, real) else Difficulty.of(blank :: any, real, if blank == "Monster" then size else nil), pen = true,
			old = if old.word and old.word ~= "" then old.word else string.upper((string.gsub(old.id, "(%l)(%u)", "%1 %2"))),
		},
	}, nil
end

-- Writes it onto the sheet that everybody reads. The same table stays in use, because many parts of a contract hold on to it.
function Rewrite.print(sheet: any, plan: Plan, number: number, at: number)
	local _, i = lineOf(sheet, plan.blank)
	sheet.lines = table.clone(sheet.lines)
	sheet.lines[i] = plan.line
	if plan.blank ~= "Target" and plan.pay > sheet.pay and not sheet.due then
		sheet.due = { hard = sheet.hard, pay = sheet.pay } -- more is only paid once the new word is really there
	end
	sheet.hard, sheet.pay, sheet.penBase = plan.hard, plan.pay, plan.base
	if plan.monster then
		sheet.monster = plan.monster
	elseif plan.twists then
		sheet.twists = plan.twists
		sheet.spec = table.clone(sheet.spec)
		sheet.spec.modifier = if table.find(plan.twists, "Overtime") then "Overtime" else "Normal"
	elseif plan.target then
		sheet.size = plan.size
		sheet.spec = table.clone(sheet.spec)
		sheet.spec.target = plan.target
	end
	sheet.pen = { n = number, blank = plan.blank, by = plan.line.by, at = at }
end

-- The contract ends. Whoever leaves before the new word has arrived is paid for the old one.
function Rewrite.settle(sheet: any)
	local due = sheet.due
	if due then
		sheet.hard, sheet.pay, sheet.due = math.min(sheet.hard, due.hard), math.min(sheet.pay, due.pay), nil
	end
end

return Rewrite
