--!strict
-- Small helpers shared by all lobby UI. Nothing here decides how anything looks.
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")

local Ui = {}

export type Member = { id: number, name: string, host: boolean, you: boolean }
export type Guest = { id: number, name: string, invited: boolean }
export type Model = {
	kind: "none" | "form" | "party",
	roomName: string,
	phase: string,
	isHost: boolean,
	max: number,
	access: string,
	members: { Member },
	guests: { Guest }, -- players in this server who are not in this party
	seconds: number,
}
export type Actions = { pickMax: (number) -> (), pickAccess: (string) -> (), create: () -> (), start: () -> (), leave: () -> (), invite: (number) -> () }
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

-- Shrinks a w x h design to the space left by the margins, and lets it grow on large screens. Rise lends it pixels from the top bar.
function Ui.fit(gui: ScreenGui, target: GuiObject, w: number, h: number, sides: number, ends: number, rise: number?)
	local scale = Ui.make("UIScale", {}, target)
	local function update()
		local room = gui.AbsoluteSize
		local limit = math.clamp(room.Y / 660, 1, 1.5)
		scale.Scale = math.max(0.4, math.min((room.X - sides * 2) / w, (room.Y + (rise or 0) - ends * 2) / h, limit))
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	update()
end

-- Slides a panel in from a small offset. With reduced motion it simply appears.
function Ui.show(panel: GuiObject, home: UDim2, on: boolean, from: Vector2)
	if panel.Visible == on then
		return
	end
	panel.Visible = on
	panel.Position = home
	if on and not GuiService.ReducedMotionEnabled then
		panel.Position = home + UDim2.fromOffset(from.X, from.Y)
		TweenService:Create(panel, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = home }):Play()
	end
end

function Ui.face(id: number): string
	return if id > 0 then `rbxthumb://type=AvatarHeadShot&id={id}&w=100&h=100` else ""
end

return Ui
