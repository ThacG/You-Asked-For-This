--!strict
-- What the sea floor looks like on this screen: the six bubbles of air, the columns over the vents, the drifting bubbles of the currents,
-- the turtle, the whale and the pearl in the clam. It moves only your own body: with the current as the server says in your attribute
-- Stream, and slowly downwards. DeepActs decides everything that counts, the numbers are in shared/Deep. Reduced effects: nothing blinks.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Deep = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Deep"))
local Drift = require(Client:WaitForChild("Drift"))
local Kit = require(Client:WaitForChild("Kit"))
local Props = require(Client:WaitForChild("Props"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))

local NEAR = 140 -- studs. nothing further away is moved
local HINGE = CFrame.new(0, 3, 4) -- where the shell of the clam turns, from its foot. Its mouth looks along -Z
local BUBBLE = Color3.fromHex("9ADCFF") -- blue is information
local PER_VENT, PER_LANE = 6, 24
local SHOULDER = 2.2 -- studs from the middle of the turtle to where a flipper begins
local PARTS = { SeaTurtle = { "FlipperL", "FlipperR" } } :: { [string]: { string } } -- models that belong to another one and move

local DeepController = {}

local player = Players.LocalPlayer
local map: Instance?
local made: { Instance } = {}
local vents: { { at: Vector3, bubbles: { Part } } } = {}
local lanes: { { from: Vector3, to: Vector3, bubbles: { Part } } } = {}
local turtles: { [Player]: { { part: BasePart, at: CFrame } } } = {}
local pearls: { [BasePart]: Part } = {}
local lids: { [BasePart]: { part: BasePart, foot: CFrame, centre: CFrame, up: number } } = {} -- the upper shells, once the clam has its model
local whale: { { part: BasePart, at: CFrame } }? = nil
local sung = 0
local meter: { gui: ScreenGui, word: TextLabel, rounds: { Frame } }?
local wasLow = false

local function bubble(size: number, color: Color3?): Part
	local part = Props.plain(Vector3.one * size, color or BUBBLE, Enum.PartType.Ball)
	part.Transparency, part.Parent = 0.55, workspace
	table.insert(made, part)
	return part
end

local function hang()
	local gui = Kit.gui("RunAir", 3)
	local base = Ui.make("Frame", { Name = "Air", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.63, 0), Size = UDim2.fromOffset(168, 54), BackgroundTransparency = 1 }, gui)
	Kit.fit(gui, base)
	local plate = Kit.box(base, 0, 0, 168, 54, Kit.WELL, 8)
	local word = Kit.text(plate, "AIR", 10, 3, 148, 22, 18, Kit.IVORY)
	local rounds = {}
	for i = 1, Deep.Bubbles do
		local round = Kit.box(plate, 10 + (i - 1) * 25, 28, 20, 20, BUBBLE, 10)
		Ui.make("UIStroke", { Color = Kit.IVORY, Thickness = 2 }, round)
		rounds[i] = round
	end
	return { gui = gui, word = word, rounds = rounds }
end

local function breathe()
	local air = player:GetAttribute("Air") :: number?
	if not map or not air then
		if meter then
			meter.gui.Enabled = false
		end
		wasLow = false
		return
	end
	local now = meter or hang()
	meter = now
	now.gui.Enabled = true
	local full, low = Deep.bubbles(air), air <= Deep.Low
	local blink = low and not Ui.calm() and os.clock() % 0.8 < 0.4
	for i, round in now.rounds do -- full and empty differ in shape of fill, not only in colour
		round.BackgroundTransparency = if i <= full then (if blink then 0.55 else 0) else 0.92
	end
	now.word.Text = if player:GetAttribute("Turtle") then "TURTLE RIDE" elseif low then "AIR LOW" else "AIR"
	now.word.TextColor3 = if low then Kit.YELLOW else Kit.IVORY
	if low and not wasLow then
		Sfx.play("OrbHum", 0.25, 1.8) -- soft, until it has a sound of its own
	end
	wasLow = low
end

local function read()
	local folder = map :: Instance
	for i = #vents + 1, (folder:GetAttribute("Vents") :: number?) or 0 do
		local at = folder:GetAttribute(`Vent{i}`) :: Vector3?
		if not at then
			break
		end
		local list = {}
		for k = 1, PER_VENT do
			list[k] = bubble(0.6 + k % 3 * 0.4)
		end
		vents[i] = { at = at, bubbles = list }
	end
	for i = #lanes + 1, 2 do
		local from, to = folder:GetAttribute(`Lane{i}From`) :: Vector3?, folder:GetAttribute(`Lane{i}To`) :: Vector3?
		if not from or not to then
			break
		end
		local list = {}
		for k = 1, PER_LANE do
			list[k] = bubble(0.5 + k % 3 * 0.25)
		end
		lanes[i] = { from = from, to = to, bubbles = list }
	end
