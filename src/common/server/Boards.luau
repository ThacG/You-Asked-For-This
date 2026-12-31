--!strict
-- The leaderboards. One number per player and board in Roblox's ordered data stores. It only ever goes up, so a repeated or late message
-- does no harm. Only Money goes down as well: it is what somebody owns right now, written again whenever it changed (Thac, 1 January 2027). Reading is rare and shared by the whole server. When Roblox has no budget left, the old list stays.
local Players = game:GetService("Players")
local UserService = game:GetService("UserService")

local Profile = require(script.Parent.Profile)
local Vault = require(script.Parent.Vault)

local Boards = {}

export type Row = { rank: number, id: number, name: string, score: number }
type Score = { id: number, score: number }

Boards.Names = { "Depth", "Money", "Contracts", "Find" }
Boards.Show = 25
Boards.Stores = { Depth = Vault.ranks("TopDepth"), Money = Vault.ranks("TopMoney"), Contracts = Vault.ranks("TopContracts"), Find = Vault.ranks("TopFind") } :: { [string]: Vault.Ranks }

local FRIENDS = 200 -- at most this many friends are looked up, 100 at a time
local FRESH = 3600 -- seconds a name is remembered
local names: { [number]: { name: string, at: number } } = {}
local lists: { [string]: { rows: { Row }, at: number } } = {}

local function key(userId: number): string
	return `User_{userId}`
end

-- cash: what they can spend now.
function Boards.scores(stats: { [string]: any }, cash: number): { [string]: number }
	return { Depth = stats.depth, Money = cash, Contracts = stats.contracts, Find = stats.bestFind or 0 }
end

-- Writes what is better than the boards know. What does not fit into the budget, or fails, is tried again when the player joins the lobby.
-- Yields. Returns the scores the boards have now.
function Boards.post(userId: number, stats: { [string]: any }, cash: number, posted: { [string]: number }): { [string]: number }
	local done: { [string]: number } = {}
	for board, score in Boards.scores(stats, cash) do
		local store, before = Boards.Stores[board], posted[board] or 0
		local new = if board == "Money" then score ~= before else score > before
		if new and store.room("Write") and store.room("Read") then
			local ok, problem = pcall(if board == "Money" then store.set else store.raise, key(userId), score)
			if ok then
				done[board] = score
				Boards.note(board, userId, score)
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
		rows[index] = { rank = if index > 1 and list[index - 1].score == entry.score then rows[index - 1].rank else index, id = entry.id, name = if known then known.name else "A colleague", score = entry.score }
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

-- Reads one global board again. Yields. false: the old list stays.
function Boards.refresh(board: string, now: number): boolean
	local store = Boards.Stores[board]
	if not store.room("List") then
		return false
	end
	local ok, found = pcall(store.top, Boards.Show)
	if not ok then
		warn("[Boards]", board, "could not be read:", found)
		return false
	end
	local list = {}
	for _, entry in found do
		local id = tonumber(string.match(entry.key, "^User_(%-?%d+)$"))
		if id and entry.value > 0 then
			table.insert(list, { id = id, score = entry.value })
		end
	end
	lists[board] = { rows = name(Boards.order(list, Boards.Show)), at = now }
	return true
end

-- Puts a new score into the list this server has already, so nobody waits minutes for their own.
function Boards.note(board: string, userId: number, score: number)
	local known = lists[board]
	if not known then
		return
	end
	local list: { Score } = {}
	for _, row in known.rows do
		if row.id ~= userId then
			table.insert(list, { id = row.id, score = row.score })
		end
	end
	if score > 0 then
		table.insert(list, { id = userId, score = score })
	end
	known.rows = name(Boards.order(list, Boards.Show))
end

function Boards.global(board: string): ({ Row }?, number?)
	local list = lists[board]
	if list then
		return list.rows, list.at
	end
	return nil, nil
end

-- One player among their friends who have played. ids: from GetFriendsWhoPlayedAsync. Yields, and errors when Roblox does not answer.
function Boards.friends(board: string, userId: number, mine: number, ids: { number }): { Row }?
	local store = Boards.Stores[board]
	local list: { Score } = if mine > 0 then { { id = userId, score = mine } } else {}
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
			if whose[found] and score > 0 then
				table.insert(list, { id = whose[found], score = score })
			end
		end
	end
	return name(Boards.order(list, Boards.Show))
end

return Boards
