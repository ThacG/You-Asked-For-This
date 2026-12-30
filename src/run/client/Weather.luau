--!strict
-- Sun, air and clouds of the open places. Every place has a day, the dusk that falls once the target is caught, and the dark, when the
-- sun itself fails. Fog and storms go on top. Whatever changes glides from one to the other, and all of it is put back at the end.
-- MoodController calls this, only looks.
local Lighting = game:GetService("Lighting")

local Weather = {}

-- light: Lighting. air: Atmosphere. clouds: Clouds in the terrain.
type Look = { light: { [string]: any }, air: { [string]: any }, clouds: { [string]: any } }
type Place = { day: Look, dusk: Look, dark: Look, storm: Look?, drone: string?, loud: number? }
local hex = Color3.fromHex

local function look(ambient: string, outdoor: string, bright: number, clock: number, density: number, haze: number, color: string, decay: string, glare: number, cover: number, cloud: string): Look
	return {
		light = { Ambient = hex(ambient), OutdoorAmbient = hex(outdoor), Brightness = bright, ClockTime = clock, EnvironmentDiffuseScale = 0.7, EnvironmentSpecularScale = 0.8, FogEnd = 100000, FogStart = 0 },
		air = { Density = density, Offset = 0.1, Color = hex(color), Decay = hex(decay), Glare = glare, Haze = haze },
		clouds = { Cover = cover, Density = 0.35, Color = hex(cloud) },
	}
end

Weather.Places = {
	-- A long afternoon with long shadows, then a red evening. The dark is an eclipse.
	Desert = {
		day = look("6A5A50", "8C7A6C", 3.1, 16.1, 0.28, 1.7, "F0CFA0", "C98A5A", 0.35, 0.42, "FFF3E2"),
		dusk = look("40303A", "5C4048", 1.5, 17.75, 0.36, 2.4, "E08A5C", "7A3A48", 0.6, 0.55, "F0A080"),
		dark = look("14131E", "1A1926", 0.12, 0.2, 0.42, 1.2, "2A2A3C", "0E0E18", 0, 0.5, "2A2838"),
		storm = look("6E5236", "8A6844", 1.1, 16.1, 0.78, 10, "C48A4E", "9A6230", 0, 0.9, "B88850"),
		drone = "RoomDesert", loud = 0.4,
	},
} :: { [string]: Place }

Weather.Dim = 0 -- 0 by day, 1 when nobody sees anything without a lamp
local before: { [any]: { [string]: any } }?
local sky: Sky?, air: Atmosphere?, clouds: Clouds?
local now: Look?

local function toward(from: any, to: any, share: number): any
	return if type(to) == "number" then from + (to - from) * share else (from :: Color3):Lerp(to, share)
end

local function mix(a: Look, b: Look, share: number): Look
	local new: any = {}
	for part, values in a :: any do
		new[part] = {}
		for key, value in values do
			local to = (b :: any)[part][key]
			if key == "ClockTime" and math.abs(to - value) > 12 then -- the short way round midnight
				new[part][key] = (value + (to + (if to < value then 24 else -24) - value) * share) % 24
			else
				new[part][key] = toward(value, to, share)
			end
		end
	end
	return new
end

local function apply(what: Look)
	for key, value in what.light do
		(Lighting :: any)[key] = value
	end
	for item, values in { [air :: any] = what.air, [clouds :: any] = what.clouds } :: { [any]: any } do
		for key, value in values do
			item[key] = value
		end
	end
end

function Weather.clear()
	if not before then
		return
	end
	for key, value in (before :: any)[Lighting] do
		(Lighting :: any)[key] = value
	end
	for _, item in { sky, air, clouds } :: { any } do
		item:Destroy()
	end
	before, now, sky, air, clouds = nil, nil, nil, nil, nil
	Weather.Dim = 0
end

-- Called every frame while an open place is outside. evening: 0 to 1. storm and fog: how thick they are, 0 to 1.
function Weather.draw(id: string, evening: number, dark: boolean, fog: number, storm: number, dt: number)
	local place = Weather.Places[id]
	local want = mix(place.day, place.dusk, evening)
	if dark then
		want = place.dark
	end
	if storm > 0 and place.storm then
		local thick = table.clone(place.storm)
		thick.light = table.clone(thick.light)
		thick.light.ClockTime = want.light.ClockTime
		if dark then
			thick.light.Brightness, thick.light.Ambient, thick.light.OutdoorAmbient = want.light.Brightness, want.light.Ambient, want.light.OutdoorAmbient
		end
		want = mix(want, thick, storm)
	end
	if fog > 0 then
		want = table.clone(want)
		want.air = table.clone(want.air)
		want.air.Density, want.air.Haze, want.air.Offset = toward(want.air.Density, 0.82, fog), toward(want.air.Haze, 6, fog), 0
	end
	if not before then
		local old = {}
		for key in want.light do
			old[key] = (Lighting :: any)[key]
		end
		before = { [Lighting] = old }
		local newSky, newAir, newClouds = Instance.new("Sky"), Instance.new("Atmosphere"), Instance.new("Clouds")
		newSky.Name, newSky.SunAngularSize, newSky.StarCount, newSky.Parent = "OpenSky", 14, 3000, Lighting
		newAir.Parent = Lighting
		newClouds.Parent = workspace.Terrain
		sky, air, clouds, now = newSky, newAir, newClouds, want
	else
		now = mix(now :: Look, want, 1 - math.exp(-1.4 * dt))
	end
	apply(now :: Look)
	Weather.Dim = math.clamp((1.2 - (now :: Look).light.Brightness) / 0.8, 0, 1)
end

return Weather
