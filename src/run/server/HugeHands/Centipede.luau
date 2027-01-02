--!strict
-- The giant centipede on the real map: the way it runs, as text for every screen, the three loose laces, and a body that one bumps into
-- while it rests. Nobody is held and nobody is moved. What it does is decided in Creatures/Huge/Centipede, and HugeService calls this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local Centipede = require(script.Parent.Parent.Creatures.Huge.Centipede)
local Floor = require(script.Parent.Parent.Floor)
local Huge = require(ReplicatedStorage.Run.Huge)
local StateService = require(script.Parent.Parent.Services.StateService)

local Hand = { rules = Centipede, first = 10 }

local AGAIN = 1 -- seconds after which the screens are told again how far it is

local function tenth(n: number): number
	return math.round(n * 10) / 10
end

-- Its way, as the screens need it: how far along, and where in the world.
local function write(now: any, mind: any, host: any): string
	local list = {}
	for _, spot in mind.trail do
		local at = host.ground(now, spot.x, spot.z)
		table.insert(list, `{tenth(spot.s)},{tenth(at.X)},{tenth(at.Y + spot.h)},{tenth(at.Z)}`)
	end
	return table.concat(list, ";")
end

local function clear(beast: any)
	for _, part in beast.own.solid or {} do
		part:Destroy()
	end
	beast.own.solid = {}
end

-- What one bumps into. A piece with somebody in it stays open until they have stepped out, so nobody is pushed anywhere.
local function build(now: any, beast: any, host: any)
	local mind, solid = beast.mind, beast.own.solid
	for seg = 1, Huge.Long.pieces do
		local x, z, h, yaw = Centipede.piece(mind, seg)
		if solid[seg] or h > 2 or x * x + z * z < Centipede.Far ^ 2 then
			continue
		end
		local free = true
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root then
				local px, pz = Floor.map(root.Position)
				free = free and (px - x) ^ 2 + (pz - z) ^ 2 > 9 ^ 2
			end
		end
		if free then
			local part = Instance.new("Part")
			part.Name, part.Size = "HugeLong", Vector3.new(Huge.Long.wide, Huge.Long.high, Huge.Long.gap + 0.6)
			part.CFrame = CFrame.lookAlong(host.ground(now, x, z) + Vector3.yAxis * (h + Huge.Long.high / 2), host.way(yaw))
			part.Anchored, part.Transparency, part.CanTouch, part.CastShadow = true, 1, false, false
			part.Parent = now.map.folder
			solid[seg] = part
		end
	end
end

function Hand.start(now: any, beast: any, host: any)
	local part, mind, own = beast.part, beast.mind, beast.own
	own.solid, own.laces, own.laid, own.toldAt = {}, {}, -1, 0
	for i = 1, Huge.Long.need do
		own.laces[i] = host.button(part, Vector3.zero, "Tie together", "Loose laces", 0.8, function(player: Player)
			local lace = mind.laces[i]
			if not host.current(now, beast) or not lace then
				return
			end
			local at = Centipede.shoe(mind, lace.seg, lace.side)
			if not host.near(player, at.x, at.z, 12) then
				return
			end
			local clock = workspace:GetServerTimeNow()
			local left = Centipede.tie(mind, clock, i)
			if left then
				part:SetAttribute("Tied" .. i, true) -- at once, also the last one, before it trips
				part:SetAttribute("Knock", clock) -- for the sound
				if left > 0 then
					StateService.Tell(player, "LongTied", left)
				end
			end
		end)
		own.laces[i].MaxActivationDistance = 11
	end
end

function Hand.show(now: any, beast: any, changed: boolean, host: any)
	local part, mind, own, clock = beast.part, beast.mind, beast.own, workspace:GetServerTimeNow()
	if own.laid ~= mind.laid then
		own.laid = mind.laid
		part:SetAttribute("Trail", write(now, mind, host))
	end
	if changed or clock >= own.toldAt then
		own.toldAt = clock + AGAIN
		part:SetAttribute("Pace", if mind.mode == "Run" then mind.speed else 0)
		part:SetAttribute("GoAt", math.max(mind.goAt, clock))
		part:SetAttribute("Along", tenth(mind.s)) -- last
	end
	part:SetAttribute("Ties", mind.ties)
	for i, prompt in own.laces do
		local lace = mind.laces[i]
		local open = mind.mode == "Rest" and lace ~= nil and not lace.tied
		prompt.Enabled = open
		part:SetAttribute("Lace" .. i, if lace and mind.mode == "Rest" then lace.seg * lace.side else nil) -- less than nothing is its other side
		part:SetAttribute("Tied" .. i, if lace then lace.tied else nil)
		if open then
			local at = Centipede.shoe(mind, lace.seg, lace.side)
			prompt.Parent.WorldPosition = host.ground(now, at.x, at.z) + Vector3.yAxis * 2
		end
	end
	local lies = mind.mode == "Rest" or mind.mode == "Trip" or mind.mode == "Knot"
	if lies then
		build(now, beast, host)
	elseif next(own.solid) then
		clear(beast)
	end
	if mind.mode == "Run" and clock >= mind.goAt then
		host.around(now, mind.x, mind.z, 60, "LongComes")
	end
	if not changed then
		return
	elseif mind.mode == "Rest" then
		host.around(now, mind.x, mind.z, 110, "LongRests")
	elseif mind.mode == "Run" and mind.goAt > clock then
		host.around(now, mind.x, mind.z, 110, "LongOn")
	elseif mind.mode == "Knot" then
		local x, z = Centipede.piece(mind, Huge.Long.pieces // 2)
		host.gifts(now, beast, 3, { x = x, z = z }, 8, 26)
		host.reward(now, beast, "LongKnot")
	end
end

function Hand.stop(_: any, beast: any)
	clear(beast)
end

return Hand
