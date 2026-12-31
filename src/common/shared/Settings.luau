--!strict
-- Every setting a player has. Both places read it as the attribute "Set" .. id on the player, for example SetMusic = 80.
-- The server checks and saves (src/common/server/Perks), a client may show its own choice at once. Which file obeys which setting stands
-- in docs/plans/LOBBY_SYSTEM.md.
export type Setting = {
	id: string, section: string, kind: "Percent" | "Number" | "Switch" | "Choice", name: string, text: string, default: any, place: "Both" | "Run" | "Lobby",
	min: number?, max: number?, step: number?, -- Percent and Number
	options: { { id: string, name: string } }?, -- Choice
}

local Settings = {}

Settings.Sections = { "Sound", "Picture", "Comfort", "Controls", "Players" }

local function percent(id: string, section: string, name: string, text: string, place: any, min: number?, max: number?): Setting
	return { id = id, section = section, kind = "Percent", name = name, text = text, default = 100, place = place, min = min or 0, max = max or 100, step = 5 }
end
local function switch(id: string, section: string, name: string, text: string, default: boolean, place: any): Setting
	return { id = id, section = section, kind = "Switch", name = name, text = text, default = default, place = place }
end
-- options: ID and name, the first one is the default.
local function choice(id: string, section: string, name: string, text: string, place: any, options: { { string } }): Setting
	local list = {}
	for index, option in options do
		list[index] = { id = option[1], name = option[2] }
	end
	return { id = id, section = section, kind = "Choice", name = name, text = text, default = list[1].id, place = place, options = list }
end

Settings.List = {
	percent("Music", "Sound", "Music", "The band. They try their best.", "Both"),
	percent("Effects", "Sound", "Effects", "Doors, crashes, coffee.", "Both"),
	percent("Creatures", "Sound", "Creatures", "What hunts you, and what you hunt. Hearing them helps.", "Run"),
	switch("Captions", "Sound", "Captions", "Shows in words what creatures nearby sound like.", false, "Run"),

	choice("Graphics", "Picture", "Graphics", "Auto looks at your device. Low is the smoothest.", "Both", { { "Auto", "Auto" }, { "Low", "Low" }, { "Medium", "Medium" }, { "High", "High" } }),
	{ id = "Field", section = "Picture", kind = "Number", name = "Field of view", text = "How wide you see during a run, in degrees.", default = 78, place = "Run", min = 60, max = 100, step = 2 },
	percent("Bright", "Picture", "Brightness", "For dark rooms and sunny windows.", "Both", 70, 150),
	switch("Dot", "Picture", "Crosshair dot", "The small dot in the middle of the view.", true, "Run"),

	switch("Calm", "Comfort", "Less motion", "Less swaying, bouncing and sliding, everywhere.", false, "Both"),
	switch("NoFlash", "Comfort", "Fewer flashes", "Lamps, lightning and cameras stop flashing.", false, "Both"),
	percent("Shake", "Comfort", "Camera shake", "When something heavy walks by.", "Run"),
	switch("Bob", "Comfort", "Head bob", "The view moves with every step.", true, "Run"),
	switch("ClockCard", "Comfort", "Time clock", "Your card shows by itself once a day.", true, "Lobby"),
	choice("Text", "Comfort", "Text size", "Makes the panels and their words larger.", "Both", { { "Normal", "Normal" }, { "Large", "Large" }, { "Largest", "Largest" } }),
	switch("Hints", "Comfort", "Tips", "Advice from head office while you work.", true, "Run"),

	percent("Mouse", "Controls", "Mouse speed", "How fast the mouse turns your head.", "Both", 20, 300),
	percent("Pad", "Controls", "Controller look speed", "How fast the right stick turns your head.", "Run", 50, 200),
	choice("Sprint", "Controls", "Sprint key", "Hold it down, or press once to start and once to stop.", "Run", { { "Hold", "Hold" }, { "Toggle", "Press once" } }),
	choice("Sneak", "Controls", "Sneak key", "Hold it down, or press once to start and once to stop.", "Run", { { "Hold", "Hold" }, { "Toggle", "Press once" } }),

	choice("Invites", "Players", "Who can invite me", "To a capsule in the lobby.", "Lobby", { { "Everybody", "Everybody" }, { "Friends", "Friends" }, { "Nobody", "Nobody" } }),
	choice("Profile", "Players", "Who can see my profile", "Your numbers and awards. Your office is always open.", "Both", { { "Everybody", "Everybody" }, { "Friends", "Friends" }, { "Nobody", "Nobody" } }),
	switch("Trails", "Players", "Trails of others", "Shows the trails other players wear.", true, "Both"),
} :: { Setting }

-- What each graphics level switches. lamps: which lamps nearby throw shadows, "All", "Mine" (only your own headlamp) or "None".
-- particles: share of all particles. mirror: the reflections in wet floors. extras: small things that move far away, such as gulls,
-- drones, distant traffic and window rocks. post: bloom and depth of field. Loot, warnings and creatures look the same on every level.
export type Look = { lamps: string, particles: number, mirror: boolean, extras: boolean, post: boolean }
Settings.Graphics = {
	Low = { lamps = "None", particles = 0.35, mirror = false, extras = false, post = false },
	Medium = { lamps = "Mine", particles = 0.7, mirror = false, extras = true, post = true },
	High = { lamps = "All", particles = 1, mirror = true, extras = true, post = true },
} :: { [string]: Look }

Settings.TextScale = { Normal = 1, Large = 1.15, Largest = 1.3 } :: { [string]: number }

-- What a choice means on this device. saved: the quality level set in Roblox's own menu, 1 to 10, or 0 when Roblox decides.
function Settings.look(chosen: any, touch: boolean, saved: number): (Look, string)
	local name
	if Settings.Graphics[chosen] then
		name = chosen
	elseif touch then
		name = if saved >= 7 then "Medium" else "Low"
	elseif saved >= 1 and saved <= 6 then
		name = if saved <= 3 then "Low" else "Medium"
	else
		name = "High"
	end
	return Settings.Graphics[name], name
end

local byId: { [string]: Setting } = {}
for _, setting in Settings.List do
	byId[setting.id] = setting
end

function Settings.get(id: any): Setting?
	return if type(id) == "string" then byId[id] else nil
end

-- A value from outside, made to fit. nil when it makes no sense.
function Settings.clean(id: any, value: any): any
	local setting = Settings.get(id)
	if not setting then
		return nil
	elseif setting.kind == "Switch" then
		return if type(value) == "boolean" then value else nil
	elseif setting.kind == "Choice" then
		for _, option in setting.options :: { any } do
			if option.id == value then
				return value
			end
		end
		return nil
	elseif type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then
		return nil
	end
	local min, max, step = setting.min :: number, setting.max :: number, setting.step :: number
	return math.clamp(min + math.round((value - min) / step) * step, min, max)
end

-- Everything, with what was saved where it still makes sense.
function Settings.all(saved: any): { [string]: any }
	local list = {}
	for _, setting in Settings.List do
		local value = if type(saved) == "table" then Settings.clean(setting.id, saved[setting.id]) else nil
		list[setting.id] = if value == nil then setting.default else value
	end
	return list
end

-- For the code that obeys a setting.
function Settings.of(player: Player, id: string): any
	local value = Settings.clean(id, player:GetAttribute("Set" .. id))
	return if value == nil then byId[id].default else value
end

return Settings
