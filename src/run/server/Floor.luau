--!strict
-- How high the ground is. The same everywhere inside a building, hills in an open place. Whoever asks where somebody's feet are, or where
-- something should lie, asks here and never the capsule's floor.
local CapsuleService = require(script.Parent.Services.CapsuleService)

local Floor = {}
local height = nil :: ((number, number) -> number)?

-- new: height by map coordinates, or nothing for a flat floor. Maps set it when they are built.
function Floor.set(new: ((number, number) -> number)?)
	height = new
end

function Floor.at(position: Vector3): number
	local threshold = CapsuleService.Threshold
	local at = threshold:PointToObjectSpace(position)
	return threshold.Y + (if height and at.Z > 0 then height(-at.X, at.Z) else 0)
end

return Floor
