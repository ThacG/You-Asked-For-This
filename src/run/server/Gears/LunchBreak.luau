--!strict
local Players = game:GetService("Players")
local Stop = require(script.Parent.Parent.LunchClock)
local Services = script.Parent.Parent.Services
local Body = require(script.Parent.Parent.Body)
local Capsule = require(Services.CapsuleService)
local Creatures = require(Services.CreatureService)
local Giants = require(Services.GiantService)
local Floor = require(script.Parent.Parent.Floor)
local Reach = require(script.Parent.Reach)
local Lunch = require(game:GetService("ReplicatedStorage").Run.LunchRules)

local LunchBreak = {}
type Still = { root: BasePart, anchored: boolean, at: CFrame, velocity: Vector3, spin: Vector3 }
type Touch = { prompt: ProximityPrompt, push: Vector3? }
type Cast = { touches: { [any]: Touch }, player: Player, root: BasePart, level: number, hit: number, ends: number, at: Vector3, pin: Part?, resume: ((number) -> ())?, beasts: { any }, people: { [Player]: Still }, giants: { any } }
local casts: { Cast } = {}

local function refuse(at: Vector3, now: number, except: Cast?): string?
	local gap = math.huge
	for _, cast in casts do
		if cast ~= except then gap = math.min(gap, (cast.at - at).Magnitude) end
	end
	return Lunch.refuse((Capsule.Threshold.Position - at).Magnitude, if Reach.Left then Reach.Left(now) else math.huge, gap)
end

function LunchBreak.use(ask: Reach.Ask): string?
	local at = ask.root.Position
	local why = refuse(at, ask.now)
	if why then return why end
	local hit = ask.now + ask.grade.begins
	local ends = hit + ask.grade.lasts
	table.insert(casts, { player = ask.player, root = ask.root, at = at, level = ask.level, hit = hit, ends = ends, touches = {}, people = {}, beasts = {}, giants = {} })
	Reach.tell("LunchBreak", "Cast", ask.player, at, hit, ask.level, { from = ask.now, ends = ends })
	return nil
end

-- The ordinary gear key is on cooldown. The caster can still reach out on any input device.
local function offer(c: Cast, target: any, part: BasePart?)
	if not part then return end
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ActionText, prompt.MaxActivationDistance = "LunchShove", "Shove", Lunch.Touch
	prompt.HoldDuration, prompt.RequiresLineOfSight = 0, true
	local touch: Touch = { prompt = prompt }
	c.touches[target] = touch
	prompt.Triggered:Connect(function(player)
		if player ~= c.player or touch.push or not c.pin or not c.pin.Parent or not part.Parent then return end
		local now = workspace:GetServerTimeNow()
		if now >= c.ends or Body.root(player) ~= c.root or not Reach.able(player, now) then return end
		local gap = part.Position - c.root.Position
		if gap.Magnitude > Lunch.Touch or not Reach.clear(c.root.Position + Reach.Eyes, part.Position) then return end
		local flat = gap * Vector3.new(1, 0, 1)
		touch.push = if flat.Magnitude > 0.01 then flat.Unit else Vector3.zAxis
		prompt.Enabled = false
	end)
	prompt.Parent = part
end

local function free(c: Cast, player: Player, landed: boolean?)
	local still = c.people[player]
	if not still then return end
	c.people[player] = nil
	local root = still.root
	local touch = c.touches[player]
	if touch then
		touch.prompt:Destroy()
		c.touches[player] = nil
	end
	if root.Parent then
		root.Anchored = still.anchored
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = still.velocity, still.spin
		if landed and touch and touch.push and not still.anchored then
			root.AssemblyLinearVelocity = touch.push * 6 + Vector3.yAxis * 18
		end
	end
	player:SetAttribute("LunchBy", nil)
end

local function stop(c: Cast)
	c.pin = Reach.lay("LunchBreak", CFrame.new(c.at), { From = c.hit - Lunch.Hit, Begins = c.hit, Until = c.ends, Reach = Lunch.Reach, By = c.player.UserId, Level = c.level })
	for _, player in Players:GetPlayers() do
		local root = Body.exposed(player)
		if player ~= c.player and root and Lunch.caught(c.at, root.Position) then
			c.people[player] = { root = root, at = root.CFrame, anchored = root.Anchored, velocity = root.AssemblyLinearVelocity, spin = root.AssemblyAngularVelocity }
			root.Anchored = true
			player:SetAttribute("LunchBy", c.player.UserId)
			offer(c, player, root)
		end
	end
	for _, one in Reach.beasts() do
		if not one.prey and Lunch.caught(c.at, one.at) then
			local beast = one.beast
			table.insert(c.beasts, beast)
			Creatures.Lunch(beast, true)
			beast.model:SetAttribute("LunchBy", c.player.UserId)
			offer(c, beast, beast.model.PrimaryPart)
		end
	end
	c.resume = Stop.start(c.at, Lunch.Reach, c.hit)
	Giants.Lunch(c.at, Lunch.Reach, c.giants)
end

local function finish(i: number, now: number, landed: boolean)
	local c = table.remove(casts, i) :: Cast
	if c.pin then c.pin:Destroy() end
	for player in c.people do free(c, player, landed) end
	if c.resume then c.resume(now) end
	for _, beast in c.beasts do
		beast.model:SetAttribute("LunchBy", nil)
		Creatures.Lunch(beast, false)
		local touch = c.touches[beast]
		if touch then
			touch.prompt:Destroy()
			if landed and touch.push and beast.model.Parent then
				local at = beast.model:GetPivot().Position
				if beast.mind.big or (beast.mind.power or 0) >= 3 then
					Creatures.Stick(beast, 0.7)
				else
					local wall = Reach.cast(at, touch.push * 16)
					local to = at + touch.push * (if wall then math.max(0, wall.Distance - 1) else 16)
					local x, z = Floor.map(if Reach.safe(to, 2) then to else at)
					Creatures.Dunk(beast, x, z, 2)
				end
			end
		end
	end
	for _, beast in c.giants do beast.lunch = nil end
	if not landed then Reach.tell("LunchBreak", "Off", c.player, c.at, now, c.level) end
end

function LunchBreak.step(now: number)
	for i = #casts, 1, -1 do
		local c = casts[i]
		for player, still in c.people do
			if Body.root(player) ~= still.root then
				free(c, player)
			else
				if not still.root.Anchored then still.anchored = false end
				still.root.Anchored, still.root.CFrame = true, still.at
			end
		end
		if Body.root(c.player) ~= c.root or not Body.humanoid(c.player) then
			finish(i, now, false)
		elseif now >= c.ends then
			finish(i, now, true)
		elseif not c.pin and now >= c.hit then
			c.at = c.root.Position
			if not Reach.able(c.player, now) or refuse(c.at, now, c) then
				if Reach.Again then Reach.Again(c.player, "LunchBreak") end
				finish(i, now, false)
			else
				stop(c)
			end
		end
	end
end

function LunchBreak.drop(player: Player, now: number)
	for i = #casts, 1, -1 do
		if casts[i].player == player then finish(i, now, false) else free(casts[i], player) end
	end
end

function LunchBreak.clear()
	while #casts > 0 do finish(#casts, workspace:GetServerTimeNow(), false) end
end

return LunchBreak
