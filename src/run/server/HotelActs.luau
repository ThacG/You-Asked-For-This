--!strict
-- What the hotel does: the lift with four doors, the keys and the locked rooms, the minibars, the chandelier and the floor that is not on
-- the dial. The server alone decides where the lift goes, who rides, who has a key and what a room holds. HotelController only draws it.
-- The rules are in shared/Lift and shared/Guests, the numbers of the shapes in shared/Hotel. PlaceService runs this.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Art = require(ReplicatedStorage.Common.Art)
local Body = require(script.Parent.Body)
local CreatureService = require(script.Parent.Services.CreatureService)
local Finds = require(ReplicatedStorage.Run.Finds)
local Furniture = require(ReplicatedStorage.Run.Furniture)
local Guests = require(ReplicatedStorage.Run.Guests)
local Hotel = require(ReplicatedStorage.Run.Hotel)
local Lift = require(ReplicatedStorage.Run.Lift)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local ShopDress = require(script.Parent.Maps.ShopDress)
local SmashService = require(script.Parent.Services.SmashService)
local StateService = require(script.Parent.Services.StateService)
local StorageService = require(script.Parent.Services.StorageService)
local Tally = require(script.Parent.Tally)

local BRASS, WOOD, MINT, TEAL = Color3.fromHex("B68A47"), Color3.fromHex("663727"), Color3.fromHex("77E6B6"), Color3.fromHex("2F7F7A")
local LAMP = Color3.fromHex("3A8C6E") -- neon burns brighter than its colour, so this one is seen as mint
local PATIENCE = 0.6 -- seconds between two presses of anything by the same player

type Key = { mark: string, part: BasePart, wall: CFrame, home: boolean }
type Door = { index: number, rect: any, leaf: BasePart, out: Vector3, shut: boolean, buttons: { ProximityPrompt } }
type State = {
	rules: Lift.Rules, house: Guests.House, doors: { Hotel.Door }, frames: { [number]: CFrame }, gates: { BasePart }, sign: Folder, from: number,
	keys: { [string]: Key }, locks: { Door }, held: { [Player]: Vector3 }, last: number?, pressed: { [Player]: number }, hunters: { any },
	connections: { RBXScriptConnection }, floor: Folder?,
}

