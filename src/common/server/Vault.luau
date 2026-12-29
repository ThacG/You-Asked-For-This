--!strict
-- One small door to saved data, used by the lobby and by runs. Published places use Roblox data stores.
-- Studio gets a STAND-IN that forgets everything when the server stops, so a playtest can never touch real saves.
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local Vault = {}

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

return Vault
