--!strict
-- The small rules of the tall halls: the searchlight of the prison, the baskets of the gym, the grip bars of the station, the post tubes
-- of the hospital, the bell pull of the mansion, and the thing in each hall that falls. The server alone decides. Numbers and rules are in shared/Halls, the hall is
-- built by Maps/Halls, and PlaceService runs this beside the rule of the place. Everything it makes lies in the map and goes with it.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Services.CreatureService)
local Floor = require(script.Parent.Floor)
local Halls = require(ReplicatedStorage.Run.Halls)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local Trip = require(ReplicatedStorage.Run.Trip)

local HallActs = {}

type State = {
	map: any, hall: any, row: any, tools: any, now: number, opened: boolean, pressed: { [Player]: number }, prompts: { ProximityPrompt },
	readyAt: number, watch: Halls.Watch, spot: BasePart?, beam: BasePart?, lever: ProximityPrompt?, blinded: { [any]: number }, balls: { any }, bellAt: number, ward: any?,
	wardEnds: number, pulls: { [Player]: any }, house: Halls.Manners, lit: string, knocks: number, pull: ProximityPrompt?, bell: ProximityPrompt?,
	head: { any }?, neck: Vector3?, -- the lamp of the tower: its parts as they were built, and what they turn around
}
local state: State?

local toMap = Floor.map

local function world(now: State, u: number, y: number, v: number): Vector3
	return now.map.place(now.hall.at(u, y, v)).Position
end

-- Where a player is in the hall, and how high their feet are above the ground there.
local function where(now: State, player: Player): (number?, number, number)
	local root, humanoid = Body.root(player), Body.humanoid(player)
	if not root or not humanoid or humanoid.Health <= 0 then
		return nil, 0, 0
	end
	local x, z = toMap(root.Position)
	local u, v = Halls.from(now.hall.box, now.hall.back, x, z)
	return u, v, root.Position.Y - humanoid.HipHeight - root.Size.Y / 2 - CapsuleService.Threshold.Y
end

local function busy(player: Player): boolean
	for _, name in { "Swallowed", "Frozen", "Flight", "Whirled", "Pillowed", "Hidden", "Detention", "Pawed" } do
		if player:GetAttribute(name) then
			return true
		end
	end
	return false
end

-- Every prompt is checked here: this map, the crew under way, hands free, near enough, not too often.
local function may(now: State, player: Player, at: Vector3, reach: number, readyAt: number): boolean
	local root, humanoid = Body.root(player), Body.humanoid(player)
	if state ~= now or not now.opened or not root or now.now - (now.pressed[player] or -100) < Halls.Patience then
		return false
	end
	local person = { alive = humanoid ~= nil and humanoid.Health > 0, busy = busy(player) or now.pulls[player] ~= nil, distance = (root.Position - at).Magnitude }
	if not Halls.may(person, reach, now.now, readyAt) then
		return false
	end
	now.pressed[player] = now.now
	return true
end

local function part(now: State, name: string, size: Vector3, at: Vector3, color: Color3): BasePart
	local one = Instance.new("Part")
	one.Name, one.Size, one.Position, one.Color, one.Material = name, size, at, color, Enum.Material.SmoothPlastic
	one.Anchored, one.CanCollide, one.CanTouch, one.CanQuery, one.CastShadow = true, false, false, false, false
	one.Parent = now.map.folder
	return one
end

local function prompt(now: State, on: BasePart, what: string, action: string, hold: number, run: (Player) -> ()): ProximityPrompt
	local one = Instance.new("ProximityPrompt")
	one.ObjectText, one.ActionText, one.HoldDuration, one.MaxActivationDistance, one.RequiresLineOfSight = what, action, hold, Halls.Reach, false
	one.Triggered:Connect(run)
	one.Parent = on
	table.insert(now.prompts, one)
	return one
end

local function unward(now: State)
	local at = now.ward and table.find(CreatureService.Wards, now.ward)
	if at then
		table.remove(CreatureService.Wards, at)
	end
	now.ward = nil
end

-- Prison ----------------------------------------------------------------------------------------------------------

local rules: { [string]: { load: (State) -> (), step: ((State) -> ())? } } = {}

