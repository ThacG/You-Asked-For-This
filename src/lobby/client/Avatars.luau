--!strict
-- The real avatar of a player as a paper sticker: their body from Roblox, standing still in a pose, with a white edge as if cut out with
-- scissors. It is built once for each player and pose. Until it is there, on low graphics and when Roblox does not answer, a picture from
-- Roblox stands in, and a paper doll where there is none.
local Players = game:GetService("Players")
local Client = script.Parent
local Kit = require(Client:WaitForChild("Kit"))
local Obey = require(Client:WaitForChild("Obey"))
local Ui = require(Client:WaitForChild("Ui"))

local Avatars = {}
local EDGE = 0.13 -- of the white edge, in studs
local FIELD = 12 -- a long lens, so the edge is as wide on the arms as on the head

-- How far a limb turns sideways, in degrees. Right and left are the player's own.
local POSES: { { [string]: number } } = {
	{ RightUpperArm = 128, RightLowerArm = 32, LeftUpperArm = -10 }, -- waves
	{ RightUpperArm = 38, RightLowerArm = -98, LeftUpperArm = -38, LeftLowerArm = 98 }, -- hands on the hips
	{ RightUpperArm = 12, LeftUpperArm = -128, LeftLowerArm = -32 },
	{ RightUpperArm = 62, RightLowerArm = 72, LeftUpperArm = -62, LeftLowerArm = -72 }, -- has no idea
}
local LIMBS = {
	{ part = "RightUpperArm", joint = "RightShoulderRigAttachment", moves = { "RightUpperArm", "RightLowerArm", "RightHand" } },
	{ part = "RightLowerArm", joint = "RightElbowRigAttachment", moves = { "RightLowerArm", "RightHand" } },
	{ part = "LeftUpperArm", joint = "LeftShoulderRigAttachment", moves = { "LeftUpperArm", "LeftLowerArm", "LeftHand" } },
	{ part = "LeftLowerArm", joint = "LeftElbowRigAttachment", moves = { "LeftLowerArm", "LeftHand" } },
}

-- From the middle outwards: what hangs on what, and at which point.
local JOINTS = {
	{ "HumanoidRootPart", "LowerTorso", "Root" }, { "LowerTorso", "UpperTorso", "Waist" }, { "UpperTorso", "Head", "Neck" },
	{ "UpperTorso", "RightUpperArm", "RightShoulder" }, { "RightUpperArm", "RightLowerArm", "RightElbow" }, { "RightLowerArm", "RightHand", "RightWrist" },
	{ "UpperTorso", "LeftUpperArm", "LeftShoulder" }, { "LeftUpperArm", "LeftLowerArm", "LeftElbow" }, { "LeftLowerArm", "LeftHand", "LeftWrist" },
	{ "LowerTorso", "RightUpperLeg", "RightHip" }, { "RightUpperLeg", "RightLowerLeg", "RightKnee" }, { "RightLowerLeg", "RightFoot", "RightAnkle" },
	{ "LowerTorso", "LeftUpperLeg", "LeftHip" }, { "LeftUpperLeg", "LeftLowerLeg", "LeftKnee" }, { "LeftLowerLeg", "LeftFoot", "LeftAnkle" },
}

local bodies: { [number]: Model | false } = {} -- false: Roblox did not answer, do not ask again soon
local waiting: { [number]: { () -> () } } = {}

-- Roblox hands a body over with its parts lying apart. Only the running world would pull them together, so it is done here.
local function assemble(body: Model)
	for _, joint in JOINTS do
		local on, part = body:FindFirstChild(joint[1]) :: BasePart?, body:FindFirstChild(joint[2]) :: BasePart?
		local name = `{joint[3]}RigAttachment`
		local a = on and on:FindFirstChild(name) :: Attachment?
		local b = part and part:FindFirstChild(name) :: Attachment?
		if on and part and a and b then
			part.CFrame = on.CFrame * a.CFrame * b.CFrame:Inverse()
		end
	end
end

-- A body without joints and scripts, standing in the middle of nothing.
local function build(id: number): Model?
	local player = Players:GetPlayerByUserId(id)
	local human = player and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local look = human and human:GetAppliedDescription() or (Players :: any):GetHumanoidDescriptionFromUserIdAsync(id)
	local body: Model = (Players :: any):CreateHumanoidModelFromDescriptionAsync(look, Enum.HumanoidRigType.R15)
	local root = body:FindFirstChild("HumanoidRootPart") :: BasePart
	body.PrimaryPart = root
	body:PivotTo(CFrame.new())
	for _, item in body:GetDescendants() do
		if item:IsA("BasePart") then
			item.Anchored = true
		end
	end
	assemble(body)
	for _, item in body:GetDescendants() do
		if item:IsA("Accessory") then -- outside the world nothing holds them, so they are put in place by hand
			local handle = item:FindFirstChild("Handle") :: BasePart?
			local weld = handle and handle:FindFirstChildWhichIsA("Weld")
			if handle and weld and weld.Part0 and weld.Part1 then
				local on = if weld.Part0 == handle then weld.Part1 else weld.Part0
				handle.CFrame = if weld.Part0 == handle then on.CFrame * weld.C1 * weld.C0:Inverse() else on.CFrame * weld.C0 * weld.C1:Inverse()
				handle:SetAttribute("On", on.Name)
			end
		end
	end
	for _, item in body:GetDescendants() do
		if item:IsA("JointInstance") or item:IsA("Constraint") or item:IsA("LuaSourceContainer") then
			item:Destroy()
		end
	end
	root.Transparency = 1
	return body
