--!strict
-- Who has which borrowed tool. Pure rules without parts or players. A tool stands on the rack, is with somebody, lies on the floor or is
-- lost. What lies about or is lost stands on the rack again after a while, as used as it was, so no contract ever gets stuck.
local Tools = require(game:GetService("ReplicatedStorage").Run.Tools)

local Rack = {}

export type Unit = { id: number, place: string, by: any?, at: any?, back: number?, tool: Tools.Tool, on: boolean } -- place: Rack, Hand, Floor or Lost. on: switched on
export type Rack = { name: string?, units: { Unit } }

function Rack.new(task: string, crew: number): Rack
	local rack: Rack = { name = Tools.For[task], units = {} }
	Rack.grow(rack, crew)
	return rack
end

-- Somebody came late, and now there are three of them. Gives true when another tool came out for them.
function Rack.grow(rack: Rack, crew: number): boolean
	local name, more = rack.name, false
	while name and #rack.units < Tools.many(name, crew) do
		table.insert(rack.units, { id = #rack.units + 1, place = "Rack", by = nil, at = nil, back = nil, tool = Tools.new(name, true), on = false })
		more = true
	end
	return more
end

function Rack.of(rack: Rack, who: any): Unit?
	for _, unit in rack.units do
		if unit.place == "Hand" and unit.by == who then
			return unit
		end
	end
	return nil
end

-- One each. False and why when it stays where it is.
function Rack.take(rack: Rack, id: any, who: any): (boolean, string?)
	local unit = rack.units[id]
	if not unit or (unit.place ~= "Rack" and unit.place ~= "Floor") then
		return false, nil
	elseif Rack.of(rack, who) then
		return false, "KitOne"
	end
	unit.place, unit.by, unit.at, unit.back = "Hand", who, nil, nil
	return true, nil
end

-- They put it down, fall over or leave. aboard: it goes straight back onto the rack. at: where it lies, or nothing when nobody knows.
function Rack.leave(rack: Rack, who: any, aboard: boolean, now: number, at: any?): Unit?
	local unit = Rack.of(rack, who)
	if unit then
		unit.by, unit.on, unit.at = nil, false, if aboard then nil else at
		unit.place = if aboard then "Rack" elseif at then "Floor" else "Lost"
		unit.back = if aboard then nil else now + Tools.Back
	end
	return unit
end

-- Gives what is back on the rack.
function Rack.step(rack: Rack, now: number): { Unit }
	local list = {}
	for _, unit in rack.units do
		if unit.back and now >= unit.back then
			unit.place, unit.at, unit.back = "Rack", nil, nil
			table.insert(list, unit)
		end
	end
	return list
end

-- A switch that counts seconds instead of presses, for the cover of the parcel. Gives true when it runs out right now.
function Rack.run(unit: Unit, dt: number): boolean
	if not unit.on then
		return false
	end
	unit.tool.left = math.max(0, unit.tool.left - dt)
	if unit.tool.left == 0 then
		unit.on = false
		return true
	end
	return false
end

return Rack
