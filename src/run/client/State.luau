--!strict
-- What the server says about the run, ready to use. Tables arrive as text and are decoded once per change.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RunText = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunText"))

local State = {}
local folder = ReplicatedStorage:WaitForChild("RunState") :: Configuration
local cache: { [string]: { text: string, value: any } } = {}

State.Notice = folder:WaitForChild("Notice") :: RemoteEvent
local request = folder:WaitForChild("Request") :: RemoteEvent

function State.get(name: string): any
	return folder:GetAttribute(name)
end

function State.list(name: string): any
	local text = folder:GetAttribute(name)
	if type(text) ~= "string" then
		if name == "Sheet" then
			RunText.Other = nil
		end
		return nil
	end
	local known = cache[name]
	if not known or known.text ~= text then
		known = { text = text, value = HttpService:JSONDecode(text) }
		cache[name] = known
		if name == "Sheet" then -- a contract may have names of its own
			RunText.Other = known.value and known.value.extra and known.value.extra.names
		end
	end
	return known.value
end

function State.on(names: { string }, act: () -> ())
	for _, name in names do
		folder:GetAttributeChangedSignal(name):Connect(act)
	end
	task.defer(act)
end

function State.ask(action: string, first: any?, second: any?, third: any?)
	request:FireServer(action, first, second, third)
end

function State.me(): any
	for _, mate in State.list("Crew") or {} do
		if mate.id == Players.LocalPlayer.UserId then
			return mate
		end
	end
	return nil
end

-- My items in one place: "Hand", "Locker" or everybody's "Cargo".
function State.items(place: string): { any }
	local list = {}
	for _, item in State.list("Items") or {} do
		if item.place == place and (place == "Cargo" or item.owner == Players.LocalPlayer.UserId) then
			table.insert(list, item)
		end
	end
	return list
end

function State.left(): number?
	local ends = State.get("EndsAt")
	return if ends then math.max(0, ends - workspace:GetServerTimeNow()) else nil
end

return State
