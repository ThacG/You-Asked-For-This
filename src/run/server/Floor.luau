--!strict
-- How high the ground is, and which storey somebody is on. The same everywhere inside a building of one floor, hills in an open place.
-- Whoever asks where somebody's feet are, or where something should lie, asks here and never the capsule's floor.
-- Map space: X runs left to right, Z away from the capsule door. In a building with more storeys each one lies further along Z, see Storeys.
local CapsuleService = require(script.Parent.Services.CapsuleService)

local Floor = {}
local height = nil :: ((number, number) -> number)?
local bottom = nil :: ((number) -> number)? -- by Z in map space
local above = nil :: ((number, number, number) -> number)?

-- new: height by map coordinates, or nothing for a flat floor. Maps set it when they are built.
-- storey: for a building with several, which one a point belongs to, by where it is on the ground plan and how high above the capsule's
-- floor. It answers with how much further along Z that storey lies in map space. base: how high the floor of a storey is, by Z in map space.
function Floor.set(new: ((number, number) -> number)?, storey: ((number, number, number) -> number)?, base: ((number) -> number)?)
	height, above, bottom = new, storey, base
end

-- How high the floor of a storey is, stairs and galleries left out.
function Floor.base(z: number): number
	return if bottom then bottom(z) else 0
end

-- From the world to the map.
function Floor.map(position: Vector3): (number, number)
	local at = CapsuleService.Threshold:PointToObjectSpace(position)
	return -at.X, at.Z + (if above and at.Z > 0 then above(-at.X, at.Z, at.Y) else 0)
end

function Floor.at(position: Vector3): number
	local x, z = Floor.map(position)
	return CapsuleService.Threshold.Y + (if height and z > 0 then height(x, z) else 0)
end

-- The upper floors inside a single house, over the ground: a keep, a diner, the loft of the supermarket. ContractService sets it with the
-- map. By map coordinates and the height over the capsule's floor it answers with how high the floor is that somebody stands on.
Floor.Deck = nil :: ((number, number, number) -> number?)?

-- How high that upper floor is where this is, or nothing on the ground.
function Floor.up(position: Vector3): number?
	local deck = Floor.Deck
	if not deck then
		return nil
	end
	local x, z = Floor.map(position)
	return deck(x, z, position.Y - CapsuleService.Threshold.Y)
end

return Floor
