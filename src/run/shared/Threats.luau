--!strict
-- Where a threat is at a given moment. The server uses it to decide hits and every client uses it to draw the same thing smoothly.
-- A threat sweeps along one axis. Noise can lure it sideways: it drifts from LureFrom to LureTo, starting at LureAt.
export type Threat = { paused: number?, kind: string, axis: "X" | "Z", from: number, to: number, period: number, offset: number, home: number, lureFrom: number, lureTo: number, lureAt: number }

local Threats = {}

Threats.Kinds = {
	Microwave = { name = "Hot microwave", size = Vector3.new(6, 4, 4), reach = 5, color = Color3.fromHex("EF4364") },
	Trolley = { name = "Runaway trolley", size = Vector3.new(4, 4, 6), reach = 4.2, color = Color3.fromHex("FF6A3D") },
}
Threats.DRIFT = 1.4 -- seconds a lured threat needs to change lanes

function Threats.lane(threat: Threat, now: number): number
	local t = math.clamp((now - threat.lureAt) / Threats.DRIFT, 0, 1)
	return threat.lureFrom + (threat.lureTo - threat.lureFrom) * t * t * (3 - 2 * t)
end

-- The position on the map's floor, before the map is placed in the world.
function Threats.at(threat: Threat, now: number): Vector3
	now = threat.paused or now
	local middle, reach = (threat.from + threat.to) / 2, (threat.to - threat.from) / 2
	local along = middle + reach * math.sin((now / threat.period + threat.offset) * math.pi * 2)
	local lane = Threats.lane(threat, now)
	return if threat.axis == "X" then Vector3.new(along, 0, lane) else Vector3.new(lane, 0, along)
end

function Threats.lure(threat: Threat, lane: number, now: number)
	threat.lureFrom, threat.lureTo, threat.lureAt = Threats.lane(threat, now), lane, now
end

function Threats.write(threat: Threat, part: Instance)
	for key, value in threat :: any do
		part:SetAttribute(key, value)
	end
end

function Threats.read(part: Instance): Threat
	return part:GetAttributes() :: any
end

return Threats
