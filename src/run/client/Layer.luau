--!strict
-- Puts the parts of the run screen where this player wants them: one layer over the usual places, so nothing changes for whoever never
-- opened the editor (ThumbView). It counts during a contract only. The forms between two contracts need the whole screen, so everything lies
-- in its usual place there. What the numbers mean stands in Layout.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent
local Layout = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Layout"))
local Settings = require(ReplicatedStorage.Common:WaitForChild("Settings"))
local State = require(Client:WaitForChild("State")) :: any
local Thumbs = require(Client:WaitForChild("Thumbs"))
local Ui = require(Client:WaitForChild("Ui"))

local Layer = {}
local AWAY = UDim2.fromScale(-9, 0) -- the editor shows copies of its own meanwhile

type Veil = { group: CanvasGroup, inside: Frame, links: { RBXScriptConnection } }
type Kid = { gui: ScreenGui, item: GuiObject, scale: UIScale, home: UDim2?, veil: Veil? }
local kids: { [string]: Kid } = {}
local followers: { () -> () } = {}

local known: { text: string, plan: Layout.Plan } = { text = "", plan = {} }
local function plan(): Layout.Plan
	local text = if State.get("Phase") == "Contract" then Settings.of(Players.LocalPlayer, Thumbs.setting()) else ""
	if text ~= known.text then
		known = { text = text, plan = Layout.read(text) }
	end
	return known.plan
end
local function editing(): boolean
	return Players.LocalPlayer:GetAttribute("MovingThumbs") == true
end

-- A see-through part lies in a group of its own, which fades as a whole. The group is only as large as the part, because it costs memory,
-- and it is there only for those who want it.
local function veil(id: string, kid: Kid, see: number)
	local old = kid.veil
	if see == 0 then
		if old then
			for _, link in old.links do
				link:Disconnect()
			end
			kid.veil, kid.item.Parent = nil, kid.gui
			old.group:Destroy()
		end
		return
	elseif old then
		old.group.GroupTransparency = see / 100
		return
	end
	local group = Ui.make("CanvasGroup", { Name = id .. "Veil", BackgroundTransparency = 1, GroupTransparency = see / 100, ZIndex = kid.item.ZIndex }, kid.gui)
	local inside = Ui.make("Frame", { Name = "Inside", BackgroundTransparency = 1 }, group)
	local function wrap()
		local size, corner = kid.item.AbsoluteSize, kid.item.AbsolutePosition - kid.gui.AbsolutePosition
		local _, up = Layout.reach(id, Thumbs.screen(kid.gui))
		local rim = 14 * kid.scale.Scale
		local top = if id == "Clock" then -up * kid.scale.Scale else rim -- the clock stands out of its ticket
		group.Position, group.Size = UDim2.fromOffset(corner.X - rim, corner.Y - top), UDim2.fromOffset(size.X + rim * 2, size.Y + top + rim)
		inside.Position, inside.Size = UDim2.fromOffset(rim - corner.X, top - corner.Y), UDim2.fromOffset(kid.gui.AbsoluteSize.X, kid.gui.AbsoluteSize.Y)
	end
	local links = {}
	for _, name in { "AbsolutePosition", "AbsoluteSize" } do
		table.insert(links, kid.item:GetPropertyChangedSignal(name):Connect(wrap))
	end
	wrap()
	kid.item.Parent = inside
	kid.veil = { group = group, inside = inside, links = links }
end

local function place(id: string)
	local kid = kids[id]
	if not kid then
		return
	end
	local now = plan()
	local own = now[id]
	local env = Thumbs.screen(kid.gui)
	kid.scale.Scale = if own then Layout.spot(id, now, env).scale else env.base
	veil(id, kid, if own then own.see else 0)
	if id == "Messages" then
		return -- whoever shows one asks Layer.spot
	elseif editing() then
		kid.item.Position = AWAY
	elseif own then
		local at = Layout.spot(id, now, env)
		kid.item.Position = UDim2.fromOffset(at.ax, at.ay)
	else
		kid.item.Position = kid.home or UDim2.new(Layout.start(id, env))
	end
end

local function update()
	for id in kids do
		place(id)
	end
	for _, act in followers do
		task.spawn(act)
	end
end

local started = false
local function start()
	if started then
		return
	end
	started = true
	local me = Players.LocalPlayer
	for _, name in { "SetScreenKeys", "SetScreenTouch", "MovingThumbs", "PerkCompass", "SetCompass" } do
		me:GetAttributeChangedSignal(name):Connect(update)
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(update)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(update)
	State.on({ "Phase" }, update)
end

-- Takes a part of the screen: its size and its place are decided here from now on. Its anchor has to be the one Layout has in mind.
function Layer.add(gui: ScreenGui, item: GuiObject, id: string)
	kids[id] = { gui = gui, item = item, scale = Ui.make("UIScale", {}, item) }
	start()
	Ui.sized(gui, function()
		place(id)
	end)
end

-- Another usual place than the one in Layout, for as long as it is needed. nil takes it back.
function Layer.home(id: string, at: UDim2?)
	local kid = kids[id]
	if kid and kid.home ~= at then
		kid.home = at
		place(id)
	end
end

-- Where this player has put it, or nil when it lies in its usual place.
function Layer.spot(id: string): UDim2?
	local now, kid = plan(), kids[id]
	if editing() then
		return AWAY
	elseif not now[id] or not now[id].x or not kid then
		return nil
	end
	local at = Layout.spot(id, now, Thumbs.screen(kid.gui))
	return UDim2.fromOffset(at.ax, at.ay)
end

function Layer.hidden(id: string): boolean
	local own = plan()[id]
	return own ~= nil and own.off
end

-- Has this player touched it at all?
function Layer.touched(id: string): boolean
	local own = plan()[id]
	return own ~= nil and (own.x ~= nil or own.see > 0)
end

-- What hangs under the clock. high: the clock lies so low that all of it hangs at the top of the screen instead.
local function hang(): ({ x: number, y: number }?, boolean)
	local now, kid = plan(), kids.Clock
	if not kid or not now.Clock or not now.Clock.x then
		return nil, false
	end
	return Layout.below(now, Thumbs.screen(kid.gui))
end
-- The lower edge of the clock, in pixels: for the first thing below it, and the least for whatever comes after that.
function Layer.under(): (number, number)
	local _, high = hang()
	if high then
		return 6, 6
	end
	local item = kids.Clock.item
	return item.AbsoluteSize.Y * 1.08 + 4 + item.Position.Y.Offset, item.AbsoluteSize.Y + 18 + item.Position.Y.Offset
end
-- How far right the middle of something lies that hangs there. All of it stays on the screen.
function Layer.across(item: GuiObject): UDim
	local at, high = hang()
	if not at or high then
		return UDim.new(0.5, 0)
	end
	local half, wide = item.AbsoluteSize.X / 2 + 4, kids.Clock.gui.AbsoluteSize.X
	return UDim.new(0, math.clamp(at.x, half, math.max(half, wide - half)))
end

-- Runs act whenever something has changed, such as the phase, the device or what the player wants.
function Layer.follow(act: () -> ())
	table.insert(followers, act)
end

return Layer
