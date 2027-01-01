--!strict
-- Head office uses the same desk as a written form, without player words or Extras.
local Replicated = game:GetService("ReplicatedStorage")
local Modes = require(Replicated.Common.Modes)
local Blanks = require(Replicated.Run.Blanks)
local Difficulty = require(Replicated.Run.Difficulty)
local Fit = require(Replicated.Run.Fit)
local Places = require(Replicated.Run.Places)
local Held = require(Replicated.Run.Unfinished)
local Lands = require(script.Parent.Open.Lands)
local Field = require(script.Parent.Open.Field)

local Quick = {}
local mode = Modes.Quick

function Quick.small(id: string): boolean
	local land = Lands.List[id]
	return land ~= nil and land.wide <= 8 and land.deep <= 8 and Places.Floors[id] == 1
end

local printed: { [string]: { [string]: string } } = {}
for kind, things in Blanks.Things do
	printed[kind] = {}
	for _, thing in things do printed[kind][thing.id] = thing.words[1] end
end

local function finished(kind: string, id: string): boolean
	return not table.find(Held[kind] or {}, id)
end

-- Draw from the easy, middle or hard end of each word list. Sort before rolling so a restored ballot agrees.
local function pool(kind: Difficulty.Blank, low: number, high: number): { string }
	local out = {}
	for id, points in Difficulty.List[kind] do
		if (kind == "Task" or printed[kind][id]) and points >= low and points <= high and finished(if kind == "Task" then "Objective" else kind, id)
			and (kind ~= "Place" or not mode.small or Quick.small(id)) then
			table.insert(out, id)
		end
	end
	table.sort(out)
	return out
end

local tiers = {}
for i, band in { { 1, 3 }, { 4, 6 }, { 7, 10 } } do
	local low, high = band[1], band[2]
	tiers[i] = {
		Place = pool("Place", low, high), Monster = pool("Monster", low, high),
		Twist = pool("Twist", low, high), Target = pool("Target", low, high), Task = pool("Task", low, high),
	}
end

function Quick.valid(sheet: any): boolean
	if table.find(sheet.twists, "Overtime") or not finished("Objective", sheet.task) or not Quick.small(sheet.spec.location) then return false end
	for _, line in sheet.lines do
		local kind = if line.blank == "Office" then "Twist" elseif line.blank == "Company" then "Monster" else line.blank
		if line.fit or not finished(kind, line.id) then return false end
	end
	return true
end

function Quick.roll(compose: any, seed: number, crew: number): { any }
	local random = Random.new(seed)
	local function pick(list: { string }): string
		return list[random:NextInteger(1, #list)]
	end
	local trio: { any } = {}
	for tier, choices in tiers do
		local place = pick(choices.Place)
		for attempt = 1, 64 do
			local words: any = {}
			for _, kind in { "Place", "Monster", "Twist", "Target" } do
				local id = if kind == "Place" then place else pick((choices :: any)[kind])
				words[kind] = { id = id, word = printed[kind][id], size = if kind == "Monster" then "Usual" else nil }
			end
			if not Fit.problem(place, words.Twist.id, {}) then continue end
			local sheet = compose(random:NextInteger(1, 9999999), (mode.pay :: { number })[tier], crew, words, pick(choices.Task))
			if not Quick.valid(sheet) or (tier > 1 and sheet.hard <= trio[tier - 1].hard) then continue end
			local plan = Field.of(place).plan(sheet.seed)
			-- Reserve a minute for the objective and any lock. Keep the printed clock through map setup and reload.
			sheet.limit = mode.longest
			sheet.seconds = math.min(sheet.limit, Places.time(place, plan.seconds) + 60)
			sheet.quickTime = sheet.seconds
			trio[tier] = sheet
			break
		end
		assert(trio[tier], "No finished Quick shift contract for " .. place)
	end
	return trio
end

return Quick
