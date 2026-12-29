--!strict
-- Tells the studio which words players write that the game does not have yet, and how often. Yuki keeps the list, see /words in Discord.
-- Only words that passed Roblox's text filter get here, and no names or IDs leave. The game never waits for an answer.
-- Needs the secret RunConfig.Words.Secret in Creator Hub, and HTTP requests allowed. Without them the words wait in a data store.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local Vault = require(ServerScriptService.Common.Vault)
local Words = require(script.Parent.Parent.Words)

local WordService = {}

local store = Vault.open("Words")
local box: Words.Box = {}
local queue: { Words.Batch } = {}
local sending = false

-- Studio stays quiet unless a test says where to send: Workspace attributes DevWordsUrl and DevWordsKey.
local function door(): (string?, any)
	if RunService:IsStudio() then
		return workspace:GetAttribute("DevWordsUrl") :: string?, workspace:GetAttribute("DevWordsKey")
	end
	local ok, secret = pcall(function()
		return HttpService:GetSecret(RunConfig.Words.Secret)
	end)
	return RunConfig.Words.Url, if ok then secret else nil
end

-- Call with what one player handed in. Words with an id are ours already, unless that was only the closest thing.
function WordService.Count(words: { [string]: { word: string, id: string?, near: boolean? } })
	for blank, word in words do
		if not word.id or word.near then
			Words.add(box, blank, word.word)
		end
	end
end

-- Sends what there is. Stops at the first batch nobody takes and leaves it for later.
function WordService.Flush()
	if sending then
		return
	end
	sending = true
	Words.pack(box, queue, function()
		return HttpService:GenerateGUID(false)
	end)
	local url, key = door()
	while url and key and queue[1] do
		local batch = queue[1]
		local ok, answer = pcall(function()
			return HttpService:RequestAsync({
				Url = url, Method = "POST", Body = HttpService:JSONEncode(batch),
				Headers = { ["Content-Type"] = "application/json", ["x-game-key"] = key },
			})
		end)
		local next_ = Words.after(ok, if ok then answer.StatusCode else 0)
		if next_ == "keep" then
			break -- later, or on the next server
		end
		local at = table.find(queue, batch)
		if at then
			table.remove(queue, at)
		end
	end
	sending = false
end

-- What could not be sent waits for whichever server starts next.
local function put()
	if #queue > 0 then
		local mine = table.clone(queue)
		pcall(store.change, "Waiting", function(old)
			local all = old or {}
			for _, batch in mine do
				table.insert(all, batch)
			end
			while #all > Words.Keep do
				table.remove(all, 1)
			end
			return all
		end)
	end
end

function WordService.Start()
	task.spawn(function()
		local waiting: { Words.Batch } = {}
		pcall(store.change, "Waiting", function(old)
			waiting = old or {}
			return if #waiting > 0 then {} else nil
		end)
		for _, batch in waiting do
			table.insert(queue, batch)
		end
		while true do
			task.wait(if RunService:IsStudio() then 5 else RunConfig.Words.Every)
			WordService.Flush()
		end
	end)
	game:BindToClose(function()
		WordService.Flush()
		put()
	end)
end

return WordService
