--!strict
-- Footprints and confetti from the shop, in the lobby and in runs. Every device draws them for itself from the attributes EquipSteps and
-- EquipCheer, so they cost the server nothing, touch nothing and nothing touches them. Obey starts it. Shapes and numbers are in Flair.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Common = ReplicatedStorage:WaitForChild("Common")
local Art = require(Common:WaitForChild("Art"))
local Flair = require(Common:WaitForChild("Flair"))
local Settings = require(Common:WaitForChild("Settings"))
local Shop = require(Common:WaitForChild("Shop"))

local FlairShow = {}

type Print = { id: string, pieces: { BasePart }, born: number, faded: boolean }
type Burst = { cheer: Flair.Cheer, bits: { BasePart }, at: Vector3, age: number, spin: number, owner: Player }
type Walker = { last: Vector3?, left: boolean, cheered: number, links: { RBXScriptConnection } }

local PALE, DARK = Color3.fromHex("FFF6E0"), Color3.fromHex("2B2430")
local me = Players.LocalPlayer
local folder: Folder? = nil
local walkers: { [Player]: Walker } = {}
local prints: { Print } = {} -- the oldest first
local spare: { [string]: { { BasePart } } } = {} -- prints that have faded, to be used again
local bursts: { Burst } = {}
local share: () -> number = function() return 1 end -- of all effects, by the graphics level
local calm: () -> boolean = function() return false end
local rule = RaycastParams.new()

local function welcome(player: Player): boolean -- may this device show what they wear?
	return player == me or Settings.of(me, "Trails") ~= false
end

local function piece(size: Vector3, color: Color3): BasePart
	local part = Instance.new("Part")
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Size, part.Color, part.Material = size, color, Enum.Material.SmoothPlastic
	return part
end

-- Footprints ------------------------------------------------------------------------------------------------------------------------------
local function away(print_: Print)
	for _, part in print_.pieces do
		part.Parent = nil
	end
	spare[print_.id] = spare[print_.id] or {}
	table.insert(spare[print_.id], print_.pieces)
end

local function leave(id: string, color: string, at: CFrame)
	local pieces = if spare[id] then table.remove(spare[id]) else nil
	if not pieces then
		pieces = {}
		for _, bit in Flair.Steps[id] do
			local round, wide, long = bit[6] == true, bit[3] :: number * Flair.Scale, bit[4] :: number * Flair.Scale
			local ink = Color3.fromHex(color)
			local light = ink.R * 0.3 + ink.G * 0.59 + ink.B * 0.11
			for _, rim in { 0, Flair.Rim } do -- the print, then its edge
				local part = piece(if round then Vector3.new(0.05, wide + rim, long + rim) else Vector3.new(wide + rim, 0.05, long + rim),
					if rim == 0 then ink elseif light < 0.55 then PALE else DARK)
				if round then
					(part :: Part).Shape = Enum.PartType.Cylinder
				end
				table.insert(pieces, part)
			end
		end
	end
	for i, bit in Flair.Steps[id] do
		for edge = 0, 1 do
			local part = pieces[i * 2 - 1 + edge]
			part.Transparency = 0
			-- A hair higher each, the edges below all of them, or pieces that overlap would flicker
			part.CFrame = at * CFrame.new(bit[1] :: number * Flair.Scale, (if edge == 1 then 0.005 else 0.045) + i * 0.004, -(bit[2] :: number) * Flair.Scale)
				* CFrame.Angles(0, -math.rad((bit[5] or 0) :: number), 0) * (if bit[6] == true then CFrame.Angles(0, 0, math.pi / 2) else CFrame.identity)
			part.Parent = folder
		end
	end
	table.insert(prints, { id = id, pieces = pieces, born = os.clock(), faded = false })
	if #prints > math.max(12, Flair.Most * share()) then
		away(table.remove(prints, 1) :: Print)
	end
end

local function walk(player: Player, walker: Walker)
	local item = Shop.get(player:GetAttribute("EquipSteps"))
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not item or not Flair.Steps[item.id] or not root or not humanoid or humanoid.Health <= 0 or humanoid.SeatPart or not welcome(player) then
		walker.last = nil
		return
	end
	local at, last = root.Position, walker.last
	local way = if last then Vector3.new(at.X - last.X, 0, at.Z - last.Z) else Vector3.zero
	if not last or way.Magnitude > Flair.Stride * 4 then -- just here, or somewhere else at once
		walker.last = at
		return
	elseif way.Magnitude < Flair.Stride then
		return
	end
	walker.last, walker.left = at, not walker.left
	local camera = workspace.CurrentCamera
	if not camera or (camera.CFrame.Position - at).Magnitude > Flair.Reach then
		return
	end
	rule.FilterDescendantsInstances = { character :: Instance }
	local ground = workspace:Raycast(at, Vector3.yAxis * -5, rule) -- nothing there: in the air
	if not ground or ground.Normal.Y < 0.5 then
		return
	end
	local ahead = way.Unit
	local aside = Vector3.new(-ahead.Z, 0, ahead.X) * (if walker.left then -Flair.Side else Flair.Side)
	local spot = ground.Position + aside
	leave(item.id, item.color :: string, CFrame.lookAt(spot, spot + ahead - ground.Normal * ahead:Dot(ground.Normal), ground.Normal))
end

