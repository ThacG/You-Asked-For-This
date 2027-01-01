--!strict
-- The farm on this screen: the tractor glides between what the server says, corn shakes where something walks through it, far fields are
-- drawn as plain blocks, the wind pump turns, and the crop circle hums and lifts you. FarmActs decides everything that counts. The only
-- thing sent from here is where the driver steers.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Finds = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Finds"))
local Furniture = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Furniture"))
local Fx = require(Client:WaitForChild("Fx"))
local Obey = require(Client:WaitForChild("Obey"))
local Sfx = require(Client:WaitForChild("Sfx"))
local State = require(Client:WaitForChild("State"))
local Tractor = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Tractor"))
local Ui = require(Client:WaitForChild("Ui"))

local FarmController = {}

local me = Players.LocalPlayer
local FLAT = Vector3.new(1, 0, 1)
local GLIDE = 11 -- how quickly the drawing follows the server
local SEND = 1 / 15 -- seconds between two messages of the driver
local SHAKE = { near = 7, walk = 0.055, run = 0.11, calm = 0.5, fades = 0.7, slow = 1.5, fast = 18 } -- running shakes it twice as far
local FIELD = { near = 150, touch = 80, slack = 12, high = 8.2, every = 0.25 } -- from here on a block is drawn plainly
local FAR = "CornFar"
local CORN = Color3.fromHex("A8913E") -- what the block looks like from far away: green leaves under gold

-- Tractor ---------------------------------------------------------------------------------------------------------

type Wheel = { part: BasePart, centre: Vector3, at: CFrame, round: number, way: number }
type Piece = { part: BasePart, centre: Vector3, trailer: boolean }
type Rig = {
	model: Model, body: BasePart, bed: BasePart, art: Folder, pieces: { Piece }, wheels: { Wheel }, seats: { BasePart }, at: CFrame, behind: CFrame,
	rolled: number, puffAt: number, soundAt: number, links: { RBXScriptConnection },
}
local rig: Rig?
local steer: UnreliableRemoteEvent?
local controls: any
local sentAt = 0

local function copies(name: string, home: Instance, act: (BasePart, Vector3) -> ())
	local set = ReplicatedStorage:FindFirstChild("FarmPieces")
	for _, ready in if set then set:GetChildren() else {} do
		if ready.Name == name and ready:IsA("BasePart") then
			local part = ready:Clone()
			part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
			part.Parent = home
			act(part, (ready:GetAttribute("Centre") or Vector3.zero) :: Vector3)
		end
	end
end

local function words(one: Rig) -- the prompts say what they would do for you
	local can, rides = me:GetAttribute("FuelCan") == true, me:GetAttribute("Ride") ~= nil
	local fuel, driven = one.model:GetAttribute("Fuel") or 0, one.model:GetAttribute("Driver") ~= nil
	for _, on in { one.body, one.bed } do
		local prompt = on:FindFirstChildOfClass("ProximityPrompt")
		if prompt then
			prompt.Enabled = not rides or (can and fuel <= Tractor.Room)
			prompt.ActionText = if can and fuel <= Tractor.Room then "Fill it up" elseif on == one.bed or driven then "Hop on" else "Drive"
			prompt.ObjectText = if on == one.bed then "Trailer" else `Tractor, {fuel} s of fuel`
		end
	end
end

local function drop()
	local one = rig
	rig = nil
	if one then
		for _, link in one.links do
			link:Disconnect()
		end
		one.art:Destroy()
	end
end

