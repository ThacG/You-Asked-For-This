--!strict
-- What the volcano does: the lava climbs with the clock, pumps hold it, barrels cool a piece of a stream, vents and the lift carry uphill.
-- The server alone decides where the lava is and whom it catches. LavaController only draws it. PlaceService runs this.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Body)
local CarryService = require(script.Parent.Services.CarryService)
local CreatureService = require(script.Parent.Services.CreatureService)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local Treasures = require(ReplicatedStorage.Run.Treasures)
local Trip = require(ReplicatedStorage.Run.Trip)
local Grid = require(script.Parent.Creatures.Grid)
local Stop = require(script.Parent.LunchClock)
local Meets = require(ReplicatedStorage.Run.Meets)
local Volcano = require(ReplicatedStorage.Run.Volcano)

local AGAIN = 4 -- seconds before somebody is told again that it is hot
local SMOKE = 3 -- and how long the trousers smoke
local STONE = 8 -- seconds a caught hunter stands as black stone
local UPHILL = 18 -- studs a second of the thing to catch
local STAYS = { Parcel = true, Mug = true, Cash = true } -- what a task needs never sinks

type State = {
	land: any, clock: any, foot: { [number]: number }, began: number?, crusts: { { rect: any, over: number, part: BasePart, rain: boolean? } },
	stones: { { part: BasePart, over: number } }, warned: { [number]: boolean }, gone: { [number]: boolean }, smoked: { [Player]: number }, bites: { [Player]: number },
	lift: { riders: { Player }, item: number?, since: number, basket: BasePart }?, blown: number, last: number?, looked: number, prey: { x: number, z: number }?,
	cage: { [BasePart]: CFrame }, -- the model of the cage and where it stands at the bottom
	off: Vector3, -- how far the model hangs beside the middle of the tower. Riders and the floor go by it
	parts: { Instance }, cells: { any }, -- the pieces of the streams. SmashService knows a pit by its table, so they are made once
}

