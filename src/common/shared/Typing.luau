--!strict
-- When each letter of a spoken line appears, and when the voice mumbles with it. Words between two ~~ are typed, left standing for a moment
-- and deleted again before the line goes on. Pure rules, see BossTalk for what is seen and heard.
local Typing = {}

export type Mood = { speed: number, pitch: number, face: string, cry: string? } -- speed: letters a second. cry: heard once at the start
export type Part = { text: string, gone: boolean } -- gone: it is deleted again
-- One moment of a line, in seconds from its start: so many letters of this state are there. mumble: which one begins. wait, erase: what is going on
export type Beat = { at: number, state: number, letters: number, mumble: number?, wait: boolean?, erase: boolean? }
export type Plan = { states: { string }, beats: { Beat }, final: string, long: number } -- states: texts to lay out, so that no word jumps to another row while it is typed

Typing.Moods = {
	Calm = { speed = 34, pitch = 1, face = "Calm" },
	Phone = { speed = 34, pitch = 0.96, face = "Phone" },
	Happy = { speed = 40, pitch = 1.12, face = "Happy", cry = "BossHappy" },
	Angry = { speed = 44, pitch = 0.86, face = "Angry", cry = "BossAngry" },
	Surprised = { speed = 42, pitch = 1.22, face = "Surprised", cry = "BossSurprised" },
} :: { [string]: Mood }
Typing.Mumbles = 8 -- BossMumble1 to BossMumble8
Typing.Group = 3 -- letters that share one mumble
Typing.Pause = { [","] = 0.12, [":"] = 0.16, ["."] = 0.26, ["!"] = 0.26, ["?"] = 0.3 } :: { [string]: number }
Typing.Think = 0.5 -- seconds before something is deleted
Typing.Erase = 75 -- letters a second, faster than any mood types
local MARK = "~~"

function Typing.mood(name: string?): Mood
	return Typing.Moods[name or "Calm"] or Typing.Moods.Calm
end

local function letters(text: string): { string }
	local list = {}
	if not utf8.len(text) then -- broken text is shown byte by byte, and never stops anything
		return string.split(text, "")
	end
	for _, code in utf8.codes(text) do
		table.insert(list, utf8.char(code))
	end
	return list
end

-- A line in its pieces. A mark without a second one is no mark: its words stay, and the sign itself never shows.
function Typing.parse(line: string): { Part }
	local parts: { Part } = {}
	local kept = ""
	local function add(text: string, gone: boolean)
		if not gone then
			if (kept == "" or string.sub(kept, -1) == " ") and #parts > 0 then -- where something was taken out, one space is enough
				text = string.gsub(text, "^ +", "")
			end
			kept ..= text
		end
		if text ~= "" then
			table.insert(parts, { text = text, gone = gone })
		end
	end
	local at = 1
	while true do
		local open = string.find(line, MARK, at, true)
		local close = if open then string.find(line, MARK, open + #MARK, true) else nil
		if not open or not close then
			add((string.gsub(string.sub(line, at), MARK, "")), false)
			return parts
		end
		add(string.sub(line, at, open - 1), false)
		add(string.sub(line, open + #MARK, close - 1), true)
		at = close + #MARK
	end
end

-- What is left in the end. Whoever clicks ahead only ever sees this.
function Typing.final(line: string): string
	local text = ""
	for _, part in Typing.parse(line) do
		text ..= if part.gone then "" else part.text
	end
	return text
end

function Typing.plan(line: string, mood: string?): Plan
	local step = 1 / Typing.mood(mood).speed
	local plan: Plan = { states = { "" }, beats = {}, final = Typing.final(line), long = 0 }
	local now, kept, count = 0, "", 0 -- count: letters of kept
	local spoken, last, typed = 0, 0, 0
	for _, part in Typing.parse(line) do
		local list = letters(part.text)
		plan.states[#plan.states] = kept .. part.text
		for i, letter in list do
			typed += 1
			local beat: Beat = { at = now, state = #plan.states, letters = count + i }
			if string.find(letter, "[%w\128-\255]") then
				if spoken % Typing.Group == 0 then -- the same line always sounds the same, and never one mumble twice in a row
					local pick = (string.byte(letter) + typed) % Typing.Mumbles + 1
					last = if pick == last then pick % Typing.Mumbles + 1 else pick
					beat.mumble = last
				end
				spoken += 1
			elseif letter == " " then
				spoken = 0
			end
			table.insert(plan.beats, beat)
			now += step
			local pause = Typing.Pause[letter]
			if pause and list[i + 1] == " " then -- only the last of three dots, and not at the very end
				now += pause
			end
		end
		if part.gone then
			table.insert(plan.beats, { at = now, state = #plan.states, letters = count + #list, wait = true })
			now += Typing.Think
			for i = #list - 1, 0, -1 do
				table.insert(plan.beats, { at = now, state = #plan.states, letters = count + i, erase = true })
				now += 1 / Typing.Erase
			end
			table.insert(plan.states, kept)
			spoken = 0
		else
			kept ..= part.text
			count += #list
		end
	end
	plan.long = now
	return plan
end

-- The newest beat after this many seconds, 0 before the first one.
function Typing.beat(plan: Plan, seconds: number): number
	local low, high = 0, #plan.beats
	while low < high do
		local middle = (low + high + 1) // 2
		if plan.beats[middle].at <= seconds then
			low = middle
		else
			high = middle - 1
		end
	end
	return low
end

return Typing
