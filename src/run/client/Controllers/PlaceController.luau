--!strict
-- How the one thing that only this place does looks and sounds: the view from inside a locker, bells, gates that drop, paintings with
-- red eyes, floors that turn violet and let go of you, special offers. PlaceService decides, the numbers are in Places.
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local Furniture = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Furniture"))
local Kit = require(Client:WaitForChild("Kit"))
local Places = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Places"))
local Sfx = require(Client:WaitForChild("Sfx"))

local PlaceController = {}

local ART = "rbxasset://textures/doubleg_run/"
local VIOLET, RED, MINT = Color3.fromHex("8C6BFF"), Color3.fromHex("FF3B2E"), Color3.fromHex("4FD6A0")
local player = Players.LocalPlayer
local random = Random.new()

local function lamp(on: BasePart, color: Color3, range: number, bright: number): PointLight
	local light = Instance.new("PointLight")
	light.Name, light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = "GadgetLight", color, range, bright, false, on
	return light
end

-- Lockers -------------------------------------------------------------------------------------------------------

local slats: ScreenGui?
local freeZoom: number?

-- The prompt hangs right in front of your nose, but a jump or the button should do, too.
local function getOut()
	for _, part in CollectionService:GetTagged("PlaceGadget") do
		local prompt = part:FindFirstChildWhichIsA("ProximityPrompt", true)
		if prompt and part:GetAttribute("Taken") == player.UserId then
			prompt:InputHoldBegin()
			task.delay(prompt.HoldDuration + 0.1, prompt.InputHoldEnd, prompt)
		end
	end
end

local function buildSlats(): ScreenGui
	local gui = Kit.gui("Locker", 3)
	local function dark(x: number, y: number, w: number, h: number, color: Color3?)
		local bar = Instance.new("Frame")
		bar.Position, bar.Size, bar.BackgroundColor3, bar.BorderSizePixel, bar.Parent = UDim2.fromScale(x, y), UDim2.fromScale(w, h), color or Color3.fromHex("15120C"), 0, gui
	end
	dark(-0.1, -0.3, 1.2, 0.42) -- the door above and below the slits, and its two sides
	dark(-0.1, 0.8, 1.2, 0.5)
	dark(-0.1, -0.3, 0.2, 1.6)
	dark(0.9, -0.3, 0.2, 1.6)
	for i = 0, 5 do
		dark(0.1, 0.12 + i * 0.116, 0.8, 0.034)
		dark(0.1, 0.12 + i * 0.116 + 0.034, 0.8, 0.006, Color3.fromHex("8A6A1E")) -- light on the lower edge
	end
	local pad = Kit.box(gui, 0, 0, 260, 64, Kit.CHARCOAL)
	pad.BackgroundTransparency, pad.AnchorPoint, pad.Position = 1, Vector2.new(0.5, 1), UDim2.fromScale(0.5, 0.79)
	Kit.button(pad, "GET OUT", 0, 0, 260, 64, Kit.YELLOW, Kit.CHARCOAL, 26, getOut)
	Kit.fit(gui, pad)
	return gui
end

-- Its doors hang open in front of you, so on this screen your own locker is not there.
local function see(home: Instance?, clear: number)
	for _, item in if home then home:GetDescendants() else {} do
		if item:IsA("BasePart") then
			item.LocalTransparencyModifier = clear
		end
	end
end

local mine: Instance?
local function hide()
	local inside = player:GetAttribute("Hidden") ~= nil
	see(mine, 0)
	mine = nil
	if inside then
		for _, part in CollectionService:GetTagged("PlaceGadget") do
			if part:GetAttribute("Taken") == player.UserId then
				mine = part.Parent
				see(mine, 1)
			end
		end
	end
	local gui = slats or buildSlats()
	slats, gui.Enabled = gui, inside
	if inside and not freeZoom then
		freeZoom = player.CameraMaxZoomDistance
		player.CameraMaxZoomDistance, player.CameraMode = 0.5, Enum.CameraMode.LockFirstPerson
		local character = player.Character
		local root = character and character.PrimaryPart
		if root then
			workspace.CurrentCamera.CFrame = CFrame.lookAlong(workspace.CurrentCamera.CFrame.Position, root.CFrame.LookVector)
		end
	elseif not inside and freeZoom then
		player.CameraMode, player.CameraMaxZoomDistance = Enum.CameraMode.Classic, freeZoom
		player.CameraMinZoomDistance = math.min(9, freeZoom) -- Roblox stays in the first person otherwise
		freeZoom = nil
		task.delay(0.2, function()
			player.CameraMinZoomDistance = 0.5
		end)
	end
