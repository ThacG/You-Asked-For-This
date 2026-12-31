--!strict
-- One small door to saved data, used by the lobby and by runs. Published places use Roblox data stores.
-- Studio gets a STAND-IN that forgets everything when the server stops, so a playtest can never touch real saves.
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Vault = {}

-- A list of numbers that can be read from the highest down. raise only ever makes a number larger, set writes any number. least, most: only numbers in between. room says whether Roblox still has
-- budget for one more request of that kind: "Read", "Write" or "List".
export type Ranks = {
	raise: (key: string, value: number) -> (), set: (key: string, value: number) -> (), top: (count: number, least: number?, most: number?) -> { { key: string, value: number } }, many: (keys: { string }) -> { [string]: number }, room: (kind: string) -> boolean,
}
export type Store = { read: (key: string) -> any, change: (key: string, how: (any) -> any?, userIds: { number }?) -> any }

Vault.IsStandIn = RunService:IsStudio()

function Vault.memory(): Store
	local data: { [string]: any } = {}
	return {
		read = function(key)
			return data[key]
		end,
		change = function(key, how)
			local new = how(data[key])
			if new ~= nil then
				data[key] = new
			end
			return data[key]
		end,
	}
end

-- Tries four times with growing pauses. The last error is passed on, so callers can tell the player.
local function stubborn(action: () -> any): any
	local problem: any
	for attempt = 1, 4 do
		local ok, result = pcall(action)
		if ok then
			return result
		end
		problem = result
		task.wait(attempt * attempt * 0.5)
	end
	error(problem, 0)
end

function Vault.open(name: string): Store
	if Vault.IsStandIn then
		return Vault.memory()
	end
	local store = DataStoreService:GetDataStore(name)
	return {
		read = function(key)
			return stubborn(function()
				return (store:GetAsync(key))
			end)
		end,
		change = function(key, how, userIds)
			return stubborn(function()
				return (store:UpdateAsync(key, function(old)
					local new = how(old)
					return new, userIds
				end))
			end)
		end,
	}
end

function Vault.memoryRanks(): Ranks
	local data: { [string]: number } = {}
	return {
		raise = function(key, value)
			data[key] = math.max(data[key] or value, value)
		end,
		set = function(key, value)
			data[key] = value
		end,
		top = function(count, least, most)
			local list = {}
			for key, value in data do
				if value >= (least or value) and value <= (most or value) then
					table.insert(list, { key = key, value = value })
				end
			end
			table.sort(list, function(a, b)
				return a.value > b.value
			end)
			return table.move(list, 1, math.min(count, #list), 1, {})
		end,
		many = function(keys)
			local found = {}
			for _, key in keys do
				found[key] = data[key]
			end
			return found
		end,
		room = function()
			return true
		end,
	}
end

-- These numbers can wait, so nothing is tried twice here. Whoever asks looks at room first and comes back later.
function Vault.ranks(name: string): Ranks
	if Vault.IsStandIn then
		return Vault.memoryRanks()
	end
	local store = DataStoreService:GetOrderedDataStore(name)
	return {
		raise = function(key, value)
			store:UpdateAsync(key, function(old)
				return if type(old) == "number" and old >= value then nil else value
			end)
		end,
		set = function(key, value)
			store:UpdateAsync(key, function(old)
				return if old == value then nil else value
			end)
		end,
		top = function(count, least, most)
			local list = {}
			for _, entry in store:GetSortedAsync(false, count, least, most):GetCurrentPage() do
				table.insert(list, { key = entry.key, value = entry.value })
			end
			return list
		end,
		many = function(keys)
			local found = {}
			for key, entry in (store :: any):BatchGetAsync(keys) do
				found[key] = entry.value
			end
			return found
		end,
		room = function(kind)
			return DataStoreService:GetRequestBudgetForRequestType((Enum.DataStoreRequestType :: any)["Ordered" .. kind]) > 3
		end,
	}
end

return Vault
