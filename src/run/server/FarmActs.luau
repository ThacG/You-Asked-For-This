--!strict
-- The tractor of the farm. The rules of the drive are in shared/Tractor, where it stands comes from the plan. The server moves it and decides
-- who sits on it. A driver sends where to steer and how much gas, everything else they send is ignored. VehicleController draws it.
-- PlaceService runs this.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Services.CreatureService)
local Grid = require(script.Parent.Creatures.Grid)
local ShopDress = require(script.Parent.Maps.ShopDress)
local Smash = require(script.Parent.Smash)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local Tractor = require(ReplicatedStorage.Run.Tractor)
local Vehicles = require(ReplicatedStorage.Run.Vehicles)

local SOFT = { Light = true, Firm = true, Tall = true } -- what it drives through. Trees, houses and the barn are none of these
local YARD = 32 -- it stays this far away from the capsule
local REACH = 16 -- from the middle of what you climb onto
local WIDE = 1.4 -- half of somebody on foot
local LATE = 0.6 -- no step from the contract for so long: it is over
local LAST = 1e9

type Rider = { player: Player, seat: number, since: number }
type Can = { by: Player?, part: BasePart?, used: boolean }
type Farm = {
	rig: Tractor.Rig, floor: Grid.Floor, foot: Grid.Floor, model: Model, body: Part, bed: Part, seats: { Seat }, riders: { [number]: Rider },
	cans: { Can }, steer: number, gas: number, steerAt: number, ack: number, ackAt: number, drove: number, honkAt: number, sent: { [Player]: { at: number, count: number } }, hit: { [number]: number },
	time: number, steppedAt: number, due: number, roarAt: number, links: { RBXScriptConnection }, solid: Tractor.Solid,
}