rules.Search = {
	load = function(now)
		local disc = part(now, "SearchSpot", Vector3.new(0.3, now.row.radius * 2, now.row.radius * 2), world(now, 0, 0.3, 40), Color3.fromHex("FFF1B8"))
		disc.Shape, disc.Material, disc.Transparency = Enum.PartType.Cylinder, Enum.Material.Neon, 0.6
		disc.CFrame = CFrame.new(disc.Position) * CFrame.Angles(0, 0, math.pi / 2)
		now.spot = disc
		disc:AddTag("Glide")
		local beam = part(now, "SearchBeam", Vector3.new(0.6, 0.6, 1), world(now, 0, 30, 40), Color3.fromHex("FFF1B8"))
		beam.Material, beam.Transparency = Enum.Material.Neon, 0.75
		now.beam = beam
		beam:AddTag("Glide")
		local lever = part(now, "TowerLever", Vector3.new(3, 6, 2), world(now, 0, 3, 50), Color3.fromHex("B9343A"))
		if now.hall.has("TowerLever") then
			lever.Transparency = 1
			now.hall.put(lever, "TowerLever", 0, 0, 50)
		end
		now.lever = prompt(now, lever, "Searchlight", "Switch off", 0.6, function(player)
			if may(now, player, lever.Position, Halls.Reach, now.watch.off) then
				now.watch.off = now.now + now.row.off
				table.clear(now.watch.inside)
				StateService.Tell(player, "LightOff")
			end
		end)
	end,
	step = function(now)
		local row, disc, beam = now.row, now.spot :: BasePart, now.beam :: BasePart
		-- It is out for good once its lamp hangs no more or the tower is down.
		local tower, lamp = now.hall.tower, now.map.whale
		if (tower and tower:GetAttribute("Broken")) or (lamp and lamp.home:GetAttribute("Falls")) then
			now.watch.off = math.huge
			if now.lever then
				now.lever.Enabled = false
			end
		end
		local lit = now.now >= now.watch.off and disc.Parent ~= nil
		disc.Transparency, beam.Transparency = if lit then 0.6 else 1, if lit then 0.75 else 1
		if not lit then
			table.clear(now.watch.inside)
			return
		end
		local u, v = Halls.spot(row, now.now)
		local on = world(now, u, 0.3, v)
		disc.CFrame = CFrame.new(on) * CFrame.Angles(0, 0, math.pi / 2)
		-- the lamp on the roof turns after its own light
		local from = world(now, 0, 34, 44)
		if lamp and not now.head then
			local head: { any } = {}
			now.head = head
			local sum, count = Vector3.zero, 0
			for _, item in lamp.home:GetDescendants() do
				if item:IsA("BasePart") then
					table.insert(head, { part = item, home = item.CFrame })
					item:AddTag("Glide")
					sum, count = sum + item.Position, count + 1
				end
			end
			now.neck = if count > 0 then sum / count else from
		end
		if now.neck then
			from = now.neck
			local out, front = (on - from) * Vector3.new(1, 0, 1), world(now, 0, 0, 60) - world(now, 0, 0, 40)
			local swing = CFrame.new(from) * CFrame.Angles(0, math.atan2(-out.X, -out.Z) - math.atan2(-front.X, -front.Z), 0) * CFrame.new(-from)
			for _, item in now.head :: { any } do
				item.part.CFrame = swing * item.home
			end
		end
		beam.Size = Vector3.new(0.6, 0.6, (on - from).Magnitude)
		beam.CFrame = CFrame.lookAt((from + on) / 2, on)
		local people: { [any]: { number } } = {}
		for _, player in Players:GetPlayers() do
			local at, back, high = where(now, player)
			if at and not busy(player) then
				people[player] = { at, back, high }
			end
		end
		local caught = Halls.search(row, now.watch, now.now, people)
		if caught then
			CreatureService.Noise("Clatter", on, row.loud)
			now.tools.everybody("Horn", (caught :: Player).DisplayName)
		end
		local x, z = toMap(on)
		for _, one in CreatureService.Hunters() do
			if (one.x - x) ^ 2 + (one.z - z) ^ 2 < row.radius ^ 2 and now.now >= (now.blinded[one.hunter] or 0) then
				now.blinded[one.hunter] = now.now + row.again
				CreatureService.Lull(one.x, one.z, 0.5, row.blind)
			end
		end
	end,
}

-- School ----------------------------------------------------------------------------------------------------------

local RADIUS = 1.2
local ARC = 12 -- how high a throw goes

local function home(now: State, ball: any)
	ball.flight = nil
	ball.part.CFrame = CFrame.new(world(now, ball.u, RADIUS, ball.v))
	ball.at = { ball.u, ball.v }
	ball.prompt.Enabled = true
