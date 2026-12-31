--!strict
-- The leaderboards. One number per player and board in Roblox's ordered data stores. It only ever goes up, so a repeated or late message
-- does no harm. Only Money goes down as well: it is what somebody owns right now, written again whenever it changed (Thac, 1 January 2027). Reading is rare and shared by the whole server. When Roblox has no budget left, the old list stays.
local Players = game:GetService("Players")
local UserService = game:GetService("UserService")

local Daily = require(game:GetService("ReplicatedStorage").Common.Daily)
local Profile = require(script.Parent.Profile)
local Vault = require(script.Parent.Vault)

local Boards = {}

export type Row = { rank: number, id: number, name: string, score: number, item: Thing? } -- item: on the board of finds
export type Thing = { k: string, v: number, m: { string }? }
type Score = { id: number, score: number, item: Thing? }

Boards.Names = { "Depth", "Money", "Contracts", "Find", "Daily", "DailyBefore" }
Boards.Show = 25
Boards.Stores = { Depth = Vault.ranks("TopDepth"), Money = Vault.ranks("TopMoney"), Contracts = Vault.ranks("TopContracts"), Find = Vault.ranks("TopFind2") } :: { [string]: Vault.Ranks }
-- The contract of the day: two stores take turns, one for the even days and one for the odd ones. A score is written as day * 10,000 + score,
-- so it only ever goes up, and what is left from the days before is out of range.
local DAILY = { [0] = Vault.ranks("TopDaily0"), [1] = Vault.ranks("TopDaily1") }
Boards.Stores.Daily, Boards.Stores.DailyBefore = DAILY[0], DAILY[1] -- only so that the names are known. Which one it is depends on the day.
local SPAN = 10000
-- Best finds of before 1 January 2027 counted for everybody who ever held a thing. They stay in TopFind, and the new board begins empty.
Boards.Posted = { Find = "Find2" } :: { [string]: string } -- under which name a profile remembers what it has written

-- Where a board is today, and what has to be taken off its numbers.
local function where(board: string): (Vault.Ranks, number)
	if board == "Daily" or board == "DailyBefore" then
		local day = Daily.day(Boards.time()) - (if board == "Daily" then 0 else 1)
		return DAILY[day % 2], day * SPAN
	end
	return Boards.Stores[board], 0
end

function Boards.time(): number
	return os.time()
end

local FRIENDS = 200 -- at most this many friends are looked up, 100 at a time
local FRESH = 3600 -- seconds a name is remembered
local names: { [number]: { name: string, at: number } } = {}
local lists: { [string]: { rows: { Row }, at: number, base: number } } = {}
local things: { [number]: Thing } = {} -- the best find of whoever is on that board

local function key(userId: number): string
	return `User_{userId}`
end

-- cash: what they can spend now.
function Boards.scores(profile: { [string]: any }, cash: number): { [string]: number }
	local stats, daily = profile.stats or {}, profile.daily or {}
	local today = Daily.day(Boards.time())
	return {
		Depth = stats.depth, Money = cash, Contracts = stats.contracts, Find = if profile.best then profile.best.v else 0,
		Daily = if daily.bestDay == today then daily.best else 0, DailyBefore = if daily.bestDay == today - 1 then daily.best else 0,
	}
end

-- Writes what is better than the boards know. What does not fit into the budget, or fails, is tried again when the player joins the lobby.
-- Yields. Returns the scores the boards have now.
-- Returned under the names that posted uses.
function Boards.post(userId: number, profile: { [string]: any }, cash: number, posted: { [string]: number }): { [string]: number }
	local done: { [string]: number } = {}
	for board, own in Boards.scores(profile, cash) do
		local store, base = where(board)
		local slot = if base > 0 then "Daily" else Boards.Posted[board] or board
		local score = if own > 0 then base + own else own
		local before = math.max(posted[slot] or 0, base)
		local new = if board == "Money" then score ~= before else score > before
		if new and store.room("Write") and store.room("Read") then
			local ok, problem = pcall(if board == "Money" then store.set else store.raise, key(userId), score)
			if ok then
				done[slot] = math.max(done[slot] or 0, score)
				if board == "Find" then
					things[userId] = profile.best
				end
				Boards.note(board, userId, own)
			else
				warn("[Boards]", board, "could not be written:", problem)
			end
		end
	end
	if next(done) then
		pcall(Profile.posted, userId, done) -- if this fails they are written once more, and that changes nothing
	end
	return done
end

-- The only line that asks Roblox for names. Tests put a pretend version here.
function Boards.lookUp(ids: { number }): { { Id: number, DisplayName: string } }
	return UserService:GetUserInfosByUserIdsAsync(ids)
