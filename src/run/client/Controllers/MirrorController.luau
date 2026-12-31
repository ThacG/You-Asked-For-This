--!strict
-- The wet floor. Everything that shines hangs a second time upside down below the floor, and the floor lets it through.
-- Walls and furniture stand down there as black shapes, so nothing shines through them. Only looks, only on this client.
-- Phones keep a plain dark floor, because this draws every lamp twice.
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Obey = require(script.Parent.Parent:WaitForChild("Obey"))

local MirrorController = {}

local CLEAR = 0.5 -- how much of the mirror world the floor lets through, before its tiles are painted on
local TALL = 3 -- lower things hide nothing
local BLACK = Color3.fromRGB(3, 3, 5)

local shop: Instance?
local world: Folder?
local surface = 0 -- height of the floor
local twins: { [BasePart]: BasePart } = {}
local links: { RBXScriptConnection } = {}

-- Rough water pulls a light into a long streak towards whoever looks at it.
local function smear(twin: BasePart, part: BasePart)
	local lamp = part.Name == "Lamp"
	local wide, high = if lamp then 7 else 2.6, if lamp then 34 else 20
	local ends = {}
	for i, y in { -high / 2, high / 2 } do
		local spot = Instance.new("Attachment")
		spot.Parent = twin
		spot.WorldCFrame = CFrame.new(twin.Position + Vector3.yAxis * y)
		ends[i] = spot
	end
	local streak = Instance.new("Beam")
	streak.Attachment0, streak.Attachment1, streak.FaceCamera, streak.Segments = ends[1], ends[2], true, 1
	streak.Width0, streak.Width1, streak.LightEmission, streak.LightInfluence, streak.Brightness = wide, wide, 1, 0, 5
	streak.Texture, streak.TextureMode = Art.of("FxStreak.png"), Enum.TextureMode.Stretch
	streak.Transparency = NumberSequence.new(0)
	local function dye()
		streak.Color, streak.Enabled = ColorSequence.new(part.Color), part.Material == Enum.Material.Neon
	end
	dye()
	table.insert(links, part:GetPropertyChangedSignal("Color"):Connect(dye))
	streak.Parent = twin
end

local function flip(part: BasePart, black: boolean)
	if twins[part] or not world or not part:IsDescendantOf(shop :: Instance) then
		return
	end
	local twin = part:Clone()
	twin:ClearAllChildren()
	for _, tag in twin:GetTags() do
		twin:RemoveTag(tag)
	end
	twin.Anchored, twin.CanCollide, twin.CanTouch, twin.CanQuery, twin.CastShadow = true, false, false, false, false
	twin.CFrame = CFrame.new(part.Position.X, 2 * surface - part.Position.Y, part.Position.Z) * part.CFrame.Rotation * CFrame.Angles(0, 0, math.pi)
	if black then
		twin.Color, twin.Material, twin.Transparency = BLACK, Enum.Material.SmoothPlastic, 0
	else
		table.insert(links, part:GetPropertyChangedSignal("Color"):Connect(function()
			twin.Color, twin.Material = part.Color, part.Material
		end))
	end
	twins[part], twin.Parent = twin, world
	if not black and (part.Name == "Lamp" or part.Name == "Siren" or string.find(part.Name, "^Lane")) then
		smear(twin, part)
	end
end

local function look(item: Instance)
	if not item:IsA("BasePart") then
		return
	end
	if item.Name == "Floor" then
		surface, item.Transparency = item.Position.Y + item.Size.Y / 2, CLEAR
	elseif (item:HasTag("ShopGlow") or item:HasTag("ShopLamp")) and item.Transparency < 1 then
		flip(item, false)
	elseif item:IsA("Part") and item.CanCollide and item.Size.Y > TALL and item.Name ~= "Lid" then
		flip(item, true)
	end
end

local function leave()
	for _, link in links do
		link:Disconnect()
	end
	table.clear(links)
	table.clear(twins)
	if world then
		world:Destroy()
	end
	shop, world = nil, nil
end

local function enter(map: Instance)
	if map.Name ~= "ContractMap" or not map:GetAttribute("Dark") or UserInputService.PreferredInput == Enum.PreferredInput.Touch or not Obey.look().mirror then
		return
	end
	leave()
	local floor = map:WaitForChild("Shell", 20) and (map :: any).Shell:WaitForChild("Floor", 20) :: BasePart?
	local roof = floor and (map :: any).Shell:WaitForChild("Roof", 20) :: BasePart?
	local patience = os.clock() + 10
	while map.Parent and not map:GetAttribute("Seed") and os.clock() < patience do -- the problems of this contract come last
		task.wait()
	end
	if not floor or not roof or map.Parent ~= workspace or map:GetAttribute("Fog") or map:GetAttribute("Flood") then -- nothing to see in it
		return
	end
	local folder = Instance.new("Folder")
	folder.Name, folder.Parent = "ShopMirror", workspace
	shop, world = map, folder
	look(floor)
	local bottom = Instance.new("Part")
	bottom.Name, bottom.Size, bottom.Color, bottom.Anchored = "Bottom", roof.Size, BLACK, true
	bottom.CanCollide, bottom.CanTouch, bottom.CanQuery, bottom.CastShadow = false, false, false, false
	bottom.CFrame, bottom.Parent = roof.CFrame - Vector3.yAxis * 2 * (roof.Position.Y - surface), folder
	for i, item in map:GetDescendants() do
		look(item)
		if i % 400 == 0 then
			task.wait() -- a big shop, spread over a few frames
			if shop ~= map then
				return
			end
		end
	end
	table.insert(links, map.DescendantAdded:Connect(look)) -- far rooms stream in later
	table.insert(links, map.DescendantRemoving:Connect(function(item)
		local twin = twins[item :: BasePart]
		if twin then
			twins[item :: BasePart] = nil
			twin:Destroy()
		end
	end))
	for _, tag in { "ShopGlow", "ShopLamp" } do
		table.insert(links, CollectionService:GetInstanceAddedSignal(tag):Connect(function(item)
			if item:IsDescendantOf(map) then
				look(item)
			end
		end))
	end
end

function MirrorController.Start()
	workspace.ChildAdded:Connect(function(map)
		task.defer(enter, map)
	end)
	workspace.ChildRemoved:Connect(function(map)
		if map == shop then
			leave()
		end
	end)
	-- Runs now as well, and again when the graphics level changes.
	Obey.follow({ "Graphics" }, function()
		local now = workspace:FindFirstChild("ContractMap")
		if not Obey.look().mirror then
			leave()
		elseif now and now ~= shop then
			task.spawn(enter, now)
		end
	end)
end

return MirrorController
