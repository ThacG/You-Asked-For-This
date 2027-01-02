--!strict
-- The index: everything there is to discover, sorted into pages, and what discovering it brings. Nothing is typed twice: the entries come
-- from Items, Mutations, Difficulty, Finds and Nerve, so whatever is added there is in here too. What nobody can meet in the live game yet
-- (see Unfinished) is left out and not counted. Pure rules, shared by runs and the lobby. docs/plans/PROGRESSION.md has the numbers.
-- A book is what one player has: entry id -> { how many, best value, the day of the first one }. It is saved exactly like that.
--   S strange pair, see Index.Strange
--   I thing to take home  M mutation  B monster  O objective  P problem  X clash  F special find  T trophy  G active item or ability, see Index.gear
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Gear = require(script.Parent.Gear)
local Items = require(script.Parent.Items)
local Mutations = require(script.Parent.Mutations)
local run = ReplicatedStorage.Run :: any
local LootLife = require(run.LootLife)
local Meets = require(run.Meets)
local Difficulty = require(run.Difficulty) :: any
local Finds = require(run.Finds) :: any
local Nerve = require(run.Nerve) :: any
local Objectives = require(run.Objectives) :: any
local RunConfig = require(run.RunConfig) :: any
local RunText = require(run.RunText) :: any
local Unfinished = require(run.Unfinished) :: { [string]: { string } }

export type Entry = { id: string, page: string, kind: string, of: string, name: string, rank: number, rarity: string, line: string? } -- kind: the letter, of: the id in its own module
export type Page = { id: string, name: string, group: string, place: string?, entries: { string } } -- group: "Items", "Places", "Mutations", "World"
export type Book = { [string]: { number } }
export type Bonus = { sell: number, mutation: number, luck: { [string]: number } } -- all as shares: 0.02 is 2%. luck: by place
export type Seen = { id: string, count: number, best: number, day: number } -- best: for a thing to catch 1 once its wish was found, see Wishes
export type View = { id: string, open: { Seen }, locked: { number } } -- locked: only how rare each of them is

local Index = {}

Index.Prizes = { -- once for each new entry, by its rarity
	{ xp = 20, money = 10 }, { xp = 30, money = 20 }, { xp = 50, money = 40 }, { xp = 90, money = 80 }, { xp = 150, money = 150 }, { xp = 300, money = 300 },
} :: { { xp: number, money: number } }
Index.PageSell, Index.MostSell = 0.02, 0.3 -- each full page, and all of them together
Index.PlaceLuck = 0.1 -- a full page of a place: this much more often a find there is one rarity better
Index.Mutating = { { 0.25, 0.06 }, { 0.5, 0.12 }, { 0.75, 0.18 }, { 1, 0.25 } } -- share of all mutations, and how much likelier they become
Index.Milestones = { -- share of the whole index, and what of the shop comes with it
	{ at = 0.25, items = { "IndexCurious" } },
	{ at = 0.5, items = { "IndexWalking", "GlowArchive" } },
	{ at = 0.75, items = { "FilingCabinet" } },
	{ at = 1, items = { "IndexAll", "TrailPaper" } },
} :: { { at: number, items: { string } } }

local function held(blank: string, id: string): boolean
	return Unfinished[blank] ~= nil and table.find(Unfinished[blank], id) ~= nil
end

Index.Rows = {} :: { [string]: Entry }
Index.Pages = {} :: { Page }
Index.Count = 0
local pageOf: { [string]: Page } = {}

local function page(id: string, name: string, group: string, place: string?): (string, string, string, number, string?) -> ()
	local new: Page = { id = id, name = name, group = group, place = place, entries = {} }
	pageOf[id] = new
	return function(kind: string, of: string, called: string, rank: number, line: string?)
		local entry = { id = kind .. of, page = id, kind = kind, of = of, name = called, rank = rank, rarity = Items.Rarities[rank].id, line = line }
		Index.Rows[entry.id] = entry
		table.insert(new.entries, entry.id)
		Index.Count += 1
	end
end

-- How rare something is that has no rarity: a monster of difficulty 8 is worth as much as a legendary item.
local function rare(hard: number): number
	return if hard >= 10 then 6 elseif hard >= 8 then 5 elseif hard >= 7 then 4 elseif hard >= 5 then 3 elseif hard >= 4 then 2 else 1
end
local function lucky(chance: number): number
	return if chance >= 0.2 then 1 elseif chance >= 0.12 then 2 elseif chance >= 0.08 then 3 elseif chance >= 0.05 then 4 else 5
end
local function sentence(words: string): string
	return string.upper(string.sub(words, 1, 1)) .. string.lower(string.sub(words, 2))
end