end

-- Names for a list of scores. Whoever is here is known already, everybody else is asked for together.
local function name(list: { Score }): { Row }
	local unknown, now = {}, os.clock()
	for _, entry in list do
		local here = Players:GetPlayerByUserId(entry.id)
		if here then
			names[entry.id] = { name = here.DisplayName, at = now }
		elseif not names[entry.id] or now - names[entry.id].at > FRESH then
			table.insert(unknown, entry.id)
		end
	end
	if #unknown > 0 then
		local ok, found = pcall(Boards.lookUp, unknown)
		for _, info in if ok then found else {} do
			names[info.Id] = { name = info.DisplayName, at = now }
		end
	end
	local rows = {}
	for index, entry in list do
		local known = names[entry.id]
		rows[index] = { rank = if index > 1 and list[index - 1].score == entry.score then rows[index - 1].rank else index, id = entry.id, name = if known then known.name else "A colleague", score = entry.score, item = entry.item }
	end
	return rows
end

-- Best first, ties by the lower ID so that the order never jumps.
function Boards.order(list: { Score }, most: number): { Score }
	table.sort(list, function(a, b)
		return if a.score == b.score then a.id < b.id else a.score > b.score
	end)
	return table.move(list, 1, math.min(most, #list), 1, {})
end

-- What exactly somebody has found. Their own profile knows it, so nothing has to be written twice. Read once for each score. Yields.
local function find(userId: number, score: number): Thing?
	local known = things[userId]
	if not known or known.v ~= score then
		local ok, profile = pcall(Profile.read, userId)
		known = if ok then profile.best else nil
		things[userId] = known :: any
	end
	return if known and known.v == score then known else nil
end

-- Reads one global board again. Yields. false: the old list stays.
function Boards.refresh(board: string, now: number): boolean
	local store, base = where(board)
	if not store.room("List") then
		return false
	end
	local ok, found
	if base > 0 then
		ok, found = pcall(store.top, Boards.Show, base + 1, base + SPAN - 1)
	else
		ok, found = pcall(store.top, Boards.Show)
	end
	if not ok then
		warn("[Boards]", board, "could not be read:", found)
		return false
	end
	local list = {}
	for _, entry in found do
		local id = tonumber(string.match(entry.key, "^User_(%-?%d+)$"))
		if id and entry.value > 0 then
			table.insert(list, { id = id, score = entry.value - base, item = if board == "Find" then find(id, entry.value) else nil })
		end
	end
	lists[board] = { rows = name(Boards.order(list, Boards.Show)), at = now, base = base }
	return true
end

-- Puts a new score into the list this server has already, so nobody waits minutes for their own.
function Boards.note(board: string, userId: number, score: number)
	local known = lists[board]
	if not known or known.base ~= select(2, where(board)) then -- a list from yesterday
		return
	end
	local list: { Score } = {}
	for _, row in known.rows do
		if row.id ~= userId then
			table.insert(list, { id = row.id, score = row.score, item = row.item })
		end
	end
	if score > 0 then
		table.insert(list, { id = userId, score = score, item = if board == "Find" then things[userId] else nil })
	end
	known.rows = name(Boards.order(list, Boards.Show))
end

function Boards.global(board: string): ({ Row }?, number?)
	local list = lists[board]
	if list and list.base == select(2, where(board)) then
		return list.rows, list.at
	end
	return nil, nil
end

-- One player among their friends who have played. ids: from GetFriendsWhoPlayedAsync. Yields, and errors when Roblox does not answer.
function Boards.friends(board: string, userId: number, mine: number, ids: { number }): { Row }?
	local store, base = where(board)
	local list: { Score } = if mine > 0 then { { id = userId, score = mine, item = if board == "Find" then find(userId, mine) else nil } } else {}
	for first = 1, math.min(#ids, FRIENDS), 100 do
		if not store.room("Read") then
			return nil
		end
		local keys, whose = {}, {}
		for index = first, math.min(first + 99, #ids, FRIENDS) do
			local id = ids[index]
			if id ~= userId then
				table.insert(keys, key(id))
				whose[key(id)] = id
			end
		end
		for found, score in if #keys > 0 then store.many(keys) else {} do
			if whose[found] and score > base and (base == 0 or score < base + SPAN) then
				table.insert(list, { id = whose[found], score = score - base })
			end
		end
	end
	list = Boards.order(list, Boards.Show)
	for _, entry in if board == "Find" then list else {} do
		entry.item = entry.item or find(entry.id, entry.score)
	end
	return name(list)
end

return Boards