local function meet(model: Instance)
	local body, bed = model:WaitForChild("Body", 10) :: BasePart?, model:WaitForChild("Bed", 10) :: BasePart?
	if not body or not bed or not model:IsA("Model") or not model:IsDescendantOf(workspace) then
		return
	end
	drop()
	local art = Instance.new("Folder")
	art.Name = "TractorArt"
	local low = CFrame.new(0, -3, 0) -- both parts hang this far above the ground, see FarmActs
	local new: Rig = { model = model, body = body, bed = bed, art = art, pieces = {}, wheels = {}, seats = {}, at = body.CFrame * low, behind = bed.CFrame * low, rolled = 0, puffAt = 0, soundAt = 0, links = {} }
	for name, trailer in { FarmTractor = false, FarmTrailer = true } do
		copies(name, art, function(part, centre)
			table.insert(new.pieces, { part = part, centre = centre, trailer = trailer })
		end)
	end
	for _, one in Furniture.List.FarmTractor.moving or {} :: { any } do
		copies(one[1], art, function(part, centre)
			table.insert(new.wheels, { part = part, centre = centre, at = CFrame.new(one[2], one[3], one[4]) * CFrame.Angles(0, math.rad(one[5]), 0), round = one[3], way = if one[5] == 180 then -1 else 1 })
		end)
	end
	for i = 1, #Tractor.Seats do
		new.seats[i] = model:WaitForChild(`Seat{i}`, 10) :: BasePart
	end
	art.Parent = workspace
	rig = new
	local function on(name: string, act: () -> ())
		table.insert(new.links, model:GetAttributeChangedSignal(name):Connect(act))
	end
	local function refresh()
		words(new)
	end
	on("Fuel", refresh)
	on("Driver", function()
		refresh()
		if model:GetAttribute("Driver") then
			Sfx.at(new.at.Position, "TaxiHorn", 0.7, 170, 0.6)
		end
	end)
	on("Thuds", function()
		local nose = new.at * CFrame.new(0, 3, Tractor.Long)
		Sfx.at(nose.Position, "CarBump", 0.7, 120, 0.8)
		Fx.Chips(nose.Position, Vector3.yAxis)
	end)
	on("Glugs", function()
		Sfx.at(new.at.Position, "SlimeBlorp", 0.6, 60, 0.8)
	end)
	table.insert(new.links, me:GetAttributeChangedSignal("FuelCan"):Connect(refresh))
	table.insert(new.links, me:GetAttributeChangedSignal("Ride"):Connect(refresh))
	refresh()
end

local function wish(): number -- thumbstick, stick or keys, to the left and to the right
	if not controls then
		local scripts = me:FindFirstChild("PlayerScripts")
		local module = scripts and scripts:FindFirstChild("PlayerModule")
		if module then
			local ok, found = pcall(function()
				return (require :: any)(module):GetControls()
			end)
			controls = if ok then found else nil
		end
	end
	return if controls then (controls:GetMoveVector() :: Vector3).X else 0
end

local function drive(dt: number)
	local one = rig
	if not one then
		return
	elseif not one.body.Parent then
		drop()
		return
	end
	local low, share = CFrame.new(0, -3, 0), 1 - math.exp(-GLIDE * dt)
	local goal, behind = one.body.CFrame * low, one.bed.CFrame * low
	local before = one.at.Position
	if (goal.Position - before).Magnitude > 30 then
		one.at, one.behind = goal, behind
	else
		one.at, one.behind = one.at:Lerp(goal, share), one.behind:Lerp(behind, share)
	end
	local far = (one.at.Position - before):Dot(one.at.LookVector) * -1 -- it looks along +Z
	one.rolled += far
	local state, now = one.model:GetAttribute("State"), os.clock()
	local runs = state == "Drive" or state == "Back" or state == "Brake" or state == "Bump"
	local shiver = if runs and not Ui.calm() then CFrame.new(0, math.abs(math.sin(now * 26)) * 0.06, 0) else CFrame.identity
	for _, piece in one.pieces do
		piece.part.CFrame = (if piece.trailer then one.behind else one.at) * shiver * CFrame.new(piece.centre)
	end
	for _, wheel in one.wheels do
		wheel.part.CFrame = one.at * wheel.at * CFrame.Angles(wheel.way * one.rolled / wheel.round, 0, 0) * CFrame.new(wheel.centre)
	end
	for i, seat in one.seats do -- so that whoever sits there glides along with it
		local spot = Tractor.Seats[i]
		seat.CFrame = (if i == 1 then one.at else one.behind) * CFrame.new(spot[1], spot[2], spot[3]) * CFrame.Angles(0, math.pi, 0)
	end
	if runs then
		local rough = ((one.model:GetAttribute("Fuel") or 0) :: number) < 8 -- it coughs before it stops
		if now > one.soundAt then
			one.soundAt = now + (if rough then 1.3 else 0.85)
			Sfx.at(one.at.Position + Vector3.yAxis * 4, "CarPass", 0.5, 190, if state == "Drive" then 0.55 else 0.42)
		end
		if now > one.puffAt then
			one.puffAt = now + (if Ui.calm() or not Obey.look().extras then 0.6 else 0.22)
			Fx.Step((one.at * CFrame.new(0, 0.3, -Tractor.Long)).Position, if rough then 0.6 else 0.3)
		end
	end
	if me:GetAttribute("Ride") == "Drive" and now - sentAt > SEND and steer then
		sentAt = now
		steer:FireServer(wish())
	end