end

-- Spots on walls ------------------------------------------------------------------------------------------------

local function glowing(part: BasePart, act: (BasePart) -> ())
	for _, item in part:GetDescendants() do
		if item:IsA("BasePart") and string.find(item:GetAttribute("Surface") or "", "^Glow_") then
			act(item)
		end
	end
end

local gadgets: { [string]: (BasePart) -> () } = {}

local function changed(part: Instance, name: string, act: () -> ())
	part:GetAttributeChangedSignal(name):Connect(act)
end

function gadgets.Locker(part)
	changed(part, "Taken", function()
		local owner = part:GetAttribute("Taken")
		Sfx.at(part.Position, "LockerDoor", if owner == player.UserId then 0.9 else 0.6, 60, if owner then 1.08 else 0.95)
		local prompt = part:FindFirstChildWhichIsA("ProximityPrompt", true)
		if prompt and owner and owner ~= player.UserId then
			prompt.Enabled = false -- occupied
		end
	end)
end

function gadgets.Call(part)
	local light = lamp(part, RED, 9, 0.8)
	local again = 0
	local function wait() -- dark while it cannot be used
		local rest = (part:GetAttribute("Rest") or 0) - workspace:GetServerTimeNow()
		light.Enabled = rest <= 0
		glowing(part, function(glow)
			glow.Color, glow.Material = if rest > 0 then Color3.fromHex("4A2A26") else RED, if rest > 0 then Enum.Material.SmoothPlastic else Enum.Material.Neon
		end)
		if rest > 0 then
			again += 1
			local mine = again
			task.delay(rest + 0.05, function()
				if mine == again and part.Parent then
					wait()
				end
			end)
		end
	end
	changed(part, "Rest", function()
		Sfx.at(part.Position, "LeverPull", 0.35, 40, 1.7)
		wait()
	end)
	changed(part, "Ring", function() -- this is the bell they run to
		Sfx.at(part.Position, "CallBell", 1, 190)
		local flash = lamp(part, Color3.fromHex("FFB03A"), 34, 5)
		TweenService:Create(flash, TweenInfo.new(0.9, Enum.EasingStyle.Quad), { Brightness = 0 }):Play()
		task.delay(1, flash.Destroy, flash)
	end)
end

function gadgets.Lever(part)
	local light = lamp(part, MINT, 10, 0.7)
	local models: { { part: BasePart, at: CFrame } } = {}
	local function set(quiet: boolean?)
		local closed = part:GetAttribute("Closed") == true
		light.Color = if closed then RED else MINT
		if #models == 0 then
			for _, item in part:GetDescendants() do
				if item:IsA("BasePart") then
					table.insert(models, { part = item, at = item.CFrame })
				end
			end
		end
		if quiet then
			return
		end
		Sfx.at(part.Position, "LeverPull", 0.8, 70)
		for _, model in models do -- a short jolt, the lever itself is one piece with its plate
			model.part.CFrame = model.at * CFrame.new(0, -0.35, 0)
			TweenService:Create(model.part, TweenInfo.new(0.35, Enum.EasingStyle.Elastic), { CFrame = model.at }):Play()
		end
	end
	set(true)
	changed(part, "Closed", set)
end

