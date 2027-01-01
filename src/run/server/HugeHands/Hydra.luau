--!strict
-- The hydra on the real map: which necks are tied, which two pull at the same thing, and what it loses when it sulks. There is nothing
-- to press and nobody is held. What it does is decided in Creatures/Huge/Hydra, and HugeService calls this.
local Hydra = require(script.Parent.Parent.Creatures.Huge.Hydra)

local Hand = { rules = Hydra, first = 8 }

function Hand.start(_: any, beast: any)
	beast.own.total = 0
end

function Hand.show(now: any, beast: any, changed: boolean, host: any)
	local part, mind, own, clock = beast.part, beast.mind, beast.own, workspace:GetServerTimeNow()
	for i, head in mind.heads do
		part:SetAttribute("Knot" .. i, if clock < head.knot then head.with else nil)
		if Hydra.Heads[i].sleeps then
			part:SetAttribute("Up" .. i, clock < head.upTill)
		end
	end
	part:SetAttribute("TearA", if mind.tear then mind.tear.a else nil)
	part:SetAttribute("TearB", if mind.tear then mind.tear.b else nil)
	local from = Hydra.from(mind)
	if mind.mode == "Visit" or (mind.mode == "Roam" and clock >= mind.until_) then
		host.around(now, from.x, from.z, Hydra.Reach, "HydraComes")
	end
	if mind.total ~= own.total then
		own.total = mind.total
		if mind.mode ~= "Sulk" then
			host.around(now, from.x, from.z, 110, "HydraKnot")
		end
	end
	if changed and mind.mode == "Sulk" then
		local side = mind.side
		local at = if side then { x = side.x - side.outX * 10, z = side.z - side.outZ * 10 } else mind
		host.gifts(now, beast, 3, at, if side then 0 else 14, if side then 20 else 28)
		host.reward(now, beast, "HydraSulks")
	end
end

return Hand