end

-- Corn ------------------------------------------------------------------------------------------------------------

type Row = { folder: Instance, at: Vector3, parts: { { part: BasePart, home: CFrame } }, shake: number, soundAt: number, plain: { BasePart }, box: Part?, far: boolean, stirred: boolean }
local rows: { [Instance]: Row } = {}
local creatures: { [Instance]: boolean } = {}
local paces: { [Instance]: { at: Vector3, speed: number } } = {}
local checkAt = 0

local function forget(folder: Instance)
	local row = rows[folder]
	rows[folder] = nil
	if row and row.box then
		row.box:Destroy()
	end
end

local function hide(row: Row, far: boolean)
	row.far = far
	for _, item in row.parts do
		item.part.LocalTransparencyModifier = if far then 1 else 0
	end
	for _, part in row.plain do
		part.LocalTransparencyModifier = if far then 0 else 1
	end
	local box = row.box
	if far and not box and #row.plain == 0 then
		box = Instance.new("Part")
		local new = box :: Part
		new.Name, new.Size, new.Color, new.Material = "FarCorn", Vector3.new(9.8, FIELD.high, 9.8), CORN, Enum.Material.Grass
		new.Anchored, new.CanCollide, new.CanTouch, new.CanQuery, new.CastShadow = true, false, false, false, false
		new.CFrame = CFrame.new(row.at + Vector3.yAxis * (FIELD.high / 2 - 0.4))
		row.box = new
	end
	if box then
		box.Parent = if far then workspace else nil
	end
end

local function sow(folder: Instance)
	local at = folder:GetAttribute("At") :: Vector3?
	if not at or rows[folder] or not folder:IsDescendantOf(workspace) then
		return
	end
	local row: Row = { folder = folder, at = at, parts = {}, shake = 0, soundAt = 0, plain = {}, far = false, stirred = false }
	rows[folder] = row
	local function add(item: Instance)
		if item:IsA("BasePart") and item.Name == FAR then
			table.insert(row.plain, item)
			item.LocalTransparencyModifier = if row.far then 0 else 1
		elseif item:IsA("BasePart") then
			table.insert(row.parts, { part = item, home = item.CFrame })
			item.LocalTransparencyModifier = if row.far then 1 else 0
		end
	end
	folder.ChildAdded:Connect(add)
	folder.ChildRemoved:Connect(function(item)
		local plain = table.find(row.plain, item :: any)
		if plain then
			table.remove(row.plain, plain)
		end
		for i = #row.parts, 1, -1 do
			if row.parts[i].part == item then
				table.remove(row.parts, i)
			end
		end
	end)
	for _, item in folder:GetChildren() do
		add(item)
	end
	folder:GetAttributeChangedSignal("Flat"):Connect(function()
		row.shake, row.stirred = 0, false
		hide(row, false)
		if (workspace.CurrentCamera.CFrame.Position - at).Magnitude < 140 then
			Sfx.at(at, "SmashWood", 0.35, 90, 1.5)
			Fx.Step(at, 0.9)
		end
	end)
end