local function item(add: any, kind: string)
	if not held("Item", kind) then
		local life = LootLife.Rows[kind] -- what it does, in place of its joke
		add("I", kind, Items.Rows[kind].name, Items.rank(kind), life and life.line)
	end
end

local add = page("General", "Found anywhere", "Items")
for kind in Items.General do
	item(add, kind)
end
add = page("Special", "Special things", "Items")
for kind in Items.Special do
	item(add, kind)
end
local places = {}
for place in Items.Places do
	if not held("Place", place) then
		table.insert(places, place)
	end
end
table.sort(places, function(a, b)
	return RunText.name(a) < RunText.name(b)
end)
for _, place in places do
	add = page(place, RunText.name(place), "Places", place)
	for _, kind in Items.Own[place] do
		item(add, kind)
	end
end
add = page("Mutations", "Mutations", "Mutations")
for _, row in Mutations.List do
	add("M", row.id, row.name, Mutations.rank(row.id), row.joke)
end
add = page("Monsters", "Monsters", "World")
for id, hard in Difficulty.List.Monster do
	if not held("Monster", id) then
		add("B", id, RunText.name(id), rare(hard), if RunText.MonsterTips[id] then RunText.MonsterTips[id][1] else nil)
	end
end
add = page("Objectives", "Objectives", "World")
for id, hard in Difficulty.List.Task do
	if not held("Objective", id) then
		add("O", id, RunText.name(id), rare(hard), Objectives.List[id].line)
	end
end
add = page("Catches", "Things to catch", "World")
for id, hard in Difficulty.List.Target do
	if not held("Target", id) then
		add("C", id, RunText.name(id), rare(hard))
	end
end
add = page("Problems", "Problems", "World")
for id, hard in Difficulty.List.Twist do
	if not held("Twist", id) then
		add("P", id, sentence(RunText.Twists[id].name), rare(hard), RunText.Twists[id].tip)
	end
end
add = page("Clashes", "CLASHES", "World")
for problem, clashes in Meets.Rows do
	for place, row in clashes do
		if not held("Place", place) and not held("Twist", problem) then
			add("X", string.sub(Meets.id(problem, place), 2), sentence(RunText.Twists[problem].name) .. " + " .. RunText.name(place), rare(Difficulty.problem(place, problem)), row.line)
		end
	end
end
add = page("Finds", "Secrets", "World")
for _, row in Finds.List do
	if not held("Place", row.place) then
		add("F", row.id, sentence(row.name), lucky(row.chance), row.tip)
	end
end
add = page("Gear", "Items & abilities", "Items")
local ranks = {}
for rank, rarity in Items.Rarities do
	ranks[rarity.id] = rank
end
for _, row in Gear.List do
	if row.ready then
		add("G", row.id, row.name, ranks[row.rarity], row.text)
	end
end
if RunConfig.DepthOn then -- without the tools nothing leaves a trophy
	add = page("Trophies", "Trophies", "Items")
	for id, row in Nerve.List do
		if not held("Monster", id) then
			add("T", id, row.trophy.name, 4, row.trophy.line)
		end
	end
end

-- Strange pairs: a page of its own that only the lobby's server can fill, see Strange there. An entry is a number and says nothing about what it
-- is. It gives what every new entry gives, but it is not part of the whole, so that a full index never depends on it.
Index.Strange = { id = "Strange", name = "STRANGE PAIRS", count = 12, rank = 5, line = "Two words that should never stand on the same contract." }
function Index.strange(number: number): string
	return "S" .. number
end
for number = 1, Index.Strange.count do
	local id = Index.strange(number)
	Index.Rows[id] = { id = id, page = Index.Strange.id, kind = "S", of = tostring(number), name = "Strange pair", rank = Index.Strange.rank, rarity = Items.Rarities[Index.Strange.rank].id, line = Index.Strange.line }
end

for _, id in { "General", "Special", "Trophies", "@", "Mutations", "Monsters", "Catches", "Objectives", "Problems", "Clashes", "Finds", "Gear" } do
	for _, one in if id == "@" then places else { id } do
		local new = pageOf[one]
		if new and #new.entries > 0 then
			table.insert(Index.Pages, new)
			table.sort(new.entries, function(a, b)
				local x, y = Index.Rows[a], Index.Rows[b]
				return if x.rank ~= y.rank then x.rank < y.rank elseif x.name ~= y.name then x.name < y.name else a < b
			end)
		end
	end
end

function Index.page(id: any): Page?
	local found = if type(id) == "string" then pageOf[id] else nil
	return if found and #found.entries > 0 then found else nil
end

-- The entry of something in a slot: an item or a trophy. Nil for tools and for what is not counted.
function Index.item(kind: string): string?
	local id = if string.sub(kind, 1, 6) == "Trophy" then "T" .. string.sub(kind, 7) else "I" .. kind
	return if Index.Rows[id] then id else nil
