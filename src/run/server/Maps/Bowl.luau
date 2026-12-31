--!strict
-- What stands in the volcano besides its props: the rock faces of the terraces, the ramps, the two streams with their bridges, the marks
-- of the vents and the sign with the level. The land itself is made by Outdoors, the lava by the clients.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Crater = require(script.Parent.Parent.Open.Crater)
local ShopDress = require(script.Parent.ShopDress)
local Volcano = require(ReplicatedStorage.Run.Volcano)

local Bowl = {}

local ROCK, ASH = Color3.fromHex("3A3438"), Color3.fromHex("56504E")
local GLOW, PLANK = Color3.fromHex("FF7A1E"), Color3.fromHex("8C6A48")
local LIP = 0.6 -- the edge of a terrace stands this far over its floor
local FONT = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)

function Bowl.Build(shell: Instance, threshold: CFrame, feet: number, land: any, block: (...any) -> Part)
	local function at(x: number, y: number, z: number): CFrame
		return threshold * CFrame.new(-x, feet + y, z)
	end
	local drop = Volcano.Drop
	local rock = { Material = Enum.Material.Basalt }

	-- The faces of the terraces, from the floor below to a low lip over the floor above. Ramps leave their gaps.
	local walls: { any } = {}
	Crater.walls(land, walls)
	for _, wall in walls do
		if wall.w > 1.5 then
			local k = table.find(Volcano.Rims, wall.z) :: number
			local low = Volcano.floor(k + 1)
			block(shell, "Rim", Vector3.new(wall.w, drop + LIP, 4), at(wall.x, low + (drop + LIP) / 2, wall.z + 1), ROCK, rock)
		end
	end
	for _, ramp in land.ramps do
		local k = table.find(Volcano.Rims, ramp.rim) :: number
		local wedge = Instance.new("WedgePart")
		wedge.Name, wedge.Anchored, wedge.Material, wedge.Color = "Ramp", true, Enum.Material.Basalt, ASH
		wedge.Size = Vector3.new(Volcano.Ramp.w, drop, Volcano.Ramp.long)
		wedge.CFrame = at(ramp.x, Volcano.floor(k + 1) + drop / 2, ramp.rim + Volcano.Ramp.long / 2) * CFrame.Angles(0, math.pi, 0)
		wedge.Parent = shell
		-- A ladder beside it, only to look at.
		local side = if ramp.x > land.left + 30 then -1 else 1
		local foot = at(ramp.x + side * (Volcano.Ramp.w / 2 + 4), Volcano.floor(k + 1), ramp.rim + 3.8)
		if ShopDress.Has("RockLadder") then
			ShopDress.Put(shell, "RockLadder", foot, Vector3.new(1, drop / 14, 1), true)
		else
			block(shell, "RockLadder", Vector3.new(4, drop + 1, 0.4), foot * CFrame.new(0, (drop + 1) / 2, 0), PLANK, { CanCollide = false, CanQuery = false, CastShadow = false })
		end
	end

	-- The streams glow where they run and where they fall over an edge. A crust can lie on any piece, see VolcanoActs.
	local wet = { Material = Enum.Material.Neon, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }
	for _, cell in Volcano.cells(land) do
		local y = Volcano.floor(Volcano.terrace(cell.z))
		block(shell, "LavaStream", Vector3.new(cell.w, 0.8, cell.d), at(cell.x, y + 0.1, cell.z), GLOW, wet) -- high enough for the rough ground far away
	end
	for _, stream in land.streams do
		for _, rim in Volcano.Rims do
			if rim >= stream.z0 then
				local k = table.find(Volcano.Rims, rim) :: number
				block(shell, "LavaFall", Vector3.new(Volcano.Stream - 2, drop + LIP, 0.4), at(stream.x, Volcano.floor(k + 1) + (drop + LIP) / 2, rim + 3.3), GLOW, wet)
			end
		end
	end
	for _, one in land.bridges do
		local y = Volcano.floor(Volcano.terrace(one.z))
		ShopDress.Put(shell, "RopeBridge", at(one.x, y + 0.25, one.z) * CFrame.Angles(0, math.pi / 2, 0))
		block(shell, "Deck", Vector3.new(one.w, 0.5, one.d), at(one.x, y + 0.15, one.z), PLANK, { Transparency = if ShopDress.Has("RopeBridge") then 1 else 0, Material = Enum.Material.WoodPlanks })
	end

	for i, vent in land.vents do
		local floor = Volcano.floor(Volcano.terrace(vent.z))
		if ShopDress.Has("SteamVent") then
			ShopDress.Put(shell, "SteamVent", at(vent.x, floor, vent.z), nil, true)
		else
			block(shell, "SteamVent", Vector3.new(8, 0.3, 8), at(vent.x, floor + 0.15, vent.z), Color3.fromHex("7A6A62"), { Material = Enum.Material.Rock })
		end
		local mark = block(shell, "Vent", Vector3.new(Volcano.VentWide * 2, 0.2, Volcano.VentWide * 2), at(vent.x, Volcano.floor(Volcano.terrace(vent.z)) + 0.1, vent.z), ASH, { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false })
		mark:SetAttribute("Vent", i)
		CollectionService:AddTag(mark, "LavaVent") -- clients puff, see LavaController
	end

	-- The level, on a board beside the door of the capsule.
	local turn = CFrame.Angles(0, math.rad(-35), 0)
	block(shell, "SignPole", Vector3.new(0.5, 6, 0.5), at(15, 3, 12), PLANK, { CanQuery = false })
	local board = block(shell, "LavaSign", Vector3.new(7, 3.6, 0.4), at(15, 7, 12) * turn, Color3.fromHex("2A2A22"), { CanQuery = false })
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face, gui.PixelsPerStud, gui.SizingMode = "Sign", Enum.NormalId.Front, 40, Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.LightInfluence, gui.MaxDistance, gui.Parent = 0, 120, board
	local label = Instance.new("TextLabel")
	label.Name = "Level"
	label.Size, label.Position, label.BackgroundTransparency = UDim2.fromScale(0.9, 0.86), UDim2.fromScale(0.05, 0.07), 1
	label.Text, label.TextColor3, label.TextScaled, label.TextWrapped, label.FontFace, label.Parent = "LAVA: LOW", GLOW, true, true, FONT, gui
	CollectionService:AddTag(board, "LavaSign")
end

return Bowl
