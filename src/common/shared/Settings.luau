--!strict
-- Every setting a player has. Both places read it as the attribute "Set" .. id on the player, for example SetMusic = 80.
-- The server checks and saves (src/common/server/Perks), a client may show its own choice at once. Which file obeys which setting stands
-- in docs/plans/LOBBY_SYSTEM.md.
export type Setting = {
	id: string, section: string, kind: "Percent" | "Number" | "Switch" | "Choice" | "Key" | "Pad" | "Spot" | "Layout", name: string, text: string, default: any, place: "Both" | "Run" | "Lobby",
	min: number?, max: number?, step: number?, -- Percent and Number
	options: { { id: string, name: string } }?, -- Choice
}

local Layout = require(script.Parent:WaitForChild("Layout"))

local Settings = {}

Settings.Sections = { "Sound", "Picture", "Comfort", "Controls", "Keys", "Players" }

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

-- key: the name of an Enum.KeyCode
local function key(id: string, key_: string, name: string, text: string, place: any): Setting
	return { id = id, section = "Keys", kind = "Key", name = name, text = text, default = key_, place = place }
end

-- button: the same for a controller
local function pad(id: string, button: string, name: string, text: string, place: any): Setting
	return { id = id, section = "Keys", kind = "Pad", name = name, text = text, default = button, place = place }
end
-- Where a thumb button lies on a touch screen: "" for the usual place, otherwise how far right and down in thousandths of the screen, and
-- its size in percent, such as "850,420,100".
local function spot(id: string, name: string): Setting
	return { id = id, section = "Keys", kind = "Spot", name = name, text = "A thumb button. Yours to move.", default = "", place = "Run" }
end
Settings.Least, Settings.Most = 70, 160 -- percent
-- Where the parts of the run screen lie, as Layout writes it. "" for the usual places. One for touch screens and one for everything else,
-- because many people play on both.
local function layout(id: string, name: string): Setting
	return { id = id, section = "Comfort", kind = "Layout", name = name, text = "Where the clock, the crew and the pockets lie.", default = "", place = "Run" }
end

