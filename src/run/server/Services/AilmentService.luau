--!strict
-- Giant heads, hiccups and sticky litter on the server, called by ProblemService. The numbers are in Ailments. What a player carries is
-- told by attributes: HeadSize, Hiccup (when the next hop is due) and Clung (pieces of litter).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Ailments = require(ReplicatedStorage.Run.Ailments)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local StateService = require(script.Parent.StateService)

local AilmentService = {}

type Piece = { part: BasePart, home: CFrame, free: number, on: Player? }
type Worn = { character: Model, pieces: { Piece }, at: CFrame }
type Job = { map: any, random: Random, has: { [string]: boolean }, openAt: number?, lookAt: number, headAt: number, hics: { [Player]: Ailments.Hic }, litter: { Piece }, worn: { [Player]: Worn }, told: { [string]: boolean }, folder: Folder? }
local job: Job?

-- Where on the body the first to the fourth piece sticks, from the middle of a usual character.
local SPOTS = { CFrame.new(0.9, 0.2, -0.45), CFrame.new(-0.85, -0.7, -0.45), CFrame.new(0.35, -1.6, 0.6), CFrame.new(-0.4, 0.5, 0.65) }
-- Office litter, nothing of any worth: paper, sticky notes and a lost sock.
local LITTER = {
	{ size = Vector3.new(1.1, 0.06, 1.4), color = "F4F1E6", material = Enum.Material.SmoothPlastic },
	{ size = Vector3.new(0.7, 0.06, 0.7), color = "FFD84A", material = Enum.Material.SmoothPlastic },
	{ size = Vector3.new(0.5, 0.25, 1.1), color = "D9534A", material = Enum.Material.Fabric },
}

local function once(now: Job, player: Player, notice: string)
	local key = `{player.UserId}{notice}`
	if not now.told[key] then
		now.told[key] = true
		StateService.Tell(player, notice)
	end
end

local function headValue(player: Player): NumberValue?
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local value = humanoid and humanoid:FindFirstChild("HeadScale")
	return if value and value:IsA("NumberValue") then value else nil
end

local function head(player: Player, size: number)
	local value = headValue(player)
	if not value then
		player:SetAttribute("HeadSize", nil)
		return
	end
	local usual = value:GetAttribute("Usual") or value.Value
	value:SetAttribute("Usual", usual)
	if math.abs(value.Value - usual * size) > 0.001 then
		value.Value = usual * size
	end
	player:SetAttribute("HeadSize", if size > 1 then size else nil)
end

-- Loose again, on the floor where its wearer last stood.
local function shake(now: Job, player: Player, clock: number)
	local mine = now.worn[player]
	if not mine then
		return
	end
	now.worn[player] = nil
	player:SetAttribute("Clung", nil)
	for i, piece in mine.pieces do
		piece.on, piece.free = nil, clock + Ailments.Sticky.again
		for _, weld in piece.part:GetChildren() do
			if weld:IsA("WeldConstraint") then
				weld:Destroy()
			end
		end
		local at = (mine.at * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, 0, -2.2)).Position
		piece.part.Anchored = true
		piece.home = CFrame.new(at.X, Floor.at(at) + 0.15, at.Z) * CFrame.Angles(0, now.random:NextNumber(0, 6.28), 0)
		piece.part.CFrame = piece.home
	end
end

