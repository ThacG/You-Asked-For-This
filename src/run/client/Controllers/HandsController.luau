--!strict
-- What you see of yourself in the first person: your own arms with your own sleeves, and whatever they hold.
-- The real arms hang from the shoulders and swing with the body, so from inside they were as thick as tree trunks and never met what they
-- held. These are copies that belong to the view. They always sit in the same place on the screen, and everything lies in them.
-- Only you see them. Everybody else sees your real arms, which GaitController poses.
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Common = ReplicatedStorage:WaitForChild("Common")
local MutationLook = require(Common:WaitForChild("Client"):WaitForChild("MutationLook")) :: any
local Mutations = require(Common:WaitForChild("Mutations")) :: any
local Settings = require(game:GetService("ReplicatedStorage"):WaitForChild("Common"):WaitForChild("Settings"))
local Ui = require(script.Parent.Parent:WaitForChild("Ui"))
local Breath = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Breath"))

local HandsController = {}
local V = Vector3.new

-- Everything is laid out in studs in front of the eyes and then drawn smaller and nearer, which looks the same but never sticks in a wall.
local NEAR = 0.36
local THICK = 0.56 -- how thick a wrist looks, whatever body somebody wears

-- One hand: how each thing is held. Palm: it lies in the open hand. Side: the hand is around its right edge.
local GRIPS = { Mug = "Side", Beans = "Side", Briefcase = "Side", ToolNet = "Side", ToolStick = "Side", ToolWrench = "Side", ToolHorn = "Side", ToolLunchbox = "Side", ToolBasket = "Side", ToolPen = "Side" } :: { [string]: string }
local TURN = { Mug = -8, Beans = 12, Briefcase = 10, Fish = 24, Pizza = 20, Cheese = 40, Cash = 30 } :: { [string]: number }

type Bone = { part: BasePart, size: Vector3, top: CFrame, bottom: CFrame }
type Arm = { side: number, bones: { Bone }, size: number } -- from the hand up to the shoulder
type Item = {
	kind: string, from: BasePart, body: BasePart, size: Vector3, big: boolean,
	odd: { string }, room: number, pose: CFrame, -- its mutations, how much more or less space they get, and how it stands
	extras: { { part: BasePart, at: CFrame, size: Vector3 } }, count: number, dressed: boolean,
}

local player = Players.LocalPlayer
local winded = 0 -- how far into a breath
local own = false
local rig: Model?
local arms: { Arm } = {}
local worn: { [Instance]: boolean } = {} -- what the copies were made from
local item: Item?
local load: { size: Vector3, body: number, at: number }? -- a caught animal, drawn by CreatureController
local bag: { [BasePart]: Item } = {} -- what a task made you pick up, except animals: food, boxes, parcels
local frame = CFrame.identity
local rise, step, stride, sway, last = 0, 0, 0, Vector2.zero, CFrame.identity
local showing = ""
local jab, jabAt = 0, 0 -- a tool goes off: how far the hand shoots forward, and since when

local BONES = { { "Hand", "Wrist", nil }, { "LowerArm", "Elbow", "Wrist" }, { "UpperArm", "Shoulder", "Elbow" } } :: { { string } }

local function bare(part: BasePart): BasePart
	local copy = part:Clone()
	for _, child in copy:GetChildren() do
		if not (child:IsA("SurfaceAppearance") or child:IsA("SpecialMesh") or child:IsA("Decal") or child:IsA("Texture")) then
			child:Destroy()
		end
	end
	copy.Anchored, copy.CanCollide, copy.CanTouch, copy.CanQuery, copy.CastShadow, copy.Massless = true, false, false, false, false, true
	copy.LocalTransparencyModifier = 0
	return copy
end

local function joint(part: BasePart, name: string?, fallback: Vector3): CFrame
	local at = name and part:FindFirstChild(name .. "RigAttachment") :: Attachment?
	return if at then CFrame.new(at.CFrame.Position) else CFrame.new(fallback)
end

local function clear()
	if rig then
		rig:Destroy()
	end
	rig, item = nil, nil
	table.clear(bag)
	table.clear(arms)
	table.clear(worn)
end