end

rules.Basket = {
	load = function(now)
		for i, spot in now.row.balls do
			local ball = part(now, "Ball", Vector3.one * RADIUS * 2, world(now, spot[1], RADIUS, spot[2]), Color3.fromHex("E8782E"))
			ball.Shape = Enum.PartType.Ball
			local entry: any = { part = ball, u = spot[1], v = spot[2], at = { spot[1], spot[2] } }
			entry.prompt = prompt(now, ball, "Ball", "Throw", 0.1, function(player)
				local root = Body.root(player)
				local u, v = where(now, player)
				if entry.flight or not root or not u or not may(now, player, ball.Position, Halls.Reach, 0) then
					return
				end
				-- the way they look, in the hall's own directions
				local x, z = toMap(root.Position + root.CFrame.LookVector * 10)
				local u2, v2 = Halls.from(now.hall.box, now.hall.back, x, z)
				local du, dv = u2 - u, v2 - v
				local hoop = Halls.shot(now.row, entry.at[1], entry.at[2], du, dv)
				local to: { number }
				if hoop then
					local row = now.row.hoops[hoop]
					to = { row[1], row[2], 11 }
				else
					local long = math.max(0.01, math.sqrt(du * du + dv * dv))
					to = { math.clamp(entry.at[1] + du / long * 16, -36, 36), math.clamp(entry.at[2] + dv / long * 16, 24, 76), RADIUS }
				end
				entry.flight = { from = ball.Position, to = world(now, to[1], to[3], to[2]), at = to, hoop = hoop, start = now.now, by = player }
				Trip.start(ball, CFrame.new(ball.Position), CFrame.new(entry.flight.to), now.now, now.row.flight, ARC)
				entry.prompt.Enabled = false
			end)
			now.balls[i] = entry
		end
	end,
	step = function(now)
		local row = now.row
		if now.ward and now.now >= now.wardEnds then
			unward(now)
		end
		for _, ball in now.balls do
			local flight = ball.flight
			if not flight then
				continue
			end
			local share = (now.now - flight.start) / row.flight
			if share < 1 then
				ball.part.CFrame = Trip.at(CFrame.new(flight.from), CFrame.new(flight.to), share, ARC)
			elseif not flight.landed then
				flight.landed = true
				Trip.stop(ball.part)
				ball.part.CFrame = CFrame.new(flight.to)
				ball.at = { flight.at[1], flight.at[2] }
				if flight.hoop then
					if now.now >= now.bellAt then
						now.bellAt = now.now + row.bell
						local x, z = Halls.point(now.hall.box, now.hall.back, 0, 40)
						now.ward, now.wardEnds = { x = x, z = z, wide = row.ward }, now.now + row.gone
						table.insert(CreatureService.Wards, now.ward)
						CreatureService.Noise("Clatter", flight.to, 60)
						now.tools.everybody("BreakBell")
					else
						now.tools.everybody("Basket", flight.by.DisplayName)
					end
				end
			elseif share > 1 + row.settle / row.flight then
				-- a ball that went in, or rolled somewhere silly, comes back to its spot
				if flight.hoop then
					home(now, ball)
				else
					ball.flight, ball.prompt.Enabled = nil, true
				end
			end
		end
	end,
}

-- Station ---------------------------------------------------------------------------------------------------------

local function let(now: State, player: Player)
	local pull = now.pulls[player]
	now.pulls[player] = nil
	local root = Body.root(player)
	if root then
		Trip.stop(root)
	end
	if pull and root and not (player:GetAttribute("Swallowed") or player:GetAttribute("Flight") or player:GetAttribute("Detention") or player:GetAttribute("Pawed")) then -- those hold them now
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
	end
end

