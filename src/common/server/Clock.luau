--!strict
-- Measures how long somebody really plays. Time stands still when they neither moved nor pressed anything for five minutes, see TimeCard.
-- One watch for each player and visit. Perks keeps it and saves what it says, a run hands it to Tally.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Daily = require(ReplicatedStorage.Common.Daily)
local TimeCard = require(ReplicatedStorage.Common.TimeCard)
local Vault = require(script.Parent.Vault)

local Clock = {}

export type Watch = { days: { [number]: number }, active: number, looked: number, at: Vector3?, facing: Vector3? } -- days: seconds by UTC day. active: when they last did something

-- The day in UTC. Workspace attribute DevDay, in Studio only: this many days later, to try out the card.
function Clock.day(): number
	local later = if Vault.IsStandIn then workspace:GetAttribute("DevDay") else nil
	return Daily.day(os.time()) + (if type(later) == "number" then math.floor(later) else 0)
end

function Clock.new(): Watch
	local played = if Vault.IsStandIn then workspace:GetAttribute("DevPlayed") else nil -- Studio only: begin with this many minutes
	return { days = if type(played) == "number" then { [Clock.day()] = played * 60 } else {}, active = os.clock(), looked = os.clock(), at = nil, facing = nil }
end

function Clock.press(watch: Watch)
	watch.active = os.clock()
end

function Clock.awake(watch: Watch): boolean
	return os.clock() - watch.active <= TimeCard.Idle
end

-- Once a second or so.
function Clock.look(watch: Watch, player: Player)
	local now = os.clock()
	local dt = math.clamp(now - watch.looked, 0, 5)
	watch.looked = now
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		local at, facing = root.Position, root.CFrame.LookVector
		if watch.at and ((at - watch.at).Magnitude > 0.5 or (facing - (watch.facing :: Vector3)).Magnitude > 0.1) then
			watch.active = now
		end
		watch.at, watch.facing = at, facing
	end
	if Clock.awake(watch) then
		local day = Clock.day()
		watch.days[day] = (watch.days[day] or 0) + dt
	end
end

-- The saved card with the time of this visit in it. Changes nothing that is saved.
function Clock.live(raw: any, visit: string, watch: Watch): TimeCard.State
	local state = TimeCard.clean(raw)
	for _, day in Clock.order(watch.days) do
		TimeCard.put(state, day, visit, watch.days[day])
	end
	return state
end

function Clock.order(days: { [any]: number }): { number }
	local list = {}
	for day in days do
		table.insert(list, day)
	end
	table.sort(list)
	return list
end

return Clock
