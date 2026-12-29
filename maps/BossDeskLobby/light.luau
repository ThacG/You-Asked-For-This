--!strict
-- Late evening in the boss's office: one warm lamp, violet dusk, small coloured lights.
local Lighting = game:GetService("Lighting")
local BASE = "rbxasset://textures/doubleg_bossdesk/"
local FILES = game:GetService("HttpService"):JSONDecode([[__FILES__]])

local function make(class: string, props: { [string]: any }, parent: Instance): any
	local item = Instance.new(class) :: any
	for key, value in props do
		item[key] = value
	end
	item.Parent = parent
	return item
end

return function(root: Instance)
	Lighting.LightingStyle = Enum.LightingStyle.Realistic
	Lighting.GeographicLatitude, Lighting.ClockTime = __SUN__
	Lighting.Brightness, Lighting.ExposureCompensation = 2.2, 0 -- the sun plays the lamp, because it looks the same at every graphics level
	Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(62, 50, 98), Color3.fromRGB(78, 62, 120)
	Lighting.ColorShift_Top, Lighting.ColorShift_Bottom = Color3.fromRGB(74, 44, 20), Color3.new()
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale = 0.4, 0.8
	Lighting.GlobalShadows, Lighting.ShadowSoftness = true, 0.3
	Lighting:ClearAllChildren()
	local sky: any = make("Sky", { CelestialBodiesShown = false, StarCount = 0, SkyboxUp = BASE .. FILES.SkyUp, SkyboxDn = BASE .. FILES.SkyDown }, Lighting)
	for _, face in { "Bk", "Ft", "Lf", "Rt" } do
		sky["Skybox" .. face] = BASE .. FILES.SkySide
	end
	make("Atmosphere", { Density = 0.2, Offset = 0.1, Haze = 0.5, Glare = 0, Color = Color3.fromRGB(150, 112, 190), Decay = Color3.fromRGB(70, 44, 110) }, Lighting)
	make("BloomEffect", { Intensity = 0.5, Size = 20, Threshold = 1.9 }, Lighting)
	make("ColorCorrectionEffect", { Name = "Grade", Contrast = 0.06, Saturation = 0.08, TintColor = Color3.fromRGB(255, 248, 240) }, Lighting)

	local lights = make("Folder", { Name = "Lights" }, root)
	local function holder(name: string, cf: CFrame, size: Vector3?, props: { [string]: any }?): Part
		local part = make("Part", { Name = name, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Transparency = 1, Size = size or Vector3.one, CFrame = cf }, lights)
		for key, value in props or {} do
			part[key] = value
		end
		return part
	end
	-- The lamp: one shadowed pool on the plaza and two wide ones that reach the capsules and the south side.
	local GOLD = Color3.fromRGB(255, 196, 128)
	local function spot(name: string, from: Vector3, to: Vector3, angle: number, brightness: number, shadows: boolean, color: Color3?)
		make("SpotLight", { Face = Enum.NormalId.Front, Angle = angle, Range = 120, Brightness = brightness, Color = color or GOLD, Shadows = shadows }, holder(name, CFrame.lookAt(from, to)))
	end
	spot("LampPool", Vector3.new(26, 76, 36), Vector3.new(2, 0, -12), 112, 0.95, true)
	spot("LampNorth", Vector3.new(6, 78, -30), Vector3.new(0, 0, -92), 118, 0.75, false)
	spot("LampSouth", Vector3.new(12, 80, 44), Vector3.new(0, 0, 90), 118, 0.6, false)
	spot("LampWest", Vector3.new(-40, 82, 14), Vector3.new(-104, 14, 24), 90, 0.5, false)
	spot("LampEast", Vector3.new(58, 74, 20), Vector3.new(106, 0, 20), 100, 0.35, false)
	spot("MugFace", Vector3.new(16, 52, -34), Vector3.new(0, 21, 14), 46, 0.7, false, Color3.fromRGB(255, 206, 150)) -- lamplight bouncing off the plaza
	spot("LampLining", Vector3.new(28, 70, 36), Vector3.new(28, 96, 36), 150, 0.8, false)

	local function glow(at: Vector3, range: number, brightness: number, color: Color3)
		make("PointLight", { Range = range, Brightness = brightness, Color = color, Shadows = false }, holder("Glow", CFrame.new(at)))
	end
	local WARM, MINT, CYAN = Color3.fromRGB(255, 178, 104), Color3.fromRGB(110, 240, 190), Color3.fromRGB(90, 190, 255)
	for _, room in (root :: any).Art:GetChildren() do
		if room.Name:match("^Room%d_Capsule$") then
			glow((room:GetPivot() * CFrame.new(0, 5, 3)).Position, 13, 1, WARM)
			glow((room:GetPivot() * CFrame.new(0, 3, 15)).Position, 18, 0.5, MINT)
		elseif room.Name == "LampPost" then
			glow((room:GetPivot() * CFrame.new(0, 9, 2)).Position, 20, 0.8, WARM)
		end
	end
	for _, v in { { -98, 34, 18, 34 }, { -118, 30, 34, 26 }, { -92, 28, 40, 26 }, { 54, 28, 82, 24, 0.5 }, { 54, 20, 74, 22, 0.5 }, { 104, 12, 22, 34 }, { 112, 12, 4, 26 } } do
		glow(Vector3.new(v[1], v[2], v[3]), v[4], v[5] or 0.55, WARM)
	end
	glow(Vector3.new(-46, 22, 68), 34, 0.9, CYAN)
	glow(Vector3.new(0, 6, 4), 15, 0.4, Color3.fromRGB(90, 230, 220))

	holder("OfficeFloor", CFrame.new(0, -232, 0), Vector3.new(1000, 4, 1000), { Transparency = 0, Color = Color3.fromRGB(34, 26, 56), Material = Enum.Material.Fabric })
	for i, v in { { 0, -497.5, 0, "CityA" }, { 0, 497.5, 180, "CityB" }, { 497.5, 0, -90, "CityB" }, { -497.5, 0, 90, "CityA" } } :: { { any } } do
		local wall = holder("City" .. i, CFrame.new(v[1], 100, v[2]) * CFrame.Angles(0, math.rad(v[3]), 0), Vector3.new(1000, 370, 1), { Transparency = 0, Color = Color3.new() })
		local gui = make("SurfaceGui", { Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(1024, 384), LightInfluence = 0, Brightness = 1 }, wall)
		make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = `{BASE}{FILES[v[4]]}` }, gui)
	end
	make("SpawnLocation", { Name = "Spawn", Anchored = true, Size = Vector3.new(6, 1, 6), CFrame = CFrame.new(0, 3.52, -10), Transparency = 1, Neutral = true, Duration = 0 }, root)
	game:GetService("SoundService").DefaultListenerLocation = Enum.ListenerLocation.Camera
	return "lit"
end
