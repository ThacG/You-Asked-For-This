--!strict
-- The city's traffic: tunnels that blink and honk, headlights, and cars that squeeze out of one wall and into another. PlaceService
-- decides when and whom they hit, see Lanes. Every client draws its own cars from the server's clock.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local Sfx = require(Client:WaitForChild("Sfx"))

local TrafficController = {}

local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))
local RED = Color3.fromHex("FF3B2E")
local PITCH = { CarTaxi = 1, CarPolice = 1.12, CarVan = 1.3, CarBus = 0.72 } :: { [string]: number }

type Piece = { part: BasePart, size: Vector3, centre: Vector3 }
type Car = {
	mark: Instance, folder: Folder, pieces: { Piece }, long: number, from: Vector3, way: CFrame, far: number, starts: number, speed: number,
	lamps: BasePart, road: BasePart?, tunnels: { BasePart }, light: PointLight, honked: boolean, passed: boolean, puffAt: number,
}
local cars: { [Instance]: Car } = {}

local function build(kind: string, home: Folder): ({ Piece }, number)
	local list: { Piece }, long = {}, 0
	local pieces = ReplicatedStorage:FindFirstChild("CityPieces")
	for _, ready in if pieces then pieces:GetChildren() else {} do
		if ready.Name == kind and ready:IsA("BasePart") then
			local part = ready:Clone()
			local centre = ready:GetAttribute("Centre") :: Vector3
			part.Parent = home
			table.insert(list, { part = part, size = part.Size, centre = centre })
			long = math.max(long, (math.abs(centre.Z) + part.Size.Z / 2) * 2)
		end
	end
	if #list == 0 then
		local part = Instance.new("Part")
		part.Size, part.Color, part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = Vector3.new(7, 5, 13), Color3.fromHex("FFC933"), true, false, false, false
		part.Parent = home
		table.insert(list, { part = part, size = part.Size, centre = Vector3.new(0, 2.5, 0) })
		long = 13
	end
	return list, long
end

local function lane(index: any): (BasePart?, { BasePart })
	local tunnels = {}
	for _, part in CollectionService:GetTagged("PlaceGadget") do
		if part:GetAttribute("Gadget") == "Tunnel" and part:GetAttribute("Lane") == index and part:IsA("BasePart") then
			table.insert(tunnels, part)
		end
	end
	local map = workspace:FindFirstChild("ContractMap")
	for _, item in if map then map:GetDescendants() else {} do
		if item.Name == "Road" and item:GetAttribute("Lane") == index then
			return item :: BasePart, tunnels
		end
	end
	return nil, tunnels
end

-- Red while something is on its way.
local function alarm(car: Car, share: number)
	local road = car.road
	if road and road.Parent then
		for _, art in road:GetChildren() do
			if art:IsA("Texture") then
				art.Color3 = Color3.new(1, 1, 1):Lerp(Color3.fromHex("FF6A5A"), share)
			end
		end
	end
	for _, tunnel in car.tunnels do
		for _, item in tunnel:GetChildren() do
			if item:IsA("BasePart") and item:GetAttribute("Surface") == "Glow_red" then
				item.Color = Color3.fromHex("5A1512"):Lerp(RED, share)
			end
		end
	end
end

local function begin(mark: Instance)
	local from, to = mark:GetAttribute("From") :: Vector3?, mark:GetAttribute("To") :: Vector3?
	if mark.Name ~= "Car" or not from or not to then
		return
	end
	local folder = Instance.new("Folder")
	folder.Name = "Traffic"
	local pieces, long = build(mark:GetAttribute("Kind") :: string, folder)
	local road, tunnels = lane(mark:GetAttribute("Lane"))
	local lamps = Instance.new("Part")
	lamps.Name, lamps.Size, lamps.Transparency = "Headlights", Vector3.new(5, 0.4, 0.4), 1
	lamps.Anchored, lamps.CanCollide, lamps.CanTouch, lamps.CanQuery, lamps.CastShadow = true, false, false, false, false
	for _, side in { -1, 1 } do -- two beams through the dusty air
		local a, b, beam = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
		a.Position, b.Position = Vector3.new(side * 2.2, 0, 0), Vector3.new(side * 3.4, -0.6, 26)
		beam.Attachment0, beam.Attachment1, beam.Width0, beam.Width1, beam.FaceCamera = a, b, 1, 9, true
		beam.Texture, beam.TextureMode, beam.TextureSpeed, beam.LightEmission, beam.LightInfluence = Art.of("FxCone.png"), Enum.TextureMode.Stretch, 0, 1, 0
		beam.Color, beam.Transparency = ColorSequence.new(Color3.fromHex("FFE7B0")), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
		a.Parent, b.Parent, beam.Parent = lamps, lamps, lamps
	end
	local spot = Instance.new("SpotLight")
	spot.Color, spot.Range, spot.Angle, spot.Brightness, spot.Face, spot.Parent = Color3.fromHex("FFE0A0"), 48, 60, 3, Enum.NormalId.Back, lamps
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness, light.Parent = RED, 26, 0, lamps
	lamps.Parent, folder.Parent = folder, workspace
	local car: Car = {
		mark = mark, folder = folder, pieces = pieces, long = long, from = from, way = CFrame.lookAlong(Vector3.zero, from - to), far = (to - from).Magnitude, -- models look along +Z
		starts = mark:GetAttribute("Starts") :: number, speed = mark:GetAttribute("Speed") :: number, lamps = lamps, road = road, tunnels = tunnels,
		light = light, honked = false, passed = false, puffAt = 0,
	}
	cars[mark] = car