-- Copies the arms. A shirt only shows on a body with a Humanoid, so the copies get one that does nothing.
local function build(character: Model): boolean
	local model = Instance.new("Model")
	local list: { Arm } = {}
	for _, side in { 1, -1 } do
		local word = if side == 1 then "Right" else "Left"
		local bones: { Bone } = {}
		for _, info in BONES do
			local part = character:FindFirstChild(word .. info[1]) :: BasePart?
			if part then
				local half = part.Size.Y / 2
				local copy = bare(part)
				copy.Parent = model
				table.insert(bones, { part = copy, size = part.Size, top = joint(part, word .. info[2], V(0, half, 0)), bottom = joint(part, info[3] and word .. info[3], V(0, -half, 0)) })
				worn[part] = true
			end
		end
		local whole = character:FindFirstChild(word .. " Arm") :: BasePart? -- the old body with one block for each arm
		if #bones == 0 and whole then
			local copy = bare(whole)
			copy.Parent = model
			table.insert(bones, { part = copy, size = whole.Size, top = CFrame.new(0, whole.Size.Y / 2, 0), bottom = CFrame.new(0, -whole.Size.Y / 2, 0) })
			worn[whole] = true
		end
		if #bones == 0 then
			model:Destroy()
			return false
		end
		table.insert(list, { side = side, bones = bones, size = math.clamp(THICK / bones[1].size.X, 0.45, 1.3) })
	end
	local humanoid = Instance.new("Humanoid")
	humanoid.EvaluateStateMachine, humanoid.RequiresNeck, humanoid.BreakJointsOnDeath = false, false, false
	humanoid.DisplayDistanceType, humanoid.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	local real = character:FindFirstChildOfClass("Humanoid")
	if real then
		humanoid.RigType = real.RigType
	end
	for _, look in character:GetChildren() do
		if look:IsA("Shirt") or look:IsA("BodyColors") then
			look:Clone().Parent = model
			worn[look] = true
		end
	end
	humanoid.Parent = model
	local glow = Instance.new("PointLight") -- the headlamp shines past them, and nobody wants to hold a black shape
	glow.Range, glow.Brightness, glow.Shadows, glow.Color, glow.Parent = 3, 0.45, false, Color3.fromHex("FFF0D8"), list[1].bones[1].part
	model.Name = "MyArms"
	rig, arms = model, list
	return true
end

-- Puts something at a place in front of the eyes.
local function place(part: BasePart, at: CFrame, size: Vector3, scale: number)
	part.CFrame = frame * (at.Rotation + at.Position * NEAR)
	part.Size = size * scale * NEAR
	part.LocalTransparencyModifier = 0
end

-- The same for an item and everything that sits on it. Its effects start once it has its size.
local function show(thing: Item, at: CFrame, scale: number)
	at *= thing.pose
	place(thing.body, at, thing.size, scale)
	for _, extra in thing.extras do
		place(extra.part, at * (extra.at.Rotation + extra.at.Position * scale), extra.size, scale)
	end
	if not thing.dressed and #thing.odd > 0 then
		thing.dressed = true
		MutationLook.dress(thing.body, thing.odd, { k = scale * NEAR, locked = true })
	end
end

-- After a change in the settings: take the thing in the hand again, with other effects.
function HandsController.Redress()
	if item then
		item.body:Destroy()
		item = nil
	end
end

-- palm: the point the hand touches. way: where the arm points. thumb: where the thumb points. The elbow follows from that.
local function reach(arm: Arm, palm: Vector3, way: Vector3, thumb: Vector3)
	local up = -way.Unit
	local back = -(thumb - up * thumb:Dot(up)).Unit
	local right = up:Cross(back)
	local turn = CFrame.fromMatrix(Vector3.zero, right, up, back)
	local s, hand = arm.size, arm.bones[1]
	local face = right * -arm.side
	local elbow = CFrame.fromAxisAngle(turn:VectorToObjectSpace(up:Cross(-Vector3.yAxis)), 0.22) -- the upper arm hangs down behind it
	local at = turn + palm - face * hand.size.X * s * 0.42
	for i, bone in arm.bones do
		if i > 1 then
			local before = arm.bones[i - 1]
			local bend = if i == 3 then elbow else CFrame.identity
			at = at * CFrame.new(before.top.Position * s) * bend * CFrame.new(-bone.bottom.Position * s)
		end
		place(bone.part, at, bone.size, s)
	end
end

local function hide(arm: Arm)
	for _, bone in arm.bones do
		bone.part.LocalTransparencyModifier = 1
	end
end

-- Both arms around something this large: where its middle goes. It stays under the middle of the screen.
-- Something low is held higher, or the bar with your pockets would hide it.
local FLOOR, FRONT, SEEN = -1.72, -1.85, -0.5
local function lift(high: number): number
	return math.max(FLOOR + high / 2, SEEN - high / 2)