function gadgets.Painting(part)
	local light = lamp(part, VIOLET, 12, 0.9)
	local eyes: { Part } = {}
	for _, side in { -1, 1 } do
		local eye = Instance.new("Part")
		eye.Name, eye.Shape, eye.Size, eye.Color, eye.Material = "Eye", Enum.PartType.Ball, Vector3.new(0.34, 0.34, 0.34), RED, Enum.Material.Neon
		eye.Anchored, eye.CanCollide, eye.CanTouch, eye.CanQuery, eye.CastShadow, eye.Transparency = true, false, false, false, false, 1
		eye.CFrame, eye.Parent = part.CFrame * CFrame.new(side * 0.48, 2.1, part.Size.Z / 2 + 0.05), part
		table.insert(eyes, eye)
	end
	local function look()
		local danger = part:GetAttribute("Danger") == true
		light.Color = if danger then RED else VIOLET
		for _, eye in eyes do
			TweenService:Create(eye, TweenInfo.new(0.25), { Transparency = if danger then 0 else 1 }):Play()
		end
	end
	look()
	changed(part, "Danger", look)
	changed(part, "Ring", function()
		Sfx.at(part.Position, "PassageWhoosh", 0.6, 70)
		Fx.Step(part.Position + part.CFrame.LookVector * -2 - Vector3.yAxis * 3, 0.4)
	end)
end

local function gadget(part: Instance)
	local kind = part:GetAttribute("Gadget")
	if part:IsA("BasePart") and part:IsDescendantOf(workspace) and type(kind) == "string" and gadgets[kind] then
		gadgets[kind](part)
	end
end

-- The way through the wall: black for a moment, on this screen only.
local function passage()
	if not player:GetAttribute("Passage") then
		return
	end
	local gui, sheet = Kit.gui("Passage", 45), Instance.new("Frame")
	sheet.Size, sheet.Position, sheet.BackgroundColor3, sheet.BackgroundTransparency, sheet.Parent = UDim2.fromScale(1.2, 1.2), UDim2.fromScale(-0.1, -0.1), Color3.fromHex("120A1E"), 1, gui
	Sfx.play("PassageWhoosh", 0.7)
	TweenService:Create(sheet, TweenInfo.new(0.2), { BackgroundTransparency = 0 }):Play()
	task.delay(0.55, function()
		TweenService:Create(sheet, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
		task.delay(0.45, gui.Destroy, gui)
	end)
end

-- Gates ---------------------------------------------------------------------------------------------------------

local function running(): boolean
	local map = workspace:FindFirstChild("ContractMap")
	return map ~= nil and map:GetAttribute("OpenAt") ~= nil
end

local function bars(home: Instance): { BasePart }
	local list: { BasePart } = {}
	for _, item in home:GetChildren() do
		if item:IsA("BasePart") and item.Name == "Bar" then
			table.insert(list, item)
		end
	end
	return list
end

local function drop(home: Instance)
	task.defer(function() -- its bars may arrive a moment later
		local list = bars(home)
		if not running() or #list == 0 or not home:IsDescendantOf(workspace) then
			return
		end
		for _, bar in list do
			local down = bar.CFrame
			bar.CFrame = down * CFrame.new(0, 10, 0)
			TweenService:Create(bar, TweenInfo.new(0.5, Enum.EasingStyle.Bounce), { CFrame = down }):Play()
		end
		local at = list[1].Position * Vector3.new(1, 0, 1) + Vector3.yAxis * (list[1].Position.Y - list[1].Size.Y / 2)
		Sfx.at(at, "GateSlam", 1, 150)
		task.delay(0.18, Fx.Step, at, 0.7)
	end)
end

local function lift(home: Instance)
	if not running() then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "GateUp", workspace
	local list = bars(home)
	for _, bar in list do
		local copy = bar:Clone()
		copy.Parent = folder
		TweenService:Create(copy, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = copy.CFrame * CFrame.new(0, 10, 0) }):Play()
	end
	if list[1] then
		Sfx.at(list[1].Position, "GateSlam", 0.5, 90, 1.5)
	end
	task.delay(0.75, folder.Destroy, folder)
end

-- Rooms without gravity -----------------------------------------------------------------------------------------

type Room = { floor: BasePart, state: string?, air: Part?, things: { { parts: { BasePart }, at: { CFrame }, seed: number } }, high: number }
local rooms: { [Instance]: Room } = {}
local push: VectorForce?