rules.Grip = {
	load = function(now)
		local bars = now.row.bars
		for i, spot in bars do
			local bar = part(now, "GripBar", Vector3.new(10, 1, 2), world(now, spot[1], spot[3], spot[2]), Color3.fromHex("FFC933"))
			bar.CFrame = CFrame.lookAlong(bar.Position, now.map.place(now.hall.way).Position - now.map.place(Vector3.zero).Position)
			if now.hall.has("GripBar") then
				bar.Transparency = 1
				now.hall.put(bar, "GripBar", spot[1], spot[3], spot[2])
			end
			prompt(now, bar, "Grip bar", "Pull along", 0, function(player)
				local home = now.map.rooms[now.hall.room]
				if not may(now, player, bar.Position, Halls.Reach, 0) then
					return
				elseif not home or home:GetAttribute("Gravity") ~= "Off" then
					StateService.Tell(player, "Heavy")
					return
				end
				local root = Body.root(player) :: BasePart
				local u, v, y
				if spot[3] < Halls.Gallery then -- up to the gallery
					u, v, y = spot[1], 5, Halls.Gallery + 3.2
				else -- along the glass to the next bar
					local next = i + 1
					while bars[next] == nil or bars[next][3] < Halls.Gallery do
						next = if bars[next] == nil then 1 else next + 1
					end
					u, v, y = bars[next][1], 5, Halls.Gallery + 3.2
				end
				root.Anchored = true
				local pull = { from = root.CFrame, to = CFrame.new(world(now, u, y, v)) * root.CFrame.Rotation, start = now.now }
				now.pulls[player] = pull
				Trip.start(root, pull.from, pull.to, pull.start, now.row.pull)
			end)
		end
	end,
	step = function(now)
		for player, pull in now.pulls do
			local character, root = player.Character, Body.root(player)
			local share = (now.now - pull.start) / now.row.pull
			if not character or not root or busy(player) or share >= 1 then
				if character and root and share >= 1 then
					character:PivotTo(pull.to)
				end
				let(now, player)
			else
				character:PivotTo(pull.from:Lerp(pull.to, share))
			end
		end
	end,
}

-- Hospital --------------------------------------------------------------------------------------------------------

rules.Post = {
	load = function(now)
		local tube = now.hall.tube
		if not tube then
			return
		end
		local send: ProximityPrompt
		send = prompt(now, tube, "Pneumatic post", "Send to the ship", 0.3, function(player)
			if not may(now, player, tube.Position, Halls.Reach, now.readyAt) then
				return
			end
			local ok, why = StorageService.Post(player)
			if ok then
				now.readyAt = now.now + now.row.send
				send.Enabled = false
				StateService.Tell(player, "Posted")
			else
				StateService.Tell(player, why or "NothingToPost")
			end
		end)
		now.spot = send :: any
	end,
	step = function(now)
		if now.spot and now.now >= now.readyAt then
			(now.spot :: any).Enabled = true
		end
	end,
}

-- Mansion ---------------------------------------------------------------------------------------------------------

-- Candles as they were built, brighter, or out. The moonlight stays, so no corner goes black.
local function burn(now: State, how: string)
	now.lit = how
	for _, one in now.hall.candles do
		if not one.bright then
			one.bright, one.range = one.light.Brightness, one.light.Range
		end
		one.light.Brightness = if how == "Dark" then 0 elseif how == "Lit" then one.bright * 2.2 else one.bright
		one.light.Range = if how == "Lit" then math.min(60, one.range + 16) else one.range
		if one.part then
			one.part.Material = if how == "Dark" then Enum.Material.SmoothPlastic else Enum.Material.Neon
			one.part.Color = Color3.fromHex(if how == "Dark" then "4A4038" else "FFB55C")
		end
	end
end

-- Each portrait looks at the loot nearest to it that is not in the ship yet.
local function gaze(now: State)
	local lying = if now.lit == "Lit" then StorageService.Lying() else {}
	for _, eye in now.hall.eyes do
		local best: Vector3?, near = nil, math.huge
		for _, item in lying do
			local far = (item.position - eye.Position).Magnitude
			if far < near and not CapsuleService.Contains(item.position) then
				best, near = item.position, far
			end
		end
		if eye:GetAttribute("LookAt") ~= best then
			eye:SetAttribute("LookAt", best)
		end
	end
end