Settings.Digits = { One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0" } :: { [string]: string }
-- Every key that may be chosen. Missing on purpose, because Roblox uses them itself: W A S D, arrows, Space, I and O (zoom), Escape, Tab,
-- the slash of the chat and the F keys.
Settings.Keys = {} :: { [string]: boolean }
for letter in string.gmatch("BCEFGHJKLMNPQRTUVXYZ", "%a") do
	Settings.Keys[letter] = true
end
for name in Settings.Digits do
	Settings.Keys[name] = true
end
for _, name in {
	"LeftShift", "RightShift", "LeftControl", "RightControl", "LeftAlt", "RightAlt", "Comma", "Period", "Semicolon", "Quote", "LeftBracket", "RightBracket",
	"Minus", "Equals", "Insert", "Delete", "Home", "End", "PageUp", "PageDown",
} do
	Settings.Keys[name] = true
end

-- Every button of a controller that may be chosen. Each has exactly one job, so choosing one swaps it with whoever had it. A stays the jump
-- and the yes of every menu, and the sticks walk and look.
Settings.Buttons = {} :: { [string]: boolean }
for _, name in {
	"ButtonX", "ButtonY", "ButtonB", "ButtonL1", "ButtonR1", "ButtonL2", "ButtonR2", "ButtonL3", "ButtonR3", "DPadUp", "DPadDown", "DPadLeft", "DPadRight",
} do
	Settings.Buttons[name] = true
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
	switch("Compass", "Comfort", "Compass", "The strip below the clock, if you bought one in the shop.", true, "Run"),
	switch("Hints", "Comfort", "Tips", "Advice from head office while you work.", true, "Run"),

	layout("ScreenKeys", "Your screen"),
	layout("ScreenTouch", "Your touch screen"),

	{ id = "Pace", section = "Controls", kind = "Number", name = "Lobby speed", text = "How fast you walk in the lobby and the offices. Runs stay the same.", default = 24, place = "Lobby", min = 10, max = 50, step = 2 },
	percent("Mouse", "Controls", "Mouse speed", "How fast the mouse turns your head.", "Both", 20, 300),
	percent("Pad", "Controls", "Controller look speed", "How fast the right stick turns your head.", "Run", 50, 200),
	choice("Sprint", "Controls", "Sprint", "Hold the key down, or press once to start and once to stop.", "Run", { { "Hold", "Hold" }, { "Toggle", "Press once" } }),
	choice("Sneak", "Controls", "Sneak", "Hold the key down, or press once to start and once to stop.", "Run", { { "Hold", "Hold" }, { "Toggle", "Press once" } }),

	key("KeyUse", "E", "Use", "Picks up, opens, talks, helps.", "Both"),
	key("KeyOther", "F", "Second action", "When a thing offers two. Also opens umbrella and map.", "Both"),
	key("KeyThird", "R", "Third action", "When a thing offers three. Also points at things.", "Run"),
	key("KeyDrop", "G", "Drop", "Puts down what is in your hands.", "Run"),
	key("KeySprint", "LeftShift", "Sprint", "Be quick. They hear it.", "Run"),
	key("KeySneak", "C", "Sneak", "Be quiet. Ctrl works, too, until you choose another key.", "Run"),
	key("KeyTorch", "T", "Torch", "Your lamp, off and on.", "Run"),
	key("KeyMain", "Q", "Throw and answer", "Snowballs, and the boss on the phone.", "Run"),
	key("KeyHang", "X", "Hang up", "Ends a call with the boss.", "Run"),
	key("KeyPrint", "J", "Small print", "Folds the list of side jobs.", "Run"),
	key("KeySlot1", "One", "Pocket 1", "Takes it in your hand, or puts it away.", "Run"),
	key("KeySlot2", "Two", "Pocket 2", "Takes it in your hand, or puts it away.", "Run"),
	key("KeySlot3", "Three", "Pocket 3", "Takes it in your hand, or puts it away.", "Run"),
	key("KeySlot4", "Four", "Pocket 4", "Only with a larger bag.", "Run"),
	key("KeySlot5", "Five", "Pocket 5", "Only with a larger bag.", "Run"),
	key("KeyItem1", "Z", "Item 1", "Hold to aim, let go to use it.", "Run"),
	key("KeyItem2", "B", "Item 2", "Hold to aim, let go to use it.", "Run"),
	key("KeySkill1", "V", "Ability", "Hold to aim, let go to use it.", "Run"),
	key("KeySkill2", "H", "Second ability", "From level 20.", "Run"),
	key("KeySettings", "P", "Settings", "Opens this form.", "Run"),

	pad("PadUse", "ButtonX", "Use", "Picks up, opens, talks, helps.", "Both"),
	pad("PadOther", "ButtonY", "Second action", "When a thing offers two. Also opens umbrella and map.", "Both"),
	pad("PadSneak", "ButtonB", "Sneak", "Be quiet. Also the third action of a thing.", "Run"),
	pad("PadSprint", "ButtonL3", "Sprint", "Press once to start and once to stop.", "Run"),
	pad("PadDrop", "DPadDown", "Drop", "Puts down what is in your hands.", "Run"),
	pad("PadMain", "DPadRight", "Point, throw, answer", "Also opens this form when there is nothing to do.", "Run"),
	pad("PadSide", "DPadLeft", "Side jobs, hang up", "Folds the small print, or ends a call with the boss.", "Run"),
	pad("PadTorch", "DPadUp", "Torch", "Your lamp, off and on.", "Run"),
	pad("PadBefore", "ButtonL1", "Pocket before", "Goes through your pockets to the left.", "Run"),
	pad("PadAfter", "ButtonR1", "Next pocket", "Goes through your pockets to the right.", "Run"),
	pad("PadTool", "ButtonR2", "Use tool", "Works with what you hold, such as the net or the camera.", "Run"),
	pad("PadAim", "ButtonL2", "Camera, items, abilities", "Raises a camera. Or hold it: L1, R1 items, R2, R3 abilities.", "Run"),
	pad("PadZoom", "ButtonR3", "Zoom", "Only with a camera in your hand.", "Run"),

	spot("SpotSprint", "Sprint"),
	spot("SpotSneak", "Sneak"),
	spot("SpotDrop", "Drop"),
	spot("SpotTorch", "Torch"),
	spot("SpotPoint", "Point"),
	spot("SpotUse", "Use"),

	choice("Invites", "Players", "Who can invite me", "To a capsule in the lobby.", "Lobby", { { "Everybody", "Everybody" }, { "Friends", "Friends" }, { "Nobody", "Nobody" } }),
	choice("Profile", "Players", "Who can see my profile", "Your numbers and awards. Your office is always open.", "Both", { { "Everybody", "Everybody" }, { "Friends", "Friends" }, { "Nobody", "Nobody" } }),
	switch("Trails", "Players", "Trails of others", "Shows the trails, footprints and confetti of other players.", true, "Both"),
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

-- A place for a thumb button. nil for the usual one and for nonsense.
function Settings.spot(value: any): { x: number, y: number, size: number }?
	local x, y, size = string.match(if type(value) == "string" and #value <= 13 then value else "", "^(%d+),(%d+),(%d+)$")
	if not x then
		return nil
	end
	return { x = math.clamp(tonumber(x) :: number, 0, 1000), y = math.clamp(tonumber(y) :: number, 0, 1000), size = math.clamp(tonumber(size) :: number, Settings.Least, Settings.Most) }
end

-- A value from outside, made to fit. nil when it makes no sense.
function Settings.clean(id: any, value: any): any
	local setting = Settings.get(id)
	if not setting then
		return nil
	elseif setting.kind == "Switch" then
		return if type(value) == "boolean" then value else nil
	elseif setting.kind == "Key" then
		return if type(value) == "string" and Settings.Keys[value] then value else nil
	elseif setting.kind == "Pad" then
		return if type(value) == "string" and Settings.Buttons[value] then value else nil
	elseif setting.kind == "Spot" then
		local at = Settings.spot(value)
		return if at then `{at.x},{at.y},{at.size}` elseif value == "" then "" else nil
	elseif setting.kind == "Layout" then
		return Layout.clean(value)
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

-- Which setting has this key or button. read: gives the value of a setting.
function Settings.holder(read: (string) -> any, key_: string): string?
	for _, setting in Settings.List do
		if (setting.kind == "Key" or setting.kind == "Pad") and read(setting.id) == key_ then
			return setting.id
		end
	end
	return nil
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