return function(tools: any): { [string]: any }
	local toMap = tools.toMap

	local function busy(player: Player): boolean -- no hands free, or no hands
		return (player:GetAttribute("Swallowed") or player:GetAttribute("Frozen") or player:GetAttribute("Flight") or player:GetAttribute("Whirled") or player:GetAttribute("Hidden")) and true or false
	end

	local function sits(farm: Farm, player: Player): number?
		for index, rider in farm.riders do
			if rider.player == player then
				return index
			end
		end
		return nil
	end

	-- Where the tractor and its trailer are in the world, tilted like the ground below them. Models look along +Z.
	local function place(now: any, x: number, z: number, yaw: number, long: number): CFrame
		local dx, dz = math.sin(yaw) * long * 0.7, math.cos(yaw) * long * 0.7
		local nose, tail = now.map.place(Vector3.new(x + dx, -0.1, z + dz)).Position, now.map.place(Vector3.new(x - dx, -0.1, z - dz)).Position
		return CFrame.lookAt((nose + tail) / 2, tail)
	end

	local function show(now: any)
		local farm: Farm = now.farm
		local rig = farm.rig
		local at, bed = place(now, rig.x, rig.z, rig.yaw, Tractor.Long), place(now, rig.tx, rig.tz, rig.tyaw, Tractor.Bed)
		farm.body.CFrame, farm.bed.CFrame = at * CFrame.new(0, 3, 0), bed * CFrame.new(0, 3, 0)
		for i, seat in farm.seats do
			local spot = Tractor.Seats[i]
			seat.CFrame = (if i == 1 then at else bed) * CFrame.new(spot[1], spot[2], spot[3]) * CFrame.Angles(0, math.pi, 0)
		end
	end

	-- What VehicleController draws it from. stop: which way something holds it.
	local function tell(now: any, stop: number)
		local farm: Farm = now.farm
		local rig = farm.rig
		farm.model:SetAttribute("Motion", Vehicles.pack({
			t = workspace:GetServerTimeNow(), x = rig.x, z = rig.z, yaw = rig.yaw, speed = rig.speed, wheel = rig.wheel,
			ack = farm.ack, held = farm.drove - farm.ackAt, stop = stop, bend = rig.tyaw, high = now.map.place(Vector3.new(rig.x, -0.1, rig.z)).Y,
		}))
	end

	local function say(farm: Farm, name: string, value: any)
		if farm.model:GetAttribute(name) ~= value then
			farm.model:SetAttribute(name, value)
		end
	end

	-- A free spot beside it that somebody can step to without going through anything.
	local function aside(farm: Farm, index: number): Grid.Point
		local rig = farm.rig
		local first, spot = index == 1, Tractor.Seats[index]
		local x, z, yaw = if first then rig.x else rig.tx, if first then rig.z else rig.tz, if first then rig.yaw else rig.tyaw
		local sin, cos = math.sin(yaw), math.cos(yaw)
		local from = { x = x + sin * spot[3], z = z + cos * spot[3] }
		for _, far in { 6.5, 8.5, 10.5 } do
			for _, side in { -1, 1 } do
				for _, along in { spot[3], 0, 4, -4 } do
					local to = { x = x + cos * side * far + sin * along, z = z - sin * side * far + cos * along }
					if Grid.open(farm.foot, to.x, to.z) and not Tractor.under(rig, to.x, to.z, 1) and Grid.clear(farm.floor, from, to) then
						return to
					end
				end
			end
		end
		local id = Grid.nearest(farm.foot, from.x, from.z)
		return if id then Grid.at(farm.foot, id) else from
	end

	-- Somebody is no longer on it. Whoever has been taken elsewhere in the meantime stays there.
	local function off(now: any, index: number)
		local farm: Farm = now.farm
		local rider = farm.riders[index]
		if not rider then
			return
		end
		farm.riders[index] = nil
		local player, seat = rider.player, farm.seats[index]
		player:SetAttribute("Ride", nil)
		if index == 1 then
			farm.steer, farm.gas, farm.rig.speed = 0, 0, 0
			tell(now, 0)
			say(farm, "Driver", nil)
		end
		local character, root, humanoid = player.Character, Body.root(player), Body.humanoid(player)
		if not character or not root or not humanoid then
			if character and player.Parent then
				Body.unseat(character)
			end
			return
		end
		local mine = humanoid.SeatPart == seat
		if mine then
			Body.unseat(character)
		end
		if (mine or not humanoid.SeatPart) and not busy(player) and not CapsuleService.Contains(root.Position) and (root.Position - seat.Position).Magnitude < 9 then
			local to = aside(farm, index)
			local at = now.map.place(Vector3.new(to.x, humanoid.HipHeight + root.Size.Y / 2, to.z))
			character:PivotTo(CFrame.new(at.Position) * root.CFrame.Rotation)
		end
	end

	local function empty(now: any)
		for index in table.clone(now.farm.riders) do
			off(now, index)
		end
	end

	local function climb(now: any, player: Player, index: number)
		local farm: Farm = now.farm
		local humanoid, character = Body.humanoid(player), player.Character
		if not humanoid or not character then
			return
		end
		Body.unseat(character)
		farm.riders[index] = { player = player, seat = index, since = farm.time }
		player:SetAttribute("Ride", if index == 1 then "Drive" else "Trailer")
		farm.seats[index]:Sit(humanoid)
		if index == 1 then
			farm.steer, farm.gas, farm.steerAt, farm.ack, farm.ackAt = 0, 0, farm.time, 0, farm.drove
			say(farm, "Driver", player.UserId)
			StateService.Tell(player, "TractorDrive")
		end
	end

	-- Cans --------------------------------------------------------------------------------------------------------

	local function holds(farm: Farm, player: Player): number?
		for index, can in farm.cans do
			if can.by == player then
				return index
			end
		end
		return nil
	end

	local function look(part: Instance, clear: number)
		for _, item in { part, table.unpack(part:GetChildren()) } :: { any } do
			if item:IsA("BasePart") then
				item.Transparency = clear
			end
		end
	end

	-- Gone from somebody's back, and back where it lay unless it is empty now.
	local function drop(now: any, index: number, used: boolean)
		local can: Can = now.farm.cans[index]
		local by, spot = can.by, now.spots[index]
		if can.part then
			can.part:Destroy()
		end
		can.by, can.part, can.used = nil, nil, used
		if by then
			by:SetAttribute("FuelCan", nil)
		end
		if not used then
			spot.readyAt = now.now
			look(spot.part, 0)
			spot.part:SetAttribute("Taken", nil)
		end
	end

	local function wear(player: Player, from: BasePart): BasePart?
		local root = Body.root(player)
		local back = root and root.Parent and (root.Parent:FindFirstChild("UpperTorso") or root)
		if not back then
			return nil
		end
		local copy = from:Clone()
		for _, item in { copy, table.unpack(copy:GetDescendants()) } :: { any } do
			if item:IsA("BasePart") then
				item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.Massless, item.Transparency = false, false, false, false, true, 0
			elseif not item:IsA("WeldConstraint") then
				item:Destroy() -- its prompt and its light
			end
		end
		copy:SetAttribute("Gadget", nil)
		CollectionService:RemoveTag(copy, "PlaceGadget")
		copy.Name = "FuelCan"
		copy.CFrame = (back :: BasePart).CFrame * CFrame.new(0, 0.1, 1.15)
		for _, grip in copy:GetChildren() do
			if grip:IsA("BasePart") then
				local at = from:FindFirstChild(grip.Name) :: BasePart?
				if at then
					grip.CFrame = copy.CFrame * from.CFrame:ToObjectSpace(at.CFrame)
				end
			end
		end
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = back :: BasePart, copy, copy
		copy.Parent = root.Parent
		return copy
	end

	local function take(now: any, index: number, player: Player)
		local farm: Farm = now.farm
		local can = farm.cans[index]
		if can.used or can.by or not Body.root(player) then
			return
		elseif holds(farm, player) then
			StateService.Tell(player, "TractorOneCan")
			return
		end
		local spot = now.spots[index]
		can.by, spot.readyAt = player, LAST
		if spot.prompt then
			spot.prompt.Enabled = false
		end
		can.part = wear(player, spot.part)
		look(spot.part, 1)
		spot.part:SetAttribute("Taken", true)
		player:SetAttribute("FuelCan", true)
		StateService.Tell(player, "TractorCan")
	end

	-- One prompt for everything: with a can you fill it up if there is room in the tank. Otherwise you drive, and when somebody drives you hop on.
	local function press(now: any, player: Player, trailer: boolean)
		local farm: Farm = now.farm
		local target = if trailer then farm.bed else farm.body
		if not now.opened or farm.time - farm.steppedAt > LATE or busy(player) or not Body.near(player, target.Position, REACH) then
			return
		end
		local index = holds(farm, player)
		if index and farm.rig.fuel <= Tractor.Room then
			drop(now, index, true)
			farm.rig.fuel = math.max(0, farm.rig.fuel) + Tractor.Can
			StateService.Tell(player, "TractorFull")
			say(farm, "Fuel", math.ceil(farm.rig.fuel))
			say(farm, "Glugs", (farm.model:GetAttribute("Glugs") or 0) + 1)
			return
		elseif sits(farm, player) then
			return
		end
		if not trailer and not farm.riders[1] then
			if player:GetAttribute("Carrying") then
				StateService.Tell(player, "TractorArms")
			elseif farm.rig.fuel <= 0 then
				StateService.Tell(player, "TractorEmpty")
			else
				climb(now, player, 1)
			end
			return
		end
		for seat = 2, #farm.seats do
			if not farm.riders[seat] then
				climb(now, player, seat)
				return
			end
		end
	end

	-- What a client sends. Only the driver's counts, and only so many a second.
	local function steer(now: any, player: Player, value: any, ahead: any, number: any)
		local farm: Farm = now.farm
		local sent = farm.sent[player] or { at = farm.time, count = 0 }
		farm.sent[player] = sent
		if farm.time - sent.at >= 1 then
			sent.at, sent.count = farm.time, 0
		end
		sent.count += 1
		if sent.count > Tractor.Rate then
			return
		end
		local index = sits(farm, player)
		if index and value == "Off" then
			if farm.time - farm.riders[index].since > 0.5 then -- the same press that let them climb on
				off(now, index)
			end
		elseif index == 1 and value == "Horn" then
			if farm.time - farm.honkAt >= Vehicles.Horn then
				farm.honkAt = farm.time
				say(farm, "Horns", (farm.model:GetAttribute("Horns") or 0) + 1)
			end
		elseif index == 1 then
			local want, gas = Vehicles.input(value), Vehicles.input(ahead)
			if want and gas and Vehicles.newer(number, farm.ack) then
				farm.steer, farm.gas, farm.steerAt, farm.ack, farm.ackAt = want, gas, farm.time, number, farm.drove
			end
		end
	end

	local function drive(now: any)
		local farm: Farm = now.farm
		local rig, people = farm.rig, {}
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root and not sits(farm, player) then
				local x, z = toMap(root.Position)
				table.insert(people, { x = x, z = z })
			end
		end
		local function crowd(x: number, z: number): boolean
			for _, one in people do
				if (one.x - x) ^ 2 + (one.z - z) ^ 2 < WIDE ^ 2 then
					return true
				end
			end
			return false
		end
		if farm.time - farm.steerAt > Tractor.Grip then
			farm.steer, farm.gas = 0, 0 -- nothing came for a while, so it rolls out
		end
		local fast = rig.speed
		local done = Tractor.step(rig, Tractor.Beat, farm.steer, farm.gas, farm.solid, crowd)
		farm.drove += Tractor.Beat
		tell(now, if done == "Bump" or done == "Brake" then math.sign(if fast ~= 0 then fast else farm.gas) else 0)
		say(farm, "State", done)
		say(farm, "Fuel", math.max(0, math.ceil(rig.fuel)))
		if done == "Empty" then
			for _, rider in farm.riders do
				StateService.Tell(rider.player, "TractorEmpty")
			end
			empty(now)
			return
		elseif done == "Bump" and math.abs(fast) > 4 then
			say(farm, "Thuds", (farm.model:GetAttribute("Thuds") or 0) + 1)
		end
		show(now)
		if done == "Still" or done == "Brake" then
			return
		elseif done == "Drive" then
			local x, z = rig.x + math.sin(rig.yaw) * (Tractor.Long - 1), rig.z + math.cos(rig.yaw) * (Tractor.Long - 1)
			SmashService.Crush(x, z, Tractor.Break)
			SmashService.Mow(x, z, Tractor.Mow)
		end
		local driver = farm.riders[1] and farm.riders[1].player
		for n, beast in CreatureService.Hunters() do
			if farm.time >= (farm.hit[n] or 0) and Tractor.under(rig, beast.x, beast.z, 1.5) and CreatureService.Trip(beast.x, beast.z, 2, Tractor.Stun, "Tractor", driver) then
				farm.hit[n] = farm.time + Tractor.Stun + Tractor.Again
				local folder = now.map.folder
				folder:SetAttribute("Bump", now.map.place(Vector3.new(beast.x, 3, beast.z)).Position)
				folder:SetAttribute("Bumps", (folder:GetAttribute("Bumps") or 0) + 1)
			end
		end
		if farm.time >= farm.roarAt then
			farm.roarAt = farm.time + Tractor.Rest
			CreatureService.Noise("Clatter", farm.body.Position, now.row.loud)
		end
	end

	-- Solid while it is parked and nobody is inside its outline, so that it never pushes anybody through anything.
	local function settle(now: any)
		local farm: Farm = now.farm
		local free = next(farm.riders) == nil
		for _, player in if free then Players:GetPlayers() else {} do
			local root = Body.root(player)
			if root then
				local x, z = toMap(root.Position)
				free = free and not Tractor.under(farm.rig, x, z, WIDE - 0.4)
			end
		end
		if free or next(farm.riders) then
			if farm.body.CanCollide ~= free then
				farm.body.CanCollide, farm.bed.CanCollide = free, free
			end
		end
	end

	local function beat(now: any, dt: number)
		local farm: Farm = now.farm
		farm.time += dt
		for index, rider in table.clone(farm.riders) do
			local humanoid = Body.humanoid(rider.player)
			if not rider.player.Parent or not humanoid or busy(rider.player) or (farm.time - rider.since > 0.5 and humanoid.SeatPart ~= farm.seats[index]) or (index == 1 and rider.player:GetAttribute("Carrying")) then
				off(now, index)
			end
		end
		for index, can in farm.cans do
			if can.by and (not can.by.Parent or not Body.root(can.by) or not can.part or not can.part.Parent) then
				if can.by.Parent then
					StateService.Tell(can.by, "TractorLost")
				end
				drop(now, index, false)
			end
		end
		if farm.time - farm.steppedAt > LATE then -- the contract is over, or somebody closes it right now
			empty(now)
		end
		farm.due = math.min(farm.due + dt, Tractor.Beat * 4) -- after a hiccup of the server it does not jump
		while farm.due >= Tractor.Beat do
			farm.due -= Tractor.Beat
			if farm.riders[1] then
				drive(now)
			else
				say(farm, "State", "Off")
			end
		end
		settle(now)
	end

	local function part(model: Model, name: string, size: Vector3, color: string, clear: boolean): Part
		local item = Instance.new("Part")
		item.Name, item.Size, item.Color, item.Material, item.Transparency = name, size, Color3.fromHex(color), Enum.Material.Metal, if clear then 1 else 0
		item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.CastShadow = true, false, false, false, false
		item.Parent = model
		return item
	end

	return {
		Tractor = {
			action = "Take fuel", hold = 0.5,
			use = take,
			load = function(now)
				local map = now.map
				local plan, layout, spot = map.plan, map.layout, map.plan.tractor
				local floor, foot = Grid.new(layout, Smash.without(plan, SOFT), 1), Grid.new(layout, plan, 2)
				SmashService.Watch(floor, 1, SOFT)
				SmashService.Watch(foot, 2)
				local function solid(x: number, z: number): boolean
					return x * x + z * z < YARD ^ 2 or not Grid.open(floor, x, z)
				end
				local model = Instance.new("Model")
				model.Name = "Tractor"
				model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- everybody should be able to see and hear where it is
				model:SetAttribute("Kind", "Tractor")
				model:SetAttribute("Origin", map.place(Vector3.zero)) -- from the numbers of Motion to the world
				local body = part(model, "Body", Vector3.new(7.6, 6, 14), "547339", ShopDress.Has("FarmTractor"))
				local bed = part(model, "Bed", Vector3.new(8.6, 1.2, 12), "A16B38", ShopDress.Has("FarmTrailer"))
				local seats = {}
				for i = 1, #Tractor.Seats do
					local seat = Instance.new("Seat")
					seat.Name, seat.Size, seat.Transparency = `Seat{i}`, Vector3.new(1.6, 0.4, 1.6), 1
					seat.Anchored, seat.CanCollide, seat.CanTouch, seat.CanQuery, seat.CastShadow = true, false, false, false, false
					seat.Parent = model
					seats[i] = seat
				end
				local farm: Farm = {
					rig = Tractor.new(spot.x, spot.z, spot.turn, solid), floor = floor, foot = foot, model = model, body = body, bed = bed, seats = seats, riders = {},
					cans = {}, steer = 0, gas = 0, steerAt = 0, ack = 0, ackAt = 0, drove = 0, honkAt = -1, sent = {}, hit = {}, time = 0, steppedAt = 0, due = 0, roarAt = 0, links = {}, solid = solid,
				}
				now.farm = farm
				for i in now.spots do
					farm.cans[i] = { used = false }
				end
				say(farm, "State", "Off")
				say(farm, "Fuel", Tractor.Fuel)
				show(now)
				tell(now, 0)
				for _, on in { body, bed } do
					local trailer = on == bed
					local prompt = Instance.new("ProximityPrompt")
					prompt.Name, prompt.ActionText, prompt.ObjectText = "Climb", if trailer then "Hop on" else "Drive", if trailer then "Trailer" else "Tractor"
					prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.Parent = 0.2, 10, false, on
					table.insert(farm.links, prompt.Triggered:Connect(function(player)
						if now.farm == farm then
							press(now, player, trailer)
						end
					end))
				end
				CollectionService:AddTag(model, "FarmTractor") -- its prompts, see FarmController
				CollectionService:AddTag(model, "Vehicle")
				model.Parent = map.folder
				table.insert(farm.links, StateService.Steer.OnServerEvent:Connect(function(player, value, ahead, number)
				if player:GetAttribute("LunchBy") then return end
					steer(now, player, value, ahead, number)
				end))
				table.insert(farm.links, RunService.Heartbeat:Connect(function(dt)
					beat(now, dt)
				end))
				table.insert(farm.links, Players.PlayerRemoving:Connect(function(player)
					local seat, can = sits(farm, player), holds(farm, player)
					if seat then
						off(now, seat)
					end
					if can then
						drop(now, can, false)
					end
					farm.sent[player] = nil
				end))
			end,
			step = function(now)
				now.farm.steppedAt = now.farm.time
			end,
			unload = function(now)
				local farm: Farm = now.farm
				if not farm then
					return
				end
				for _, link in farm.links do
					link:Disconnect()
				end
				empty(now)
				for index, can in farm.cans do
					if can.by then
						drop(now, index, false)
					end
				end
				farm.model:Destroy()
				now.farm = nil
			end,
		},
	}
end
