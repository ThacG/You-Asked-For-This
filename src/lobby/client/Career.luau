--!strict
-- What the server knows about one's own way up, asked for once and kept: the career, everything owned, the pages of the index and the files
-- of others. The screens only ever talk to this. The interface is in docs/plans/PROGRESSION.md.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Pile = require(ReplicatedStorage:WaitForChild("Lobby"):WaitForChild("Pile"))

local Career = {}
export type Answer = { ok: boolean, reason: string?, [string]: any }

local remote: RemoteFunction? = nil
local mine: any = nil
local heard: { (any) -> () } = {}
local things: { Pile.Thing }? = nil
local asking = false

-- Always an answer, also when nobody is there to give one.
function Career.call(action: string, ...: any): Answer
	local office = ReplicatedStorage:WaitForChild("Office")
	remote = remote or office:WaitForChild("Career", 15) :: RemoteFunction?
	if not remote then
		return { ok = false, reason = "Failed" }
	end
	local args = table.pack(...)
	local ok, answer = pcall(function()
		return (remote :: RemoteFunction):InvokeServer(action, table.unpack(args, 1, args.n))
	end)
	return if ok and type(answer) == "table" then answer else { ok = false, reason = "Failed" }
end

local function take(new: any)
	if type(new) == "table" and not (mine and type(new.rev) == "number" and new.rev < (mine.rev or 0)) then
		mine = new
		for _, act in heard do
			task.spawn(act, new)
		end
	end
end

-- act runs now, if something is known already, and after every change.
function Career.follow(act: (any) -> ())
	table.insert(heard, act)
	if mine then
		task.spawn(act, mine)
	end
end

function Career.now(): any
	return mine
end

-- Everything one owns, in parts of a thousand. nil: the server did not answer.
function Career.stash(again: boolean?): { Pile.Thing }?
	while asking do
		task.wait()
	end
	if things and not again and #things == (Players.LocalPlayer:GetAttribute("Stash") or #things) then -- something may have arrived since
		return things
	end
	asking = true
	local list: { Pile.Thing }, from: number? = {}, nil
	repeat
		local answer = Career.call("Stash", from)
		if not answer.ok or type(answer.items) ~= "table" then
			asking = false
			return nil
		end
		for _, one in answer.items do
			table.insert(list, one)
		end
		from = if answer.next ~= from then answer.next else nil
	until not from
	things, asking = list, false
	return list
end

-- The next look asks the server again.
function Career.forget()
	things = nil
end

-- Takes out what is gone, so that a sale does not fetch everything anew.
function Career.drop(numbers: { number })
	local gone = {}
	for _, i in numbers do
		gone[i] = true
	end
	local left = {}
	for _, one in things or {} do
		if not gone[one.i] then
			table.insert(left, one)
		end
	end
	things = if things then left else nil
end

function Career.start()
	(ReplicatedStorage:WaitForChild("Office"):WaitForChild("News") :: RemoteEvent).OnClientEvent:Connect(function(what: string, value: any)
		if what == "Career" then
			take(value)
		end
	end)
	task.spawn(function()
		take(Career.call("Mine").career)
	end)
end

return Career