end

local function water(eye: Vector3, time: number)
	for i, vent in vents do
		local up = Deep.blow(time, i) ~= nil and (vent.at - eye).Magnitude < NEAR
		for k, part in vent.bubbles do
			local high = (time * 9 + k * 2.3) % 14
			part.Transparency = if up then 0.35 else 1
			part.CFrame = CFrame.new(vent.at + Vector3.new(math.sin(k * 2.4 + time) * 0.8, high, math.cos(k * 1.7 + time) * 0.8))
		end
	end
	local way, warns = Deep.way(time), Deep.warns(time)
	for _, lane in lanes do
		local along = lane.to - lane.from
		local long = along.Magnitude
		local across = along:Cross(Vector3.yAxis).Unit
		for k, part in lane.bubbles do
			local share = (k / PER_LANE + way * time * Deep.Push / long) % 1
			local at = lane.from + along * share + across * ((k * 37 % 11) - 5) + Vector3.yAxis * ((k * 13 % 5) - 1)
			part.CFrame = CFrame.new(at)
			part.Color = if warns then Kit.YELLOW else BUBBLE
			-- About to turn: every other one goes, so it is seen without colour as well.
			part.Transparency = if (at - eye).Magnitude > NEAR or (warns and k % 2 == 0) then 1 else 0.55
		end
	end
end

local function piece(list: { { part: BasePart, at: CFrame } }, size: Vector3, at: CFrame, color: string, shape: Enum.PartType?)
	local part = Props.plain(size, Color3.fromHex(color), shape)
	part.Parent = workspace
	table.insert(list, { part = part, at = at })
end

