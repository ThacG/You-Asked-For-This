--!strict
-- Using active items and abilities: keys, controller and thumbs, the aim, what the slots show, and moving the own body when something throws
-- or pulls it. The client only says which slot and where it looks. GearService decides, GearShow draws it.
-- Hold to aim, let go to use it. What needs no aim works at once. On a controller L2 is held, and then the buttons above it choose.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Common = ReplicatedStorage:WaitForChild("Common")
local Run = ReplicatedStorage:WaitForChild("Run")
local Gear = require(Common:WaitForChild("Gear"))
local GearShow = require(Client:WaitForChild("GearShow"))
local HandsController = require(script.Parent:WaitForChild("HandsController"))
local Hardware = require(Client:WaitForChild("Hardware"))
local Sticker = require(Client:WaitForChild("Sticker"))
local HudController = require(script.Parent:WaitForChild("HudController"))
local Keys = require(Common:WaitForChild("Client"):WaitForChild("Keys"))
local Kit = require(Client:WaitForChild("Kit"))
local Rules = require(Run:WaitForChild("GearRules"))
local RunText = require(Run:WaitForChild("RunText"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Sight = require(Run:WaitForChild("GearSight"))
local State = require(Client:WaitForChild("State"))
local Ui = require(Client:WaitForChild("Ui"))

local GearController = {}

local me = Players.LocalPlayer
local PADS = { Item1 = { Enum.KeyCode.ButtonL1, "L1" }, Item2 = { Enum.KeyCode.ButtonR1, "R1" }, Skill1 = { Enum.KeyCode.ButtonR2, "R2" }, Skill2 = { Enum.KeyCode.ButtonR3, "R3" } } :: { [string]: { any } }
local SPREADS = { DeskFan = true, GlueBottle = true, InflatableBoss = true, Stamp = true } :: { [string]: boolean } -- these come down on a spot of the floor, so a ring shows how wide
type Face = { base: Frame, key: TextLabel, count: TextLabel, shade: Frame, level: UIGradient, clock: TextLabel, button: TextButton }
local faces: { [string]: Face } = {}
local aiming: string?
local asked: { [string]: number } = {} -- pressed here, no answer yet: until when the slot looks busy
local ring: Part, edge: CylinderHandleAdornment, dot: Part, lane: Part, glow: Highlight, words: TextLabel
local pad: InputContext

local function now(): number
	return workspace:GetServerTimeNow()
end

local function root(): BasePart?
	local character = me.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- What lies in a slot, when it is something that can be used.
local function what(slot: string): (Gear.Row?, Gear.Grade?)
	local id = me:GetAttribute(slot)
	local row = Gear.get(id)
	return row, if row then Gear.grade(id, me:GetAttribute((string.gsub(slot, "%d", "Grade%0"))) or 1) else nil
end

local function playing(): boolean
	local human = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	return State.get("Phase") == "Contract" and human ~= nil and human.Health > 0 and not human.SeatPart and not HudController.ShelfOpen and not me:GetAttribute("SettingsOpen") and not me:GetAttribute("Watching") and not me:GetAttribute("Ride")
end

local function waits(slot: string): number
	return math.max((me:GetAttribute("Ready" .. slot) or 0) - now(), (asked[slot] or 0) - now(), 0)
end

-- Aiming --------------------------------------------------------------------------------------------------------------------------------

local function hide()
	ring.Parent, dot.Parent, lane.Parent, glow.Adornee, words.Visible = nil, nil, nil, nil, false
end

local function say(text: string, good: boolean)
	words.Text, words.TextColor3, words.Visible = text, if good then Kit.MINT else Kit.YELLOW, true
	local color = if good then Kit.MINT else Kit.YELLOW
	ring.Color, edge.Color3, dot.Color, lane.Color, glow.FillColor = color, color, color, color, color
end

local function colleague(from: Vector3, way: Vector3, reach: number, wide: number): any
	local list = {}
	for _, player in Players:GetPlayers() do
		local part = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if player ~= me and part then
			table.insert(list, { at = part.Position, player = player })
		end
	end
	return Rules.pick(list, from, way, reach, wide, function(one)
		return Sight.clear(from, one.at)
	end)
end

-- What can trade places with somebody: the colleagues, the monsters and the target, whichever is closest to the middle of the view
local function partner(from: Vector3, way: Vector3, reach: number): any
	local list = {} :: { any }
	for _, player in Players:GetPlayers() do
		local part = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if player ~= me and part then
			table.insert(list, { at = part.Position, player = player })
		end
	end
	local map = workspace:FindFirstChild("ContractMap")
	for _, model in if map then map:GetChildren() else {} do
		if model:IsA("Model") and model:GetAttribute("Creature") and not model:GetAttribute("Vanished") then
			table.insert(list, { at = model:GetPivot().Position, model = model })
		end
	end
	return Rules.pick(list, from, way, reach, 3, function(one)
		return Sight.clear(from, one.at + Vector3.yAxis * 0.5)
	end)
end

local function aim()
	local slot = aiming
	if not slot then
		return
	end
	local row, grade = what(slot)
	local middle, camera = root(), workspace.CurrentCamera
	if not row or not grade or not middle or not camera or not playing() then
		aiming = nil
		hide()
		return
	end
	local from, way, text = middle.Position + Sight.Eyes, camera.CFrame.LookVector, RunText.Gear
	if SPREADS[row.id] then
		local at = Sight.spot(from, way, grade.range)
		local flat = way * Vector3.new(1, 0, 1)
		ring.Parent, dot.Parent, glow.Adornee = if at then workspace else nil, nil, nil
		lane.Parent = if at and grade.long and flat.Magnitude > 0.02 then workspace else nil
		if at and lane.Parent then -- the way the wind will go
			lane.Size, lane.CFrame = Vector3.new(grade.radius * 2, 0.15, grade.long), CFrame.lookAlong(at + Vector3.yAxis * 0.15, flat.Unit) * CFrame.new(0, 0, -grade.long / 2)
		end
		if at then
			local good = ((at - (State.get("Door") or Vector3.yAxis * -1e4)) * Vector3.new(1, 0, 1)).Magnitude >= Rules.Door + grade.radius
			edge.Radius, edge.InnerRadius = grade.radius, grade.radius - 0.5
			ring.Size, ring.CFrame = Vector3.new(0.15, grade.radius * 2, grade.radius * 2), CFrame.new(at + Vector3.yAxis * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
			say(if good then text.Here else text.GearHome, good)
		else
			say(text.GearFar, false)
		end
		return
	end
	if row.id == "EmergencySlide" or row.id == "RevolvingDoors" then
		ring.Parent, dot.Parent, glow.Adornee = nil, nil, nil
		local door, why, good = State.get("Door") or Vector3.yAxis * -1e4, nil :: string?, true
		local function free(at: Vector3, far: number)
			good = good and ((at - door) * Vector3.new(1, 0, 1)).Magnitude >= Rules.Door + far
		end
		if row.id == "EmergencySlide" then
			local start, stop, no = Sight.slide(middle.Position, way, grade.range)
			why = no
			lane.Parent = if start and stop and (stop - start).Magnitude > 1 then workspace else nil
			if start and stop and lane.Parent then
				lane.Size, lane.CFrame = Vector3.new(5, 0.15, (stop - start).Magnitude), CFrame.lookAt((start + stop) / 2 + Vector3.yAxis * 0.5, stop + Vector3.yAxis * 0.5)
				for _, share in { 0, 0.5, 1 } do
					free(start:Lerp(stop, share), 2)
				end
			end
		else -- a ring where the one will stand, a square where the other will
			local first, second, no = Sight.doors(middle.Position, way, grade.range)
			why = no
			ring.Parent, lane.Parent = if first then workspace else nil, if second then workspace else nil
			if first then
				edge.Radius, edge.InnerRadius = grade.radius, grade.radius - 0.5
				ring.Size, ring.CFrame = Vector3.new(0.15, grade.radius * 2, grade.radius * 2), CFrame.new(first.at + Vector3.yAxis * 0.15) * CFrame.Angles(0, 0, math.pi / 2)
				free(first.at, grade.radius)
			end
			if second then
				lane.Size, lane.CFrame = Vector3.new(grade.radius * 2, 0.15, grade.radius * 2), CFrame.lookAlong(second.at + Vector3.yAxis * 0.15, second.face)
				free(second.at, grade.radius)
			end
		end
		why = why or if good then nil else "GearHome"
		say(if why then (text :: any)[why] else text.Here, why == nil)
		return
	end
	if row.id == "SwapShift" then
		local one = partner(from, way, grade.range)
		lane.Parent, ring.Parent, dot.Parent = nil, nil, nil
		glow.Adornee = one and (one.model or one.player.Character)
		say(if not one then text.GearFar elseif one.player then string.upper(one.player.DisplayName) else text.Here, one ~= nil)
		return
	end
	if row.id == "StickyNote" then
		local mine = {} :: { any }
		local home = workspace:FindFirstChild("GearWorld")
		for _, mark in if home then home:GetChildren() else {} do
			if mark.Name == "Note" and mark:GetAttribute("By") == me.UserId then
				table.insert(mine, { at = (mark :: BasePart).Position })
			end
		end
		local free = #mine < grade.count
		local body = if free then partner(from, way, Rules.Note.Reach) else nil
		local hit = if free and not body then Sight.cast(from, way * Rules.Note.Reach) else nil
		hit = if hit and hit.Instance.Transparency >= 1 and not hit.Instance.CanQuery then nil else hit
		local one, act = Rules.note(mine, from, way, body ~= nil or hit ~= nil)
		local sticks, wait_ = act == "Stick", math.ceil(waits(slot))
		lane.Parent, ring.Parent = nil, nil
		glow.Adornee = if sticks and body then (body.model or body.player.Character) else nil
		dot.Parent = if (sticks and hit) or act == "Take" then workspace else nil
		if dot.Parent then
			dot.CFrame = CFrame.new(if one then one.at else (hit :: any).Position)
		end
		if sticks then
			say(`{text.Stick} · {grade.count - #mine}`, true)
		elseif act == "Take" then
			say(text.Take, true)
		elseif act == "Jump" then
			local far = (one.at - from).Magnitude
			local ready = wait_ <= 0 and far <= grade.range and not me:GetAttribute("Carrying")
			say(if wait_ > 0 then string.format(text.Waits, wait_) elseif far > grade.range then text.GearFar elseif me:GetAttribute("Carrying") then RunText.Notices.GearArms[1] else `{text.Jump} · {math.floor(far)}`, ready)
		else
			say(text.GearFar, false)
		end
		return
	end
	local mate = colleague(from, way, grade.reach or grade.range, if row.id == "BubbleWrap" then 9 else 3)
	local hit = if mate or row.id == "BubbleWrap" then nil else Sight.cast(from, way * grade.range)
	lane.Parent, ring.Parent, dot.Parent, glow.Adornee = nil, nil, if hit then workspace else nil, if mate then mate.player.Character else nil
	if mate then
		say(string.upper(mate.player.DisplayName), true)
	elseif row.id == "BubbleWrap" then
		say(text.Yourself, true)
	else
		local why = Sight.holds(from, hit)
		if hit then
			dot.CFrame = CFrame.new(hit.Position)
		end
		say(if why then (text :: any)[why] else text.Hold, why == nil)
	end
end

-- Pressing ------------------------------------------------------------------------------------------------------------------------------

local function use(slot: string)
	local row = what(slot)
	local camera = workspace.CurrentCamera
	if not row or not camera or not playing() then
		return
	end
	if waits(slot) > 0 and not (row.early and (asked[slot] or 0) <= now()) then
		Sfx.play("PurchaseDenied", 0.25, 1.3)
		return
	end
	-- At once, before the server has answered. What it refuses, the slot takes back.
	if me:GetAttribute(Rules.leftName(slot)) ~= 0 then
		asked[slot] = now() + 0.6
		GearShow.Hand(me, row.id, 1)
		HandsController.Jab(if row.id == "GrapplingStapler" then 1.6 else 0.9)
		Sfx.play("LeverPull", 0.3, 1.4)
	end
	local yaw, pitch = Rules.angles(camera.CFrame.LookVector)
	State.ask("Gear", slot, yaw, pitch)
end

-- The final deadline is held: pressing begins it, letting go lets it go. Who only taps the button taps it a second time. Shortly before it
-- would burst out by itself it goes where they look.
local charge: { slot: string, from: number, last: boolean }?
local TAP, FULL = 0.35, 2.95
local function let(slot: string)
	local camera = workspace.CurrentCamera
	if camera and playing() then
		State.ask("Gear", slot, Rules.angles(camera.CFrame.LookVector))
	end
end
local function charging()
	local one = charge
	if one then
		local long = now() - one.from
		if long > 0.8 and not me:GetAttribute("Deadline") then
			charge = nil
		elseif long >= FULL and not one.last then
			one.last = true
			let(one.slot)
		end
	end
end

local function press(slot: string)
	local row = what(slot)
	if not row or not playing() then
		return
	elseif row.id == "FinalDeadline" and charge then
		let(slot)
	elseif row.id == "FinalDeadline" then
		if waits(slot) <= 0 and me:GetAttribute(Rules.leftName(slot)) ~= 0 then
			charge = { slot = slot, from = now(), last = false }
		end
		use(slot)
	elseif row.aims and (waits(slot) <= 0 or row.early) and me:GetAttribute(Rules.leftName(slot)) ~= 0 then
		aiming = slot -- a second slot while the first is held takes the aim over
	else
		use(slot)
	end
end

local function release(slot: string)
	if charge and charge.slot == slot and now() - charge.from >= TAP then
		let(slot)
	end
	if aiming == slot then
		aiming = nil
		hide()
		use(slot)
	end
end

-- home: a screen that stays. What lies in PlayerGui itself is gone after the first knock-down.
local function bind(home: ScreenGui)
	local keys = Instance.new("InputContext")
	keys.Name = "Gear"
	pad = Instance.new("InputContext")
	pad.Name, pad.Priority, pad.Sink, pad.Enabled = "GearPad", 1700, true, false -- only while L2 is held, and then the pockets do not turn
	for slot, button in PADS do
		for context, key in { [keys] = "Key" .. slot, [pad] = button[1] } :: { [InputContext]: any } do
			local action = Instance.new("InputAction")
			action.Name, action.Type = slot, Enum.InputActionType.Bool
			Keys.attach(action, key)
			action.Pressed:Connect(function()
				press(slot)
			end)
			action.Released:Connect(function()
				release(slot)
			end)
			action.Parent = context
		end
	end
	local hold = Instance.new("InputAction")
	hold.Name, hold.Type = "Hold", Enum.InputActionType.Bool
	Keys.attach(hold, "PadAim")
	local function held(on: boolean)
		if not on and pad.Enabled and aiming then -- letting go of L2 first takes it back
			aiming = nil
			hide()
		end
		pad.Enabled = on
		me:SetAttribute("GearHeld", on or nil)
	end
	hold.Pressed:Connect(function()
		held(playing() and me:GetAttribute("Holding") ~= "ToolCamera" and (what("Item1") or what("Item2") or what("Skill1") or what("Skill2")) ~= nil)
	end)
	hold.Released:Connect(function()
		held(false)
	end)
	hold.Parent = keys
	keys.Parent, pad.Parent = home, home
end

-- The slots -----------------------------------------------------------------------------------------------------------------------------

local function label(parent: Instance, x: number, y: number, w: number, h: number, size: number, color: Color3): TextLabel
	local item = Kit.text(parent, "", x, y, w, h, size, color, Enum.TextXAlignment.Center, Kit.COMIC)
	item.ZIndex = 8
	local stroke = Instance.new("UIStroke")
	stroke.Color, stroke.Thickness, stroke.Parent = Hardware.INK, 2, item
	return item
end

local function dress(slot: string, base: Frame): Face
	local size = base.Size.X.Offset
	local round = slot:sub(1, 5) == "Skill"
	local shade = Instance.new("Frame") -- it covers the whole sticker, and its gradient leaves open what has come back
	shade.Name, shade.Size, shade.BackgroundColor3, shade.BorderSizePixel, shade.ZIndex, shade.Visible = "Wait", UDim2.fromScale(1, 1), Hardware.INK, 0, 7, false
	local corner, level = Instance.new("UICorner"), Instance.new("UIGradient")
	corner.CornerRadius, corner.Parent = UDim.new(0, if round then size / 2 else 9), shade
	level.Name, level.Rotation, level.Parent = "Level", 90, shade
	shade.Parent = base
	local button = Instance.new("TextButton")
	button.Name, button.Size, button.BackgroundTransparency, button.Text, button.ZIndex, button.Selectable, button.Parent = "Use", UDim2.fromScale(1, 1), 1, "", 9, false, base
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			press(slot)
			local link: RBXScriptConnection
			link = UserInputService.InputEnded:Connect(function(ended) -- also when the thumb has moved away from the slot
				if ended == input then
					link:Disconnect()
					release(slot)
				end
			end)
		end
	end)
	local cap = Sticker.key(base, "", size / 2 - 9, size - 6, 18)
	cap.ZIndex = 8
	local dot = Sticker.plate(base, size - 13, -6, 19, 19, Hardware.INK, 10, 2, 0)
	local count = label(dot, 0, 0, 19, 19, 14, Kit.WHITE)
	for i, item in { cap, count } do
		local holder = (item.Parent :: GuiObject).Parent :: GuiObject
		holder.ZIndex = 7 + i
	end
	return { base = base, shade = shade, level = level, button = button, key = cap, count = count, clock = label(base, 0, 0, size, size - 4, 24, Kit.WHITE) }
end

local function draw()
	for slot in PADS do
		local base = HudController.Gear(slot)
		if not base then
			continue
		end
		local face = faces[slot]
		if not face or face.base ~= base then
			face = dress(slot, base)
			faces[slot] = face
		end
		local row, grade = what(slot)
		local wait_, left = waits(slot), me:GetAttribute(Rules.leftName(slot))
		local full = if row and grade then Gear.wait(row.id, me:GetAttribute((string.gsub(slot, "%d", "Grade%0"))) or 1) else 1
		local share = if row then math.clamp(wait_ / math.max(full, 0.6), 0, 1) else 0
		face.shade.Visible = share > 0.01
		local open = math.clamp(1 - share, 0.001, 0.997)
		face.level.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(open, 1), NumberSequenceKeypoint.new(open + 0.002, 0.3), NumberSequenceKeypoint.new(1, 0.3) })
		face.clock.Text = if row and wait_ > 1 then tostring(math.ceil(wait_)) else ""
		face.count.Text = if row and left then `{left}` else ""
		;((face.count.Parent :: GuiObject).Parent :: GuiObject).Visible = face.count.Text ~= ""
		local input = UserInputService.PreferredInput
		face.key.Text = if not row or input == Enum.PreferredInput.Touch then "" elseif input == Enum.PreferredInput.Gamepad then `L2 {PADS[slot][2]}` else Keys.name("Key" .. slot)
		local cap = (face.key.Parent :: GuiObject).Parent :: GuiObject -- as wide as its words
		local wide = math.max(18, #face.key.Text * 7.6 + 8)
		cap.Visible, cap.Size, cap.Position = face.key.Text ~= "", UDim2.fromOffset(wide, 18), UDim2.fromOffset((base.Size.X.Offset - wide) / 2, base.Size.Y.Offset - 6)
		face.button.Visible = row ~= nil
	end
end

-- Moving the own body -------------------------------------------------------------------------------------------------------------------

local flight = 0 -- a new one ends the old one

local function able(): (BasePart?, Humanoid?)
	local middle = root()
	local human = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if middle and human and human.Health > 0 and not human.SeatPart and not middle.Anchored then
		return middle, human
	end
	return nil, nil
end

local function stand(human: Humanoid)
	if human.Parent and human.Health > 0 then
		human.PlatformStand = false
		human:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end

local function thrown(push: Vector3)
	local middle, human = able()
	if not middle or not human then
		return
	end
	flight += 1
	local mine = flight
	human.PlatformStand = true
	middle.AssemblyLinearVelocity = push * Vector3.new(1, math.sqrt(workspace.Gravity / 196.2), 1) -- as high in low gravity
	task.delay(0.45, function()
		if mine == flight then
			stand(human)
		end
	end)
end

-- Along the points the server has checked. Anything else that takes hold of the body ends it.
local function fly(event: GearShow.Event)
	local middle, human = able()
	if not middle or not human then
		return
	end
	local points: { Vector3 } = { middle.Position }
	for i = 2, 9 do
		local point = event["p" .. i]
		if not point then
			break
		end
		table.insert(points, point)
	end
	local seconds = math.max(0.2, event.stops - now())
	local began = os.clock()
	flight += 1
	local mine = flight
	human.PlatformStand = true
	while mine == flight do
		local dt = task.wait()
		local still = able()
		local t = (os.clock() - began) / seconds
		if still ~= middle or State.get("Phase") ~= "Contract" or t >= 1 or (middle.Position - Rules.along(points, t)).Magnitude > 16 then
			break
		end
		middle.AssemblyLinearVelocity = (Rules.along(points, math.min(1, t + dt / seconds)) - middle.Position) / dt * 0.6 + Vector3.yAxis * workspace.Gravity * dt
		middle.AssemblyAngularVelocity = Vector3.zero
	end
	if mine == flight then
		if able() == middle then
			middle.AssemblyLinearVelocity = Vector3.zero
		end
		stand(human)
	end
end

-- The wind of a desk fan only carries whoever is in the air. It lets them sail, and a second jump is not needed for it to end.
local SAIL, GLIDE = 2.4, 0.4 -- how fast against a small monster, and which share of their weight it takes
local function blow(dt: number)
	local home = workspace:FindFirstChild("GearWorld")
	local middle, human = able()
	if not home or not middle or not human or human.FloorMaterial ~= Enum.Material.Air or State.get("Phase") ~= "Contract" then
		return
	end
	local clock = now()
	for _, part in home:GetChildren() do
		if part.Name == "Fan" and clock >= (part:GetAttribute("Begins") or 0) and clock < (part:GetAttribute("Until") or 0) then
			local at, face = (part :: BasePart).Position, (part :: BasePart).CFrame.LookVector
			local share = Rules.blown(at, face, part:GetAttribute("Long") or 24, part:GetAttribute("Wide") or 20, middle.Position - Vector3.yAxis * 2)
			if share > 0 and Sight.clear(at + Vector3.yAxis * 2, middle.Position) then
				local speed = middle.AssemblyLinearVelocity
				local lacks = (part:GetAttribute("Push") or 13) * SAIL * share - speed:Dot(face)
				local lift = if speed.Y < 0 then workspace.Gravity * GLIDE * dt else 0
				middle.AssemblyLinearVelocity = speed + face * math.clamp(lacks, 0, 110 * dt) + Vector3.yAxis * lift
			end
		end
	end
end

-- Downhill on an emergency slide: on the seat of the trousers and quick. Whoever walks against it climbs up instead.
local STEEP, GRIP = 0.2, 55 -- rise for each stud from which one slides, and studs a second faster each second
local function ride(dt: number)
	local home = workspace:FindFirstChild("GearWorld")
	local middle, human = able()
	local rides = false
	for _, part in if home and middle and human and State.get("Phase") == "Contract" then home:GetChildren() else {} do
		local clock = now()
		if part.Name ~= "Slide" or clock < (part:GetAttribute("Begins") or 0) or clock >= (part:GetAttribute("Until") or 0) then
			continue
		end
		local from, long = (part :: BasePart).CFrame, part:GetAttribute("Long") or 30
		local down = from.LookVector * (if from.LookVector.Y > 0 then -1 else 1)
		local off, up = Rules.beside(from.Position, from.Position + from.LookVector * long, (middle :: BasePart).Position - Vector3.yAxis * 3)
		if off > 2.6 or up < -0.8 or up > 1.8 or -down.Y < STEEP * Vector3.new(down.X, 0, down.Z).Magnitude or (human :: Humanoid).MoveDirection:Dot(down) < -0.3 then
			continue
		end
		rides = true
		local speed = (middle :: BasePart).AssemblyLinearVelocity
		local along = speed:Dot(down)
		local most = part:GetAttribute("Fast") or 36
		local goal = math.min(most, math.max(along, 8) + GRIP * dt)
		local side = (speed - down * along) * Vector3.new(1, 0, 1)
		;(middle :: BasePart).AssemblyLinearVelocity = down * math.max(along, goal) + side * 0.5
	end
	if (me:GetAttribute("Riding") == true) ~= rides then
		me:SetAttribute("Riding", rides or nil)
	end
end

-- On the roof of a lift. Every client has a floor of its own there, which moves with the same sum on all screens, and takes its own body along.
-- The server only has one while the lift stands still, for what is put down on it, and that one does not count here.
local decks: { [BasePart]: { floor: Part, level: number, hopped: boolean } } = {}
local HOP = 17 -- studs a second when it stops too hard
local function lift()
	local home = workspace:FindFirstChild("GearWorld")
	for mark, deck in decks do
		if not mark.Parent then
			deck.floor:Destroy()
			decks[mark] = nil
		end
	end
	local middle, human = able()
	local clock, half = now(), 0
	for _, item in if home then home:GetChildren() else {} do
		local part = item :: BasePart
		local sinks = clock - (part:GetAttribute("Until") :: number? or math.huge)
		if (part.Name == "LiftFloor" or part.Name == "LiftCage") and part.CanCollide then
			part.CanCollide = part.Name == "LiftCage"
		end
		if part.Name ~= "Lift" or clock < (part:GetAttribute("Begins") :: number? or 0) then
			continue
		end
		local t, high = clock - part:GetAttribute("Begins") :: number, part:GetAttribute("High") :: number
		half = Rules.Lift.Half * (part:GetAttribute("Size") :: number? or 1)
		local deck = decks[part]
		if not deck then
			local floor = Instance.new("Part")
			floor.Name, floor.Size, floor.Transparency, floor.Anchored = "LiftDeck", Vector3.new(half * 2, 1, half * 2), 1, true
			floor.CanCollide, floor.CanTouch, floor.CanQuery, floor.CastShadow = false, false, false, false
			floor.Parent = workspace
			deck = { floor = floor, level = 0, hopped = t > Rules.Lift.Rise + 0.3 }
			decks[part] = deck
		end
		local level = Rules.lift(t, high, if sinks > 0 then sinks else nil, part:GetAttribute("Quick") == true)
		local before = deck.level
		deck.level = level
		deck.floor.CFrame = part.CFrame * CFrame.new(0, level - 0.5, 0)
		if not middle or not human then
			deck.floor.CanCollide = false
			continue
		end
		local off = part.CFrame:PointToObjectSpace(middle.Position)
		local feet = off.Y - human.HipHeight - middle.Size.Y / 2 - (if human.RigType == Enum.HumanoidRigType.R6 then 2 else 0)
		deck.floor.CanCollide = feet > math.min(before, level) - 1.6 and level > 0.3 -- whoever stands below is not hit on the head
		if math.abs(off.X) > half or math.abs(off.Z) > half or feet < before - 1.6 or feet > before + 1.2 or human.SeatPart then
			continue
		end
		if level ~= before and (t < Rules.Lift.Rise + 0.6 or sinks > 0) then
			middle.CFrame += Vector3.yAxis * math.max(level - before, level - feet)
			local speed = middle.AssemblyLinearVelocity
			middle.AssemblyLinearVelocity = Vector3.new(speed.X, math.max(speed.Y, 0), speed.Z)
		end
		if not deck.hopped and t >= Rules.Lift.Rise then
			deck.hopped = true
			if not Ui.calm() then
				middle.AssemblyLinearVelocity += Vector3.yAxis * HOP
			end
		end
	end
end

-- Out of the other door. The view turns with the body, so that forward is still away from the door. The push waits until the body is there.
local function arrive(event: GearShow.Event)
	local camera, face, out = workspace.CurrentCamera, event.face, event.turn
	local till = os.clock() + 0.6
	local middle = root()
	while middle and os.clock() < till and (middle.Position - event.stands).Magnitude > 8 do
		task.wait()
		middle = root()
	end
	if not middle or not camera or (middle.Position - event.stands).Magnitude > 8 then
		return
	end
	local angle = math.atan2(-out.X, -out.Z) - math.atan2(face.X, face.Z) -- the camera follows the body by itself, it only has to look the other way
	camera.CFrame = CFrame.new(camera.CFrame.Position) * CFrame.Angles(0, angle, 0) * camera.CFrame.Rotation
	if event.push then
		thrown(event.push)
	end
end

-- Out of a note on a wall: with the back to it, or the wall would be all there is to see.
local function turned(event: GearShow.Event)
	local camera, till = workspace.CurrentCamera, os.clock() + 0.5
	local middle = root()
	while middle and os.clock() < till and ((middle.Position - event.to) * Vector3.new(1, 0, 1)).Magnitude > 4 do
		task.wait()
		middle = root()
	end
	if middle and camera then
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, event.face)
	end