local function stick(now: Job, player: Player, root: BasePart, piece: Piece)
	local character = player.Character :: Model
	local mine = now.worn[player]
	if not mine then
		mine = { character = character, pieces = {}, at = root.CFrame, trail = {} }
		now.worn[player] = mine
	end
	table.insert(mine.pieces, piece)
	local spot, size = SPOTS[#mine.pieces], character:GetScale()
	piece.on = player
	piece.part.CFrame = root.CFrame * (spot.Rotation + spot.Position * size) * CFrame.Angles(math.pi / 2, 0, now.random:NextNumber(-0.6, 0.6))
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = piece.part, root, piece.part
	piece.part.Anchored = false
	player:SetAttribute("Clung", #mine.pieces)
	once(now, player, "Clung")
end

-- Loose paper around the places where loot lies. Never loot itself, so nothing is ever owned or lost twice.
local function scatter(now: Job, spots: { Vector3 }, folder: Folder)
	local order = table.clone(spots)
	now.random:Shuffle(order)
	for i = 1, math.min(Ailments.Sticky.pieces, #order * 2) do
		local spot = order[(i - 1) % #order + 1]
		local row = LITTER[now.random:NextInteger(1, #LITTER)]
		local part = Instance.new("Part")
		part.Name, part.Size, part.Color, part.Material = "Litter", row.size, Color3.fromHex(row.color), row.material
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow, part.Massless = true, false, false, false, false, true
		local home = now.map.place(Vector3.new(spot.X + now.random:NextNumber(-2.5, 2.5), 0.05, spot.Z + now.random:NextNumber(-2.5, 2.5))) * CFrame.Angles(0, now.random:NextNumber(0, 6.28), 0)
		part.CFrame, part.Parent = home, folder
		table.insert(now.litter, { part = part, home = home, free = 0 })
	end
end

-- An unseen mark in every narrow door, looking into the small room. Clients stop big heads there, see Ailments.bars.
local function doors(map: any, folder: Folder)
	local plan = map.plan
	for _, link in plan.links or {} do
		local a, b = plan.rooms[link.a], plan.rooms[link.b]
		local small = if a and not a.wide then a elseif b and not b.wide then b else nil
		if link.kind ~= "Door" or not small or (a and b and not a.wide and not b.wide) then
			continue
		end
		local alongX = link.along == "X"
		local into = if alongX then Vector3.new(0, 0, math.sign(small.box.z - link.z)) else Vector3.new(math.sign(small.box.x - link.x), 0, 0)
		if into.Magnitude < 0.5 then
			continue
		end
		local at = map.place(Vector3.new(link.x, 3, link.z)).Position
		local mark = Instance.new("Part")
		mark.Name, mark.Size, mark.Transparency = "HeadDoor", Vector3.new(link.width, 6, 0.2), 1
		mark.Anchored, mark.CanCollide, mark.CanTouch, mark.CanQuery, mark.CastShadow = true, false, false, false, false
		mark.CFrame = CFrame.lookAlong(at, map.place(Vector3.new(link.x, 3, link.z) + into).Position - at)
		mark:SetAttribute("Wide", link.width)
		mark.Parent = folder
	end
end

function AilmentService.Unload()
	local now = job
	job = nil
	for _, player in Players:GetPlayers() do
		if now then
			head(player, 1)
		end
		player:SetAttribute("Hiccup", nil)
		player:SetAttribute("Clung", nil)
	end
	if now and now.folder then
		now.folder:Destroy()
		for _, piece in now.litter do
			piece.part:Destroy()
		end
	end
end

function AilmentService.Load(map: any, twists: { string }, seed: number, spots: { Vector3 })
	AilmentService.Unload()
	local has = {}
	for _, id in twists do
		if id == "GiantHeads" or id == "Hiccups" or id == "Sticky" then
			has[id] = true
		end
	end
	if not next(has) then
		return
	end
	local new: Job = { map = map, random = Random.new(seed + 311), has = has, openAt = nil, lookAt = 0, headAt = 0, hics = {}, litter = {}, worn = {}, told = {}, folder = nil }
	if map.plan and (has.GiantHeads or has.Sticky) then
		local folder = Instance.new("Folder")
		folder.Name, folder.Parent = "Ailments", map.folder
		new.folder = folder
		if has.GiantHeads then
			doors(map, folder)
		end
		if has.Sticky and #spots > 0 then
			scatter(new, spots, folder)
		end
	end
	job = new
end

function AilmentService.Legs(player: Player?): number
	return if player then Ailments.legs(player:GetAttribute("Clung") :: number?) else 1
end

local function hiccups(now: Job, clock: number, crowd: { { player: Player, root: BasePart } })
	local out: { [Player]: boolean } = {}
	for _, one in crowd do
		local player, root = one.player, one.root
		if player:GetAttribute("Swallowed") then
			continue
		end
		out[player] = true
		local mine = now.hics[player]
		if not mine then
			mine = Ailments.hic(clock, now.random)
			now.hics[player] = mine
		end
		local what = Ailments.hiccup(mine, clock, (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude, now.random)
		if what == "Warn" then
			player:SetAttribute("Hiccup", mine.nextAt)
			once(now, player, "Hiccups")
		elseif what == "Hop" then
			CreatureService.Noise("Clatter", root.Position, Ailments.Hiccup.loud)
		elseif what == "Cured" then
			player:SetAttribute("Hiccup", nil)
			StateService.Tell(player, "HiccupsGone")
		end
	end
	for player in now.hics do -- in the capsule, down or gone: it starts over
		if not out[player] then
			now.hics[player] = nil
			player:SetAttribute("Hiccup", nil)
		end
	end
end

local function sticky(now: Job, clock: number, crowd: { { player: Player, root: BasePart } })
	for player, mine in now.worn do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if player.Parent ~= Players or character ~= mine.character or not root or not humanoid or humanoid.Health <= 0 then
			shake(now, player, clock)
		else
			mine.at = root.CFrame
			if humanoid.Sit then
				table.clear(mine.trail)
			elseif Ailments.jumped(mine.trail, clock, root.Position.Y, root.AssemblyLinearVelocity.Y) then
				shake(now, player, clock)
			end
		end
	end
	if clock < now.lookAt then
		return
	end
	now.lookAt = clock + 0.15
	for _, one in crowd do
		local worn = now.worn[one.player]
		local count = if worn then #worn.pieces else 0
		if count >= Ailments.Sticky.most then
			continue
		end
		local at = one.root.Position
		for _, piece in now.litter do
			local away = piece.home.Position - at
			if not piece.on and clock >= piece.free and math.abs(away.Y) < 6 and away.X * away.X + away.Z * away.Z < Ailments.Sticky.reach ^ 2 then
				stick(now, one.player, one.root, piece)
				break
			end
		end
	end
end

-- crowd: everybody who is out on the map.
function AilmentService.Step(clock: number, openAt: number, crowd: () -> { { player: Player, root: BasePart } })
	local now = job
	if not now then
		return
	end
	if now.has.GiantHeads and clock >= now.headAt then -- also gives a new body today's head
		now.headAt = clock + 0.5
		local size = Ailments.head(clock - openAt)
		for _, player in Players:GetPlayers() do
			head(player, size)
			if size >= Ailments.Head.door and player:GetAttribute("HeadSize") then
				once(now, player, "BigHead")
			end
		end
	end
	if now.has.Hiccups or now.has.Sticky then
		local list = crowd()
		if now.has.Hiccups then
			hiccups(now, clock, list)
		end
		if now.has.Sticky then
			sticky(now, clock, list)
		end
	end
end

return AilmentService