local function tint(room: Room, share: number)
	for _, art in room.floor:GetChildren() do
		if art:IsA("Texture") then
			art.Color3 = Color3.new(1, 1, 1):Lerp(VIOLET, share)
		end
	end
end

-- Motes that rise from the floor, and everything light goes with them.
local function float(home: Instance, room: Room)
	local floor = room.floor
	local air = Instance.new("Part")
	air.Name, air.Size, air.CFrame, air.Transparency = "Air", Vector3.new(floor.Size.X - 2, 0.2, floor.Size.Z - 2), floor.CFrame * CFrame.new(0, floor.Size.Y / 2 + 0.3, 0), 1
	air.Anchored, air.CanCollide, air.CanTouch, air.CanQuery, air.CastShadow = true, false, false, false, false
	local motes = Instance.new("ParticleEmitter")
	motes.Texture, motes.Rate = `{ART}FxStar.png`, math.clamp(floor.Size.X * floor.Size.Z / 90, 8, 40) * (if GuiService.ReducedMotionEnabled then 0.4 else 1)
	motes.Size, motes.Lifetime, motes.Speed, motes.SpreadAngle = NumberSequence.new(0.35, 0.15), NumberRange.new(3, 5), NumberRange.new(1.5, 3.2), Vector2.new(12, 12)
	motes.Color, motes.LightEmission, motes.LightInfluence, motes.EmissionDirection = ColorSequence.new(Color3.fromHex("C9B8FF")), 0.6, 0, Enum.NormalId.Top
	motes.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.3), NumberSequenceKeypoint.new(1, 1) })
	motes.Parent = air
	local glow = lamp(air, VIOLET, 40, 1.2)
	glow.Parent = air
	air.Parent = workspace
	room.air = air
	table.clear(room.things)
	for _, thing in home:GetChildren() do
		local core = if thing.Name == "Thing" and not thing:GetAttribute("Broken") then thing:FindFirstChildWhichIsA("BasePart") else nil
		local piece = core and Furniture.List[core.Name]
		if piece and piece.class == "Light" then
			local entry = { parts = {} :: { BasePart }, at = {} :: { CFrame }, seed = random:NextNumber(0, 6.28) }
			for _, item in thing:GetChildren() do
				if item:IsA("BasePart") and item.Transparency < 1 then
					table.insert(entry.parts, item)
					table.insert(entry.at, item.CFrame)
				end
			end
			table.insert(room.things, entry)
		end
	end
end

local function settle(room: Room)
	if room.air then
		room.air:Destroy()
		room.air = nil
	end
	for _, thing in room.things do
		for i, part in thing.parts do
			TweenService:Create(part, TweenInfo.new(0.3, Enum.EasingStyle.Bounce), { CFrame = thing.at[i] }):Play()
		end
	end
	table.clear(room.things)
	room.high = 0
	tint(room, 0)
end

local function within(room: Room): boolean
	local root = player.Character and player.Character.PrimaryPart
	if not root then
		return false
	end
	local spot = room.floor.CFrame:PointToObjectSpace(root.Position)
	return math.abs(spot.X) < room.floor.Size.X / 2 and math.abs(spot.Z) < room.floor.Size.Z / 2
end

local function turn(home: Instance, room: Room)
	local state = home:GetAttribute("Gravity") :: string?
	if state == room.state then
		return
	end
	local was, here = room.state, within(room)
	room.state = state
	if state == "Off" then
		tint(room, 0.75)
		float(home, room)
		Sfx.at(room.floor.Position + Vector3.yAxis * 5, "GravityOff", if here then 1 else 0.6, 110)
	else
		if was == "Off" then
			Sfx.at(room.floor.Position + Vector3.yAxis * 5, "GravityOn", if here then 1 else 0.6, 110)
		end
		settle(room)
	end
end

