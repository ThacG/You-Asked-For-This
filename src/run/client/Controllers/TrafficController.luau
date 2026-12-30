--!strict
-- The city's traffic: a honk, red lights along the kerb, headlights, and cars that come out of one tunnel and leave through another.
-- PlaceService decides when and whom they hit, see Roads. Every client draws its own cars from the server's clock.
local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx"))
local Sfx = require(Client:WaitForChild("Sfx"))

local TrafficController = {}

local Art = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Art"))
local Roads = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Roads"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))
local RED = Color3.fromHex("FF3B2E")
local PITCH = { CityTaxi = 1, CityVan = 1.3, CityBus = 0.72 } :: { [string]: number }

local OLD = { CityTaxi = "CarTaxi", CityVan = "CarVan", CityBus = "CarBus" } :: { [string]: string } -- the first models, until the new ones are there

type Piece = { part: BasePart, centre: Vector3 }
type Car = {
	mark: Instance, folder: Folder, pieces: { Piece }, kind: string, long: number, from: Vector3, ahead: Vector3, right: Vector3, far: number,
	round: number?, starts: number, speed: number, lamps: BasePart, marks: { BasePart }, light: PointLight, honked: boolean, passed: boolean, puffAt: number,
}
local cars: { [Instance]: Car } = {}

local function build(kind: string, home: Folder): { Piece }
	local list: { Piece } = {}
	local new, old = ReplicatedStorage:FindFirstChild("TownPieces"), ReplicatedStorage:FindFirstChild("CityPieces")
	for _, set in { { from = new, name = kind }, { from = old, name = OLD[kind] } } do
		for _, ready in if set.from and #list == 0 then set.from:GetChildren() else {} do
			if ready.Name == set.name and ready:IsA("BasePart") then
				local part = ready:Clone()
				part.Parent = home
				table.insert(list, { part = part, centre = ready:GetAttribute("Centre") :: Vector3 })
			end
		end
	end
	if #list == 0 then
		local part, long = Instance.new("Part"), Roads.Long[kind] or 15
		part.Size, part.Color, part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = Vector3.new(7, 6, long), Color3.fromHex("FFC933"), true, false, false, false
		part.Parent = home
		table.insert(list, { part = part, centre = Vector3.new(0, 3.6, 0) })
	end
	return list
end

-- The kerb lines, tunnel lamps and traffic lights that warn of this car, see Streets.
local function warners(lane: any, back: any): { BasePart }
	local list = {}
	for _, part in CollectionService:GetTagged("TrafficMark") do
		local side = part:GetAttribute("Back")
		if part:IsA("BasePart") and (part:GetAttribute("Lane") == lane or part:GetAttribute("Other") == lane) and (side == nil or side == back) then
			table.insert(list, part)
		end
	end
	return list
end

-- Red while something is on its way.
local function alarm(car: Car, share: number)
	for _, part in car.marks do
		part.Color = (part:GetAttribute("Calm") :: Color3):Lerp(RED, share)
		if part.Name == "RoadLine" then
			part.Material = if share > 0 then Enum.Material.Neon else Enum.Material.SmoothPlastic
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
	local kind = mark:GetAttribute("Kind") :: string
	local ahead = (to - from).Unit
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
		mark = mark, folder = folder, pieces = build(kind, folder), kind = kind, long = Roads.Long[kind] or 15, from = from, ahead = ahead,
		right = ahead:Cross(Vector3.yAxis), far = (to - from).Magnitude, round = mark:GetAttribute("Round") :: number?,
		starts = mark:GetAttribute("Starts") :: number, speed = mark:GetAttribute("Speed") :: number, lamps = lamps,
		marks = warners(mark:GetAttribute("Lane"), mark:GetAttribute("Back")), light = light, honked = false, passed = false, puffAt = 0,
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

local function at(car: Car, along: number): Vector3
	return car.from + car.ahead * along + car.right * Roads.side(car.far, car.round, along)
end

-- nose: how far along the road. A car lies between its nose and its tail, also in a bend, and the dark of the tunnels hides the rest.
local function draw(car: Car, nose: number, t: number)
	local front, rear = at(car, nose), at(car, nose - car.long)
	local bounce = if Ui.calm() then 0 else math.abs(math.sin(t * 19)) * 0.16
	local middle = CFrame.lookAt((front + rear) / 2, rear) + Vector3.yAxis * bounce -- models look along +Z
	local hidden = nose <= 0 or nose - car.long >= car.far
	for _, piece in car.pieces do
		piece.part.CFrame = middle * CFrame.new(piece.centre)
		piece.part.LocalTransparencyModifier = if hidden then 1 else 0
	end
	car.lamps.CFrame = middle * CFrame.new(0, 2 - bounce, car.long / 2)
end

local function frame()
	local time = workspace:GetServerTimeNow()
	for _, car in cars do
		local t = time - car.starts
		local nose = t * car.speed
		if not car.honked and t > -2.3 then
			car.honked = true
			Sfx.at(car.from + Vector3.yAxis * 5, "TaxiHorn", 1, 170, PITCH[car.kind] or 1)
		end
		local over = nose - car.long > car.far
		alarm(car, if over then 0 elseif Ui.calm() then 0.7 else 0.55 + 0.45 * math.sin(t * 11))
		draw(car, nose, t)
		car.light.Brightness = if t < 0 then 1.6 + math.sin(t * 11) else 0
		if t < 0 then
			car.lamps.CFrame = CFrame.lookAlong(at(car, 2) + Vector3.yAxis * 3, -car.ahead) -- the light in the tunnel
		end
		if not car.passed and nose > 0 then
			car.passed = true
			Fx.Step(car.from, 0.9)
			local root = car.pieces[1].part
			Sfx.at(root.Position, "CarPass", 1, 160)
		end
		if nose > 0 and not over and t > car.puffAt then
			car.puffAt = t + 0.12
			Fx.Step(at(car, math.max(0, nose - car.long)), 0.25)
		end
		if over and car.lamps.Parent then
			Fx.Step(at(car, car.far), 0.9)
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
