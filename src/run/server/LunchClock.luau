--!strict
-- Services take a snapshot at the bell. Moving into the circle later never adds a clock.
type Inside = (Vector3) -> boolean
type Resume = (number) -> ()
type Snapshot = (Inside, number) -> Resume
local clocks: { Snapshot } = {}
local zones: { [Inside]: boolean } = {}
local Stop = {}

function Stop.watch(snapshot: Snapshot)
	table.insert(clocks, snapshot)
end

function Stop.inside(at: Vector3): boolean
	for inside in zones do
		if inside(at) then return true end
	end
	return false
end

function Stop.start(at: Vector3, reach: number, now: number): Resume
	local function inside(point: Vector3): boolean
		return (point - at).Magnitude <= reach
	end
	local all = {}
	zones[inside] = true
	for _, snapshot in clocks do table.insert(all, snapshot(inside, now)) end
	return function(clock)
		zones[inside] = nil
		for _, resume in all do resume(clock - now) end
	end
end

return Stop
