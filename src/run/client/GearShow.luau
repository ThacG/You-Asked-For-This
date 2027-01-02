--!strict
-- What items and abilities look and sound like. The server tells every screen one event for each moment:
--   { kind = "Stamp", what = "Cast", by = UserId, at = Vector3, when = time of the server, level = 1 to 3, ... }
-- and GearShow.List[kind][what] plays it. Each kind has its own file, such as GearFxStamp and GearFxGlue, and they share GearFx. What lasts (the
-- wrap, the running, the panting) hangs on attributes of the player, and what lies in the world on the unseen parts in workspace.GearWorld, so
-- that somebody who comes later sees it too. This file knows who holds what in the hand, and which sound belongs to a moment.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Away = require(Client:WaitForChild("GearFxAway"))
local Boss = require(Client:WaitForChild("GearFxBoss"))
local Doors = require(Client:WaitForChild("GearFxDoors"))
local Lift = require(Client:WaitForChild("GearFxLift"))
local Espresso = require(Client:WaitForChild("GearFxEspresso"))
local Fan = require(Client:WaitForChild("GearFxFan"))
local Glue = require(Client:WaitForChild("GearFxGlue"))
local Clause = require(Client:WaitForChild("GearFxClause"))
local Conflict = require(Client:WaitForChild("GearFxConflict"))
local Deadline = require(Client:WaitForChild("GearFxDeadline"))
local Hits = require(Client:WaitForChild("GearFxHits"))
local Promotion = require(Client:WaitForChild("GearFxPromotion"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local Kit = require(Client:WaitForChild("Kit"))
local Lunch = require(Client:WaitForChild("GearFxLunch"))
local Notice = require(Client:WaitForChild("GearFxNotice"))
local Note = require(Client:WaitForChild("GearFxNote"))
local Opener = require(Client:WaitForChild("GearFxOpener"))
local Overtime = require(Client:WaitForChild("GearFxOvertime"))
local Paper = require(Client:WaitForChild("GearFxPaper"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Shake = require(Client:WaitForChild("GearFxShake"))
local Shock = require(Client:WaitForChild("GearFxShock"))
local Slide = require(Client:WaitForChild("GearFxSlide"))
local Space = require(Client:WaitForChild("GearFxSpace"))
local Stamp = require(Client:WaitForChild("GearFxStamp"))
local Stapler = require(Client:WaitForChild("GearFxStapler"))
local Swap = require(Client:WaitForChild("GearFxSwap"))
local Magnet = require(Client:WaitForChild("GearFxMagnet"))
local Scroll = require(Client:WaitForChild("GearFxScroll"))
local Drill = require(Client:WaitForChild("GearFxDrill"))
local Staff = require(Client:WaitForChild("GearFxStaff"))
local Undo = require(Client:WaitForChild("GearFxUndo"))
local Wrap = require(Client:WaitForChild("GearFxWrap"))

local GearShow = {}

export type Event = { kind: string, what: string, by: number, at: Vector3, when: number, level: number, [string]: any }

local V = Vector3.new
local WRAP, CLIP, RUN, INK = Color3.fromHex("BFE4FF"), Color3.fromHex("C9CDD2"), Color3.fromHex("FF8A3C"), Color3.fromHex("6B46C1")
local function now(): number
	return workspace:GetServerTimeNow()
end

local function sound(name: string, at: Vector3, volume: number, far: number, speed: number?)
	Sfx.at(at, name, volume, far, speed)
end

local function body(id: number): (BasePart?, Model?)
	local player = Players:GetPlayerByUserId(id)
	local character = player and player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?, character
end

local function hand(id: number): Vector3?
	local root, character = body(id)
	local part = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")) :: BasePart?
	return if part then part.Position elseif root then root.Position else nil
end

Stamp.Sound, Overtime.Sound, Wrap.Sound, Stapler.Sound, Stapler.Hand = sound, sound, sound, sound, hand
Fan.Sound, Fan.Hand, Glue.Sound, Glue.Hand, Paper.Sound = sound, hand, sound, hand, sound
Overtime.Step = function(strength)
	Hands.Jab(strength)
end
Swap.Sound, Boss.Sound, Boss.Hand, Opener.Sound = sound, sound, hand, sound
Slide.Sound, Slide.Hand, Doors.Sound, Doors.Hand, Staff.Sound, Staff.Hand = sound, hand, sound, hand, sound, hand
Note.Sound, Note.Hand, Drill.Sound, Drill.Hand = sound, hand, sound, hand
Glue.Step, Paper.Step, Espresso.Step = Overtime.Step, Overtime.Step, Overtime.Step
Espresso.Sound, Undo.Sound, Magnet.Sound, Scroll.Sound = sound, sound, sound, sound
Away.Sound, Conflict.Sound = sound, sound
Clause.Sound, Deadline.Sound, Notice.Sound, Promotion.Sound = sound, sound, sound, sound
Hits.Sound, Lift.Sound, Lunch.Sound, Shake.Sound, Shock.Sound, Space.Sound = sound, sound, sound, sound, sound, sound

-- What lies in the hand for a moment. Everybody sees it, in the first person it lies in your own hand. Plain for as long as the model is not
-- there ---------------------------------------------------------------------------------------------------------------------------------
local MODELS = { BubbleWrap = "GearWrapRoll", DeskFan = "GearFanHand", EmergencySlide = "GearSlideCase", GlueBottle = "GearGlueBottle", GrapplingStapler = "GearStapler", InflatableBoss = "GearBossPack", LetterOpener = "GearOpenerBlade", LunchBreak = "GearLunchWatch", LunchSandwich = "GearLunchSandwich", Overtime = "GearCard", PaperStorm = "GearPaperStack", RevolvingDoors = "GearDoorsPack", StaffEntrance = "GearStaffHandle", Stamp = "GearStampHand", StickyNote = "GearNotePad", SwapShift = "GearSwapCards" } :: { [string]: string }
GearShow.Models = MODELS -- also for the copies that lie around, see GearFindController
local TURNED = { -- a blade goes on where the arm ends, and a watch looks at whoever holds it
	LetterOpener = CFrame.new(0, -0.5, 0) * CFrame.Angles(-math.pi / 2, 0, 0), LunchBreak = CFrame.new(0, -0.5, -0.5) * CFrame.Angles(0, math.pi, 0),
} :: { [string]: CFrame }
local HANDS = {
	BubbleWrap = function(base: Part)
		base.Size, base.Color, base.Material = V(0.9, 1.1, 0.9), WRAP, Enum.Material.SmoothPlastic
		base.Shape = Enum.PartType.Cylinder
	end,
	DeskFan = function(base: Part)
		base.Size, base.Color, base.Material = V(1.1, 1.3, 0.6), RUN, Enum.Material.Metal
	end,
	EmergencySlide = function(base: Part)
		base.Size, base.Color, base.Material = V(1.1, 0.75, 0.7), Color3.fromHex("4A2C28"), Enum.Material.Fabric
	end,
	GlueBottle = function(base: Part)
		base.Size, base.Color, base.Material = V(0.7, 1.4, 0.6), Kit.IVORY, Enum.Material.SmoothPlastic
	end,
	GrapplingStapler = function(base: Part)
		base.Size, base.Color, base.Material = V(0.45, 0.5, 1.7), RUN, Enum.Material.Metal
	end,
	InflatableBoss = function(base: Part)
		base.Size, base.Color, base.Material = V(1.1, 0.5, 0.9), Color3.fromHex("4B4147"), Enum.Material.SmoothPlastic
	end,
	LetterOpener = function(base: Part)
		base.Size, base.Color, base.Material = V(0.3, 0.08, 3), Color3.fromHex("D9A441"), Enum.Material.Metal
	end,
	LunchBreak = function(base: Part)
		base.Size, base.Color, base.Material = V(0.9, 1.2, 0.2), Color3.fromHex("B98232"), Enum.Material.Metal
	end,
	LunchSandwich = function(base: Part)
		base.Size, base.Color, base.Material = V(0.85, 0.4, 0.8), Color3.fromHex("E8CFA0"), Enum.Material.SmoothPlastic
	end,
	Overtime = function(base: Part)
		base.Size, base.Color, base.Material = V(0.6, 0.9, 0.12), Kit.IVORY, Enum.Material.SmoothPlastic
	end,
	PaperStorm = function(base: Part)
		base.Size, base.Color, base.Material = V(1.2, 0.35, 0.9), Kit.IVORY, Enum.Material.SmoothPlastic
	end,
	RevolvingDoors = function(base: Part)
		base.Size, base.Color, base.Material = V(1.2, 0.4, 0.5), Color3.fromHex("C9953A"), Enum.Material.Metal
	end,
	StaffEntrance = function(base: Part)
		base.Size, base.Color, base.Material = V(1.2, 0.35, 0.4), Color3.fromHex("A8A29A"), Enum.Material.Metal
	end,
	Stamp = function(base: Part)
		base.Size, base.Color, base.Material = V(0.7, 1, 0.7), INK, Enum.Material.Wood
	end,
	StickyNote = function(base: Part)
		base.Size, base.Color, base.Material = V(0.8, 0.35, 0.8), Color3.fromHex("FFD21F"), Enum.Material.SmoothPlastic
	end,
	SwapShift = function(base: Part)
		base.Size, base.Color, base.Material = V(0.6, 0.9, 0.08), INK, Enum.Material.SmoothPlastic
	end,
} :: { [string]: (Part) -> () }

function GearShow.Hand(player: Player, kind: string, seconds: number)
	local character = player.Character
	local grip = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")) :: BasePart?
	local make = HANDS[kind]
	if not character or not grip or not make then
		return
	end
	local old = character:FindFirstChild("GearStandIn")
	if old then
		old:Destroy()
	end
	local set = ReplicatedStorage:FindFirstChild("GearPieces")
	local ready = set and set:FindFirstChild(MODELS[kind])
	local part = (if ready then ready:Clone() else Instance.new("Part")) :: Part
	part.Name, part.Anchored = "GearStandIn", false
	part:SetAttribute("Turn", if kind == "LunchBreak" then 180 else nil) -- for the own eyes
	if not ready then
		make(part)
	end
	part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, true
	part.CFrame = grip.CFrame * (TURNED[kind] or CFrame.new(0, -0.5, -0.5))
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = grip, part, part
	part.Parent = character
	if player == Players.LocalPlayer and not player:GetAttribute("Prop") then -- HandsController shows it in the first person
		player:SetAttribute("Prop", "GearStandIn")
	end
	task.delay(seconds, function()
		if part.Parent then
			part:Destroy()
		end
		if player == Players.LocalPlayer and player:GetAttribute("Prop") == "GearStandIn" and not (player.Character and player.Character:FindFirstChild("GearStandIn")) then
			player:SetAttribute("Prop", nil)
		end
	end)
end

Lunch.Eat = function(player, seconds)
	GearShow.Hand(player, "LunchSandwich", seconds)
end

-- The moments --------------------------------------------------------------------------------------------------------------------------

GearShow.List = {
	BubbleWrap = { Cast = Wrap.Cast, Pop = Wrap.Pop, Off = Wrap.Off },
	StaffEntrance = { Cast = Staff.Cast, Through = Staff.Through, Off = Staff.Off },
	StaplerScroll = { Cast = Scroll.Cast, Nail = Scroll.Nail, Off = Scroll.Off },
	CompanyMagnet = { Cast = Magnet.Cast, Pull = Magnet.Pull, Drag = Magnet.Drag, Bounce = Boss.Bounce, Off = Magnet.Off },
	ConflictOfInterest = { Cast = Conflict.Cast, Roll = Conflict.Roll, Gone = Conflict.Gone, Fly = Shock.Fly, Bounce = Boss.Bounce, Off = Conflict.Off },
	DeskFan = { Cast = Fan.Cast, Push = Fan.Push, Over = Fan.Over, Flat = Fan.Flat, Off = Fan.Off },
	EmergencySlide = { Cast = Slide.Cast, Slip = Slide.Slip, Off = Slide.Off },
	FireDrill = { Cast = Drill.Cast, Ring = Drill.Ring, Leave = Drill.Leave, Slip = Drill.Slip, Off = Drill.Off },
	FinalDeadline = { Cast = Deadline.Cast, Loose = Deadline.Loose, Beam = Deadline.Beam, Fly = Shock.Fly, Bounce = Boss.Bounce, Off = Deadline.Off },
	FirmHandshake = { Cast = Shake.Cast, Punch = Shake.Punch, Fly = Shock.Fly, Bounce = Boss.Bounce, Off = Shake.Off },
	GlueBottle = { Cast = Glue.Cast, Hold = Glue.Hold, Giant = Glue.Giant, Off = Glue.Off },
	GoingUp = { Cast = Lift.Cast, Fly = Shock.Fly, Shake = Lift.Shake, Down = Lift.Down, Off = Lift.Off },
	GrapplingStapler = { Pull = Stapler.Pull, Loot = Stapler.Loot, Snag = Stapler.Snag },
	HundredHits = { Cast = Hits.Cast, Arrive = Hits.Arrive, Off = Hits.Off },
	ImmortalityClause = { Cast = Clause.Cast, Fly = Clause.Fly, Off = Clause.Off },
	InflatableBoss = { Cast = Boss.Cast, Argue = Boss.Argue, Bang = Boss.Bang, Bounce = Boss.Bounce, Off = Boss.Off },
	LetterOpener = { Cast = Opener.Cast, Swing = Opener.Swing, Blow = Opener.Blow, Bounce = Boss.Bounce, Off = Opener.Off },
	LunchBreak = { Cast = Lunch.Cast, Off = Lunch.Off },
	OutOfOffice = { Cast = Away.Cast, Out = Away.Out, Back = Away.Back, Spit = Away.Spit },
	Overtime = { Cast = Overtime.Cast, Off = Overtime.Off },
	PaperStorm = { Cast = Paper.Cast, Torn = Paper.Torn, Off = Paper.Off },
	PersonalSpace = { Cast = Space.Cast, Fly = Shock.Fly, Bounce = Boss.Bounce, Off = Space.Off },
	Promotion = { Cast = Promotion.Cast, Step = Promotion.Step, Shrink = Promotion.Shrink, Bounce = Boss.Bounce, Off = Promotion.Off },
	RevolvingDoors = { Cast = Doors.Cast, Through = Doors.Through, Off = Doors.Off },
	Stamp = { Cast = Stamp.Cast, Bounce = Stamp.Bounce, Off = Stamp.Off },
	StickyNote = { Cast = Note.Cast, Jump = Note.Jump, Off = Note.Off, Stick = function() end, Take = function() end },
	SwapShift = { Cast = Swap.Cast, Swap = Swap.Swap, Off = Swap.Off },
	Termination = { Form = function(event) Notice.Form(event) end, Stamp = Notice.Stamp, Leave = Notice.Leave, Off = Notice.Off },
	TripleEspresso = { Cast = Espresso.Cast, Off = Espresso.Off },
	CtrlZ = { Cast = Undo.Cast, Undo = Undo.Undo, Off = Undo.Off },
} :: { [string]: { [string]: (Event) -> () } }

local HOLDS = { BubbleWrap = 1.1, DeskFan = 0.12, EmergencySlide = 0.12, GlueBottle = 1, GrapplingStapler = 1, InflatableBoss = 0.12, LetterOpener = 0.82, PaperStorm = 0.3, RevolvingDoors = 0.15, StaffEntrance = 0.12, Stamp = 1.1, StickyNote = 0.7, SwapShift = 0.9 } :: { [string]: number }

function GearShow.Play(event: Event)
	local act = GearShow.List[event.kind] and GearShow.List[event.kind][event.what]
	if not act then
		return
	end
	local player = Players:GetPlayerByUserId(event.by)
	if player and event.kind ~= "Overtime" and HOLDS[event.kind] and (event.what == "Cast" or event.what == "Stick" or event.what == "Take" or event.what == "Pull" or event.what == "Loot" or event.what == "Snag") and player ~= Players.LocalPlayer then
		GearShow.Hand(player, event.kind, HOLDS[event.kind])
	end
	if player and event.kind == "LunchBreak" and event.what == "Cast" then -- the watch shows how long it still is
		GearShow.Hand(player, event.kind, math.max(0.5, (event.ends or event.when) - now()))
	end
	if player and event.kind == "Overtime" and event.what == "Cast" then -- the card stays in the fist for as long as it runs
		GearShow.Hand(player, event.kind, math.max(0.5, event.stops - now()))
	end
	task.spawn(act, event)
end

-- What lasts ---------------------------------------------------------------------------------------------------------------------------

local flinched: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any
function GearShow.Start()
	Players.PlayerRemoving:Connect(function(player)
		Away.Gone(player)
		Conflict.Leaves(player)
		Wrap.Gone(player)
		Overtime.Gone(player)
		Espresso.Gone(player)
		Paper.Gone(player)
		Promotion.Gone(player)
		Clause.Gone(player)
	end)
	task.spawn(Fx.ready)
	while true do
		local clock = now()
		for _, player in Players:GetPlayers() do
			Wrap.Watch(player, clock)
			Overtime.Watch(player, clock)
			Espresso.Watch(player, clock)
			Paper.Watch(player, clock)
			Promotion.Watch(player)
			Clause.Watch(player, clock)
		end
		Glue.Watch(clock)
		Fan.Watch(clock)
		Boss.Watch(clock)
		Slide.Watch(clock)
		Doors.Watch(clock)
		Staff.Watch(clock)
		Lift.Watch(clock)
		Note.Watch(clock)
		Notice.Watch(clock)
		Lunch.Watch(clock)
		local map = workspace:FindFirstChild("ContractMap")
		for _, part in if map then map:GetChildren() else {} do
			local till = part:GetAttribute("Flinch")
			if till and till > clock and flinched[part] ~= till then
				flinched[part] = till
				Stamp.Giant(part :: BasePart, clock - Glue.Trod > 0.5)
			end
		end
		task.wait(0.1)
	end
end

return GearShow
