--!strict
-- The chapters of the mode Story. What they are is not in here: they come from an optional module, see Extras, and without it there is no
-- such mode. This file only knows what a chapter has to look like, who may play which one, and what a profile remembers of them.
-- Nothing in here is ever sent to a client, except the name of a chapter to somebody who has opened it.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Extras = require(script.Parent.Extras)
local Rows = require(ReplicatedStorage.Common.Rows)

local Chapters = {}

-- number: 1, 2, 3 ... without a gap. place and seed: always the same map. monster: who hunts from the start, or nobody.
-- minutes: what it is worth. bonus: times as much money, 1 without it. hard: 1 to 10, like every word. checks: checkpoints after the start, one or two. lives: the place does what it always does, such as the air under water.
-- lines: the printed contract. goods: a row for what there is to wear, see Rows. wear: its id.
-- build: build(threshold, sheet) gives a map of its own, as Maps/Outdoors returns one. Without it the place builds its usual one.
-- film: film(when, facts) gives a film as data, see Reel, and the things that are in it. when: "before" or "after".
-- play: play(stage) gives what happens out there, see StoryService.
export type Chapter = {
	number: number, title: string, place: string, seed: number, monster: { [string]: any }?, target: string?, minutes: number, bonus: number?, hard: number, checks: number, lives: boolean?,
	lines: { any }, goal: string, tips: { string }, names: { [string]: string }?, tune: string?, wear: string, goods: { [string]: any },
	build: ((threshold: CFrame, sheet: any) -> any)?, film: (when: string, facts: any) -> (any, { Instance }?), play: (stage: any) -> any,
}
-- done: how often each chapter was finished, by its number as text. at: the one they are in the middle of, and its checkpoint.
export type Progress = { done: { [string]: number }, at: { n: number, k: number }? }

local known: { Chapter }? = nil

local function sound(one: any): boolean
	return type(one) == "table" and type(one.number) == "number" and type(one.title) == "string" and type(one.place) == "string" and type(one.seed) == "number"
		and type(one.minutes) == "number" and one.minutes > 0 and type(one.hard) == "number" and type(one.checks) == "number" and one.checks >= 1
		and type(one.lines) == "table" and type(one.goal) == "string" and type(one.tips) == "table" and Rows.is(one.wear)
		and type(one.goods) == "table" and type(one.film) == "function" and type(one.play) == "function"
end

-- All chapters, in their order. It ends at the first one that is missing or broken, because the next one could never be opened.
function Chapters.list(): { Chapter }
	if known then
		return known
	end
	local by, list = {}, {}
	local given = Extras.call("Story", "List")
	for _, one in if type(given) == "table" then given else {} do
		if sound(one) then
			by[one.number] = one
		else
			warn("[Chapters] this chapter is not complete:", type(one) == "table" and one.number)
		end
	end
	while by[#list + 1] do
		table.insert(list, by[#list + 1])
		Rows.learn(by[#list].goods)
	end
	known = list
	return list
end

function Chapters.forget() -- for tests
	known = nil
end

function Chapters.get(number: any): Chapter?
	return if type(number) == "number" then Chapters.list()[number] else nil
end

-- Can the mode be played here? studio: also while it is unfinished.
function Chapters.ready(studio: boolean): boolean
	return #Chapters.list() > 0 and (studio or Extras.call("Story", "Finished") == true)
end

-- What a profile knows ------------------------------------------------------------------------------------------

local function whole(value: any): number
	return if type(value) == "number" and value == value and value > 0 then math.min(math.floor(value), 1e6) else 0
end

function Chapters.clean(saved: any): Progress
	local new: Progress = { done = {}, at = nil }
	if type(saved) ~= "table" then
		return new
	end
	for number, count in if type(saved.done) == "table" then saved.done else {} do
		if type(number) == "string" and whole(count) > 0 then
			new.done[number] = whole(count)
		end
	end
	local at = saved.at
	if type(at) == "table" and whole(at.n) > 0 and whole(at.k) > 0 then
		new.at = { n = whole(at.n), k = whole(at.k) }
	end
	return new
end

function Chapters.done(progress: Progress, number: number): number
	return progress.done[tostring(number)] or 0
end

-- The first one is open to everybody, each other one after the one before it. One that was played with somebody else stays open.
function Chapters.open(progress: Progress, number: any): boolean
	return Chapters.get(number) ~= nil and (number == 1 or Chapters.done(progress, number - 1) > 0 or Chapters.done(progress, number) > 0)
end

-- Where somebody goes on: in the middle of a chapter, or at the first one they have not finished, or at the last one there is.
function Chapters.newest(progress: Progress): number
	local at = progress.at
	if at and Chapters.open(progress, at.n) then
		return at.n
	end
	local last = 1
	for number in Chapters.list() do
		if Chapters.open(progress, number) then
			last = number
			if Chapters.done(progress, number) == 0 then
				break
			end
		end
	end
	return last
end

-- Where this person begins a chapter: its number, and the checkpoint they have reached in it. wanted: what they picked. Only what they have
-- opened, or the newest one that is.
function Chapters.start(progress: Progress, wanted: any): { n: number, k: number }?
	local number = if Chapters.open(progress, wanted) then wanted else Chapters.newest(progress)
	local chapter = Chapters.get(number)
	if not chapter then
		return nil
	end
	local at = progress.at
	return { n = number, k = if at and at.n == number then math.min(at.k, chapter.checks) else 0 }
end

-- The chapters somebody has opened, for their own screen. Of the others nobody hears.
function Chapters.shelf(progress: Progress): { any }
	local list = {}
	for number, chapter in Chapters.list() do
		if Chapters.open(progress, number) then
			table.insert(list, { n = number, title = chapter.title, done = Chapters.done(progress, number) > 0, going = progress.at ~= nil and progress.at.n == number })
		end
	end
	return list
end

-- A run is over. one: n, k (the last checkpoint) and won. Gives what is remembered from now on.
function Chapters.take(progress: Progress, one: any): Progress
	local new = Chapters.clean(progress)
	local number, check = whole(one.n), whole(one.k)
	if number == 0 then
		return new
	elseif one.won == true then
		new.done[tostring(number)] = Chapters.done(new, number) + 1
		if new.at and new.at.n == number then
			new.at = nil
		end
	elseif check > 0 and not (new.at and new.at.n == number and new.at.k > check) then
		new.at = { n = number, k = check }
	end
	return new
end

return Chapters