rules.Manners = {
	load = function(now)
		local row = now.row
		local u, v = row.bell[1], row.bell[2]
		local rope = part(now, "BellPull", Vector3.new(1, 8, 1), world(now, u, Halls.Grand.landing + 6, v), Color3.fromHex("B9343A"))
		if now.hall.has("BellPull") then
			rope.Transparency = 1
			now.hall.put(rope, "BellPull", u, Halls.Grand.landing + 2, v)
		end
		now.bell = prompt(now, rope, "Bell pull", "Ring", 0.6, function(player)
			if may(now, player, rope.Position, Halls.Reach, now.house.ready) and Halls.pull(row, now.house, now.now) then
				burn(now, "Lit")
				local x, z = Halls.point(now.hall.box, now.hall.back, 0, 40)
				local ward = { x = x, z = z, wide = row.ward }
				now.ward = ward
				table.insert(CreatureService.Wards, ward)
				if now.bell then
					now.bell.Enabled = false
				end
				gaze(now)
				now.tools.everybody("CandlesLit")
			end
		end)
		SmashService.Broke = function(x: number, z: number)
			if state == now and now.opened and Halls.inside(now.hall.box, x, z) and Halls.broke(row, now.house, now.now) then
				burn(now, "Dark")
				unward(now)
				gaze(now)
				now.tools.everybody("CandlesOut")
			end
		end
	end,
	step = function(now)
		local how = Halls.candles(now.house, now.now)
		if how ~= now.lit then
			burn(now, how)
			if how ~= "Lit" then
				unward(now)
			end
		end
		gaze(now)
		local bell, stair = now.bell :: ProximityPrompt, now.hall.stair
		if stair and stair:GetAttribute("Broken") then -- the stair is gone, and the bell pull with it
			if bell.Parent then
				(bell.Parent :: Instance):Destroy()
			end
		else
			bell.Enabled = how ~= "Dark" and now.now >= now.house.ready
		end
	end,
}

-- The thing that falls, in every hall -------------------------------------------------------------------------

local function fall(now: State)
	local whale = now.map.whale
	if not whale then
		return
	end
	local fallen = now.row.fall
	local pull: ProximityPrompt
	pull = prompt(now, whale.lever, fallen.what, fallen.action, if fallen.knocks then 0.5 else 1, function(player)
		if not pull.Enabled or not may(now, player, whale.lever.Position, Halls.Reach, 0) then
			return
		end
		if fallen.knocks then
			local count, last = Halls.knock(now.knocks, fallen.knocks)
			now.knocks = count
			if not last then
				StateService.Tell(player, "Knocked", tostring(fallen.knocks - count))
				return
			end
		end
		if SmashService.Whale() then
			pull.Enabled = false
			whale.lever:SetAttribute("Pulled", true)
			now.tools.everybody("HallFalls")
		end
	end)
	now.pull = pull
	SmashService.Landed = function(x: number, z: number, reach: number)
		if state ~= now then
			return
		end
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root then
				local px, pz = toMap(root.Position)
				if (px - x) ^ 2 + (pz - z) ^ 2 < (reach - 2) ^ 2 and root.Position.Y - Floor.at(root.Position) < 8 then
					now.tools.hit(player, now.row.hurts, "Bonked")
				end
			end
		end
		CreatureService.Trip(x, z, reach + 4, fallen.stun or 5, "Whale")
	end
end

-- ---------------------------------------------------------------------------------------------------------------

function HallActs.unload()
	local now = state
	state = nil
	if not now then
		return
	end
	SmashService.Landed = nil
	SmashService.Broke = nil
	for player in table.clone(now.pulls) do
		let(now, player)
	end
	unward(now)
	for _, one in now.prompts do
		one:Destroy()
	end
end

-- After SmashService and CreatureService. tools: everybody and hit, from PlaceService.
function HallActs.load(map: any, tools: any)
	HallActs.unload()
	local hall = map.hall
	if not hall then
		return
	end
	local new: State = {
		map = map, hall = hall, row = hall.row, tools = tools, now = 0, opened = false, pressed = {}, prompts = {}, readyAt = 0,
		house = Halls.manners(), lit = "Normal", knocks = 0,
		watch = Halls.watch(), blinded = {}, balls = {}, bellAt = 0, wardEnds = 0, pulls = {},
	}
	state = new
	rules[hall.row.rule].load(new)
	fall(new)
end

function HallActs.open(now: number)
	if state then
		state.now, state.opened = now, true
	end
end

function HallActs.step(now: number)
	local current = state
	if current and current.opened then
		current.now = now
		-- however it came down, its prompt goes with it
		local whale = current.map.whale
		if current.pull and whale and whale.home:GetAttribute("Falls") then
			current.pull.Enabled = false
		end
		local rule = rules[current.row.rule]
		if rule.step then
			rule.step(current)
		end
	end
end

function HallActs.remove(player: Player) -- they left the game
	if state then
		state.pulls[player] = nil
		state.pressed[player] = nil
	end
end

function HallActs.Look(): any -- for tests
	return state
end

return HallActs
