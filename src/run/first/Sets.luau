--!strict
-- Where the film plays: the boss's desk it leaves from, open space, and the shop's car park on its moon. The models come from the
-- lobby, the window view and scripts/blender/capsule/film.py. Each set stands on its own, far from the others.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Sets = {}

Sets.Art = "rbxasset://textures/doubleg_run/" -- local copies until uploads are approved
local hex = Color3.fromHex

function Sets.part(parent: Instance, size: Vector3, at: CFrame, color: Color3, props: { [string]: any }?): Part
	local item = Instance.new("Part")
	item.Size, item.CFrame, item.Color = size, at, color
	item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.CastShadow = true, false, false, false, false
	item.Material = Enum.Material.SmoothPlastic
	for key, value in props or {} :: { [string]: any } do
		(item :: any)[key] = value
	end
	item.Parent = parent
	return item
end

-- One model from the staged pieces, standing with its own zero point at the pivot.
function Sets.piece(parent: Instance, folder: string, name: string, at: CFrame): Model
	local model = Instance.new("Model")
	model.Name = name
	local pieces = ReplicatedStorage:FindFirstChild(folder)
	for _, ready in if pieces then pieces:GetChildren() else {} do
		if ready.Name == name then
			local copy = ready:Clone() :: BasePart
			copy.CFrame, copy.Parent = CFrame.new(copy:GetAttribute("Centre")), model
		end
	end
	model.WorldPivot = CFrame.identity
	model:PivotTo(at)
	model.Parent = parent
	return model
end

-- A picture that always faces the camera. size is in studs.
function Sets.picture(parent: Instance, art: string, at: Vector3, size: Vector2): (Part, BillboardGui)
	local part = Sets.part(parent, Vector3.one, CFrame.new(at), Color3.new(), { Transparency = 1 })
	local gui = Instance.new("BillboardGui")
	gui.Size, gui.LightInfluence, gui.MaxDistance = UDim2.fromScale(size.X, size.Y), 0, math.huge
	local image = Instance.new("ImageLabel")
	image.Size, image.BackgroundTransparency, image.Image, image.Parent = UDim2.fromScale(1, 1), 1, `{Sets.Art}{art}.png`, gui
	gui.Parent = part
	return part, gui
end

export type Ship = { model: Model, jets: { ParticleEmitter }, flames: { Beam }, light: PointLight }

-- The crew's own capsule, seen from outside, with its shutter closed and flames underneath.
function Sets.ship(parent: Instance, id: string): Ship
	local model = Sets.piece(parent, "FilmPieces", `Capsule{id}`, CFrame.identity)
	for _, item in model:GetChildren() do
		if item:IsA("BasePart") and item:GetAttribute("Surface") == "Glow_state" then -- the lit frame around the doorway
			item.Color = hex("3A8C6E")
			local shutter = Sets.piece(model, "FilmPieces", "FilmShutter", CFrame.new(item.Position.X, 1.5, item.Position.Z + 0.35))
			for _, piece in shutter:GetChildren() do
				piece.Parent = model
				if piece:GetAttribute("Surface") == "Glow_state" then
					piece.Color = hex("3A8C6E")
				end
			end
			shutter:Destroy()
			break
		end
	end
	local engine = Sets.part(model, Vector3.one, CFrame.new(0, 0.5, 0), Color3.new(), { Transparency = 1 })
	local ship: Ship = { model = model, jets = {}, flames = {}, light = Instance.new("PointLight") }
	ship.light.Color, ship.light.Range, ship.light.Brightness, ship.light.Parent = hex("FFA046"), 46, 0, engine
	for i, jet in { { 0.4, 9, 24 }, { -7, 5, 15 }, { 7, 5, 13 } } do
		local top, tip = Instance.new("Attachment"), Instance.new("Attachment")
		top.Position, tip.Position = Vector3.new(jet[1], 0, 0), Vector3.new(jet[1] * 1.15, -jet[3], 0)
		top.Parent, tip.Parent = engine, engine
		local fire = Instance.new("ParticleEmitter")
		fire.Texture, fire.FlipbookLayout, fire.FlipbookMode = `{Sets.Art}FilmFxjet.png`, Enum.ParticleFlipbookLayout.Grid8x8, Enum.ParticleFlipbookMode.OneShot
		fire.Enabled, fire.Rate, fire.Lifetime, fire.Speed, fire.SpreadAngle = false, 34, NumberRange.new(0.35, 0.6), NumberRange.new(jet[3] * 0.9, jet[3] * 1.5), Vector2.new(9, 9)
		fire.EmissionDirection, fire.Rotation, fire.LightEmission, fire.LightInfluence, fire.Brightness = Enum.NormalId.Bottom, NumberRange.new(150, 210), 0.3, 0, 1.5
		fire.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, jet[2] * 0.9), NumberSequenceKeypoint.new(0.5, jet[2] * 1.5), NumberSequenceKeypoint.new(1, jet[2] * 0.5) })
		fire.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(0.7, 0.3), NumberSequenceKeypoint.new(1, 1) })
		fire.Parent = top
		table.insert(ship.jets, fire)
		local flame = Instance.new("Beam")
		flame.Texture, flame.TextureMode, flame.TextureLength, flame.TextureSpeed = `{Sets.Art}FilmFxtorn.png`, Enum.TextureMode.Static, jet[3], 3 + i * 0.6
		flame.Attachment0, flame.Attachment1, flame.FaceCamera, flame.Segments = top, tip, true, 6
		flame.Width0, flame.Width1, flame.LightEmission, flame.LightInfluence, flame.Brightness = jet[2] * 0.8, jet[2] * 0.4, 0.4, 0, 1.6
		flame.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.55, 0.2), NumberSequenceKeypoint.new(1, 1) })
		flame.Enabled, flame.Parent = false, engine
		table.insert(ship.flames, flame)
	end
	return ship
