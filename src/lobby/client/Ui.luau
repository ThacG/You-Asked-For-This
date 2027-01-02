--!strict
-- Small helpers shared by all lobby UI. Nothing here decides how anything looks.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Settings = require(ReplicatedStorage:WaitForChild("Common"):WaitForChild("Settings"))

local Ui = {}

export type Member = { id: number, name: string, host: boolean, you: boolean, level: number? }
export type Guest = { id: number, name: string, state: string?, again: number? } -- state: what became of the invitation, again: seconds until the next one
export type Model = {
	kind: "none" | "form" | "party",
	roomName: string,
	phase: string,
	isHost: boolean,
	max: number,
	access: string,
	chapter: { n: number, title: string, done: boolean, going: boolean }?, -- the one of the story that is picked
	mode: string?, daily: boolean, -- the contract of the day instead of their own words
	members: { Member },
	guests: { Guest }, -- players in this server who are not in this party
	seconds: number,
}
export type Actions = { pickMax: (number) -> (), pickAccess: (string) -> (), pickDaily: () -> (), pickMode: () -> (), pickChapter: () -> (), create: () -> (), start: () -> (), leave: () -> (), invite: (number) -> () }
export type View = { render: (Model) -> (), notice: (string, string, string) -> (), focus: () -> GuiObject? }

function Ui.make(class: string, props: { [string]: any }, parent: Instance?): any
	local item = Instance.new(class) :: any
	if item:IsA("GuiObject") then
		item.BorderSizePixel = 0
	end
	for key, value in props do
		item[key] = value
	end
	item.Parent = parent
	return item
end

-- True when things should hold still: Roblox's own setting or ours. Ask again every time, players change it while they play.
function Ui.calm(): boolean
	local me = Players.LocalPlayer
	return GuiService.ReducedMotionEnabled or (me ~= nil and Settings.of(me, "Calm") == true)
end

-- How much larger this player wants panels and words, 1 to 1.3.
function Ui.text(): number
	local me = Players.LocalPlayer
	return if me then Settings.TextScale[Settings.of(me, "Text")] or 1 else 1
end

-- How large everything on the screen of a run is before anybody changes it: a design of 830 x 345 has to fit.
function Ui.hud(gui: ScreenGui): number
	local room = gui.AbsoluteSize
	return math.max(0.4, math.min(room.X / 830, room.Y / 345, math.clamp(room.Y / 660, 1, 1.5) * Ui.text()))
end

-- A phone: thumbs at the bottom, and no room to spare.
function Ui.phone(gui: ScreenGui): boolean
	return UserInputService.PreferredInput == Enum.PreferredInput.Touch and math.min(gui.AbsoluteSize.X, gui.AbsoluteSize.Y) < 500
end

-- Calls update now, when the screen changes its size and when the player picks another text size.
function Ui.sized(gui: ScreenGui, update: () -> ())
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	local me = Players.LocalPlayer
	if me then
		local link = me:GetAttributeChangedSignal("SetText"):Connect(update)
		gui.Destroying:Once(function()
			link:Disconnect()
		end)
	end
	update()
end

-- Shrinks a w x h design to the space left by the margins, and lets it grow on large screens. Rise lends it pixels from the top bar.
-- share: how much of the height it may take on a large screen. A phone needs all of it for thumb-sized keys.
function Ui.fit(gui: ScreenGui, target: GuiObject, w: number, h: number, sides: number, ends: number, rise: number?, share: number?)
	local scale = Ui.make("UIScale", {}, target)
	local function update()
		local room = gui.AbsoluteSize
		local text = Ui.text()
		local limit = math.clamp(room.Y / 660, 1, 1.5) * text
		local most = room.Y + (rise or 0) - ends * 2
		if share then
			most *= math.min(1, (1 - (1 - share) * math.clamp((room.Y - 480) / 420, 0, 1)) * text)
		end
		scale.Scale = math.max(0.4, math.min((room.X - sides * 2) / w, most / h, limit))
	end
	Ui.sized(gui, update)
end

-- Slides a panel in from a small offset. With reduced motion it simply appears.
function Ui.show(panel: GuiObject, home: UDim2, on: boolean, from: Vector2)
	if panel.Visible == on then
		return
	end
	panel.Visible = on
	panel.Position = home
	if on and not Ui.calm() then
		panel.Position = home + UDim2.fromOffset(from.X, from.Y)
		TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = home }):Play()
	end
end

-- Keeps something selected on a panel that needs an answer, for as long as a controller is in use and the panel is up. Also when the
-- controller is picked up later, or when a film or a loading screen had the selection before.
function Ui.focus(panel: GuiObject, first: () -> GuiObject?)
	local me, was = Players.LocalPlayer, false
	local function check()
		local now = GuiService.SelectedObject
		local on = panel.Visible and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
			and not me:GetAttribute("InCinematic") and not me.PlayerGui:FindFirstChild("Loading")
		if on and (not was or not now) then
			GuiService.SelectedObject = first()
		elseif was and not on and now and now:IsDescendantOf(panel) then
			GuiService.SelectedObject = nil
		end
		was = on
	end
	for _, signal in {
		panel:GetPropertyChangedSignal("Visible"), GuiService:GetPropertyChangedSignal("SelectedObject"),
		UserInputService:GetPropertyChangedSignal("PreferredInput"), me:GetAttributeChangedSignal("InCinematic"), me:GetAttributeChangedSignal("Loaded"),
	} do
		signal:Connect(check)
	end
	check()
end

-- Gives the mouse back while a screen wants an answer. In the first person and with shift lock Roblox locks it in the middle again in every
-- frame, and a modal button outside the screen does not stop that, so this runs right after the camera. The right button still looks around.
local asking: { [string]: () -> boolean } = {}
function Ui.freeMouse(name: string, asked: () -> boolean)
	asking[name] = asked
	RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 5, function()
		if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default and asked() and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	end)
end

-- Does any screen want the mouse right now? The run hides the pointer in the first person, and nobody can click what they cannot aim at.
-- but: the one who asks.
function Ui.wantsMouse(but: string?): boolean
	for name, asked in asking do
		if name ~= but and asked() then
			return true
		end
	end
	return false
end

function Ui.face(id: number): string
	return if id > 0 then `rbxthumb://type=AvatarHeadShot&id={id}&w=100&h=100` else ""
end

-- Where something that follows the world goes when it would be behind a board of the HUD: below it. Such boards have the tag HudBoard.
-- x: its middle, half: half its width, y: its lower edge, high: its height, all counted from the corner of gui.
function Ui.below(gui: ScreenGui, x: number, half: number, y: number, high: number): number
	local corner = gui.AbsolutePosition
	for _ = 1, 2 do -- under the clock there may be another board
		for _, board in game:GetService("CollectionService"):GetTagged("HudBoard") do
			if board:IsA("GuiObject") and board.Visible and board.AbsoluteSize.Y > 0 then
				local from = board.AbsolutePosition - corner
				local to = from + board.AbsoluteSize
				if x + half > from.X and x - half < to.X and y > from.Y and y - high < to.Y + 4 then
					y = to.Y + 4 + high
				end
			end
		end
	end
	return y
end

return Ui
