--!strict
-- The supermarket in plain parts, moved over from the first prototype (src/server/Shift.server.lua).
-- Map space: X runs left to right, Z runs away from the capsule door, Y = 0 is the floor. place() turns that into the world.
local Supermarket = {}

export type Map = { folder: Folder, place: (Vector3) -> CFrame, loot: { Vector3 }, objective: { Vector3 }, setback: { near: Vector3, far: Vector3 } }

local COLORS = { floor = "A7C4CF", shelf = "494C74", wall = "DCE6EA", trim = "293550", boxA = "FF9979", boxB = "FFC95C" }
local SHELF_ROWS = { 14, 36, 58 }

function Supermarket.Build(threshold: CFrame): Map
	local folder = Instance.new("Folder")
	folder.Name = "ContractMap"
	local function place(at: Vector3): CFrame
		return threshold * CFrame.new(-at.X, at.Y, at.Z)
	end
	local function block(name: string, size: Vector3, at: Vector3, color: string, props: { [string]: any }?): Part
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame, part.Color = name, size, place(at), Color3.fromHex(color)
		part.Anchored = true
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		for key, value in props or {} :: { [string]: any } do
			(part :: any)[key] = value
		end
		part.Parent = folder
		return part
	end

	-- The floor sits a hair below the capsule floor, so the two never flicker where they meet.
	block("Floor", Vector3.new(78, 1, 108), Vector3.new(0, -0.6, 30), COLORS.floor)
	for _, x in { -1, 1 } do
		block("Wall", Vector3.new(1, 24, 108), Vector3.new(x * 39.5, 11, 30), COLORS.wall)
	end
	block("Wall", Vector3.new(80, 24, 1), Vector3.new(0, 11, 84.5), COLORS.wall)
	block("Wall", Vector3.new(80, 24, 1), Vector3.new(0, 11, -24.5), COLORS.wall)
	block("Lid", Vector3.new(80, 1, 110), Vector3.new(0, 34, 30), COLORS.wall, { Transparency = 1, CanQuery = false })
	block("Banner", Vector3.new(40, 5, 0.4), Vector3.new(0, 17, 83.7), COLORS.trim)

	for _, side in { -1, 1 } do
		for column = 1, 2 do
			for _, z in SHELF_ROWS do
				local at = Vector3.new(side * column * 13, 2.5, z)
				block("Shelf", Vector3.new(5, 5, 14), at, COLORS.shelf)
				for i = 1, 5 do
					block("Box", Vector3.new(3, 2, 2), at + Vector3.new(0, 3.5, i * 2.5 - 7.5), if i % 2 == 0 then COLORS.boxA else COLORS.boxB)
				end
			end
		end
	end

	-- Between the shelves, along the walls and across the back. Farther is not better, only farther.
	local loot = {}
	for _, z in { 14, 36, 58 } do
		for _, x in { -34, -19.5, 19.5, 34 } do
			table.insert(loot, Vector3.new(x, 1.1, z))
		end
	end
	for _, at in { { -26, 25 }, { 26, 25 }, { -26, 47 }, { 26, 47 }, { -13, 47 }, { 13, 47 }, { -30, 76 }, { 30, 76 }, { -14, 76 }, { 14, 76 }, { -34, 25 }, { 34, 25 }, { -34, 47 }, { 34, 47 }, { -22, 80 }, { 22, 80 }, { -7, 80 }, { 7, 80 } } do
		table.insert(loot, Vector3.new(at[1], 1.1, at[2]))
	end
	return {
		folder = folder, place = place, loot = loot,
		objective = { Vector3.new(-5, 1.5, 69), Vector3.new(0, 1.5, 70), Vector3.new(5, 1.5, 69) },
		setback = { near = Vector3.new(0, 3, 4), far = Vector3.new(0, 3, 58) },
	}
end

return Supermarket