-- Near ones are plants, far ones are only cones, or a box while the model is missing. Both hide the same.
local function sort()
	local eye = workspace.CurrentCamera.CFrame.Position
	local limit = if UserInputService.PreferredInput == Enum.PreferredInput.Touch or not Obey.look().extras then FIELD.touch else FIELD.near
	for _, row in rows do
		local away = ((row.at - eye) * FLAT).Magnitude
		local far = not row.folder:GetAttribute("Flat") and not row.folder:GetAttribute("Kelp") and away > (if row.far then limit - FIELD.slack else limit)
		if far ~= row.far then
			hide(row, far)
		end
	end
end

-- Everything on this screen that walks, and how fast.
local function walkers(dt: number): { { at: Vector3, speed: number } }
	local list = {}
	local function add(of: Instance, part: BasePart?)
		if not part then
			return
		end
		local was = paces[of]
		if not was then
			was = { at = part.Position, speed = 0 }
			paces[of] = was
		end
		local speed = ((part.Position - was.at) * FLAT).Magnitude / math.max(dt, 1 / 240)
		was.speed += (math.min(speed, 40) - was.speed) * math.min(1, dt * 8)
		was.at = part.Position
		if was.speed > SHAKE.slow then
			table.insert(list, { at = part.Position, speed = was.speed })
		end
	end
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character and not player:GetAttribute("Ride") then
			add(character, character.PrimaryPart)
		end
	end
	for model in creatures do
		add(model, model:FindFirstChild("Body") :: BasePart?)
	end
	return list
end

local function sway(dt: number)
	if next(rows) == nil then
		return
	end
	local now, list = os.clock(), walkers(dt)
	if now > checkAt then
		checkAt = now + FIELD.every
		sort()
	end
	local eye, soft = workspace.CurrentCamera.CFrame.Position, if Ui.calm() then SHAKE.calm else 1
	for _, row in rows do
		if row.far or row.folder:GetAttribute("Flat") then
			continue
		end
		local want = 0
		for _, one in list do
			local dx, dz = one.at.X - row.at.X, one.at.Z - row.at.Z
			if dx * dx + dz * dz < SHAKE.near ^ 2 then
				want = math.max(want, if one.speed > SHAKE.fast then SHAKE.run else SHAKE.walk)
			end
		end
		row.shake = if want > 0 then math.max(want, row.shake - dt * SHAKE.run / SHAKE.fades) else math.max(0, row.shake - dt * SHAKE.run / SHAKE.fades)
		if row.shake > 0 then
			row.stirred = true
			local lean = row.shake * soft
			local pivot = CFrame.new(row.at)
			local tilt = pivot * CFrame.Angles(math.sin(now * 13 + row.at.X) * lean, 0, math.sin(now * 11 + row.at.Z) * lean) * pivot:Inverse()
			for _, item in row.parts do
				item.part.CFrame = tilt * item.home
			end
			if want > 0 and now > row.soundAt and (eye - row.at).Magnitude < 60 then
				row.soundAt = now + (if want == SHAKE.run then 0.45 else 0.8)
				Sfx.at(row.at + Vector3.yAxis * 3, "SandDig", if want == SHAKE.run then 0.3 else 0.16, if want == SHAKE.run then 60 else 32, 1.9)
			end
		elseif row.stirred then
			row.stirred = false
			for _, item in row.parts do
				item.part.CFrame = item.home
			end
		end
	end
end

-- Wind pump and crop circle ---------------------------------------------------------------------------------------

local fans: { { part: BasePart, at: CFrame, centre: Vector3 } } = {}
local circle: BasePart?
local humAt = 0

