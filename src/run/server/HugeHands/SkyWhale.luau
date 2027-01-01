--!strict
-- The sky whale on the real map: who sits in which armchair, the pepper mill, and what it has eaten, for the room in its belly. What it
-- does is decided in Creatures/Huge/SkyWhale, and HugeService calls this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Huge = require(ReplicatedStorage.Run.Huge)
local SkyWhale = require(script.Parent.Parent.Creatures.Huge.SkyWhale)
local StateService = require(script.Parent.Parent.Services.StateService)

local Hand = { rules = SkyWhale, first = 9, took = "WhaleIn", out = "WhaleOut", most = 22 }

local function left(): number?
	local state = ReplicatedStorage:FindFirstChild("RunState")
	local ends = if state then state:GetAttribute("EndsAt") :: number? else nil
	return if ends then ends - workspace:GetServerTimeNow() else nil
end

function Hand.start(now: any, beast: any, host: any)
	local mind, own = beast.mind, beast.own
	local middle = Vector3.new(0, Huge.Whale.room, 0)
	local function may(player: Player): boolean
		local hold = host.of(player)
		return host.current(now, beast) and hold ~= nil and hold.beast == beast and not hold.flyAt
	end
	own.mill = host.button(beast.part, middle, "Grind", "Pepper mill", 0.4, function(player: Player)
		if may(player) then
			local clock = workspace:GetServerTimeNow()
			local more = SkyWhale.grind(mind, clock, player.UserId)
			if more then
				beast.part:SetAttribute("Knock", clock) -- for the sound
				if more > 0 then
					StateService.Tell(player, "WhalePepper", more)
				end
			end
		end
	end)
	own.down = host.button(beast.part, middle, "Get off", "Way out", 0, function(player: Player)
		if may(player) then
			SkyWhale.off(mind, player.UserId)
		end
	end, true)
	own.told = {} :: { [any]: number }
	own.mill.MaxActivationDistance, own.down.MaxActivationDistance = 24, 24
end

function Hand.show(now: any, beast: any, changed: boolean, host: any)
	local part, mind, own, clock = beast.part, beast.mind, beast.own, workspace:GetServerTimeNow()
	part:SetAttribute("Mouth", if mind.mouth then host.ground(now, mind.mouth.x, mind.mouth.z) else nil)
	part:SetAttribute("Belly", table.concat(mind.belly, ","))
	local up = false
	for id, since in mind.riders do
		if clock >= since + Huge.Whale.rise then
			up = true
			local player = Players:GetPlayerByUserId(id)
			if player and own.told[id] ~= since then
				own.told[id] = since
				StateService.Tell(player, Hand.took)
			end
		end
	end
	own.mill.Enabled = up and (mind.mode == "Swim" or mind.mode == "Suck")
	own.down.Enabled = up
	if mind.mode == "Swim" then
		host.around(now, mind.x, mind.z, 60, "WhaleComes")
	end
	if not changed then
		return
	elseif mind.mode == "Sneeze" then
		host.around(now, mind.x, mind.z, 80, "WhaleAchoo")
	elseif mind.mode == "Dizzy" then
		host.gifts(now, beast, 3, mind, if mind.hole then 0 else 6, 24)
		host.reward(now, beast, "WhaleSneezed")
	end
end

-- The swirl got hold of somebody, see CurseService.Struck.
function Hand.grab(now: any, player: Player, _: string, host: any)
	local clock, character = workspace:GetServerTimeNow(), player.Character
	local root = character and character.PrimaryPart
	for _, beast in now.beasts do
		local mind = beast.mind
		local near = root and ((root.Position - beast.part.Position) * Vector3.new(1, 0, 1)).Magnitude < SkyWhale.Reach + 20
		if near and SkyWhale.board(mind, clock, player.UserId, left()) then
			local used = {}
			for id in mind.riders do
				local other = Players:GetPlayerByUserId(id)
				if other and other ~= player then
					used[other:GetAttribute("HugeVine") or 0] = true
				end
			end
			local seat = 1
			while used[seat] do
				seat += 1
			end
			player:SetAttribute("HugeVine", seat) -- which armchair
			if not host.take(now, player, beast) then
				mind.riders[player.UserId] = nil
				player:SetAttribute("HugeVine", nil)
			end
			return
		end
	end
end

-- In their armchair. Their own screen does it smoothly, see HugeBodies.
function Hand.hold(_: any, player: Player, hold: any, clock: number)
	if clock >= hold.placed then
		hold.placed = clock + 0.3
		local t = math.clamp((clock - hold.since) / Huge.Whale.rise, 0, 1);
		(player.Character :: Model):PivotTo(hold.beast.part.CFrame * CFrame.new(0, Huge.Whale.room * t + 3, 0))
	end
end

function Hand.from(_: any, beast: any, _: Player): Vector3
	return beast.part.Position + Vector3.yAxis * (Huge.Whale.room - 8)
end

return Hand
