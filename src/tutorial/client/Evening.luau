--!strict
-- The office around the desk at night: violet dusk, one warm lamp and the city behind the windows. The same numbers as in the lobby, see
-- maps/BossDeskLobby/light.luau. LightingStyle has to be set to Realistic in Studio, scripts may not.
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Art = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Art")) :: any
local Published = require(ReplicatedStorage.Common:WaitForChild("Published")) :: any
local Course = require(ReplicatedStorage:WaitForChild("Tutorial"):WaitForChild("Course"))

local Evening = {}
local FOLDER = "doubleg_bossdesk"

-- The newest picture whose name starts like this. Their numbers change with every build of the lobby.
function Evening.picture(start: string): string
	for name in Published.Pictures do
		local file = string.match(name, `^{FOLDER}/({start}_%d+%.png)$`)
		if file then
			return Art.of(file, FOLDER)
		end
	end
	return ""
end

local function make(class: string, props: { [string]: any }, parent: Instance): any
	local item = Instance.new(class) :: any
	for key, value in props do
		item[key] = value
	end
	item.Parent = parent
	return item
end

local function effect(class: string, name: string, props: { [string]: any })
	local item = Lighting:FindFirstChild(name) or Lighting:FindFirstChildOfClass(class :: any) or Instance.new(class :: any)
	for key, value in props do
		(item :: any)[key] = value
	end
	item.Name, item.Parent = name, Lighting
end

function Evening.light()
	Lighting.GeographicLatitude, Lighting.ClockTime, Lighting.Brightness, Lighting.ExposureCompensation = 40, 9.5, 2.2, 0
	Lighting.Ambient, Lighting.OutdoorAmbient = Color3.fromRGB(62, 50, 98), Color3.fromRGB(78, 62, 120)
	Lighting.ColorShift_Top, Lighting.ColorShift_Bottom = Color3.fromRGB(74, 44, 20), Color3.new()
	Lighting.EnvironmentDiffuseScale, Lighting.EnvironmentSpecularScale, Lighting.ShadowSoftness = 0.4, 0.8, 0.3
	local side, up, down = Evening.picture("SkySide"), Evening.picture("SkyUp"), Evening.picture("SkyDown")
	if side ~= "" then
		effect("Sky", "Sky", { CelestialBodiesShown = false, StarCount = 0, SkyboxUp = up, SkyboxDn = down, SkyboxBk = side, SkyboxFt = side, SkyboxLf = side, SkyboxRt = side })
	end
	effect("Atmosphere", "Atmosphere", { Density = 0.2, Offset = 0.1, Haze = 0.5, Glare = 0, Color = Color3.fromRGB(150, 112, 190), Decay = Color3.fromRGB(70, 44, 110) })
	effect("BloomEffect", "Bloom", { Intensity = 0.5, Size = 20, Threshold = 1.9 })
	effect("ColorCorrectionEffect", "Grade", { Contrast = 0.06, Saturation = 0.08, TintColor = Color3.fromRGB(255, 248, 240) })
end

-- Four walls with the city on them, far behind the desk, and the floor of the office. They also hide everybody else's course.
function Evening.city(origin: Vector3, parent: Instance)
	local middle = origin + Vector3.new(Course.Long / 2, 0, 0)
	local function wall(name: string, cf: CFrame, size: Vector3, color: Color3): Part
		return make("Part", { Name = name, Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, CastShadow = false, Size = size, CFrame = cf, Color = color, Material = Enum.Material.SmoothPlastic }, parent)
	end
	wall("OfficeFloor", CFrame.new(middle - Vector3.yAxis * 150), Vector3.new(1000, 4, 1000), Color3.fromRGB(34, 26, 56))
	for i, row in { { 0, -498, 0, "CityA" }, { 0, 498, 180, "CityB" }, { 498, 0, -90, "CityB" }, { -498, 0, 90, "CityA" } } :: { { any } } do
		local part = wall("City" .. i, CFrame.new(middle + Vector3.new(row[1], 70, row[2])) * CFrame.Angles(0, math.rad(row[3]), 0), Vector3.new(1000, 440, 1), Color3.fromRGB(30, 24, 58))
		local image = Evening.picture(row[4])
		if image ~= "" then
			local gui = make("SurfaceGui", { Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(1024, 450), LightInfluence = 0, Brightness = 1 }, part)
			make("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = image }, gui)
		end
	end
end

return Evening