end

function Sets.fire(ship: Ship, on: boolean)
	for i, jet in ship.jets do
		jet.Enabled, ship.flames[i].Enabled = on, on
	end
	ship.light.Brightness = if on then 6 else 0
end

-- The rift the capsule leaves the office through. Its opening is a matter of width.
function Sets.tear(parent: Instance, at: Vector3, high: number): (number) -> ()
	local _, gui = Sets.picture(parent, "FxTear", at, Vector2.new(high, high))
	return function(open: number)
		gui.Enabled = open > 0.01
		gui.Size = UDim2.fromScale(high * open, high * (0.55 + 0.45 * open))
	end
end

function Sets.desk(at: CFrame): Folder
	local set = Instance.new("Folder")
	set.Name = "Desk"
	Sets.piece(set, "FilmPieces", "Desk", at)
	Sets.piece(set, "FilmPieces", "Pad", at)
	for _, item in { { "Mug", -52, -34, 40 }, { "Monitor", 48, -70, -20 }, { "BooksA", -46, -86, 8 }, { "BooksA", -45, -86, -4, 9 }, { "NoteBig", 34, 6, 24 }, { "NoteBig", -30, 14, -14 }, { "Pencil", 22, 24, 150 } } :: { { any } } do
		Sets.piece(set, "FilmPieces", item[1], at * CFrame.new(item[2], item[5] or 0, item[3]) * CFrame.Angles(0, math.rad(item[4]), 0))
	end
	local wall = Sets.part(set, Vector3.new(760, 380, 2), at * CFrame.new(0, 150, -190), hex("3B2B5E"))
	local city = Instance.new("Decal")
	city.Texture, city.Face, city.Parent = `{Sets.Art}FilmCity.png`, Enum.NormalId.Back, wall
	for _, x in { -372, 372 } do
		local side = Sets.part(set, Vector3.new(2, 380, 640), at * CFrame.new(x, 150, 120), hex("2C2148"))
		local view = city:Clone()
		view.Face, view.Color3, view.Parent = if x < 0 then Enum.NormalId.Right else Enum.NormalId.Left, hex("B9A6D8"), side
		for i = 0, 5 do
			Sets.part(set, Vector3.new(5, 380, 5), at * CFrame.new(x * 0.988, 150, -180 + i * 106), hex("1D1838"))
		end
	end
	for i = -3, 3 do
		Sets.part(set, Vector3.new(5, 380, 5), at * CFrame.new(i * 96, 150, -186), hex("1D1838"))
	end
	for _, y in { 60, 190 } do
		Sets.part(set, Vector3.new(760, 5, 5), at * CFrame.new(0, y, -186), hex("1D1838"))
	end
	Sets.part(set, Vector3.new(900, 4, 900), at * CFrame.new(0, 342, 0), hex("221A3C"))
	local lamp = Sets.part(set, Vector3.one, at * CFrame.new(30, 60, 40), Color3.new(), { Transparency = 1 })
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Parent = hex("FFD9A0"), 60, 3, lamp
	return set
end

function Sets.moon(at: CFrame): Folder
	local set = Instance.new("Folder")
	set.Name = "Moon"
	Sets.piece(set, "WindowPieces", "LotMoon", at)
	Sets.part(set, Vector3.new(118, 1, 64), at * CFrame.new(0, -0.4, -30), hex("23272D"), { Material = Enum.Material.Asphalt })
	for i = -6, 6 do
		if math.abs(i) ~= 0 then
			Sets.part(set, Vector3.new(0.35, 0.06, 15), at * CFrame.new(i * 9.5, 0.13, -46), hex("C9CDC8"), { Material = Enum.Material.Concrete })
		end
	end
	Sets.piece(set, "FilmPieces", "FilmShop", at * CFrame.new(0, 0, -63))
	for _, item in { { "LotCarA", -38, -45, 180 }, { "LotCarB", 38, -46, 0 }, { "LotTrolleys", 33, -8, 14 }, { "SpaceCart", -21, -8, 200 }, { "LotLamp", -29, -31, 90 }, { "LotLamp", 47, -30, 90 }, { "RockA", -30, 2, 60 }, { "RockC", 13, 4, 10 } } :: { { any } } do
		Sets.piece(set, "WindowPieces", item[1], at * CFrame.new(item[2], 0, item[3]) * CFrame.Angles(0, math.rad(item[4]), 0))
		if item[1] == "LotLamp" then
			local bulb = Sets.part(set, Vector3.one, at * CFrame.new(item[2], 21.6, item[3]), Color3.new(), { Transparency = 1 })
			local light = Instance.new("SpotLight")
			light.Face, light.Angle, light.Range, light.Brightness, light.Color, light.Parent = Enum.NormalId.Bottom, 115, 50, 5, hex("FFC27A"), bulb
		end
	end
	for _, x in { -36, 0, 36 } do -- the shop's windows light the ground in front
		local glow = Sets.part(set, Vector3.one, at * CFrame.new(x, 8, -56), Color3.new(), { Transparency = 1 })
		local light = Instance.new("PointLight")
		light.Range, light.Brightness, light.Color, light.Parent = 34, 2.2, hex("FFD79A"), glow
	end
	Sets.picture(set, "PlanetGiant", (at * CFrame.new(-210, 250, -560)).Position, Vector2.new(560, 560))
	return set
end

return Sets