-- Cheers ------------------------------------------------------------------------------------------------------------------------------------
-- One sound where they stand, as loud as this player wants effects.
local function hear(at: Vector3, name: string, volume: number)
	local stand, voice = Instance.new("Attachment"), Instance.new("AudioEmitter")
	stand.Name, stand.Parent, stand.WorldPosition = "Cheer", workspace.Terrain, at
	voice:SetDistanceAttenuation({ [0] = 1, [12] = 0.75, [Flair.Reach] = 0 })
	voice.Parent = stand
	local player, wire = Instance.new("AudioPlayer"), Instance.new("Wire")
	player.Volume = volume * Settings.of(Players.LocalPlayer, "Effects") / 100
	Art.hear(player, name)
	wire.SourceInstance, wire.TargetInstance, wire.Parent = player, voice, player
	player.Parent = stand
	player:Play()
	task.delay(8, stand.Destroy, stand)
end

function FlairShow.cheer(player: Player)
	local walker, item = walkers[player], Shop.get(player:GetAttribute("EquipCheer"))
	local cheer = item and Flair.Cheers[item.id]
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local camera = workspace.CurrentCamera
	if not walker or not item or not cheer or not root or not camera or not welcome(player) or os.clock() - walker.cheered < Flair.Rest
		or (camera.CFrame.Position - root.Position).Magnitude > Flair.Reach then
		return
	end
	walker.cheered = os.clock()
	hear(root.Position, if cheer.out > 10 then "CheerFirework" else "CheerPop", if cheer.up < 5 then 0.3 else 0.6)
	local colors, bits = Flair.colors(item.id, item), {}
	for i = 1, math.max(4, math.floor(cheer.count * share() * (if calm() then 0.4 else 1))) do
		local part = piece(Vector3.new(cheer.size[1], cheer.size[2], cheer.size[3]), Color3.fromHex(colors[(i - 1) % #colors + 1]));
		(part :: Part).Shape = (Enum.PartType :: any)[cheer.shape]
		part.Material, part.Transparency = (Enum.Material :: any)[cheer.material], cheer.clear or 0
		part.CFrame, part.Parent = CFrame.new(root.Position), folder
		bits[i] = part
	end
	table.insert(bursts, { cheer = cheer, bits = bits, at = root.Position + Vector3.yAxis * (cheer.from or 2), age = 0, spin = if calm() then 0 else 5, owner = player })
end

local function fly(dt: number)
	for n = #bursts, 1, -1 do
		local burst = bursts[n]
		burst.age += dt
		local over = burst.age / burst.cheer.lasts
		for i, part in burst.bits do
			if over >= 1 then
				part:Destroy()
			else
				local x, y, z = Flair.at(burst.cheer, i, burst.age)
				part.CFrame = CFrame.new(burst.at + Vector3.new(x, y, z)) * CFrame.Angles(burst.age * burst.spin + i, i * 2, burst.age * burst.spin * 0.7)
				part.Transparency = math.max(burst.cheer.clear or 0, (over - 0.7) / 0.3)
			end
		end
		if over >= 1 then
			table.remove(bursts, n)
		end
	end
end

-- Coming and going ---------------------------------------------------------------------------------------------------------------------------
local function meet(player: Player, arrivals: boolean)
	if walkers[player] then
		return
	end
	local walker: Walker = { last = nil, left = false, cheered = -math.huge, links = {} }
	walkers[player] = walker
	if arrivals then
		table.insert(walker.links, player.CharacterAdded:Connect(function(character)
			walker.last = nil
			if character:WaitForChild("HumanoidRootPart", 10) then
				task.wait(0.5) -- once they stand somewhere
				FlairShow.cheer(player)
			end
		end))
		-- Just chosen, or their profile has only been read now
		table.insert(walker.links, player:GetAttributeChangedSignal("EquipCheer"):Connect(function()
			FlairShow.cheer(player)
		end))
	end
end

local function quit(player: Player)
	for _, link in if walkers[player] then walkers[player].links else {} do
		link:Disconnect()
	end
	walkers[player] = nil
end

-- In the lobby they cheer when somebody arrives, in a run after every finished contract.
function FlairShow.start(place: "Lobby" | "Run", how: { share: () -> number, calm: () -> boolean })
	if folder then
		return
	end
	local new = Instance.new("Folder")
	new.Name, new.Parent = "Flair", workspace
	folder, share, calm = new, how.share, how.calm
	rule.FilterType = Enum.RaycastFilterType.Exclude
	Players.PlayerAdded:Connect(function(player)
		meet(player, place == "Lobby")
	end)
	Players.PlayerRemoving:Connect(quit)
	for _, player in Players:GetPlayers() do
		meet(player, place == "Lobby")
	end
	if place == "Run" then
		task.spawn(function()
			local state = ReplicatedStorage:WaitForChild("RunState", 60)
			local done = state and state:GetAttribute("Done") or 0
			if state then
				state:GetAttributeChangedSignal("Done"):Connect(function()
					local now = state:GetAttribute("Done") or 0
					local more = now > done
					done = now -- a new run begins at nothing again
					for _, player in if more then Players:GetPlayers() else {} do
						FlairShow.cheer(player)
					end
				end)
			end
		end)
	end
	local wait = 0
	RunService.Heartbeat:Connect(function(dt)
		fly(dt)
		wait += dt
		if wait < 0.05 then
			return
		end
		wait = 0
		for player, walker in walkers do
			walk(player, walker)
		end
		local now = os.clock()
		while prints[1] and now - prints[1].born >= Flair.Lasts do
			away(table.remove(prints, 1) :: Print)
		end
		for _, one in prints do
			if not one.faded and now - one.born > Flair.Lasts * 0.7 then
				one.faded = true
				for _, piece_ in one.pieces do
					piece_.Transparency = 0.6
				end
			end
		end
	end)
end

return FlairShow
