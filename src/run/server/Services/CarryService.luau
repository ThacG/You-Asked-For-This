--!strict
-- Downed teammates. They stay where they fell until somebody carries them to the capsule. Nobody wakes up before the doors shut.
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local Floor = require(script.Parent.Parent.Floor)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Tally = require(script.Parent.Parent.Tally)

local CarryService = {}

local GROUP = "Fallen" -- touches nothing, so it can never block a doorway or push its carrier
local REACH = 11
-- In both arms, face up, across the chest.
local HOLD = CFrame.fromMatrix(Vector3.new(0, -0.2, -1.85), Vector3.zAxis, -Vector3.xAxis, -Vector3.yAxis)
local LIE = CFrame.Angles(math.rad(90), 0, 0)

type Fallen = { player: Player, character: Model, root: BasePart, prompt: ProximityPrompt, at: CFrame, carrier: Player?, saved: boolean }
local fallen: { [Player]: Fallen } = {}

local function burden(player: Player): Fallen?
	for _, one in fallen do
		if one.carrier == player then
			return one
		end
	end
	return nil
end

local function release(one: Fallen)
	local weld = one.root:FindFirstChild("Carried")
	if weld then
		weld:Destroy()
	end
	if one.carrier then
		local carrier = one.carrier
		one.carrier = nil
		carrier:SetAttribute("Carrying", nil)
		StorageService.Refresh(carrier)
	end
end

-- Flat on the floor. Outside that is the shop floor, inside the capsule's own.
local function lay(one: Fallen, at: CFrame, exact: boolean?) -- exact: in the air or on water, at just that height
	release(one)
	local ground = if exact then at.Y elseif CapsuleService.Contains(at.Position) then CapsuleService.Origin.Y else Floor.at(at.Position)
	local up = if exact or CapsuleService.Contains(at.Position) then nil else Floor.up(at.Position)
	if up then
		ground = CapsuleService.Threshold.Y + up
	end
	local _, turn = at:ToOrientation()
	one.root.Anchored = true
	one.at = CFrame.new(at.X, ground + 0.65, at.Z) * CFrame.Angles(0, turn, 0)
	one.character:PivotTo(one.at * LIE)
	one.prompt.Enabled = not one.saved
	-- The downed player's own screen ignores a move that arrives together with the anchor, so say it once more.
	local spot = one.at
	task.delay(0.3, function()
		if one.at == spot and not one.carrier and one.character.Parent and fallen[one.player] == one then
			one.character:PivotTo(spot * CFrame.new(0, 0.02, 0) * LIE)
		end
	end)
end

local function lift(one: Fallen, player: Player)
	local root = Body.root(player)
	if one.saved or one.carrier or not root or not Body.near(player, one.root.Position, REACH) then
		return
	elseif Body.full(player) or player:GetAttribute("Carrying") then
		StateService.Tell(player, "ArmsFull")
		return
	end
	one.carrier, one.prompt.Enabled = player, false
	player:SetAttribute("Carrying", one.player.DisplayName)
	StorageService.Refresh(player)
	one.character:PivotTo(root.CFrame * HOLD)
	local weld = Instance.new("WeldConstraint")
	weld.Name, weld.Part0, weld.Part1, weld.Parent = "Carried", root, one.root, one.root
	one.root.Anchored = false
	StateService.Tell(one.player, "PickedUp")
end

-- Call when a character has just died outside. The body stays as it is and lies down.
function CarryService.Down(player: Player, at: CFrame)
	CarryService.PutDown(player)
	CarryService.Clear(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not character or not root then
		return
	end
	Body.unseat(character)
	local jointed = character:FindFirstChildWhichIsA("Motor6D", true) ~= nil
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") then
			part.CollisionGroup, part.Massless, part.CanTouch = GROUP, true, false
			part.AssemblyLinearVelocity, part.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
			if not jointed and part ~= root and not part:FindFirstAncestorOfClass("Accessory") then
				local weld = Instance.new("WeldConstraint")
				weld.Part0, weld.Part1, weld.Parent = root, part, part
			end
		end
	end
	root.RootPriority = -10
	root:AddTag("Glide") -- belts, rivers and rising lava move whoever lies there in steps
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name, prompt.ObjectText, prompt.ActionText = "Carry", player.DisplayName, "Carry"
	prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0.5, 8, false
	prompt.KeyboardKeyCode, prompt.GamepadKeyCode = Enum.KeyCode.F, Enum.KeyCode.ButtonY -- not E, or loot lying next to them would hide it
	prompt.Parent = root
	local one: Fallen = { player = player, character = character, root = root, prompt = prompt, at = at, carrier = nil, saved = CapsuleService.Contains(at.Position) }
	prompt.Triggered:Connect(function(who)
		lift(one, who)
	end)
	fallen[player] = one
	lay(one, at)
end

-- Out of somebody's arms, just in front of them. False when they carried nobody.
function CarryService.PutDown(player: Player): boolean
	local one = burden(player)
	if one then
		local root = Body.root(player)
		lay(one, if root then root.CFrame else one.root.CFrame)
	end
	return one ~= nil
end

function CarryService.Clear(player: Player)
	local one = fallen[player]
	if one then
		release(one)
		one.root:RemoveTag("Glide")
		one.prompt:Destroy()
		fallen[player] = nil
	end
end

function CarryService.Reset()
	for player in fallen do
		CarryService.Clear(player)
	end
end

function CarryService.Saved(player: Player): boolean
	local one = fallen[player]
	return one ~= nil and one.saved
end

-- How many are still lying outside, or on their way when the doors shut.
function CarryService.Left(): number
	local count = 0
	for _, one in fallen do
		count += if one.saved then 0 else 1
	end
	return count
end

-- Whoever lies where way() knows better is laid there instead. The volcano floats them to the new shore.
-- With a second answer of true they are held at just that height.
function CarryService.Refloat(way: (Vector3) -> (CFrame?, boolean?))
	for _, one in fallen do
		if not one.carrier and not one.saved and one.character.Parent and one.root.Parent then
			local to, exact = way(one.root.Position)
			if to then
				lay(one, to, exact)
			end
		end
	end
end

-- A few times a second: carried far enough, dropped by accident, or gone.
function CarryService.Step()
	for player, one in fallen do
		local carrier = one.carrier
		if not player.Parent or not one.character.Parent or not one.root.Parent then
			CarryService.Clear(player)
		elseif carrier then
			local root = Body.root(carrier)
			if not carrier.Parent or not root then
				lay(one, one.root.CFrame)
			elseif CapsuleService.Contains(root.Position) then
				one.saved = true
				lay(one, CapsuleService.Beside(player:GetAttribute("Seat") :: number))
				StateService.Tell(player, "Saved")
				StateService.Tell(carrier, "SavedMate")
				Tally.add(carrier, "Rescue")
			end
		end
	end
end

function CarryService.Init()
	for _, other in { "Default", "Crew", GROUP } do
		if not PhysicsService:IsCollisionGroupRegistered(other) then
			PhysicsService:RegisterCollisionGroup(other)
		end
	end
	for _, other in { "Default", "Crew", GROUP } do
		PhysicsService:CollisionGroupSetCollidable(GROUP, other, false)
	end
	Players.PlayerRemoving:Connect(function(player)
		CarryService.PutDown(player)
		CarryService.Clear(player)
	end)
end

-- What it costs the crew to leave teammates behind, as a share of the contract's pay.
function CarryService.Share(left: number): number
	return math.max(0, 1 - RunConfig.LeftBehind * left)
end

return CarryService