end

local function finish(mark: Instance)
	local car = cars[mark]
	if car then
		cars[mark] = nil
		alarm(car, 0)
		car.folder:Destroy()
	end
end

-- nose: how far along the road. Between a wall and its nose a car is as long as there is room for it.
local function draw(car: Car, nose: number, t: number)
	local head, tail = math.clamp(nose, 0, car.far), math.clamp(nose - car.long, 0, car.far)
	local share = math.max(0.02, (head - tail) / car.long)
	local bounce = if Ui.calm() then 0 else math.abs(math.sin(t * 19)) * 0.16
	local bulge = 1 + (1 - share) * 0.14
	local at = car.way + car.from + car.way.LookVector * -((head + tail) / 2) + Vector3.yAxis * bounce
	for _, piece in car.pieces do
		piece.part.Size = piece.size * Vector3.new(bulge, bulge, share)
		piece.part.CFrame = at * CFrame.new(piece.centre * Vector3.new(bulge, bulge, share))
		piece.part.LocalTransparencyModifier = if nose <= 0 or tail >= car.far then 1 else 0
	end
	car.lamps.CFrame = at * CFrame.new(0, 2 - bounce, (head - tail) / 2)
end

local function frame()
	local time = workspace:GetServerTimeNow()
	for _, car in cars do
		local t = time - car.starts
		local nose = t * car.speed
		if not car.honked and t > -2.3 then
			car.honked = true
			Sfx.at(car.from + Vector3.yAxis * 5, "TaxiHorn", 1, 170, PITCH[car.mark:GetAttribute("Kind") :: string] or 1)
		end
		local over = nose - car.long > car.far
		alarm(car, if over then 0 elseif Ui.calm() then 0.7 else 0.55 + 0.45 * math.sin(t * 11))
		draw(car, nose, t)
		car.light.Brightness = if t < 0 then 1.6 + math.sin(t * 11) else 0
		if t < 0 then
			car.lamps.CFrame = car.way + car.from + Vector3.yAxis * 3 -- the light in the tunnel
		end
		if not car.passed and nose > 0 then
			car.passed = true
			Fx.Step(car.from, 0.9)
			local root = car.pieces[1].part
			Sfx.at(root.Position, "CarPass", 1, 160)
		end
		if nose > 0 and not over and t > car.puffAt then
			car.puffAt = t + 0.12
			Fx.Step(car.from + car.way.LookVector * -math.max(0, nose - car.long), 0.25)
		end
		if over and car.lamps.Parent then
			Fx.Step(car.from + car.way.LookVector * -car.far, 0.9)
			for _, piece in car.pieces do
				piece.part.LocalTransparencyModifier = 1
			end
			car.lamps:Destroy()
			Debris:AddItem(car.folder, 0.5)
			finish(car.mark)
		end
	end
end

local function enter(map: Instance)
	if map.Name ~= "ContractMap" then
		return
	end
	map.ChildAdded:Connect(begin)
	map:GetAttributeChangedSignal("Bumps"):Connect(function()
		local at = map:GetAttribute("Bump") :: Vector3?
		if at then
			Sfx.at(at, "CarBump", 1, 150)
			Fx.Chips(at, Vector3.yAxis)
			Fx.Step(at, 0.8)
		end
	end)
end

function TrafficController.Start()
	workspace.ChildAdded:Connect(function(map)
		task.defer(enter, map)
	end)
	workspace.ChildRemoved:Connect(function(map)
		if map.Name == "ContractMap" then
			for mark in table.clone(cars) do
				finish(mark)
			end
		end
	end)
	local now = workspace:FindFirstChild("ContractMap")
	if now then
		enter(now)
	end
	RunService.PreRender:Connect(frame)
end

return TrafficController