end

local function want(id: number, ready: () -> ())
	if bodies[id] ~= nil then
		ready()
	elseif waiting[id] then
		table.insert(waiting[id], ready)
	else
		waiting[id] = { ready }
		task.spawn(function()
			local ok, body = pcall(build, id)
			bodies[id] = if ok and body then body else false
			if bodies[id] == false then
				task.delay(60, function()
					bodies[id] = nil
				end)
			end
			local list = waiting[id]
			waiting[id] = nil
			for _, fn in list do
				fn()
			end
		end)
	end
end

local function pose(body: Model, which: number)
	for _, limb in LIMBS do
		local angle = POSES[(which - 1) % #POSES + 1][limb.part]
		local part = body:FindFirstChild(limb.part) :: BasePart?
		local joint = part and part:FindFirstChild(limb.joint) :: Attachment?
		if angle and part and joint then
			local pivot = CFrame.new((part.CFrame * joint.CFrame).Position)
			local turn = pivot * CFrame.Angles(0, 0, math.rad(angle)) * pivot:Inverse()
			for _, item in body:GetDescendants() do
				if item:IsA("BasePart") and table.find(limb.moves, item:GetAttribute("On") or item.Name) then
					item.CFrame = turn * item.CFrame
				end
			end
		end
	end
end

local function whiten(body: Model): Model
	for _, item in body:GetDescendants() do
		if item:IsA("Clothing") or item:IsA("ShirtGraphic") or item:IsA("BodyColors") or item:IsA("Humanoid") or item:IsA("Decal") or item:IsA("SurfaceAppearance") or item:IsA("WrapLayer") or item:IsA("CharacterMesh") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			item.Color, item.Material = Color3.new(1, 1, 1), Enum.Material.Neon
			if item:IsA("MeshPart") then
				item.TextureID = ""
			end
		elseif item:IsA("SpecialMesh") then
			item.TextureId, item.VertexColor = "", Vector3.one * 4
		end
	end
	return body
end

local function sticker(frame: ViewportFrame, source: Model, which: number)
	local body = source:Clone()
	pose(body, which)
	local low, high = math.huge, -math.huge
	for _, part in body:GetChildren() do -- without hats and wings, which would make the person small
		if part:IsA("BasePart") then
			low, high = math.min(low, part.Position.Y - part.Size.Y / 2), math.max(high, part.Position.Y + part.Size.Y / 2)
		end
	end
	high += 0.75 -- hair
	low -= EDGE * 1.5
	local far = (high - low) / 2 / math.tan(math.rad(FIELD / 2))
	local camera = Instance.new("Camera")
	camera.FieldOfView = FIELD
	camera.CFrame = CFrame.lookAt(Vector3.new(0, (high + low) / 2, -far), Vector3.new(0, (high + low) / 2, 0))
	camera.Parent = frame
	frame.CurrentCamera = camera
	local paper = whiten(source:Clone())
	pose(paper, which)
	for i = 0, 5 do
		local copy = if i == 5 then paper else paper:Clone()
		local angle = i / 6 * math.pi * 2
		copy.Name = "Edge"
		copy:PivotTo(CFrame.new(math.cos(angle) * EDGE, math.sin(angle) * EDGE, 4) * copy:GetPivot())
		copy.Parent = frame
	end
	body.Parent = frame
end

-- Puts a player into parent, filling it. which: the pose, 1 to 4.
function Avatars.show(parent: Instance, id: number, which: number): Frame
	local all: Frame = Ui.make("Frame", { Name = "Avatar", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, parent)
	local stand: ImageLabel = Kit.art(all, "CrewDoll", 0, 0, 0, 0)
	stand.Size, stand.ScaleType = UDim2.fromScale(1, 1), Enum.ScaleType.Fit
	if id > 0 then
		stand.Image = `rbxthumb://type=Avatar&id={id}&w=352&h=352`
	end
	local _, level = Obey.look()
	if level == "Low" and id > 0 or not Players.LocalPlayer then
		return all
	end
	want(id, function()
		local body = bodies[id]
		if body and all.Parent then
			local view = Ui.make("ViewportFrame", { Name = "Body", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(1.7, 1.14), ZIndex = 2, BackgroundTransparency = 1, Ambient = Color3.fromRGB(190, 186, 180), LightColor = Color3.fromRGB(255, 248, 236), LightDirection = Vector3.new(0.6, -0.8, 1) }, all)
			if pcall(sticker, view, body, which) then
				stand:Destroy()
				local shade = view:Clone() -- the same cut-out in the dark, a little lower: without it a white avatar is lost on the paper
				shade.Name, shade.ZIndex, shade.ImageColor3, shade.ImageTransparency = "Shade", 1, Color3.fromHex("1D2B33"), 0.55
				shade.Position += UDim2.fromOffset(2, 3)
				shade.CurrentCamera = shade:FindFirstChildOfClass("Camera")
				for _, copy in shade:GetChildren() do
					if copy.Name ~= "Edge" and copy:IsA("Model") then
						copy:Destroy()
					end
				end
				shade.Parent = all
			else
				view:Destroy()
			end
		end
	end)
	return all
end

-- A photo of head and shoulders, for lists of people who are not here.
function Avatars.photo(id: number): string
	return if id > 0 then `rbxthumb://type=AvatarBust&id={id}&w=180&h=180` else ""
end

Players.PlayerRemoving:Connect(function(player)
	bodies[player.UserId] = nil
end)

return Avatars
