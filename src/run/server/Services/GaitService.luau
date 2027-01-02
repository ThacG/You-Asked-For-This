--!strict
-- Sprint, walk and sneak. The client asks, the server decides, keeps the energy and sets the speed.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local Cruise = require(ReplicatedStorage.Run.Cruise)
local GearRules = require(ReplicatedStorage.Run.GearRules)
local Kinds = require(script.Parent.Parent.Creatures.Kinds)
local ProblemService = require(script.Parent.ProblemService)
local Pool = require(ReplicatedStorage.Run.Pool)
local Rides = require(ReplicatedStorage.Run.Rides)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)

local GaitService = {}

local TICK = 0.1
type Legs = { want: string, energy: number, spent: boolean, asks: number }
local legs: { [Player]: Legs } = {}

local function of(player: Player): Legs
	local mine = legs[player]
	if not mine then
		mine = { want = "Walk", energy = 1, spent = false, asks = 0 }
		legs[player] = mine
	end
	return mine
end

-- What this player may do right now.
local function gait(player: Player, mine: Legs): string
	local clock = workspace:GetServerTimeNow()
	if (player:GetAttribute("Crash") or 0) > clock and (player:GetAttribute("Rush") or 0) <= clock then
		return "Walk" -- after a gumball, see CandyActs
	end
	return if mine.want == "Sprint" and (mine.spent or (player:GetAttribute("Carrying") and not player:GetAttribute("Light")) or player:GetAttribute("Frog")) then "Walk" else mine.want
end

local function apply(player: Player, mine: Legs)
	local humanoid = Body.humanoid(player)
	local now = gait(player, mine)
	player:SetAttribute("Gait", now)
	player:SetAttribute("Energy", math.round(mine.energy * 50) / 50)
	player:SetAttribute("Spent", mine.spent)
	if humanoid then
		local speed = (RunConfig.Speed :: any)[now]
		if player:GetAttribute("Carrying") and not player:GetAttribute("Light") then
			speed = math.min(speed, RunConfig.Speed.Carry * (player:GetAttribute("PerkCarry") or 1)) -- Perk…: from the office shop, see Perks
			speed = math.max(speed, math.min(RunConfig.Speed.Walk, speed * (player:GetAttribute("LootPace") or 1))) -- what rolls or got lighter, see LootLife
		else
			speed *= player:GetAttribute("LootPace") or 1
		end
		speed *= ProblemService.Legs(player) * (player:GetAttribute("Pace") or 1) -- Pace: from the target nearby, see TrickService
		if player:GetAttribute("Frog") then
			speed *= Kinds.Frog.legs
		end
		if (player:GetAttribute("SlowUntil") or 0) > workspace:GetServerTimeNow() then
			speed *= Kinds.Slow
		end
		if player:GetAttribute("Surf") then -- the board does the work
			speed = math.max(speed, RunConfig.Speed.Walk * player:GetAttribute("Surf"))
		elseif player:GetAttribute("Wade") and not player:GetAttribute("LootWade") then
			speed *= player:GetAttribute("Wade")
		elseif player:GetAttribute("Sand") then -- the pyramid comes down, see PyramidService
			speed *= player:GetAttribute("Sand")
		end
		if player:GetAttribute("Carrying") then
			speed *= player:GetAttribute("Heft") or 1 -- a hard thing is a heavy thing, see Toughness
		end
		if (player:GetAttribute("Sauna") or 0) > workspace:GetServerTimeNow() then -- nice and warm, see PoolActs
			speed *= Pool.Sauna.pace
		end
		if (player:GetAttribute("Buffet") or 0) > workspace:GetServerTimeNow() then -- espresso jelly, see CruiseActs
			speed *= Cruise.Dome.pace
		end
		if (player:GetAttribute("Snack") or 0) > workspace:GetServerTimeNow() then -- from a prize stall, see RideActs
			speed *= Rides.Snack.pace
		end
		speed *= player:GetAttribute("Glue") or 1 -- a puddle, see TrapService
		speed *= player:GetAttribute("Deadline") or 1 -- charging the final deadline
		speed *= (player:GetAttribute("Promoted") or 1) ^ 0.35 -- a giant: long steps, but slow ones
		speed *= GearRules.legs(player, workspace:GetServerTimeNow()) -- Overtime and the espresso, and what comes after them
		if player:GetAttribute("FormsStill") or player:GetAttribute("Frozen") or math.max(player:GetAttribute("Pinned") or 0, player:GetAttribute("Hugged") or 0, player:GetAttribute("Stuck") or 0) > workspace:GetServerTimeNow() then
			speed = 0
		end
		if humanoid.WalkSpeed ~= speed then
			humanoid.WalkSpeed = speed
		end
	end
end

-- How much breath is left, and some of it back, as a share of all of it.
function GaitService.Energy(player: Player): number
	return of(player).energy
end

function GaitService.Boost(player: Player, share: number)
	local mine = of(player)
	mine.energy = math.min(1, mine.energy + share)
	mine.spent = mine.spent and mine.energy < RunConfig.Energy.Again
end

function GaitService.Ask(player: Player, want: any)
	if want ~= "Sprint" and want ~= "Sneak" and want ~= "Walk" then
		return
	end
	local mine = of(player)
	mine.asks += 1
	if mine.asks > 12 then -- more presses in a second than any thumb can make
		return
	end
	mine.want = want
	player:SetAttribute("Hurry", want == "Sprint" or nil) -- asking to run, even with full arms: it blows out a candle
	apply(player, mine)
end

function GaitService.Start()
	Players.PlayerRemoving:Connect(function(player)
		legs[player] = nil
	end)
	while true do
		for _, player in Players:GetPlayers() do
			local mine = of(player)
			mine.asks = math.max(0, mine.asks - 12 * TICK)
			local root, humanoid = Body.root(player), Body.humanoid(player)
			local moving = root ~= nil and humanoid ~= nil and not humanoid.Sit and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 4
			if (player:GetAttribute("Rush") or 0) > workspace:GetServerTimeNow() or GearRules.running(player, workspace:GetServerTimeNow()) then
				mine.energy, mine.spent = 1, false -- sugar does not get tired
			elseif GearRules.drowsy(player, workspace:GetServerTimeNow()) then -- and coffee does in the end
				mine.energy, mine.spent = 0, true
			elseif gait(player, mine) == "Sprint" and moving then
				mine.energy = math.max(0, mine.energy - TICK / (RunConfig.Energy.Lasts * (player:GetAttribute("PerkSprint") or 1)))
				mine.spent = mine.energy == 0
			else
				mine.energy = math.min(1, mine.energy + TICK * (player:GetAttribute("PerkRefill") or 1) / RunConfig.Energy.Back)
				mine.spent = mine.spent and mine.energy < RunConfig.Energy.Again
			end
			apply(player, mine)
		end
		task.wait(TICK)
	end
end

return GaitService