end
local function middle(size: Vector3): Vector3
	return V(0, lift(size.Y), FRONT - size.Z / 2)
end

local function hug(at: Vector3, wide: number, high: number)
	for _, arm in arms do
		reach(arm, at + V(arm.side * wide / 2, -high * 0.12, 0.12), V(-arm.side * 0.16, 0.36, -0.9), Vector3.yAxis)
	end
end

local WIDE, HIGH, DEEP = 2.5, 1.55, 2.2 -- the most room something may take in both arms
local function fit(size: Vector3): number
	return math.min(1, WIDE / size.X, HIGH / size.Y, DEEP / size.Z)
end

-- Several small things of a task lie side by side in your arms, further left and smaller when the right hand holds something else.
local ROOM, ASIDE = { 2.3, 1.25, 0.88, 0.88 }, { { 0 }, { 0.66, -0.66 }, { 0, -0.92, 0.92 }, { 0, -0.92, 0.92, 0 } } -- a fourth one sits on top of the first
local function bagged(): number
	local most = (player:GetAttribute("TaskBag") or 0) :: number
	for from in bag do -- also what belongs to a side job
		most = math.max(most, (from:GetAttribute("Place") or 1) :: number)
	end
	return math.clamp(most, 0, 4)
end
local function slot(size: Vector3, place: number): (Vector3, number)
	local count, busy = math.max(bagged(), math.min(place, 4)), item ~= nil and not item.big
	local small = if busy then 0.6 else 1
	local scale = math.min(1, ROOM[count] * small / size.X, HIGH * small / size.Y, DEEP * small / size.Z)
	local x = (ASIDE[count][math.min(place, count)] or 0) * small - (if busy then 0.95 else 0)
	return V(x, lift(size.Y * scale) + (if place >= 4 then size.Y * scale * 0.9 else 0), FRONT - 0.25 - size.Z * scale / 2), scale
end

-- For CreatureController: is the view showing arms, and where does an animal of this size stand in them. Gives the ground under its feet
-- and how much smaller it is drawn. body: how wide its trunk is, because tails and wings do not count for the hands.
function HandsController.On(): boolean
	return own and rig ~= nil
end

-- place: one of several small ones, see slot.
function HandsController.Cradle(size: Vector3, body: number, place: number?): (CFrame, number)
	if place then
		local at, scale = slot(size, place)
		return frame * CFrame.new((at - V(0, size.Y * scale / 2, 0)) * NEAR), scale * NEAR
	end
	load = { size = size, body = body, at = os.clock() }
	local scale = fit(size)
	local at = middle(size * scale)
	return frame * CFrame.new((at - V(0, size.Y * scale / 2, 0)) * NEAR), scale * NEAR
end

local function held(character: Model): BasePart?
	local kind = player:GetAttribute("Holding") or player:GetAttribute("Prop") -- Prop: something that is no item, see Optional modules
	local body = kind and character:FindFirstChild(kind)
	return if body and body:IsA("BasePart") then body else nil
end

-- Everything of an item that can be seen, without what makes it work in the world.
local function whole(body: BasePart): BasePart
	local copy = body:Clone()
	for _, child in copy:GetDescendants() do
		if child:IsA("BasePart") then
			child.Anchored, child.CanCollide, child.CanTouch, child.CanQuery, child.CastShadow = true, false, false, false, false
		elseif not (child:IsA("Model") or child:IsA("SurfaceAppearance") or child:IsA("SpecialMesh") or child:IsA("Decal") or child:IsA("Texture")) then
			child:Destroy()
		end
	end
	for _, tag in CollectionService:GetTags(copy) do
		CollectionService:RemoveTag(copy, tag)
	end
	copy.Anchored, copy.CanCollide, copy.CanTouch, copy.CanQuery, copy.CastShadow, copy.Massless = true, false, false, false, false, true
	copy.LocalTransparencyModifier = 0
	return copy
end

-- Hides the real thing in the real hand. Says how many parts it has, because some may arrive later.
local function conceal(body: BasePart): number
	local count = 0
	body.LocalTransparencyModifier = 1
	for _, part in body:GetDescendants() do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = 1
			count += if part:GetAttribute("Extra") then 0 else 1
		end
	end
	return count
end