return function(tools: any): { [string]: any }
	local toMap = tools.toMap

	local function busy(player: Player): boolean
		return (player:GetAttribute("Swallowed") or player:GetAttribute("Flight") or player:GetAttribute("Whirled") or player:GetAttribute("Detention") or player:GetAttribute("Pawed")) and true or false
	end

	local function floorY(now: any): number
		return now.map.folder:GetAttribute("FloorY")
	end

	local function share(state: State): number
		return Volcano.share(state.clock)
	end

	local function crusts(state: State): { any }
		local list = {}
		for _, one in state.crusts do
			table.insert(list, one.rect)
		end
		return list
	end

	local function burns(state: State, x: number, z: number, y: number?): boolean
		return Volcano.burns(state.land, share(state), x, z, y, crusts(state))
	end

	-- Dry ground a player can stand and walk on, near where the lava caught them and uphill of it.
	local function shore(now: any, x: number, z: number): (number, number)
		local state: State = now.lava
		local layout = now.map.layout
		local sx, sz = Volcano.shore(state.land, share(state), x, z)
		for ring = 0, 24 do
			for i = -ring, ring do
				for _, off in { { i, -ring }, { i, ring }, { -ring, i }, { ring, i } } do
					local column, row = math.round((sx + layout.Half) / layout.Step) + off[1], math.round(sz / layout.Step) + off[2]
					local cx, cz = column * layout.Step - layout.Half, row * layout.Step
					if state.foot[row * layout.Side + column + 1] and not burns(state, cx, cz) then
						return cx, cz
					end
				end
			end
		end
		return 0, 12 -- beside the capsule
	end

	-- At this height of the map, standing on the ground.
	local function ground(now: any, x: number, z: number, up: number?): Vector3
		return now.map.place(Vector3.new(x, (up or 0) - 0.1, z)).Position
	end

	-- At a height of its own above the highest terrace, whatever the ground below does.
	local function level(now: any, x: number, z: number, up: number): Vector3
		return ground(now, x, z, up - Volcano.height((now.lava :: State).land, x, z))
	end

	local function put(now: any, player: Player, x: number, z: number)
		local character, root, humanoid = player.Character, Body.root(player), Body.humanoid(player)
		if character and root and humanoid then
			Body.unseat(character)
			character:PivotTo(CFrame.new(ground(now, x, z, humanoid.HipHeight + root.Size.Y / 2 + 0.3)))
		end
	end

	local function make(now: any, name: string, size: Vector3, at: Vector3, color: string, material: Enum.Material): Part
		local part = Instance.new("Part")
		part.Name, part.Size, part.CFrame, part.Color, part.Material = name, size, CFrame.new(at), Color3.fromHex(color), material
		part.Anchored, part.CanTouch = true, false
		part.Parent = now.map.folder
		table.insert(now.lava.parts, part)
		return part
	end

	-- The lava itself ------------------------------------------------------------------------------------------

	-- A lost terrace is a pit: nothing that hunts walks there any more.
	local function band(state: State, k: number): any
		local from, to = Volcano.Rims[k - 1], Volcano.Rims[k] or Volcano.Back
		return { x = (state.land.left + state.land.right) / 2, z = (from + to) / 2 + 1, w = state.land.right - state.land.left, d = to - from - 2, wades = Volcano.Big }
	end

	local function clock(now: any)
		local state: State = now.lava
		local folder = now.map.folder
		Volcano.tick(state.clock, now.now)
		folder:SetAttribute("LavaLevel", Volcano.level(share(state)))
		local k, seconds = Volcano.warning(state.clock, now.now)
		if k and seconds then
			folder:SetAttribute("Warn", k)
			folder:SetAttribute("WarnAt", workspace:GetServerTimeNow() + seconds)
			if not state.warned[k] then
				state.warned[k] = true
				tools.everybody("LavaWarn")
			end
		else
			folder:SetAttribute("Warn", nil)
			folder:SetAttribute("WarnAt", nil)
		end
		for _, one in { 4, 3, 2 } do
			if not state.gone[one] and Volcano.flooded(one, share(state)) then
				state.gone[one] = true
				SmashService.Pit(band(state, one), true)
				CreatureService.Reroute()
				for index, spot in now.spots do -- drowned pumps, barrels and the foot of the lift do nothing more
					if Volcano.terrace(spot.at.z) == one and spot.prompt then
						tools.rest(now, index, math.huge)
					end
				end
			end
		end
		local sign = now.map.folder:FindFirstChild("LavaSign", true)
		local label = sign and (sign :: Instance):FindFirstChild("Level", true)
		if label and label:IsA("TextLabel") then
			local percent = math.floor(math.min(1, share(state) / Volcano.Gone[2]) * 100)
			label.Text = if state.clock.held > now.now then `LAVA {percent}%: PUMPED` else `LAVA {percent}%`
		end
	end

	local function walkers(now: any)
		local state: State = now.lava
		for _, player in Players:GetPlayers() do
			local root, humanoid = Body.root(player), Body.humanoid(player)
			local wades = false
			if root and humanoid and humanoid.Health > 0 and not busy(player) and not Stop.inside(root.Position) and not (state.lift and table.find(state.lift.riders, player)) then
				local x, z = toMap(root.Position)
				local feet = root.Position.Y - humanoid.HipHeight - root.Size.Y / 2 - floorY(now)
				wades = burns(state, x, z, feet)
				if wades and now.now >= (state.bites[player] or 0) then
					state.bites[player] = now.now + Volcano.Bite
					player:SetAttribute("Smoke", workspace:GetServerTimeNow() + SMOKE)
					if now.now - (state.smoked[player] or -AGAIN) >= AGAIN then
						state.smoked[player] = now.now
						StateService.Tell(player, "LavaHop")
					end
					local deep = if Volcano.flooded(Volcano.terrace(z), share(state)) then Volcano.level(share(state)) - feet else 0
					tools.burn(player, Volcano.cost(deep))
				end
			end
			local pace = if wades then Volcano.Pace else nil
			if player:GetAttribute("Wade") ~= pace then
				player:SetAttribute("Wade", pace)
			end
		end
		-- Somebody who is down rides a black slab to the new shore.
		CarryService.Refloat(function(position: Vector3): CFrame?
			local x, z = toMap(position)
			if not burns(state, x, z) then
				return nil
			end
			local sx, sz = shore(now, x, z)
			local slab = make(now, "Slab", Vector3.new(7, 0.4, 7), ground(now, sx, sz, 0.1), "26222A", Enum.Material.Slate)
			slab.CanCollide = false
			tools.everybody("LavaSlab")
			return CFrame.new(ground(now, sx, sz, 1))
		end)
	end

	local function hunters(now: any)
		local state: State = now.lava
		for _, beast in CreatureService.Hunters() do
			if beast.walls or beast.under or (beast.body or 3) >= Volcano.Big or not burns(state, beast.x, beast.z) then
				continue
			end
			local x, z = Volcano.shore(state.land, share(state), beast.x, beast.z)
			CreatureService.Dunk(beast.hunter, x, z, STONE)
			local stone = make(now, "Stone", Vector3.new(3, 5, 3), ground(now, x, z, 2.5), "1E1A26", Enum.Material.Basalt)
			stone.Transparency, stone.CanCollide, stone.CanQuery = 0.35, false, false
			table.insert(state.stones, { part = stone, over = now.now + STONE })
		end
	end

	-- What lies where the lava comes sinks, except what a task needs.
	local function loot(now: any)
		local state: State = now.lava
		if now.now - state.looked < 0.5 then
			return
		end
		state.looked = now.now
		for _, item in StorageService.Lying() do
			local x, z = toMap(item.position)
			if (state.lift and state.lift.item == item.id) or not burns(state, x, z) then
				continue
			end
			local row = StorageService.Ledger().items[item.id]
			local kind = if row then row.kind else ""
			if STAYS[kind] or string.sub(kind, 1, 6) == "Trophy" or string.sub(kind, 1, 4) == "Tool" or (Treasures.special(kind) and kind ~= "WarmEgg") then
				local sx, sz = shore(now, x, z)
				StorageService.Return(item.id, ground(now, sx, sz))
			else
				StorageService.Eat(item.id)
			end
		end
	end

	local function eggs()
		local holders: { [any]: boolean } = {}
		for _, item in StorageService.Ledger().items do
			if item.kind == "WarmEgg" and item.place == "Hand" and item.owner ~= nil then
				holders[item.owner] = true
			end
		end
		for _, player in Players:GetPlayers() do
			player:SetAttribute("EggGlow", (holders[player.UserId] or holders[player]) and true or nil)
		end
	end

	-- The thing to catch always walks uphill ahead of the lava.
	local function target(now: any, dt: number)
		local state: State = now.lava
		local warned = now.map.folder:GetAttribute("Warn")
		tools.uphill(function(x: number, z: number): (number?, number?)
			local own = state.prey
			if own and (own.x - x) ^ 2 + (own.z - z) ^ 2 < 100 then
				x, z = own.x, own.z
			end
			local k = Volcano.terrace(math.max(0, z))
			if burns(state, x, z) then
				state.prey = nil
				return shore(now, x, z)
			end
			if k <= 1 or (k ~= warned and not Volcano.flooded(k, share(state))) then
				state.prey = nil
				return nil, nil
			end
			local rim = Volcano.Rims[k - 1]
			local ramp = Volcano.way(state.land, rim, x, z) or x
			local tz = if math.abs(x - ramp) > 6 then rim + Volcano.Ramp.long + 4 else rim - 8
			local dx, dz = ramp - x, tz - z
			local far = math.max(0.01, math.sqrt(dx * dx + dz * dz))
			local step = math.min(far, UPHILL * dt)
			state.prey = { x = x + dx / far * step, z = z + dz / far * step }
			return state.prey.x, state.prey.z
		end)
	end

	-- Ways up ------------------------------------------------------------------------------------------------

	local function vents(now: any)
		local state: State = now.lava
		local blows, wait = Volcano.blows(now.now - (state.began :: number))
		now.map.folder:SetAttribute("Blow", workspace:GetServerTimeNow() + wait)
		if blows <= state.blown then
			return
		end
		state.blown = blows
		for _, vent in state.land.vents do
			local x, z = Volcano.up(state.land, vent.x, vent.z)
			if not x or not z or Volcano.flooded(Volcano.terrace(vent.z), share(state)) then
				continue
			end
			for _, player in Players:GetPlayers() do
				local root, humanoid = Body.root(player), Body.humanoid(player)
				if root and humanoid and not busy(player) then
					local px, pz = toMap(root.Position)
					local feet = root.Position.Y - humanoid.HipHeight - root.Size.Y / 2 - floorY(now)
					if (px - vent.x) ^ 2 + (pz - vent.z) ^ 2 < Volcano.VentWide ^ 2 and feet < Volcano.height(state.land, vent.x, vent.z) + 3 then
						put(now, player, x, z)
						StateService.Tell(player, "Vented")
					end
				end
			end
			for _, beast in CreatureService.Hunters() do
				if (beast.x - vent.x) ^ 2 + (beast.z - vent.z) ^ 2 < Volcano.VentWide ^ 2 and not beast.walls and not beast.under and (beast.body or 3) < Volcano.Big then
					CreatureService.Dunk(beast.hunter, x, z, 1)
				end
			end
		end
	end

	local function ride(now: any)
		local state: State = now.lava
		local lift = state.lift
		if not lift then
			return
		end
		local way = state.land.lift
		local t = math.clamp((now.now - lift.since) / Volcano.Lift, 0, 1)
		local x, z = way.x + (way.topX - way.x) * t, way.z + (way.topZ - way.z) * t
		local up = Volcano.floor(4) * (1 - t) + 0.5
		local first, moved = not lift.basket:GetAttribute("Trip"), level(now, x, z, up) - ground(now, way.x, way.z, 0.5)
		local goes = level(now, way.topX, way.topZ, 0.5) - level(now, way.x, way.z, Volcano.floor(4) + 0.5)
		local function trip(part: BasePart, from: CFrame) -- so that every screen draws the steps in between
			if first then
				Trip.start(part, from, from + goes, lift.since, Volcano.Lift)
			end
		end
		trip(lift.basket, CFrame.new(ground(now, way.x, way.z, 0.5) + state.off))
		lift.basket.CFrame = CFrame.new(level(now, x, z, up) + state.off)
		for part, home in state.cage do
			trip(part, home)
			part.CFrame = home + moved
		end
		for i, player in lift.riders do
			local root, humanoid = Body.root(player), Body.humanoid(player)
			local character = player.Character
			if root and humanoid and character then
				character:PivotTo(CFrame.new(level(now, x + (i - 1.5) * 2.4, z, up + humanoid.HipHeight + root.Size.Y / 2 + 0.3) + state.off))
				trip(root, CFrame.new(level(now, way.x + (i - 1.5) * 2.4, way.z, Volcano.floor(4) + 0.5 + humanoid.HipHeight + root.Size.Y / 2 + 0.3) + state.off))
				root.Anchored = t < 1
				if t >= 1 then
					Trip.stop(root)
					put(now, player, x + (i - 1.5) * 4, z + 6)
				end
			end
		end
		if lift.item then
			StorageService.Float(lift.item, level(now, x, z, up) + state.off)
			if t >= 1 then
				StorageService.Return(lift.item, ground(now, x, z + 6))
			end
		end
		if t >= 1 then
			Trip.stop(lift.basket)
			lift.basket.CFrame = CFrame.new(ground(now, way.x, way.z, 0.5) + state.off)
			for part, home in state.cage do
				Trip.stop(part)
				part.CFrame = home
			end
			state.lift = nil
		end
	end

	local function board(now: any, player: Player)
		local state: State = now.lava
		if state.lift or Volcano.flooded(4, share(state)) then
			return
		end
		local way = state.land.lift
		local riders, item = { player }, nil :: number?
		local cx, cz = toMap(ground(now, way.x, way.z) + state.off)
		for _, other in Players:GetPlayers() do
			local root, humanoid = Body.root(other), Body.humanoid(other)
			if other ~= player and #riders < Volcano.Riders and root and humanoid and humanoid.Health > 0 and not busy(other) then
				local x, z = toMap(root.Position)
				if (x - cx) ^ 2 + (z - cz) ^ 2 < (Volcano.Basket + 4) ^ 2 then
					table.insert(riders, other)
				end
			end
		end
		if #riders == 1 then -- alone, a heavy thing fits in beside you
			for _, lying in StorageService.Lying() do
				local x, z = toMap(lying.position)
				if lying.heavy and (x - cx) ^ 2 + (z - cz) ^ 2 < (Volcano.Basket + 4) ^ 2 then
					item = lying.id
					break
				end
			end
		end
		local basket = now.map.folder:FindFirstChild("LiftBasket") :: Part
		state.lift = { riders = riders, item = item, since = now.now, basket = basket }
		StateService.Tell(player, "Lifted")
	end

	local function harden(now: any, best: any, lasts: number, rain: boolean?)
		local state: State = now.lava
		for _, one in state.crusts do
			if one.rect == best then
				one.over = math.max(one.over, now.now + lasts)
				if not rain then one.rain = nil end
				return
			end
		end
		local y = Volcano.floor(Volcano.terrace(best.z))
		local part = make(now, "Crust", Vector3.new(best.w + 1, 0.5, best.d), level(now, best.x, best.z, y + 0.6), "26222A", Enum.Material.Basalt)
		table.insert(state.crusts, { rect = best, over = now.now + lasts, part = part, rain = rain })
		SmashService.Pit(best, false)
		CreatureService.Reroute()
	end

	-- Choose once per cycle. A rising lake must never move an advertised crossing.
	local function rain(now: any, dt: number)
		local state, folder = now.lava, now.map.folder
		local open = folder:GetAttribute("OpenAt")
		if not folder:GetAttribute("MeetFlood") or not open then
			if state.clouds then
				state.clouds, state.cycle, Grid.Steam = nil, nil, nil
				for _, one in state.crusts do
					if one.rain then one.over = now.now end
				end
			end
			return
		end
		local row = Meets.Rows.Flood.Volcano
		local cycle = math.floor((now.now-open)/row.every)
		if state.cycle ~= cycle or state.open ~= open then
			local kept = {}
			-- Lunch can leave an earlier crossing on the clock.
			if state.open == open then
				for _, p in state.clouds do
					if p.age < row.warn + row.lasts then table.insert(kept, p) end
				end
			end
			state.open, state.cycle, state.clouds = open, cycle, kept
			local random = Random.new(folder:GetAttribute("Seed") + cycle*131)
			local function cloud(x: number, z: number, cell: any?)
				if z < 34 or #state.clouds >= row.clouds then return end
				table.insert(state.clouds, { x = x, z = z, r = random:NextInteger(row.small, row.big)/2, cell = cell, age = 0 })
			end
			for _, stream in state.land.streams do
				local choices = {}
				for _, cell in state.cells do
					if stream.x == cell.x and cell.d >= 6 and cell.z >= 34 and (cell.z % 80) > 10 and (cell.z % 80) < 74 and not Volcano.flooded(Volcano.terrace(cell.z), share(state)) then
						local free = true
						for _, one in state.crusts do
							if one.rect == cell then free = false end
						end
						if free then table.insert(choices, cell) end
					end
				end
				if #choices > 0 then
					local cell = choices[random:NextInteger(1, #choices)]
					cloud(cell.x, cell.z, cell)
				end
			end
			local edge = Volcano.lowestDry(share(state))*80
			cloud(random:NextInteger(state.land.left+10, state.land.right-10), edge, nil)
			Grid.Steam = function(a, b)
				for _, p in state.clouds do
					if p.live and p.age < row.warn + row.steam and Meets.crosses(a, b, p.x, p.z, p.r) then return true end
				end
				return false
			end
		end
		local messages = {}
		for _, p in state.clouds do
			local y = Volcano.floor(Volcano.terrace(p.z))
			local paused = Stop.inside(level(now, p.x, p.z, y+2))
			if not paused then
				p.age += dt
			end
			local left = row.warn + row.lasts - p.age
			p.live = not paused and p.age >= row.warn and left > 0 and not Volcano.flooded(Volcano.terrace(p.z), share(state))
			if p.live and p.cell and not p.made then
				harden(now, p.cell, row.lasts, true)
				p.made = true
			end
			if paused and p.made then
				for _, one in state.crusts do
					if one.rect == p.cell and one.rain then one.over += dt end
				end
			end
			if not paused and (p.age < row.warn or p.live) then
				local stage = if not p.live then 0 elseif p.age < row.warn + row.steam then 1 elseif left <= row.crack and p.cell then 2 else 3
				if stage == 3 then continue end
				table.insert(messages, table.concat({ p.x, p.z, y, p.r, stage, if p.cell then p.cell.d else 0 }, ","))
			end
		end
		local value = table.concat(messages, ";")
		if value ~= folder:GetAttribute("Steam") then folder:SetAttribute("Steam", value) end
	end

	local function tip(now: any, index: number, player: Player)
		local state: State = now.lava
		local at = now.spots[index].at
		local best: any, far = nil, math.huge
		for _, cell in state.cells do
			local off = (cell.x - at.x) ^ 2 + (cell.z - at.z) ^ 2
			if off < far then
				best, far = cell, off
			end
		end
		if not best or Volcano.flooded(Volcano.terrace(best.z), share(state)) then
			return
		end
		harden(now, best, Volcano.Crust)
		tools.rest(now, index, math.huge)
		StateService.Tell(player, "Crusted")
	end

	local function melt(now: any)
		local state: State = now.lava
		for i = #state.crusts, 1, -1 do
			local one = state.crusts[i]
			if now.now >= one.over then
				table.remove(state.crusts, i)
				one.part:Destroy()
				SmashService.Pit(one.rect, true)
				CreatureService.Reroute()
			end
		end
		for i = #state.stones, 1, -1 do
			if now.now >= state.stones[i].over then
				state.stones[i].part:Destroy()
				table.remove(state.stones, i)
			end
		end
	end

	return { Lava = {
		load = function(now: any)
			local plan, layout = now.map.plan, now.map.layout
			local land = plan.volcano
			local solid = table.clone(plan)
			solid.walls = table.clone(plan.walls)
			for _, cell in Volcano.cells(land) do
				table.insert(solid.walls, cell)
			end
			now.lava = {
				land = land, clock = Volcano.clock(300), foot = layout.walk(solid, layout.Body.Player), crusts = {}, stones = {}, warned = {}, gone = {},
				smoked = {}, bites = {}, blown = 0, looked = 0, parts = {}, cage = {}, off = Vector3.new(0, 0, 0), cells = Volcano.cells(land),
			}
			local state: State = now.lava
			for _, cell in state.cells do
				(cell :: any).wades = Volcano.Big
				SmashService.Pit(cell, true)
			end
			CreatureService.Reroute()
			local way = land.lift
			local basket = make(now, "LiftBasket", Vector3.new(6, 0.5, 6), ground(now, way.x, way.z, 0.5), "6A5A48", Enum.Material.DiamondPlate)
			basket.CanCollide = false
			-- With the model there, its cage is what rides and the plain floor is only the mark it is moved by.
			local low, high = nil :: Vector3?, nil :: Vector3?
			for _, item in now.map.folder:GetDescendants() do
				if item.Name == "LiftCage" and item:IsA("BasePart") then
					low, high = (low or item.Position):Min(item.Position), (high or item.Position):Max(item.Position)
					state.cage[item] = item.CFrame
					basket.Transparency = 1
				end
			end
			if low and high then
				local middle = (low + high) / 2 - basket.Position
				state.off = Vector3.new(middle.X, 0, middle.Z)
				basket.CFrame = CFrame.new(basket.Position + state.off)
			end
			for index, spot in now.spots do
				local prompt = spot.prompt
				if prompt and spot.at.kind == "Pump" then
					prompt.ActionText, prompt.HoldDuration = "Turn the pump", now.row.hold
				elseif prompt and spot.at.kind == "Barrel" then
					prompt.ActionText, prompt.HoldDuration = "Tip it in", 1
				elseif prompt and spot.at.kind == "Lift" then
					prompt.ActionText, prompt.HoldDuration = "Ride up", 0.5
				end
			end
			now.map.folder:SetAttribute("LavaLevel", Volcano.Low)
			now.map.folder:SetAttribute("Terraces", Vector3.new(land.left, land.right, Volcano.Back))
			now.map.folder:SetAttribute("StreamBanks", Vector3.new(land.streams[1].x, land.streams[2].x, land.streams[1].z0))
		end,
		use = function(now: any, index: number, player: Player)
			local state: State = now.lava
			local at = now.spots[index].at
			if Volcano.flooded(Volcano.terrace(at.z), share(state)) then
				return
			end
			if at.kind == "Pump" then
				Volcano.pump(state.clock, now.now)
				tools.rest(now, index, math.huge)
				tools.everybody("Pumped")
				CreatureService.Noise("Clatter", now.spots[index].part.Position, now.row.loud)
			elseif at.kind == "Barrel" then
				tip(now, index, player)
			elseif at.kind == "Lift" then
				board(now, player)
			end
		end,
		step = function(now: any, at: number)
			local state: State = now.lava
			if not state.began then
				state.began = at
				state.clock = Volcano.clock(now.lasts or 300)
			end
			local dt = math.clamp(at - (state.last or at), 0, 0.5)
			state.last = at
			clock(now)
			rain(now, dt)
			melt(now)
			ride(now)
			walkers(now)
			hunters(now)
			loot(now)
			eggs()
			target(now, dt)
			vents(now)
		end,
		unload = function(now: any)
			Grid.Steam = nil
			local state: State? = now.lava
			if state then
				for _, part in state.parts do
					part:Destroy()
				end
				for _, player in if state.lift then state.lift.riders else {} do
					local root = Body.root(player)
					if root then
						Trip.stop(root)
						root.Anchored = false
					end
				end
				state.lift = nil
			end
			for _, player in Players:GetPlayers() do
				player:SetAttribute("Smoke", nil)
				player:SetAttribute("Wade", nil)
				player:SetAttribute("EggGlow", nil)
			end
		end,
	} }
end
