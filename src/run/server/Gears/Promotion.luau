--!strict
-- Promotion: somebody grows into a giant, tramples what is in the way and shrinks again. The body jumps to its full size here at the hit
-- and back at the end. What lies between is drawn by every screen, see GearFxPromotion. Who grows stands still and cannot be touched.
local Body = require(script.Parent.Parent.Body)
local Floor = require(script.Parent.Parent.Floor)
local Services = script.Parent.Parent.Services
local Capsule = require(Services.CapsuleService)
local Creatures = require(Services.CreatureService)
local Giants = require(Services.GiantService)
local Smash = require(Services.SmashService)
local Storage = require(Services.StorageService)
local Reach = require(script.Parent.Reach)

local Promotion = {}
local flat = Vector3.new(1, 0, 1)
type Cast = { character: Model, scale: number, hit: number, stops: number, ends: number?, grade: any, level: number,
	size: number, high: number, human: Humanoid?, still: boolean, at: Vector3, distance: number, foot: number, grown: boolean, next: number }
local casts: { [Player]: Cast } = {}

local function close(at: Vector3): boolean
	return ((at - Capsule.Threshold.Position) * flat).Magnitude <= 30
end

local STILL = 1.3 -- seconds after the hit: the film is over then

local function room(feet: Vector3, high: number, size: number): number
	return math.min(size, (Reach.high(feet) - 1.6) / high)
end

function Promotion.use(ask: Reach.Ask): string?
	local p, g = ask.player, ask.grade
	local feet = Reach.ground(ask.root.Position, 12)
	if not feet then return "GearRoom" end
	if close(feet) then return "GearHome" end
	local character = p.Character :: Model
	local scale = character:GetScale()
	local head = character:FindFirstChild("Head")
	local high = if head and head:IsA("BasePart") then math.max(3, head.Position.Y + head.Size.Y / 2 - feet.Y) else 5 * scale
	local size = room(feet, high, g.size)
	if size < 1.8 then return "GearRoom" end
	local hit = ask.now + g.begins
	local human = Body.humanoid(p)
	if human then Body.hold(human, "Promotion") end
	p:SetAttribute("FormsStill", true)
	p:SetAttribute("AwayTill", hit + 0.6)
	casts[p] = { character = character, scale = scale, hit = hit, stops = hit + g.lasts, grade = g, level = ask.level,
		size = size, high = high, human = human, still = true, at = feet, distance = 0, foot = 1, grown = false, next = hit }
	Reach.tell("Promotion", "Cast", p, feet, hit, ask.level, { from = ask.now, stops = hit + g.lasts, size = size, high = high * size, scale = scale, over = math.clamp((Reach.high(feet) - 0.5) / (high * size), 1, 1.12), stride = g.stride * size })
	return nil
end

local function stomp(p: Player, c: Cast, at: Vector3, now: number)
	local radius = c.size * 1.3
	Reach.tell("Promotion", "Step", p, at, now, c.level, { foot = c.foot, size = c.size })
	c.foot = 3 - c.foot
	local x, z = Floor.map(at)
	if Reach.safe(at, radius) then
		local power = math.clamp(math.floor(c.size), 2, 4)
		Smash.Crush(x, z, radius, power)
		Smash.Breach(x, z, radius * 1.6, power)
	end
	local function under(pos: Vector3): boolean
		return math.abs(pos.Y - at.Y) < 8 and ((pos - at) * flat).Magnitude <= radius
	end
	for _, one in Reach.beasts() do
		if under(one.at) then
			if one.prey then
				one.beast.bounce = Creatures.Clock()
			else
				Creatures.Apply(one.beast, p, "Promotion", c.grade.flat, Vector3.yAxis)
			end
		end
	end
	Giants.Flinch(x, z, radius, 1, 2 * c.high * c.size)
	for _, mate in Reach.mates(p, now) do
		if under(mate.at) then
			Reach.tell("Promotion", "Bounce", p, mate.at, now, c.level, { who = mate.player.UserId, push = Vector3.yAxis * 32 })
		end
	end
	for _, item in Storage.Lying() do
		if under(item.position) then Storage.Hop(item.id) end
	end
end

local function free(p: Player, c: Cast)
	if not c.still then return end
	c.still = false
	if c.human then Body.free(c.human, "Promotion") end
	p:SetAttribute("FormsStill", nil)
	p:SetAttribute("AwayTill", nil)
end

function Promotion.drop(p: Player, now: number)
	local c = casts[p]
	if not c then return end
	casts[p] = nil
	free(p, c)
	p:SetAttribute("Promoted", nil)
	if c.grown then c.character:ScaleTo(c.scale) end
	Reach.tell("Promotion", "Off", p, c.at, now, c.level)
end

function Promotion.step(now: number)
	for p, c in casts do
		if now < c.next then continue end
		c.next = now + 0.099
		local root = Body.root(p)
		if not root or p.Character ~= c.character or (c.ends and now >= c.ends) then
			Promotion.drop(p, now)
			continue
		end
		local feet = Reach.ground(root.Position, 4 * c.size + 4)
		if not c.grown then
			local human = Body.humanoid(p)
			if not feet or close(root.Position) or not human or human.SeatPart then Promotion.drop(p, now) continue end
			c.size = room(feet, c.high, c.size)
			if c.size < 1.8 then Promotion.drop(p, now) continue end
			c.at, c.grown = feet, true
			c.character:ScaleTo(c.scale * c.size)
			p:SetAttribute("Promoted", c.size)
			Reach.put(p, feet)
			stomp(p, c, feet, now)
		elseif c.ends then
			p:SetAttribute("Promoted", 1 + (c.size - 1) * (c.ends - now) / c.grade.shrink)
		elseif now >= c.stops or close(root.Position) then
			c.ends = now + c.grade.shrink
			free(p, c)
			Reach.tell("Promotion", "Shrink", p, root.Position, now, c.level, { ends = c.ends })
		elseif feet then
			if now >= c.hit + 0.6 and p:GetAttribute("AwayTill") and c.still then p:SetAttribute("AwayTill", nil) end
			if now >= c.hit + STILL then free(p, c) end
			c.distance += ((feet - c.at) * flat).Magnitude
			c.at = feet
			local stride = c.grade.stride * c.size
			if c.distance >= stride then
				c.distance %= stride
				stomp(p, c, feet + root.CFrame.RightVector * (if c.foot == 1 then -0.5 else 0.5) * c.size, now)
			end
		end
	end
end

function Promotion.clear()
	for p in casts do Promotion.drop(p, workspace:GetServerTimeNow()) end
end

return Promotion