local function take(body: BasePart?, model: Model)
	local count = if body then conceal(body) else 0
	if item and item.from == body and item.count == count then
		return
	elseif item then
		item.body:Destroy()
		item = nil
	end
	if body then
		local copy, odd = whole(body), MutationLook.of(body)
		MutationLook.paint(copy, odd)
		local extras = {}
		for _, part in copy:GetDescendants() do
			if part:IsA("Weld") then
				part:Destroy() -- place moves them
			elseif part:IsA("BasePart") then
				part.Anchored = true
				table.insert(extras, { part = part, at = copy.CFrame:ToObjectSpace(part.CFrame), size = part.Size })
			end
		end
		copy.Parent = model
		item = {
			kind = body.Name, from = body, body = copy, size = body.Size, big = player:GetAttribute("Carrying") ~= nil,
			odd = odd, room = math.clamp(Mutations.scale(odd), 0.7, 1.25), pose = MutationLook.pose(odd), extras = extras, count = count, dressed = false,
		}
	end
end

-- Copies of the food, boxes and parcels you carry. The real ones are only for the others.
local function load2(model: Model)
	local mine: { [BasePart]: boolean } = {}
	for _, body in CollectionService:GetTagged("InArms") do
		if body:IsA("BasePart") and body:GetAttribute("By") == player.UserId and not body:GetAttribute("Beast") and body:IsDescendantOf(workspace) then
			mine[body] = true
			conceal(body)
			if not bag[body] then
				local copy = whole(body)
				copy.Transparency = body.Transparency
				local extras = {}
				for _, part in copy:GetDescendants() do
					if part:IsA("BasePart") then
						table.insert(extras, { part = part, at = copy.CFrame:ToObjectSpace(part.CFrame), size = part.Size })
					end
				end
				copy.Parent = model
				bag[body] = { kind = body.Name, from = body, body = copy, size = body.Size, big = false, odd = {}, room = 1, pose = CFrame.identity, extras = extras, count = 0, dressed = true }
			end
		end
	end
	for body, thing in bag do
		if not mine[body] then
			thing.body:Destroy()
			bag[body] = nil
			for _, part in if body.Parent then { body, table.unpack(body:GetDescendants()) } else {} :: { any } do
				if part:IsA("BasePart") then
					part.LocalTransparencyModifier = 0
				end
			end
		end
	end
end