return function(tools: any): { [string]: any }
	local toMap = tools.toMap

	local function part(parent: Instance, name: string, size: Vector3, at: CFrame, color: Color3, solid: boolean?): BasePart
		local one = Instance.new("Part")
		one.Name, one.Size, one.CFrame, one.Color = name, size, at, color
		one.Anchored, one.Material, one.CanCollide, one.CanTouch = true, Enum.Material.SmoothPlastic, solid == true, false
		one.CanQuery = solid == true
		one.Parent = parent
		return one
	end

	local function folder(parent: Instance, name: string): Folder
		local one = Instance.new("Folder")
		one.Name, one.Parent = name, parent
		return one
	end

	local function prompt(on: BasePart, at: Vector3, what: string, action: string, hold: number, reach: number, key: Enum.KeyCode?): (ProximityPrompt, Attachment)
		local hook = Instance.new("Attachment")
		hook.Parent = on
		hook.WorldPosition = at
		local one = Instance.new("ProximityPrompt")
		one.ObjectText, one.ActionText, one.HoldDuration, one.MaxActivationDistance, one.RequiresLineOfSight = what, action, hold, reach, false
		if key then
			one.KeyboardKeyCode, one.GamepadKeyCode, one.UIOffset = key, Enum.KeyCode.ButtonY, Vector2.new(0, 72)
		end
		one.Parent = hook
		return one, hook
	end

	-- Every prompt is checked here: the right map, the crew under way, hands free, near enough and not too often.
	local function may(now: any, player: Player, at: Vector3, reach: number): boolean
		local state: State = now.hotel
		if not state or not now.opened or player:GetAttribute("Swallowed") or player:GetAttribute("Frozen") or player:GetAttribute("Flight") or player:GetAttribute("Whirled") or player:GetAttribute("Pillowed") then
			return false
		end
		local humanoid = Body.humanoid(player)
		if not humanoid or humanoid.Health <= 0 or not Body.near(player, at, reach + 3) or now.now - (state.pressed[player] or -100) < PATIENCE then
			return false
		end
		state.pressed[player] = now.now
		return true
	end

	local function tell(player: Player, why: string)
		StateService.Tell(player, why)
	end

	-- The lift -------------------------------------------------------------------------------------------------------

	local function kind(state: State, index: number): string
		return if index == 0 then "Hall" else state.doors[index].kind
	end

	-- Where a player is from the middle of the cabin of one door.
	local function at(state: State, index: number, position: Vector3): (number, number, number)
		local point = state.frames[index]:PointToObjectSpace(position)
		return point.X, point.Z, point.Y
	end

	local function riders(state: State, index: number): { { player: Player, where: string } }
		local list = {}
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root then
				local x, z, y = at(state, index, root.Position)
				local where = if y > -2 and y < 11 then Hotel.where(kind(state, index), x, z) else nil
				if index == 0 and y > -2 and y < 14 and math.abs(x) < 13 and math.abs(z) < 13 then
					where = "Cabin" -- the whole floor goes back with it, nobody is left up there
				end
				if where then
					table.insert(list, { player = player, where = where })
				end
			end
		end
		return list
	end

	-- To the same place in the other cabin, but never in a wall.
	local function move(player: Player, from: CFrame, to: CFrame, toKind: string)
		local character, root = player.Character, Body.root(player)
		if not character or not root then
			return
		end
		Body.unseat(character)
		local offset = from:ToObjectSpace(character:GetPivot())
		local x, z = Hotel.place(toKind, offset.X, offset.Z)
		character:PivotTo(to * CFrame.new(x, offset.Y, z) * offset.Rotation)
		root.AssemblyLinearVelocity = Vector3.zero
	end

	local function cargo(state: State, index: number): ({ { id: number, x: number, z: number } }, boolean)
		local list, heavy = {}, false
		for _, item in StorageService.Lying() do
			local x, z, y = at(state, index, item.position)
			if y > -2 and y < 11 and Hotel.where(kind(state, index), x, z) == "Cabin" then
				table.insert(list, { id = item.id, x = x, z = z })
				heavy = heavy or item.heavy
			end
		end
		return list, heavy
	end

	local function target(state: State, index: number): (number?, number?)
		local x, z = CreatureService.Loose()
		if x and z and index > 0 then
			local lx, lz = Hotel.toDoor(state.doors[index], x, z)
			if Hotel.where(state.doors[index].kind, lx, lz) == "Cabin" then
				return lx, lz
			end
		end
		return nil, nil
	end

	local function heavy(state: State): boolean
		local index = state.rules.at
		local _, weighty = cargo(state, index)
		if weighty or target(state, index) then
			return true
		end
		for _, rider in riders(state, index) do
			if rider.where == "Cabin" and rider.player:GetAttribute("Carrying") then
				return true
			end
		end
		return false
	end

	local function publish(state: State)
		local rules = state.rules
		state.sign:SetAttribute("At", rules.at)
		state.sign:SetAttribute("Mode", rules.mode)
		state.sign:SetAttribute("Goal", if rules.mode == "Riding" then rules.goal else -1) -- nobody knows before the gate is shut
		for i, gate in state.gates do
			local open = rules.at == i and rules.mode ~= "Riding"
			gate.CanCollide, gate.CanQuery = not open, not open
			gate:SetAttribute("Open", rules.at == i and rules.mode == "Open")
		end
	end

	-- The gate closes: whoever stands in it is pushed in or out.
	local function push(state: State)
		local index = state.rules.at
		if index == 0 then
			return
		end
		for _, rider in riders(state, index) do
			local root = Body.root(rider.player)
			if rider.where == "Gate" and root then
				local x, z, y = at(state, index, root.Position)
				local nx, nz = Hotel.push(kind(state, index), x, z)
				local character = rider.player.Character :: Model
				local goal = state.frames[index] * CFrame.new(nx, y, nz)
				character:PivotTo(character:GetPivot() + (goal.Position - root.Position))
			end
		end
	end

	local function board(state: State)
		state.hunters = {}
		local index = state.rules.at
		if index == 0 then
			return
		end
		for _, beast in CreatureService.Hunters() do
			local x, z = Hotel.toDoor(state.doors[index], beast.x, beast.z)
			if Hotel.aboard(state.doors[index].kind, x, z, beast.body) then
				table.insert(state.hunters, beast.hunter)
			end
		end
	end

	local function arrive(now: any, from: number, to: number)
		local state: State = now.hotel
		local there, toKind = state.frames[to], kind(state, to)
		local loose = { target(state, from) }
		local items = cargo(state, from)
		for _, rider in riders(state, from) do
			if rider.where == "Cabin" then
				move(rider.player, state.frames[from], there, toKind)
				if to == 0 then
					tell(rider.player, "Thirteen")
				end
			end
		end
		for _, item in items do
			local x, z = Hotel.place(toKind, item.x, item.z)
			StorageService.Return(item.id, (there * CFrame.new(x, -0.1, z)).Position)
		end
		if to > 0 then
			local door = state.doors[to]
			if loose[1] then
				local x, z = Hotel.place(toKind, loose[1], loose[2] :: number)
				CreatureService.Move(Hotel.toMap(door, x, z))
			end
			for i, hunter in state.hunters do
				local x, z = Hotel.toMap(door, (i - 1) * 3 - 1.5, Hotel.Cabins[toKind].front - 1)
				CreatureService.Dunk(hunter, x, z, Lift.Dizzy)
			end
		end
		state.hunters = {}
	end

	local function press(now: any, player: Player, index: number, hook: Attachment)
		local state: State = now.hotel
		local root = Body.root(player)
		if not root or not may(now, player, hook.WorldPosition, 10) then
			return
		end
		local x, z = at(state, index, root.Position)
		local where = if index == 0 then "Cabin" else Hotel.where(kind(state, index), x, z)
		if not where then
			return
		end
		local done, why = Lift.press(state.rules, index, where == "Cabin")
		if why then
			tell(player, why)
		end
		if done then
			state.sign:SetAttribute("Pressed", (state.sign:GetAttribute("Pressed") or 0) + 1)
			publish(state)
		end
	end

	local function stepLift(now: any, dt: number)
		local state: State = now.hotel
		local rules = state.rules
		local blocked = false
		if rules.mode == "Shutting" and rules.at > 0 then
			for _, rider in riders(state, rules.at) do
				blocked = blocked or rider.where == "Gate"
			end
		end
		local events = Lift.step(rules, dt, blocked, rules.mode == "Shutting" and heavy(state))
		for _, event in events do
			if event.kind == "Gone" then
				push(state)
				board(state)
				state.from = rules.at
			elseif event.kind == "Bell" or event.kind == "Extra" then
				arrive(now, state.from, rules.at)
				if event.kind == "Bell" then
					CreatureService.Noise("Clatter", state.gates[rules.at].Position, Lift.Loud)
				end
			elseif event.kind == "Shut" and event.door == 0 then
				for _, rider in riders(state, 0) do
					tell(rider.player, "ThirteenOver")
				end
			end
		end
		publish(state)
	end

	-- Gates, dials and buttons of the four doors.
	local function doors(now: any, state: State)
		local home = state.sign
		for i, door in state.doors do
			local frame = now.map.place(Vector3.new(door.x, 0, door.z)) * CFrame.Angles(0, door.turn, 0)
			state.frames[i] = frame
			local front = if door.kind == "Hall" then 7 else 1.4
			local gate = part(home, "LiftGate", Vector3.new(8, 9, 0.4), frame * CFrame.new(0, 4.5, front), BRASS, true)
			local modelled = ShopDress.Has("LiftGate") and ShopDress.Has("LiftHand") -- then clients draw them, see HotelController
			gate.Transparency = if modelled then 1 else 0.25
			gate:SetAttribute("Door", i)
			CollectionService:AddTag(gate, "HotelGate")
			state.gates[i] = gate
			local high = if door.kind == "Hall" then 13 else 11
			local dial = part(home, "LiftDial", Vector3.new(6, 2.6, 0.3), if modelled then frame * CFrame.new(0, high - 1.45 + (if door.kind == "Hall" then 0.9 else 0), front + (if door.kind == "Hall" then 1.2 else 0.8)) else frame * CFrame.new(0, high, front + 0.9), WOOD)
			dial.Transparency = if modelled then 1 else 0
			dial:SetAttribute("Door", i)
			CollectionService:AddTag(dial, "HotelDial")
			for dot = 1, i do -- the door's number in dots, the dial shows the same
				part(home, "DoorDot", Vector3.new(0.5, 0.5, 0.3), frame * CFrame.new((dot - (i + 1) / 2) * 0.9, high - 1.9, front + 0.9), LAMP).Material = Enum.Material.Neon
			end
			for _, side in { -5, 5 } do -- lit mint, so a door is found from far away
				local lamp = part(home, "LiftLamp", Vector3.new(0.6, 1.6, 0.6), frame * CFrame.new(side, 7, front + 0.8), LAMP)
				local round = Instance.new("SpecialMesh")
				round.MeshType, round.Parent = Enum.MeshType.Sphere, lamp
				lamp.Material = Enum.Material.Neon
				local light = Instance.new("PointLight")
				light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = MINT, 18, 1.2, false, lamp
			end
			local knob = part(home, "LiftButton", Vector3.one, frame * CFrame.new(0, 4, front), BRASS) -- not on the gate, that one goes up
			knob.Transparency = 1
			local button, hook = prompt(knob, knob.Position, "The lift", "Press the button", 0, 10)
			button.Triggered:Connect(function(player)
				if now.hotel == state then
					press(now, player, i, hook)
				end
			end)
		end
	end

	-- The floor that is not on the dial: a small sealed room far beside the house, where nothing hunts.
	local function thirteenth(now: any, state: State)
		local x, z = (now.map.layout.Half or 180) + 160, 180
		local frame = now.map.place(Vector3.new(x, 0, z))
		state.frames[0] = frame
		local room = folder(now.map.folder, "Lift")
		state.floor = room
		local dressed = ShopDress.Has("SuitcaseStack") and ShopDress.Has("LiftDoor")
		local function paper(on: BasePart, art: string, face: Enum.NormalId, wide: number, high: number)
			local skin = Instance.new("Texture")
			skin.Name, skin.Texture, skin.Face, skin.StudsPerTileU, skin.StudsPerTileV, skin.Parent = "Surface", Art.of(`{art}.png`), face, wide, high, on
		end
		part(room, "Floor", Vector3.new(28, 1, 28), frame * CFrame.new(0, -0.6, 0), Color3.fromHex("7A2230"), true)
		paper(part(room, "Ceiling", Vector3.new(28, 1, 28), frame * CFrame.new(0, 14.5, 0), TEAL, true), "PlaceSurfaceHotelCeiling", Enum.NormalId.Bottom, 14, 14)
		for i = 0, 3 do
			local turn = frame * CFrame.Angles(0, i * math.pi / 2, 0)
			paper(part(room, "Wall", Vector3.new(28, 14, 1), turn * CFrame.new(0, 7, 13.5), TEAL, true), "PlaceSurfaceHotelWall", Enum.NormalId.Front, 14, 14)
			local lamp = part(room, "Glow", Vector3.new(1, 1.4, 1), turn * CFrame.new(8, 9, if dressed then 10 else 12.4), Color3.fromHex("FFCF92"))
			lamp.Material = Enum.Material.Neon
			if dressed then
				lamp.Transparency = 1
				ShopDress.Put(room, "FabricLamp", turn * CFrame.new(8, 6.5, 11.7) * CFrame.Angles(0, math.pi, 0), nil, true)
				if i > 0 then -- every door says 13 and none of them opens
					ShopDress.Put(room, "GuestDoor", turn * CFrame.new(-3, -0.1, 12.9) * CFrame.Angles(0, math.pi, 0), nil, true)
					ShopDress.Put(room, "GuestLeaf", turn * CFrame.new(-3, 4.4, 12.9) * CFrame.Angles(0, math.pi, 0), nil, true)
				end
			end
			local light = Instance.new("PointLight")
			light.Color, light.Range, light.Brightness, light.Shadows, light.Parent = lamp.Color, 26, 0.7, false, lamp
		end
		local case = part(room, "Case", Vector3.new(4, 2.4, 2.4), frame * CFrame.new(0, 1.2, -9), Color3.fromHex("7A4A30"), true)
		if dressed then
			case.Transparency = 1
			ShopDress.Put(room, "SuitcaseStack", frame * CFrame.new(0, -0.1, -9))
			ShopDress.Put(room, "BrassPalm", frame * CFrame.new(10.5, -0.1, -10.5))
			ShopDress.Put(room, "BrassPalm", frame * CFrame.new(-10.5, -0.1, -10.5))
			ShopDress.Put(room, "LiftDoor", frame * CFrame.new(0, -0.1, 11) * CFrame.Angles(0, math.pi, 0))
			ShopDress.Put(room, "LiftGate", frame * CFrame.new(0, 4.4, 9.6) * CFrame.Angles(0, math.pi, 0))
			part(room, "Shaft", Vector3.new(8, 9, 0.5), frame * CFrame.new(0, 4.5, 11), Color3.fromHex("1A1410"), true)
		end
		local open = prompt(case, (frame * CFrame.new(0, 3, -8)).Position, Finds.Rows.Thirteenth.name, Finds.Acts.Floor13.action, Finds.Acts.Floor13.hold, 10)
		open.Triggered:Connect(function(player)
			if now.hotel ~= state or not open.Enabled or not may(now, player, case.Position, 10) then
				return
			end
			open.Enabled = false
			Tally.secret(Players:GetPlayers(), "FindThirteenth")
			for i, gift in Finds.gifts(Finds.Rows.Thirteenth, now.random, if RunService:IsStudio() then nil else LootArt.ready) do
				local spot = frame * CFrame.new((i - 1) * 2.5, LootArt.height(gift) / 2 - 0.05, -5.5)
				StorageService.Spawn(gift, math.floor(RunConfig.Loot[gift].value * now.reward + 0.5), spot)
			end
		end)
		local button, hook = prompt(case, (frame * CFrame.new(0, 4, if dressed then 8.6 else 6)).Position, "The lift", "Press the button", 0, 12)
		part(room, "Button", Vector3.new(1.4, 1.4, 1.4), frame * CFrame.new(0, 3.5, 6), BRASS).Transparency = if dressed then 1 else 0
		button.Triggered:Connect(function(player)
			if now.hotel == state then
				press(now, player, 0, hook)
			end
		end)
	end

	-- Keys and rooms ------------------------------------------------------------------------------------------------

	local function pockets(state: State, player: Player)
		local marks = {}
		for mark, owner in state.house.keys do
			if owner == player.UserId then
				table.insert(marks, mark)
			end
		end
		table.sort(marks)
		player:SetAttribute("HotelKeys", if #marks > 0 then table.concat(marks, ",") else nil)
	end

	local function lay(key: Key, at: CFrame?)
		key.part.CFrame = at or key.wall
		key.part.Transparency = 0
		local hook = key.part:FindFirstChildOfClass("Attachment")
		local take = hook and hook:FindFirstChildOfClass("ProximityPrompt")
		if hook and take then
			hook.WorldPosition, take.Enabled = key.part.Position, true
		end
	end

	-- Whoever leaves or is down loses the keys, where they stood last.
	local function drop(state: State, player: Player)
		local where = state.held[player]
		state.held[player] = nil
		for i, mark in Guests.drop(state.house, player.UserId) do
			local key = state.keys[mark]
			lay(key, if where then CFrame.new(where + Vector3.new(i - 1, 0, 0)) else nil)
		end
		player:SetAttribute("HotelKeys", nil)
	end

	local function keys(now: any, state: State)
		local home = folder(now.map.folder, "Lift")
		for _, one in Hotel.keys(now.map.plan, #state.house.rooms, now.seed) do
			local y = if one.wall then 5.5 else 0.9
			local wall = now.map.place(Vector3.new(one.x, y, one.z))
			local piece = part(home, "Key", Vector3.new(0.9, 1.5, 0.25), wall, Color3.fromHex("E5C04A"))
			piece:SetAttribute("Mark", one.mark)
			CollectionService:AddTag(piece, "HotelKey")
			local take = prompt(piece, piece.Position, "A key", "Take it", 0, 9)
			state.keys[one.mark] = { mark = one.mark, part = piece, wall = wall, home = one.wall }
			take.Triggered:Connect(function(player)
				if now.hotel ~= state or not take.Enabled or not may(now, player, piece.Position, 9) then
					return
				end
				if Guests.take(state.house, one.mark, player.UserId) then
					take.Enabled, piece.Transparency = false, 1
					state.held[player] = piece.Position
					pockets(state, player)
					tell(player, "KeyTaken")
				end
			end)
		end
	end

	local function unlock(now: any, lock: Door)
		if lock.shut then
			lock.shut = false
			SmashService.Wall(lock.rect, false)
			CreatureService.Reroute()
		end
	end

	-- The door swings open, and there is something behind it.
	local function swing(now: any, state: State, lock: Door)
		local room = state.house.rooms[lock.index]
		lock.leaf.CanCollide, lock.leaf.CanQuery = false, false
		lock.leaf:SetAttribute("Open", true)
		for _, button in lock.buttons do
			button.Enabled = false
		end
		unlock(now, lock)
		local box = now.map.plan.rooms[now.map.plan.locks[lock.index].room].box
		local rect = lock.rect
		local inward = Vector3.new(math.sign(box.x - rect.x), 0, math.sign(box.z - rect.z))
		local side = if rect.w > rect.d then Vector3.new(0, 0, inward.Z) else Vector3.new(inward.X, 0, 0)
		for _, gift in Finds.gifts({ place = "Hotel", rank = room.rank, gifts = 1 } :: any, now.random, if RunService:IsStudio() then nil else LootArt.ready) do
			local spot = Vector3.new(rect.x, LootArt.height(gift) / 2 - 0.05, rect.z) + side * 5
			StorageService.Spawn(gift, math.floor(RunConfig.Loot[gift].value * now.reward + 0.5), now.map.place(spot))
		end
	end

	local function knockOrOpen(now: any, state: State, lock: Door, player: Player, hook: Attachment, open: boolean)
		local root = Body.root(player)
		if not root or not may(now, player, hook.WorldPosition, 9) or (root.Position - lock.leaf.Position):Dot(lock.out) < 0 or not lock.shut then
			return
		end
		if not open then
			local heard = Guests.knock(state.house, lock.index)
			if heard then
				tell(player, heard)
				lock.leaf:SetAttribute("Knocked", heard)
			end
			return
		end
		local result = Guests.open(state.house, lock.index, player.UserId)
		if result == "Locked" then
			tell(player, "NoKey")
		elseif result == "Pillow" then
			pockets(state, player)
			tell(player, "Pillow")
			lock.leaf:SetAttribute("Pillow", (lock.leaf:GetAttribute("Pillow") or 0) + 1)
			CreatureService.Noise("Clatter", lock.leaf.Position, Guests.Loud)
			player:SetAttribute("Pillowed", true)
			root.Anchored = true
			task.delay(Guests.Down, function()
				player:SetAttribute("Pillowed", nil)
				if root.Parent then
					root.Anchored = false
				end
			end)
		elseif result == "Open" then
			pockets(state, player)
			swing(now, state, lock)
		end
	end

	local function locks(now: any, state: State)
		local home = folder(now.map.folder, "Doors")
		for i, lock in now.map.plan.locks or {} do
			local room = state.house.rooms[i]
			if not room then
				break
			end
			local box = now.map.plan.rooms[lock.room].box
			local alongX, modelled = lock.w > lock.d, ShopDress.Has("GuestLeaf")
			local out = if alongX then Vector3.new(0, 0, math.sign(lock.z - box.z)) else Vector3.new(math.sign(lock.x - box.x), 0, 0)
			local thick = if modelled then 1 else 0.6
			local size = if alongX then Vector3.new(lock.w, 9, thick) else Vector3.new(thick, 9, lock.d)
			local leaf = part(home, "GuestLeaf", size, now.map.place(Vector3.new(lock.x, 4.4, lock.z)), TEAL, true)
			leaf:SetAttribute("Mark", room.mark)
			leaf:SetAttribute("Out", now.map.place(out).Position - now.map.place(Vector3.zero).Position)
			CollectionService:AddTag(leaf, "HotelLeaf")
			local world = leaf:GetAttribute("Out") :: Vector3
			if modelled then -- clients draw the leaf, it swings
				leaf.Transparency = 1
				ShopDress.Put(home, "GuestDoor", CFrame.lookAlong(leaf.Position - Vector3.yAxis * 4.5, -world))
			end
			local one: Door = { index = i, rect = lock, leaf = leaf, out = world, shut = true, buttons = {} }
			table.insert(state.locks, one)
			SmashService.Wall(lock, true)
			local front = leaf.Position + world * 1.2
			local knock, knockAt = prompt(leaf, front, "Guest room", "Knock", Guests.Knock, 8)
			local unlockIt, unlockAt = prompt(leaf, front + Vector3.yAxis * 0.1, "Guest room", "Unlock", 0.4, 8, Enum.KeyCode.F)
			one.buttons = { knock, unlockIt }
			for button, open in { [knock] = false, [unlockIt] = true } do
				button.Triggered:Connect(function(player)
					if now.hotel == state then
						knockOrOpen(now, state, one, player, if open then unlockAt else knockAt, open)
					end
				end)
			end
		end
		CreatureService.Reroute()
	end

	-- Minibars and the chandelier ------------------------------------------------------------------------------------

	local function minibars(now: any, state: State)
		local price = Guests.price(now.map.depth or 1)
		for i, thing in now.map.plan.things do
			local home = if thing.kind == "MiniBar" then now.map.homes[i] else nil
			local core = home and home:FindFirstChild("MiniBar")
			if not home or not core or not core:IsA("BasePart") then
				continue
			end
			local out = Vector3.new(-math.sin(thing.turn or 0), 0, math.cos(thing.turn or 0))
			local front = now.map.place(Vector3.new(thing.x, 3, thing.z) + out * (Furniture.List.MiniBar.d / 2 + 0.6)).Position
			local snack = prompt(core, front, "Minibar", `Eat: {price} off the crew's pay`, 0.6, 7)
			snack.Triggered:Connect(function(player)
				local humanoid = Body.humanoid(player)
				if now.hotel ~= state or not snack.Enabled or home:GetAttribute("Broken") or not humanoid or not may(now, player, front, 7) then
					return
				end
				if humanoid.Health >= humanoid.MaxHealth then
					tell(player, "NotHungry")
				elseif Guests.snack(state.house, i) then
					snack.Enabled = false
					humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + Guests.Heals)
					now.bill = (now.bill or 0) + price
					tell(player, "Snack")
				end
			end)
		end
	end

	local function chandelier(now: any, state: State)
		local whale = now.map.whale
		if not whale or whale.kind ~= "Chandelier" then
			return
		end
		SmashService.Landed = function(x: number, z: number, reach: number)
			if now.hotel ~= state then
				return
			end
			for _, player in Players:GetPlayers() do
				local root = Body.root(player)
				if root then
					local px, pz = toMap(root.Position)
					if (px - x) ^ 2 + (pz - z) ^ 2 < reach * reach then
						tools.hit(player, Hotel.Fallen, "Bonked")
					end
				end
			end
			CreatureService.Trip(x, z, reach + 4, Hotel.Under, "Whale")
		end
		local cut = prompt(whale.lever, whale.lever.Position, "The rope", "Cut it", Hotel.Still, 9)
		cut.Triggered:Connect(function(player)
			if now.hotel == state and cut.Enabled and may(now, player, whale.lever.Position, 9) and SmashService.Whale() then
				cut.Enabled = false
				tools.everybody("RopeCut")
			end
		end)
		table.insert(state.connections, whale.home:GetAttributeChangedSignal("Falls"):Connect(function()
			cut.Enabled = false -- however it came down
			for _, rope in CollectionService:GetTagged("HotelRope") do
				rope:ClearAllChildren()
			end
		end))
	end

	-- -----------------------------------------------------------------------------------------------------------------

	return {
		Lift = {
			load = function(now: any)
				local plan = now.map.plan
				local state: State = {
					rules = Lift.new(4, now.seed + 61, table.find(now.map.finds or {}, "Thirteenth") ~= nil), house = Guests.new(#(plan.locks or {}), now.seed + 63),
					doors = Hotel.doors(plan), frames = {}, gates = {}, sign = folder(now.map.folder, "Lift"), from = 1,
					keys = {}, locks = {}, held = {}, pressed = {}, hunters = {}, connections = {},
				}
				now.hotel = state
				CollectionService:AddTag(state.sign, "HotelLift")
				state.rules.doors = #state.doors
				doors(now, state)
				if state.rules.extra then
					thirteenth(now, state)
				end
				keys(now, state)
				locks(now, state)
				minibars(now, state)
				chandelier(now, state)
				publish(state)
				table.insert(state.connections, Players.PlayerRemoving:Connect(function(player)
					drop(state, player)
					state.pressed[player] = nil
				end))
			end,
			step = function(now: any, clock: number)
				local state: State = now.hotel
				local dt = math.clamp(clock - (state.last or clock), 0, 1)
				state.last = clock
				stepLift(now, dt)
				for player in state.held do
					local root, humanoid = Body.root(player), Body.humanoid(player)
					if not root or not humanoid or humanoid.Health <= 0 then
						drop(state, player)
						tools.everybody("KeyLeft")
					elseif (player:GetAttribute("HotelKeys") or "") == "" then
						state.held[player] = nil -- used up
					elseif humanoid.FloorMaterial ~= Enum.Material.Air then
						state.held[player] = root.Position - Vector3.yAxis * 2
					end
				end
				for _, lock in state.locks do
					if lock.shut and (not lock.leaf:IsDescendantOf(workspace) or not lock.leaf.CanCollide) then
						unlock(now, lock) -- something went through it
					end
					if lock.shut then
						for _, player in Players:GetPlayers() do
							local root = Body.root(player)
							if player:GetAttribute("King") and root and (root.Position - lock.leaf.Position).Magnitude <= 7 then
								swing(now, state, lock) -- doors open for a king, and nobody hits him with a pillow
								break
							end
						end
					end
				end
			end,
			unload = function(now: any)
				local state: State = now.hotel
				now.hotel = nil
				if not state then
					return
				end
				SmashService.Landed = nil
				for _, connection in state.connections do
					connection:Disconnect()
				end
				for _, player in Players:GetPlayers() do
					local root = Body.root(player)
					if root and player:GetAttribute("Pillowed") then
						root.Anchored = false
					end
					player:SetAttribute("Pillowed", nil)
					player:SetAttribute("HotelKeys", nil)
				end
			end,
		},
	}
end
