--!strict
-- Shows the decorations from the shop: on the sill and on the wall of the capsule, and mugs in the hands of people in the lobby. Everybody sees
-- them, nobody bumps into them. Where they stand and how they move is in Decor. Without the models nothing happens.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Common = ReplicatedStorage:WaitForChild("Common")
local Decor = require(Common:WaitForChild("Decor"))

local DecorShow = {}

local FLOOR = CFrame.new(0, 20, 0) -- the middle of the floor of the capsule, as in CapsuleService
local REACH = 45 -- further away nothing moves
local GLASS, WAX = Color3.fromHex("E2501C"), Color3.fromHex("FFC02E")

type Mover = { move: Decor.Move, parts: { { part: BasePart, at: CFrame, size: Vector3 } } }
export type Thing = { id: string, folder: Model, at: CFrame, movers: { Mover } }

local function copies(piece: string): { BasePart }
	local set, list = ReplicatedStorage:FindFirstChild("DecorPieces"), {}
	for _, part in if set then set:GetChildren() else {} do
		if part.Name == piece and part:IsA("BasePart") then
			local copy = part:Clone()
			copy.Anchored, copy.CanCollide, copy.CanTouch, copy.CanQuery = true, false, false, false
			table.insert(list, copy)
		end
	end
	return list
end

local function centre(part: BasePart): CFrame
	return CFrame.new(part:GetAttribute("Centre") or Vector3.zero)
end

-- The whole thing with its foot at a place, or nil while its model is missing.
function DecorShow.build(id: string, at: CFrame, parent: Instance): Thing?
	local row = Decor.List[id]
	local body = if row then copies(row.piece) else {}
	if #body == 0 then
		return nil
	end
	local folder = Instance.new("Model")
	folder.Name = "Decor" .. id
	for _, part in body do
		part.CFrame = at * centre(part)
		part.Parent = folder
		local surface = part:GetAttribute("Surface")
		if surface == "Glass" then -- glowing orange, and not real glass, which hides what shines behind it
			part.Material, part.Color, part.Transparency, part.CastShadow = Enum.Material.Neon, GLASS, 0.55, false
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = GLASS, 7, 0.8, false, part
		elseif type(surface) == "string" and string.sub(surface, 1, 5) == "Glow_" then
			part.Color = WAX
		end
	end
	local movers: { Mover } = {}
	for _, move in row.moves or {} do
		local mover: Mover = { move = move, parts = {} }
		for _ = 1, if move.kind == "Wax" then #Decor.Blobs else 1 do
			for _, part in copies(move.piece) do
				if move.kind == "Wax" then
					part.Color, part.CastShadow = WAX, false
				end
				part.CFrame = at * centre(part)
				part.Parent = folder
				table.insert(mover.parts, { part = part, at = centre(part), size = part.Size })
			end
		end
		table.insert(movers, mover)
	end
	folder.Parent = parent
	return { id = id, folder = folder, at = at, movers = movers }
end

function DecorShow.move(thing: Thing, t: number, calm: boolean)
	for _, mover in thing.movers do
		local move = mover.move
		local pivot = CFrame.new(unpack(move.at or { 0, 0, 0 }))
		local turn = CFrame.identity
		if move.kind == "Nod" then
			turn = pivot * CFrame.Angles(Decor.bobble(t, calm), 0, Decor.bobble(t + 0.25, calm) * 0.25) * pivot:Inverse()
		elseif move.kind == "Shake" then
			turn = pivot * CFrame.Angles(0, Decor.bobble(t, calm) * 2, Decor.bobble(t + 0.2, calm) * 0.3) * pivot:Inverse()
		elseif move.kind == "Swing" then
			turn = pivot * CFrame.Angles(0, 0, Decor.swing(t, calm)) * pivot:Inverse()
		elseif move.kind == "Bird" then
			turn = CFrame.new(0, 0, (Decor.bird(t, calm) - 1) * Decor.Inside)
		end
		for i, one in mover.parts do
			if move.kind == "Wax" then
				local x, y, z, size = Decor.wax(i, t, calm)
				one.part.Size = one.size * (size / math.max(one.size.Y, 0.01))
				one.part.CFrame = thing.at * CFrame.new(x, y, z)
			else
				one.part.CFrame = thing.at * turn * one.at
			end
		end
	end
end

-- The capsule ----------------------------------------------------------------------------------------------------------------------------
local function place(slot: string, id: string): CFrame
	local row = Decor.List[id]
	if slot == "Desk" then
		return FLOOR * CFrame.new(unpack(Decor.Desk))
	end
	return FLOOR * CFrame.new(Decor.Wall[1], Decor.Wall[2] - (row.low or 0), Decor.Wall[3] - (row.back or 0)) * CFrame.Angles(0, math.pi, 0)
end

-- The sign that hangs there otherwise keeps its board and loses its words.
local function sign(shown: boolean)
	local room = workspace:FindFirstChild("Capsule") and (workspace :: any).Capsule:FindFirstChild("Room")
	for _, part in if room then room:GetDescendants() else {} do
		if part.Name == "Poster" and part:IsA("BasePart") and FLOOR:PointToObjectSpace(part.Position).X < 0 then
			local words = part:FindFirstChildWhichIsA("SurfaceGui")
			if words then
				words.Enabled = shown
			end
		end
	end
