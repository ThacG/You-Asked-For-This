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
			-- Broken columns in front of it, so that it reads as a cliff. Only to look at.
			if ShopDress.Has("BasaltColumns") then
				local n = math.max(1, math.floor(wall.w / 13 + 0.5))
				for i = 1, n do
					local x = wall.x - wall.w / 2 + (i - 0.5) * wall.w / n
					local fall = false
					for _, stream in land.streams do
						fall = fall or math.abs(stream.x - x) < Volcano.Stream / 2 + wall.w / n / 2 - 1
					end
					if not fall then
						local odd = (i * 7 + k * 5) % 4
						ShopDress.Put(shell, "BasaltColumns", at(x, low - 1.4, wall.z + 3.1 + odd * 0.25) * CFrame.Angles(0, if odd % 2 == 0 then math.pi else 0, 0), Vector3.new(wall.w / n / 38, (drop + 1.7 + odd * 0.35) / 34, 0.2), true)
					end
				end
			end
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
				local low = Volcano.floor(k + 1)
				-- It runs over the lip, bends down and lands in a pool.
				block(shell, "LavaStream", Vector3.new(Volcano.Stream - 1, 0.5, 4.6), at(stream.x, low + drop + LIP, rim + 1), GLOW, wet)
				local bend = block(shell, "LavaBend", Vector3.new(Volcano.Stream - 1, 1.6, 1.6), at(stream.x, low + drop + LIP - 0.55, rim + 3.3), GLOW, wet)
				bend.Shape = Enum.PartType.Cylinder
				block(shell, "LavaFall", Vector3.new(Volcano.Stream - 1, drop + LIP - 0.4, 0.9), at(stream.x, low + (drop + LIP - 0.4) / 2, rim + 3.6), GLOW, wet)
				local pool = block(shell, "LavaPool", Vector3.new(0.6, 13, 13), at(stream.x, low + 0.24, rim + 6) * CFrame.Angles(0, 0, math.pi / 2), GLOW, wet)
				pool.Shape = Enum.PartType.Cylinder
				for _, side in if ShopDress.Has("BasaltColumns") then { -1, 1 } else {} do -- the cheeks of the fall
					ShopDress.Put(shell, "BasaltColumns", at(stream.x + side * (Volcano.Stream / 2 + 1.6), low - 1, rim + 3.8), Vector3.new(0.11, (drop + 3.2) / 34, 0.27), true)
				end
			end
		end
	end
	-- Stones along both banks, some with a foot in the lava. They hide where it lies on the ground.
	if ShopDress.Has("BlackBoulder") then
		for i, stream in land.streams do
			for _, side in { -1, 1 } do
				local z, n = stream.z0 + 6, i * 11 + side
				while z < Volcano.Back - 3 do
					n += 1
					local size = 0.3 + n * 7 % 5 * 0.055
					local terrace = Volcano.terrace(z)
					local free = true
					for _, one in land.bridges do
						free = free and not (one.x == stream.x and math.abs(one.z - z) < one.d / 2 + 2.5)
					end
					for _, rim in Volcano.Rims do
						free = free and not (z > rim - 2 and z < rim + 5.5)
					end
					if free then
						ShopDress.Put(shell, "BlackBoulder", at(stream.x + side * (Volcano.Stream / 2 + 0.7 + n % 3 * 0.35), Volcano.floor(terrace) - size * 2.6, z) * CFrame.Angles(0, n * 1.9, 0), Vector3.one * size, true)
					end
					z += size * 8.6
				end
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