local function lift(dt: number)
	local spot = circle
	if not spot or not spot.Parent then
		return
	end
	local row, now = Finds.Acts.Lift, os.clock()
	if now > humAt then
		humAt = now + 4
		Sfx.at(spot.Position + Vector3.yAxis * 4, "OrbHum", 0.4, 70, 0.6)
	end
	local character = me.Character
	local root, humanoid = character and character.PrimaryPart, character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 or humanoid.Sit or root.Anchored or ((root.Position - spot.Position) * FLAT).Magnitude > row.wide or State.get("Phase") ~= "Contract" then
		return
	end
	-- Up for a few seconds, down for a few, so that nobody stays out of reach for good.
	local breath = math.clamp(math.sin(workspace:GetServerTimeNow() * 0.6) * 1.6, -1, 1) * 0.5 + 0.5
	local feet = root.Position.Y - root.Size.Y / 2 - humanoid.HipHeight - spot.Position.Y
	local up = math.clamp((row.high * breath - feet) * 1.4, -5, 5)
	if breath > 0.08 then
		local v = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(v.X, v.Y + (up - v.Y) * math.min(1, dt * 7), v.Z)
	end
end

local function found(item: Instance)
	if item:IsA("BasePart") and item:GetAttribute("Find") == "CropCircle" and item:IsDescendantOf(workspace) then
		circle = item
	end
end

local function spot(item: Instance)
	if item.Name == "Fan" and item:IsA("BasePart") and item:GetAttribute("Centre") then
		local centre = item:GetAttribute("Centre") :: Vector3
		table.insert(fans, { part = item, at = item.CFrame * CFrame.new(-centre), centre = centre })
	end
end

local function enter(map: Instance)
	if map.Name ~= "ContractMap" or (map:GetAttribute("Place") ~= "Farm" and map:GetAttribute("Place") ~= "Underwater") then -- the kelp sways like corn
		return
	end
	local function look(item: Instance)
		if item:IsA("Model") and item:GetAttribute("Creature") then
			creatures[item] = true
		end
	end
	map.ChildAdded:Connect(look)
	map.ChildRemoved:Connect(function(item)
		creatures[item], paces[item] = nil, nil
	end)
	map.DescendantAdded:Connect(spot)
	for _, item in map:GetChildren() do
		look(item)
	end
	for _, item in map:GetDescendants() do
		spot(item)
	end
end

local function leave(map: Instance)
	if map.Name ~= "ContractMap" then
		return
	end
	drop()
	for folder in table.clone(rows) do
		forget(folder)
	end
	table.clear(creatures)
	table.clear(paces)
	table.clear(fans)
	circle = nil
end

local function tagged(tag: string, come: (Instance) -> (), go: ((Instance) -> ())?)
	CollectionService:GetInstanceAddedSignal(tag):Connect(come)
	if go then
		CollectionService:GetInstanceRemovedSignal(tag):Connect(go)
	end
	for _, item in CollectionService:GetTagged(tag) do
		task.spawn(come, item)
	end
end

function FarmController.Start()
	task.spawn(function()
		steer = ReplicatedStorage:WaitForChild("RunState"):WaitForChild("Steer") :: UnreliableRemoteEvent
	end)
	workspace.ChildAdded:Connect(enter)
	workspace.ChildRemoved:Connect(leave)
	local now = workspace:FindFirstChild("ContractMap")
	if now then
		enter(now)
	end
	tagged("FarmTractor", meet, function(model)
		if rig and rig.model == model then
			drop()
		end
	end)
	tagged("CornRow", sow, forget)
	tagged("Find", found)
	UserInputService.JumpRequest:Connect(function() -- works on a keyboard, a controller and a phone
		local ride = me:GetAttribute("Ride")
		if (ride == "Drive" or ride == "Trailer" or ride == "RoverDrive" or ride == "RoverSeat") and steer then -- a slide or the duck has its own way off
			steer:FireServer("Off")
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		if player.Character then
			paces[player.Character] = nil
		end
	end)
	RunService.PreRender:Connect(function(dt)
		drive(dt)
		sway(dt)
		local turn = os.clock() * (if Ui.calm() then 0.5 else 1.4)
		for i = #fans, 1, -1 do
			local fan = fans[i]
			if fan.part.Parent then
				fan.part.CFrame = fan.at * CFrame.Angles(0, 0, turn) * CFrame.new(fan.centre)
			else
				table.remove(fans, i)
			end
		end
	end)
	RunService.PreSimulation:Connect(lift)
end

return FarmController
