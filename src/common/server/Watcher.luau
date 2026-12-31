--!strict
-- Tells Roblox's own analytics how people get on, so that a step where many give up can be seen in Creator Hub. Only what happened in the
-- game: no names, no words anybody typed. It never waits, never raises an error and stops before Roblox's limit. Studio sends nothing.
-- Limits (create.roblox.com/docs/production/analytics): 120 events a minute and 20 more for each player, 100 names of events, three fields.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Watcher = {}

-- The first hours, in order. A step that comes again is ignored by Roblox.
Watcher.Steps = { "Joined", "TutorialBegun", "TutorialDone", "FirstContractWritten", "CapsuleLeft", "ObjectiveDone", "FirstSale", "SecondRun" }
Watcher.Contract = { "Dealt", "DoorsOpen", "ObjectiveDone", "Home" } -- every contract again

local sent: { number } = {} -- when, for the last minute
local told: { [Player]: { [string]: boolean } } = setmetatable({}, { __mode = "k" }) :: any

local function send(player: any, act: (service: any, player: Player) -> ())
	local who = if type(player) == "number" then Players:GetPlayerByUserId(player) else player
	if RunService:IsStudio() or not who or not who.Parent then
		return
	end
	local now = os.clock()
	while sent[1] and now - sent[1] > 60 do
		table.remove(sent, 1)
	end
	if #sent >= 100 + 15 * #Players:GetPlayers() then
		return
	end
	table.insert(sent, now)
	pcall(function()
		act(game:GetService("AnalyticsService"), who)
	end)
end

-- One step of the first hours. player: the player or their user ID.
function Watcher.join(player: any, step: string)
	local number = table.find(Watcher.Steps, step)
	local who = if type(player) == "number" then Players:GetPlayerByUserId(player) else player
	if not number or not who or (told[who] and told[who][step]) then
		return
	end
	told[who] = told[who] or {}
	told[who][step] = true
	send(who, function(service, one)
		service:LogOnboardingFunnelStepEvent(one, number, step)
	end)
end

-- One step of one contract. id: the run and the depth, so that every contract is a funnel of its own.
function Watcher.contract(player: Player, id: string, step: string)
	send(player, function(service, one)
		service:LogFunnelStepEvent(one, "Contract", id, table.find(Watcher.Contract, step), step)
	end)
end

-- Money that came or went. balance: what they have now. how: "Gameplay" or "Shop". what: for what, a short word of ours.
function Watcher.money(player: Player, amount: number, balance: number, how: string, what: string)
	if amount ~= 0 and amount == amount then
		send(player, function(service, one)
			local flow = if amount > 0 then Enum.AnalyticsEconomyFlowType.Source else Enum.AnalyticsEconomyFlowType.Sink
			service:LogEconomyEvent(one, flow, "Money", math.abs(amount), math.max(0, balance), (Enum.AnalyticsEconomyTransactionType :: any)[how].Name, what)
		end)
	end
end

-- The time clock. what: "Punch" with the number of the stamp, or "Parcel" with the number of the parcel. full: cards filled so far.
function Watcher.clock(player: Player, what: string, number: number, full: number)
	send(player, function(service, one)
		service:LogCustomEvent(one, "Clock" .. what, number, {
			[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = `{what} {number}`,
			[Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = `Cards {math.min(full, 6)}`,
		})
	end)
end

local function band(value: number, steps: { number }): string
	local from = 1
	for _, step in steps do
		if value < step then
			return `{from} to {step - 1}`
		end
		from = step
	end
	return `{from} or more`
end

-- How a contract ended: one event for each word, because an event has only three fields. Once for the whole crew.
-- one: place, monster, objective, problem, depth, difficulty, seconds, result.
function Watcher.result(player: Player, one: { [string]: any })
	local depth, hard = band(one.depth, { 2, 4, 7, 11 }), band(math.floor(one.difficulty), { 4, 6, 8 })
	for word, id in { Place = one.place, Monster = one.monster, Objective = one.objective, Problem = one.problem } do
		send(player, function(service, who)
			service:LogCustomEvent(who, "Contract" .. word, one.seconds, {
				[Enum.AnalyticsCustomFieldKeys.CustomField01.Name] = `{id} {one.result}`,
				[Enum.AnalyticsCustomFieldKeys.CustomField02.Name] = `Depth {depth}`,
				[Enum.AnalyticsCustomFieldKeys.CustomField03.Name] = `Difficulty {hard}`,
			})
		end)
	end
end

return Watcher