local function draw(dt: number)
	local character, camera = player.Character, workspace.CurrentCamera
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not own or not character or not humanoid or camera.CameraType == Enum.CameraType.Scriptable or player:GetAttribute("Zoom") then -- behind a raised camera there is nothing to see of them
		if rig then
			rig.Parent = nil
		end
		last, rise, showing = camera.CFrame, 0, ""
		return
	end
	for from in worn do -- a new body or new clothes
		if from.Parent ~= character then
			clear()
			break
		end
	end
	if not rig and not build(character) then
		return
	end
	local model = rig :: Model
	local body = held(character)
	take(body, model)
	load2(model)
	for _, part in character:GetChildren() do
		if part:IsA("BasePart") and worn[part] then
			part.LocalTransparencyModifier = 1
		end
	end
	local carrying = player:GetAttribute("Carrying") ~= nil
	if load and os.clock() - load.at > 0.2 then
		load = nil
	end
	local signR, signL = nil :: { Vector3 }?, nil :: { Vector3 }?
	if HandsController.Sign and not item and not carrying and bagged() == 0 then
		signR, signL = HandsController.Sign()
	end
	local what = if signR then "Sign" elseif item then item.kind elseif carrying then "Arms" elseif bagged() > 0 then "Bag" else ""
	if what ~= showing then
		showing, rise = what, 0
	end
	model.Parent = if what == "" then nil else camera
	-- Coming up from below, lagging a little behind a turn, and swinging with every step.
	local calm = Ui.calm()
	rise = if calm then 1 else rise + (1 - rise) * (1 - math.exp(-14 * dt))
	local turned = last:ToObjectSpace(camera.CFrame).LookVector
	last = camera.CFrame
	local root = character.PrimaryPart
	local speed = if root and humanoid.FloorMaterial ~= Enum.Material.Air and not humanoid.Sit then (root.AssemblyLinearVelocity * V(1, 0, 1)).Magnitude else 0
	if calm then
		sway, stride = Vector2.zero, 0
	else
		local aim = Vector2.new(math.clamp(-turned.X * 1.6, -0.16, 0.16), math.clamp(-turned.Y * 1.6, -0.12, 0.12))
		sway = sway:Lerp(aim, 1 - math.exp(-11 * dt))
		stride += ((if Settings.of(Players.LocalPlayer, "Bob") then math.min(speed / 16, 1.3) else 0) - stride) * (1 - math.exp(-9 * dt))
		step += dt * (4 + speed * 0.42)
	end
	local tired = if calm then 0 else Breath.tired((Players.LocalPlayer:GetAttribute("Energy") or 1) :: number, Players.LocalPlayer:GetAttribute("Spent") == true)
	winded += ((if calm then 0 else 1.7 + 5.5 * tired) * dt) -- the faster somebody breathes, the faster the hands go up and down
	local breath = if calm then 0 else math.sin(winded) * (0.012 + 0.03 * tired)
	local shift = V(sway.X + math.sin(step) * 0.05 * stride, sway.Y + breath - math.abs(math.cos(step)) * 0.06 * stride - (1 - rise) * 1.3, 0)
	local since = os.clock() - jabAt
	local out = if since < 0.07 then since / 0.07 elseif since < 0.4 then (1 - (since - 0.07) / 0.33) ^ 2 else 0
	shift += V(-0.35, 0.3, -1) * (if calm then 0 else jab * out)
	frame = camera.CFrame * CFrame.new(shift * NEAR) * CFrame.Angles(0, 0, sway.X * -0.25)
	if what == "" then
		return
	end
	if signR then
		rise = 1
		reach(arms[1], signR[1], signR[2], signR[3])
		if signL then
			reach(arms[2], signL[1], signL[2], signL[3])
		else
			hide(arms[2])
		end
		return
	end
	for from, thing in bag do
		local at, scale = slot(thing.size, (from:GetAttribute("Place") or 1) :: number)
		show(thing, CFrame.new(at) * CFrame.Angles(0.12, 0, 0), scale)
	end
	local full = bagged() > 0
	if item and item.big then
		local scale = fit(item.size)
		local size = item.size * scale
		local at = middle(size)
		show(item, CFrame.new(at) * CFrame.Angles(0.12, 0, 0), scale)
		hug(at, size.X, size.Y)
	elseif item then
		local grip = GRIPS[item.kind] or "Palm"
		local scale = math.min(1, 1.3 * item.room / math.max(item.size.X, item.size.Z), 1.1 * item.room / item.size.Y)
		local size = item.size * scale
		local turn = CFrame.Angles(0, math.rad(TURN[item.kind] or item.body:GetAttribute("Turn") or 0), 0)
		local right = arms[1]
		if grip == "Side" then
			local at = V(1.34, -0.84, -2.6)
			show(item, CFrame.new(at) * CFrame.Angles(0.1, 0, 0.04) * turn, scale)
			reach(right, at + V(size.X / 2 - 0.04, -0.06, 0.06), V(-0.3, 0.4, -0.86), Vector3.yAxis)
		else
			local at = V(1.3, -1.3, -2.7)
			show(item, CFrame.new(at + V(0, size.Y / 2, 0)) * CFrame.Angles(0.1, 0, 0) * turn, scale)
			reach(right, at + V(size.X * 0.06, 0, size.Z * 0.16), V(-0.42, 0.34, -0.84), V(1, 0, 0.4))
		end
		if full then -- the other arm keeps the things of the task
			reach(arms[2], V(-1.65, -1.45, -2.1), V(0.2, 0.36, -0.9), Vector3.yAxis)
		else
			hide(arms[2])
		end
	elseif full then
		hug(V(0, -1.1, -2.2), if bagged() == 1 then 1.7 else 2.6, 1)
	elseif load then
		local scale = fit(load.size)
		local size = load.size * scale
		hug(middle(size), load.body * scale * 0.86, size.Y)
	else -- a teammate, who lies across in front of you
		for _, arm in arms do
			reach(arm, V(arm.side * 0.86, -1.28, -2.3), V(-arm.side * 0.34, 0.3, -0.9), Vector3.yAxis)
		end
	end
end

function HandsController.Eyes(now: boolean)
	own = now
end

-- What empty hands do in the view, set by an ability for as long as it lasts: for the right and the left one where the palm is, which way the
-- arm points and where its thumb points. nil: that one is not there.
HandsController.Sign = nil :: (() -> ({ Vector3 }?, { Vector3 }?))?

-- Forward when it punches or throws, and back with a minus when it kicks.
function HandsController.Jab(strength: number)
	jab, jabAt = strength, os.clock()
end

function HandsController.Start()
	RunService:BindToRenderStep("CapsuleHands", Enum.RenderPriority.Camera.Value + 3, draw)
	player.CharacterRemoving:Connect(clear)
end

return HandsController