end

-- The entry of an active item or ability. It opens when somebody owns one or uses one, and its count is 1 for that and 1 for every use.
function Index.gear(id: any): string?
	local entry = if type(id) == "string" then "G" .. id else ""
	return if Index.Rows[entry] then entry else nil
end

function Index.day(time: number): number
	return time // 86400
end

local function whole(value: any, most: number): number
	local number = tonumber(value) or 0
	return if number == number then math.floor(math.clamp(number, 0, most)) else 0
end

-- Writes something down. True when it is new and counts. An id that is not known here is ignored, so that a request cannot fill a save.
function Index.add(book: Book, id: string, count: number, best: number?, day: number): boolean
	if not Index.Rows[id] or count < 1 then
		return false
	end
	local old = book[id]
	book[id] = { whole((if old then old[1] else 0) + count, 1e9), math.max(if old then old[2] else 0, whole(best, 1e12)), if old then old[3] else day }
	return old == nil
end

-- The same for things that may have been counted before, such as a look through an old stash. Doing it again changes nothing.
function Index.raise(book: Book, id: string, count: number, best: number?, day: number): boolean
	local old = book[id]
	return Index.add(book, id, if old then math.max(0, count - old[1]) else count, best, day)
end

-- Whatever a save says. Entries this version does not know stay, because a newer server may have written them, or one comes back.
function Index.clean(raw: any): Book
	local book: Book = {}
	for id, row in if type(raw) == "table" then raw else {} do
		if type(id) == "string" and type(row) == "table" then
			book[id] = { math.max(1, whole(row[1], 1e9)), whole(row[2], 1e12), whole(row[3], 1e6) }
		end
	end
	return book
end

-- How many of a page, or of everything.
function Index.count(book: Book, id: string?): (number, number)
	local have, of = 0, 0
	for _, one in Index.Pages do
		if id == nil or one.id == id then
			of += #one.entries
			for _, entry in one.entries do
				have += if book[entry] then 1 else 0
			end
		end
	end
	return have, of
end

function Index.share(book: Book, id: string?): number
	local have, of = Index.count(book, id)
	return if of > 0 then have / of else 0
end

function Index.prize(id: string): { xp: number, money: number }
	local row = Index.Rows[id]
	return if row then Index.Prizes[row.rank] else { xp = 0, money = 0 }
end

-- What a book is good for right now.
function Index.bonus(book: Book): Bonus
	local bonus: Bonus = { sell = 0, mutation = 0, luck = {} }
	for _, one in Index.Pages do
		if Index.share(book, one.id) >= 1 then
			bonus.sell += Index.PageSell
			if one.place then
				bonus.luck[one.place] = Index.PlaceLuck
			end
		end
	end
	bonus.sell = math.min(Index.MostSell, math.floor(bonus.sell * 100 + 0.5) / 100)
	local share = Index.share(book, "Mutations")
	for _, step in Index.Mutating do
		if share >= step[1] then
			bonus.mutation = step[2]
		end
	end
	return bonus
end

-- A map is shared, so the best bonus aboard counts for everybody, and two of the same do not add up. sell stays each player's own.
function Index.crew(list: { Bonus }): Bonus
	local best: Bonus = { sell = 0, mutation = 0, luck = {} }
	for _, one in list do
		best.mutation = math.max(best.mutation, one.mutation)
		for place, luck in one.luck do
			best.luck[place] = math.max(best.luck[place] or 0, luck)
		end
	end
	return best
end

-- Everything of the shop that this much of the index brings.
function Index.earned(book: Book): { string }
	local list, share = {}, Index.share(book)
	for _, step in Index.Milestones do
		if share >= step.at then
			table.move(step.items, 1, #step.items, #list + 1, list)
		end
	end
	return list
end

-- May somebody know that this page exists? The page of a place only opens once they worked there, so that the index gives no map away.
-- places: contracts by place, from the profile. Whoever has something from there has been there, too, even if it was never counted.
function Index.known(book: Book, places: any, id: string): boolean
	local one = Index.page(id)
	if not one or not one.place then
		return one ~= nil
	end
	return type(places) == "table" and (tonumber(places[one.place]) or 0) > 0 or (Index.count(book, id)) > 0
end

-- One page as its owner may see it. Of what is still locked a client learns only how rare it is, never which one is missing.
function Index.view(book: Book, id: string): View?
	local one = Index.page(id)
	if not one then
		return nil
	end
	local view: View = { id = id, open = {}, locked = {} }
	for _, entry in one.entries do
		local row = book[entry]
		if row then
			table.insert(view.open, { id = entry, count = row[1], best = row[2], day = row[3] })
		else
			table.insert(view.locked, Index.Rows[entry].rank)
		end
	end
	return view
end

return Index
