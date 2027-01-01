--!strict
-- The walking volcano on the real map: where its feet are, where it looks, and how dizzy it is. There is no button on it: one only has to
-- run. What it does is decided in Creatures/Huge/WalkingVolcano, and HugeService calls this.
local Players = game:GetService("Players")

local StateService = require(script.Parent.Parent.Services.StateService)
local WalkingVolcano = require(script.Parent.Parent.Creatures.Huge.WalkingVolcano)

local Hand = { rules = WalkingVolcano, first = 9 }

function Hand.show(now: any, beast: any, changed: boolean, host: any)
	local part, mind, own = beast.part, beast.mind, beast.own
	for i, leg in mind.legs do
		part:SetAttribute("Leg" .. i, host.ground(now, leg.x, leg.z))
	end
	local share = math.round(WalkingVolcano.share(mind) * 20) / 20
	part:SetAttribute("Turned", share)
	part:SetAttribute("Look", if mind.bearing then host.way(mind.bearing) else nil)
	if mind.mode == "Walk" or mind.mode == "Look" then
		host.around(now, mind.x, mind.z, 70, "PeakComes")
	end
	if share < 0.15 then
		own.told = nil
	elseif share >= 0.35 and not own.told and mind.eye ~= nil then -- whoever runs round it learns that it works
		own.told = true
		local player = Players:GetPlayerByUserId(mind.eye)
		if player then
			StateService.Tell(player, "PeakTurns")
		end
	end
	if not changed then
		return
	elseif mind.mode == "Heave" then
		host.around(now, mind.x, mind.z, 110, "PeakHeaves")
	elseif mind.mode == "Sit" then
		host.around(now, mind.x, mind.z, 110, "PeakRests")
	elseif mind.mode == "Nap" then
		local at = WalkingVolcano.front(mind)
		host.gifts(now, beast, 3, at, if mind.side then 0 else 15, if mind.side then 24 else 30)
		host.reward(now, beast, "PeakNaps")
	end
end

return Hand