-- The model, or a stand-in of a few parts.
local function creature(name: string, stand: (list: { { part: BasePart, at: CFrame } }) -> ()): { { part: BasePart, at: CFrame } }
	if Props.has(name) then
		local pieces = Props.make(name, 1, BUBBLE).pieces
		for _, more in PARTS[name] or {} do
			table.move(Props.make(more, 1, BUBBLE).pieces, 1, 1, #pieces + 1, pieces)
		end
		return pieces
	end
	local list = {}
	stand(list)
	return list
end

-- flap: how far its flippers are up. They turn at the shoulder, where they meet the shell.
local function put(list: { { part: BasePart, at: CFrame } }, at: CFrame, flap: number?)
	for _, one in list do
		local side = if flap and string.match(one.part.Name, "^Flipper") then math.sign(one.at.X) else 0
		local shoulder = CFrame.new(side * SHOULDER, one.at.Y, one.at.Z)
		one.part.CFrame = if side == 0 then at * one.at else at * shoulder * CFrame.Angles(0, 0, side * (flap :: number)) * shoulder:Inverse() * one.at
	end
end

local function destroy(list: { { part: BasePart, at: CFrame } })
	for _, one in list do
		one.part:Destroy()
	end
end

local function turtle(list: { { part: BasePart, at: CFrame } })
	piece(list, Vector3.new(5, 2.2, 6), CFrame.identity, "4E9A6A")
	piece(list, Vector3.one * 2, CFrame.new(0, 0.3, -4), "8CC08A", Enum.PartType.Ball)
	for _, side in { -1, 1 } do
		for _, z in { -1.8, 2.2 } do
			piece(list, Vector3.new(3, 0.5, 1.6), CFrame.new(side * 3.4, -0.4, z) * CFrame.Angles(0, side * 0.5, 0), "8CC08A")
		end
	end
end

local function blue(list: { { part: BasePart, at: CFrame } })
	piece(list, Vector3.new(14, 12, 34), CFrame.identity, "4A6A8A")
	piece(list, Vector3.new(10, 8, 14), CFrame.new(0, -1, 23), "4A6A8A")
	piece(list, Vector3.new(16, 2, 9), CFrame.new(0, 0, 33), "3E5A78")
	for _, side in { -1, 1 } do
		piece(list, Vector3.new(12, 1.5, 6), CFrame.new(side * 11, -5, -6) * CFrame.Angles(0, side * 0.4, side * -0.3), "3E5A78")
		piece(list, Vector3.one * 1.6, CFrame.new(side * 7.2, 0, -12), "101820", Enum.PartType.Ball)
	end
end

local function creatures(time: number)
	for _, who in Players:GetPlayers() do
		local root = who.Character and who.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local rides = map ~= nil and root ~= nil and who:GetAttribute("Turtle") ~= nil
		if rides and root then
			turtles[who] = turtles[who] or creature("SeaTurtle", turtle)
			put(turtles[who], root.CFrame * CFrame.new(0, -3.6, 0), math.sin(time * 3) * 0.35)
		elseif turtles[who] then
			destroy(turtles[who])
			turtles[who] = nil
		end
	end
	for who, list in turtles do -- of somebody who left the game in the middle of a ride
		if not who.Parent then
			destroy(list)
			turtles[who] = nil
		end
	end
	local folder = map
	local song = folder and folder:GetAttribute("Song") :: number?
	local at = folder and folder:GetAttribute("SongAt") :: Vector3?
	if song and at and time - song < 14 then
		if sung ~= song then
			sung = song
			Sfx.play("OrbHum", 0.5, 0.45) -- its song, until it has one of its own
		end
		whale = whale or creature("FindWhale", blue)
		local share = (time - song) / 14
		put(whale :: any, CFrame.new(at + Vector3.new((share - 0.5) * 220, 62 + math.sin(time) * 2, 0)) * CFrame.Angles(0, math.pi / 2, 0))
	elseif whale then
		destroy(whale)
		whale = nil
	end
	for part, pearl in pearls do
		local what = Deep.clam(time)
		pearl.Transparency = if part:GetAttribute("Gone") or what == "Shut" or not part.Parent then 1 else 0
		-- Smaller and red as it shuts.
		pearl.Size = Vector3.one * (if what == "Pearl" then 2 else 1.2)
		pearl.Color = if what == "Pearl" then Color3.fromHex("FFF4D0") else Color3.fromHex("FF7060")
		pearl.CFrame = CFrame.new(part.Position + Vector3.yAxis * 3.2)
		local lid = lids[part]
		if lid then
			local up = lid.up + ((if what == "Shut" then 0 else 0.75) - lid.up) * 0.12
			if math.abs(up - lid.up) > 0.0005 then
				lid.up = up
				lid.part.CFrame = lid.foot * HINGE * CFrame.Angles(up, 0, 0) * HINGE:Inverse() * lid.centre
			end
		end
	end
end

local function find(item: Instance)
	if map and item:IsA("BasePart") and item:GetAttribute("Find") == "BigPearl" and item:IsDescendantOf(workspace) and not pearls[item] then
		local pearl = bubble(2, Color3.fromHex("FFF4D0"))
		pearl.Material = Enum.Material.Neon
		pearls[item] = pearl
		for _, near in workspace:GetPartBoundsInRadius(item.Position, 14) do
			local centre = near:GetAttribute("Centre") :: Vector3?
			if near.Name == "Lid" and centre then
				lids[item] = { part = near, foot = near.CFrame * CFrame.new(-centre), centre = CFrame.new(centre), up = 0 }
			end
		end
	end
end

-- Before physics: the water carries you, and you come down slowly.
local function move(dt: number)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not map or not humanoid or not root or root.Anchored then
		return
	end
	local stream = player:GetAttribute("Stream") :: Vector3?
	if stream then
		Drift.push(root, stream, dt)
	end
	local velocity = root.AssemblyLinearVelocity
	if velocity.Y < -Deep.Fall then
		root.AssemblyLinearVelocity = Vector3.new(velocity.X, -Deep.Fall, velocity.Z)
	end
end

local function leave()
	map = nil
	for _, item in made do
		item:Destroy()
	end
	for _, list in turtles do
		destroy(list)
	end
	if whale then
		destroy(whale)
		whale = nil
	end
	table.clear(made)
	table.clear(vents)
	table.clear(lanes)
	table.clear(turtles)
	table.clear(pearls)
	table.clear(lids)
	if meter then
		meter.gui.Enabled = false
	end
end

local function enter(new: Instance)
	if new.Name ~= "ContractMap" or new == map then
		return
	end
	leave()
	task.wait(1) -- its parts and attributes arrive after it
	if new.Parent ~= workspace or new:GetAttribute("Place") ~= "Underwater" then
		return
	end
	map = new
	for _, item in CollectionService:GetTagged("Find") do
		find(item)
	end
end

local function frame()
	if not map then
		return
	end
	local time, eye = workspace:GetServerTimeNow(), workspace.CurrentCamera.CFrame.Position
	read()
	water(eye, time)
	creatures(time)
	breathe()
end

function DeepController.Start()
	workspace.ChildAdded:Connect(enter)
	workspace.ChildRemoved:Connect(function(old)
		if old == map then
			leave()
		end
	end)
	CollectionService:GetInstanceAddedSignal("Find"):Connect(find)
	local now = workspace:FindFirstChild("ContractMap")
	if now then
		task.spawn(enter, now)
	end
	RunService.PreRender:Connect(frame)
	RunService.PreSimulation:Connect(move)
end

return DeepController