end

local function capsule(calm: () -> boolean)
	local home: { [string]: Thing? }, wait = {}, 1
	RunService.Heartbeat:Connect(function(dt)
		wait += dt
		if wait >= 0.5 then
			wait = 0
			local office = ReplicatedStorage:FindFirstChild("Office")
			for _, slot in { "Desk", "Wall" } do
				local id = office and office:GetAttribute("Cabin" .. slot)
				local row = if type(id) == "string" then Decor.List[id] else nil
				local now = home[slot]
				if now and (not row or now.id ~= id) then
					now.folder:Destroy()
					home[slot] = nil
				end
				if row and row.spot == slot and not home[slot] then
					home[slot] = DecorShow.build(id, place(slot, id), workspace)
				end
				if slot == "Wall" and (now ~= nil) ~= (home[slot] ~= nil) then
					sign(home[slot] == nil)
				end
			end
		end
		local camera = workspace.CurrentCamera
		if not camera or (camera.CFrame.Position - FLOOR.Position).Magnitude > REACH then
			return
		end
		for _, thing in home do
			if thing and #thing.movers > 0 then
				DecorShow.move(thing, workspace:GetServerTimeNow() % 86400, calm()) -- the same moment for everybody
			end
		end
	end)
end

-- The lobby ------------------------------------------------------------------------------------------------------------------------------
-- The handle lies in the left hand, the cup stands in front of it and looks to the outside. The arm holds it up whatever the rest of the body
-- does: many ways to run keep the arms behind the back, where nobody would see it.
local ARM = { LeftShoulder = CFrame.Angles(0.45, 0, -0.1), LeftElbow = CFrame.Angles(1.25, 0, 0), LeftWrist = CFrame.identity } :: { [string]: CFrame }
local GRIP = CFrame.new(0, -0.15, 0) * CFrame.Angles(0, -math.pi / 2, 0) * CFrame.new(-0.52, -0.4, 0)
local LEVEL = CFrame.Angles(-1.7, 0, 0) -- the shoulder and the elbow together, so that nothing is spilled
local arms: { [Player]: { root: BasePart, chest: BasePart, joints: { any } } } = {}

local function carry(player: Player)
	local character = player.Character
	arms[player] = nil
	local old = character and character:FindFirstChild("Mug")
	if old and old:GetAttribute("Decor") then
		old:Destroy()
	end
	local hand = character and (character:FindFirstChild("LeftHand") or character:FindFirstChild("Left Arm")) :: BasePart?
	local id = player:GetAttribute("EquipMug")
	local row = if type(id) == "string" then Decor.List[id] else nil
	if not hand or not row or row.spot ~= "Hand" then
		return
	end
	local at = hand.CFrame * (if hand.Name == "LeftHand" then LEVEL else CFrame.new(0, -1, 0)) * GRIP
	local thing = DecorShow.build(id :: any, at, character :: Instance)
	if not thing then
		return
	end
	thing.folder.Name = "Mug"
	thing.folder:SetAttribute("Decor", true)
	for _, part in thing.folder:GetChildren() do
		if part:IsA("BasePart") then
			local weld = Instance.new("WeldConstraint")
			weld.Part0, weld.Part1, weld.Parent = hand, part, part
			part.Massless, part.Anchored = true, false
		end
	end
	local joints = {}
	for _, joint in (character :: Instance):GetDescendants() do
		if ARM[joint.Name] and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
			table.insert(joints, joint)
		end
	end
	local root, chest = (character :: Instance):FindFirstChild("HumanoidRootPart"), (character :: Instance):FindFirstChild("UpperTorso")
	if root and chest then
		arms[player] = { root = root :: BasePart, chest = chest :: BasePart, joints = joints }
	end
end

local function lobby()
	local function meet(player: Player)
		local function body(character: Model)
			if character:WaitForChild("LeftHand", 10) or character:FindFirstChild("Left Arm") then
				carry(player)
			end
		end
		player.CharacterAdded:Connect(body)
		player:GetAttributeChangedSignal("EquipMug"):Connect(function()
			carry(player)
		end)
		if player.Character then
			task.spawn(body, player.Character)
		end
	end
	Players.PlayerAdded:Connect(meet)
	Players.PlayerRemoving:Connect(function(player)
		arms[player] = nil
	end)
	RunService.Stepped:Connect(function() -- after the animations
		for _, arm in arms do
			local lean = arm.chest.CFrame.Rotation:Inverse() * arm.root.CFrame.Rotation -- some people stand and run bent forward
			for _, joint in arm.joints do
				joint.Transform = if joint.Name == "LeftShoulder" then lean * ARM.LeftShoulder else ARM[joint.Name]
			end
		end
	end)
	for _, player in Players:GetPlayers() do
		meet(player)
	end
end

function DecorShow.start(where: "Lobby" | "Run", how: { calm: () -> boolean })
	if where == "Run" then
		capsule(how.calm)
	else
		lobby()
	end
end

return DecorShow