end

local function hear(event: GearShow.Event)
	if event.what == "No" then
		asked[event.slot] = nil
		charge = if charge and charge.slot == event.slot then nil else charge
		if event.why == "GearWait" then
			Sfx.play("PurchaseDenied", 0.25, 1.3)
		end
		return
	end
	GearShow.Play(event)
	if event.who ~= me.UserId then
		return
	elseif event.what == "Pull" then
		task.spawn(fly, event)
	elseif event.what == "Jump" then
		if event.face then
			task.spawn(turned, event)
		end
	elseif event.what == "Through" then
		task.spawn(arrive, event)
	elseif event.push then
		thrown(event.push)
	end
end

function GearController.Start()
	ring, dot, lane, glow = Instance.new("Part"), Instance.new("Part"), Instance.new("Part"), Instance.new("Highlight")
	ring.Shape, dot.Shape, dot.Size = Enum.PartType.Cylinder, Enum.PartType.Ball, Vector3.one * 0.9
	for _, part in { ring, dot, lane } do
		part.Name, part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = "GearAim", true, false, false, false, false
		part.Material, part.Transparency = Enum.Material.Neon, 0.55
	end
	for _, part in { ring, lane } do
		part.Transparency, part.Material = 0.86, Enum.Material.SmoothPlastic -- the floor below stays visible
	end
	edge = Instance.new("CylinderHandleAdornment")
	edge.Height, edge.Transparency, edge.CFrame = 0.25, 0.1, CFrame.Angles(0, math.pi / 2, 0)
	edge.Adornee, edge.Parent = ring, ring
	local gui = Kit.gui("RunGear", 6)
	glow.FillTransparency, glow.OutlineColor, glow.Parent = 0.7, Kit.IVORY, gui
	words = label(gui, 0, 0, 340, 26, 20, Kit.MINT)
	words.AnchorPoint, words.Position, words.Visible = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0.5, 34), false
	bind(gui)
	RunService:BindToRenderStep("GearAim", Enum.RenderPriority.Camera.Value + 1, aim)
	RunService.Heartbeat:Connect(blow)
	RunService.Heartbeat:Connect(charging)
	RunService.Heartbeat:Connect(ride)
	RunService:BindToRenderStep("GearLift", Enum.RenderPriority.Camera.Value - 5, lift) -- the body goes up in the same frame as the platform under it, and before the camera
	local remote = ReplicatedStorage:WaitForChild("RunState"):WaitForChild("Gear") :: RemoteEvent
	remote.OnClientEvent:Connect(hear)
	task.spawn(GearShow.Start)
	while true do
		draw()
		task.wait(0.1)
	end
end

return GearController
