--!strict
-- The jellyfish of the sky on the real map: who hangs on which thread, what they see from up there, the cord that one can take down, and
-- the spark. What it does is decided in Creatures/Huge/Jellyfish, and HugeService calls this.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Huge = require(ReplicatedStorage.Run.Huge)
local Jellyfish = require(script.Parent.Parent.Creatures.Huge.Jellyfish)
local Pings = require(script.Parent.Parent.Pings)
local StateService = require(script.Parent.Parent.Services.StateService)

local Hand = { rules = Jellyfish, first = 9, took = "JellyUp", out = "JellyDown", most = 16 }

local SHOWN = 8 -- seconds the crew goes on seeing what somebody saw from up there

-- Which thread somebody hangs on, and how high they are by now.
local function hook(beast: any, id: any, clock: number): (any, number)
	for _, thread in beast.mind.threads do
		if thread.holds == id then
			local t = math.clamp((clock - thread.since) / Huge.Jelly.rise, 0, 1)
			return thread, Huge.Jelly.up * t * t * (3 - 2 * t)
		end
	end
	return nil, Huge.Jelly.up
end

function Hand.start(now: any, beast: any, host: any)
	local mind, own = beast.mind, beast.own
	local middle = Vector3.new(0, Huge.Jelly.up, 0)
	local function may(player: Player): boolean
		local hold = host.of(player)
		return host.current(now, beast) and hold ~= nil and hold.beast == beast and not hold.flyAt
	end
	own.cord = host.button(beast.part, middle, "Take the cord", "Lamp", 0.5, function(player: Player)
		if may(player) and Jellyfish.pull(mind, workspace:GetServerTimeNow(), player.UserId) then
			StateService.Tell(player, "JellyCord")
		end
	end)
	own.down = host.button(beast.part, middle, "Let go", "Thread", 0, function(player: Player)
		if may(player) then
			Jellyfish.off(mind, workspace:GetServerTimeNow(), player.UserId)
		end
	end, true)
	own.cord.MaxActivationDistance, own.down.MaxActivationDistance = 24, 24
	own.seen = {} :: { [any]: boolean }
end

function Hand.show(now: any, beast: any, changed: boolean, host: any)
	local part, mind, own, clock = beast.part, beast.mind, beast.own, workspace:GetServerTimeNow()
	part:SetAttribute("Ring", mind.ring)
	part:SetAttribute("Cord", if mind.cord then host.ground(now, mind.cord.x, mind.cord.z) else nil)
	local up = false
	for i, thread in mind.threads do
		part:SetAttribute("Cargo" .. i, thread.cargo)
		part:SetAttribute("Lift" .. i, if thread.holds ~= nil then thread.since else nil)
		local player = if thread.holds ~= nil then Players:GetPlayerByUserId(thread.holds) else nil
		if not player then
			continue
		end
		player:SetAttribute("HugeVine", i)
		if clock >= thread.since + Huge.Jelly.rise then
			up = true
			local target = if host.target then host.target() else nil
			if target then -- from up there one sees everything, and so does the crew
				Pings.add("Jelly", target, clock + SHOWN)
			end
			if not own.seen[thread.holds] then
				own.seen[thread.holds] = true
				StateService.Tell(player, "JellySee")
			end
		end
	end
	for id in own.seen do
		if not mind.riders[id] then
			own.seen[id] = nil
		end
	end
	own.cord.Enabled = up and not mind.cord and (mind.mode == "Drift" or mind.mode == "Charge")
	own.down.Enabled = up
	for _, id in mind.zaps do
		local player = Players:GetPlayerByUserId(id)
		if player then
			host.hurt(player, Jellyfish.Zap)
			StateService.Tell(player, "JellyZap")
		end
	end
	table.clear(mind.zaps)
	if not changed then
		return
	elseif mind.mode == "Charge" then
		host.around(now, mind.x, mind.z, 60, if mind.cord then "JellyEarth" else "JellyCharge")
	elseif mind.mode == "Dim" then
		host.gifts(now, beast, 3, mind, if mind.hole then 0 else 6, 22)
		host.reward(now, beast, "JellyDim")
	end
end

-- On the end of their thread. Their own screen does it smoothly, see HugeBodies.
function Hand.hold(now: any, player: Player, hold: any, clock: number, host: any)
	if clock >= hold.placed then
		hold.placed = clock + 0.3
		local thread, high = hook(hold.beast, player.UserId, clock)
		if thread then
			(player.Character :: Model):PivotTo(CFrame.new(host.ground(now, thread.x, thread.z) + Vector3.yAxis * (high + 3)) * hold.back.Rotation)
		end
	end
end

function Hand.from(_: any, _: any, player: Player): Vector3
	local root = player.Character and (player.Character :: Model).PrimaryPart
	return if root then root.Position else Vector3.zero
end

return Hand