local function drift(dt: number)
	local t, floating = os.clock(), false
	for home, room in rooms do
		if room.state == "Warn" then
			tint(room, if GuiService.ReducedMotionEnabled then 0.4 else 0.25 + 0.25 * math.sin(t * 7)) -- a slow blink
		elseif room.state == "Off" then
			floating = floating or within(room)
			room.high = math.min(1, room.high + dt / 2)
			for _, thing in room.things do
				local up = (1.6 + math.sin(t * 0.8 + thing.seed) * 0.6) * room.high
				for i, part in thing.parts do
					if part.Parent then
						local at = thing.at[i]
						part.CFrame = CFrame.new(at.Position + Vector3.yAxis * up) * CFrame.Angles(math.sin(t * 0.5 + thing.seed) * 0.25 * room.high, 0, math.cos(t * 0.6 + thing.seed) * 0.25 * room.high) * at.Rotation
					end
				end
			end
		end
	end
	-- Everybody pulls themselves up, because everybody owns their own character.
	local character = player.Character
	local root = character and character.PrimaryPart
	if push and push.Parent ~= root then
		push:Destroy()
		push = nil
	end
	if floating and root then
		local force = push
		if not force then
			local new, middle = Instance.new("VectorForce"), Instance.new("Attachment")
			middle.Name, middle.Parent = "FloatCentre", root
			new.Name, new.Attachment0, new.RelativeTo, new.ApplyAtCenterOfMass = "Float", middle, Enum.ActuatorRelativeTo.World, true
			new.Parent = root
			push, force = new, new
		end
		(force :: VectorForce).Force = Vector3.yAxis * root.AssemblyMass * math.max(0, workspace.Gravity - Places.List.Station.pull)
	elseif push then
		local middle = push.Attachment0
		push:Destroy()
		push = nil
		if middle then
			middle:Destroy()
		end
	end
end

-- -------------------------------------------------------------------------------------------------------------

local function enter(map: Instance)
	if map.Name ~= "ContractMap" then
		return
	end
	table.clear(rooms)
	changed(map, "Offer", function()
		if map:GetAttribute("Offer") then
			Sfx.play("OfferChime", 0.7)
		end
	end)
	changed(map, "Jams", function()
		local at = map:GetAttribute("Jam") :: Vector3?
		if at then
			Sfx.at(at, "GateBonk", 1, 150)
			Fx.Chips(at + Vector3.yAxis * 4, Vector3.yAxis)
			Fx.Step(at, 0.8)
		end
	end)
	local function room(home: Instance)
		if map:GetAttribute("Place") ~= "Station" or not home:IsA("Folder") then
			return
		end
		local floor = home:WaitForChild("Floor", 10)
		if floor and floor:IsA("BasePart") and home.Parent == map then
			local new: Room = { floor = floor, things = {}, high = 0 }
			rooms[home] = new
			changed(home, "Gravity", function()
				turn(home, new)
			end)
			turn(home, new)
		end
	end
	for _, home in map:GetChildren() do
		task.spawn(room, home)
	end
	map.ChildAdded:Connect(room)
end

local function leave(map: Instance)
	if map.Name == "ContractMap" then
		for _, room in rooms do
			if room.air then
				room.air:Destroy()
			end
		end
		table.clear(rooms)
	end
end

function PlaceController.Start()
	player:GetAttributeChangedSignal("Hidden"):Connect(hide)
	player:GetAttributeChangedSignal("Passage"):Connect(passage)
	UserInputService.JumpRequest:Connect(function()
		if player:GetAttribute("Hidden") then
			getOut()
		end
	end)
	for tag, act in { PlaceGadget = gadget, PlaceGate = drop } :: { [string]: (Instance) -> () } do
		CollectionService:GetInstanceAddedSignal(tag):Connect(act)
		for _, item in CollectionService:GetTagged(tag) do
			task.spawn(act, item)
		end
	end
	CollectionService:GetInstanceRemovedSignal("PlaceGate"):Connect(lift)
	workspace.ChildAdded:Connect(function(map)
		task.defer(enter, map)
	end)
	workspace.ChildRemoved:Connect(leave)
	local now = workspace:FindFirstChild("ContractMap")
	if now then
		enter(now)
	end
	RunService.PreSimulation:Connect(drift)
end

return PlaceController
