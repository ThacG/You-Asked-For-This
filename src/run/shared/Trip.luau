--!strict
-- A way that is known from its first moment: from here to there, this long, and maybe in an arc. The server writes it on the part once and
-- goes on moving the part in its own steps, because its word counts. Every screen works out the same way for every frame, see GlideController,
-- so neither the thing nor a camera that follows it ever jerks.
local Trip = {}

Trip.Tag = "Trip"

-- high: how far above the straight line it is half way.
function Trip.at(from: CFrame, to: CFrame, share: number, high: number?): CFrame
	local t = math.clamp(share, 0, 1)
	return from:Lerp(to, t) + Vector3.yAxis * (high or 0) * math.sin(math.pi * t)
end

-- starts: on the clock of the server, workspace:GetServerTimeNow().
function Trip.start(part: BasePart, from: CFrame, to: CFrame, starts: number, lasts: number, high: number?)
	part:SetAttribute("TripFrom", from)
	part:SetAttribute("TripTo", to)
	part:SetAttribute("TripLasts", lasts)
	part:SetAttribute("TripHigh", high)
	part:SetAttribute("Trip", starts) -- last, because screens wait for it
	part:AddTag(Trip.Tag)
end

-- It has arrived, or something else has it now. Before the part is put anywhere else.
function Trip.stop(part: BasePart)
	if part:GetAttribute("Trip") then
		part:RemoveTag(Trip.Tag)
		for _, name in { "Trip", "TripFrom", "TripTo", "TripLasts", "TripHigh" } do
			part:SetAttribute(name, nil)
		end
	end
end

-- Where a part is on its trip. Nothing: it is not on one.
function Trip.of(part: BasePart, now: number): CFrame?
	local starts, lasts = part:GetAttribute("Trip"), part:GetAttribute("TripLasts")
	local from, to = part:GetAttribute("TripFrom"), part:GetAttribute("TripTo")
	if type(starts) ~= "number" or type(lasts) ~= "number" or typeof(from) ~= "CFrame" or typeof(to) ~= "CFrame" then
		return nil
	end
	return Trip.at(from, to, (now - starts) / math.max(lasts, 1e-3), part:GetAttribute("TripHigh") :: number?)
end

return Trip
