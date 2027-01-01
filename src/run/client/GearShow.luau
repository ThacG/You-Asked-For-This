--!strict
-- What items and abilities look and sound like. The server tells every screen one event for each moment:
--   { kind = "Stamp", what = "Cast", by = UserId, at = Vector3, when = time of the server, level = 1 to 3, ... }
-- and GearShow.List[kind][what] plays it. Each kind has its own file, GearFxStamp, GearFxOvertime, GearFxWrap and GearFxStapler, and they
-- share GearFx. What lasts (the wrap, the running, the panting) hangs on attributes of the player, so that somebody who comes later sees it
-- too. This file knows who holds what in the hand, and which sound belongs to a moment.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = script.Parent
local Fx = require(Client:WaitForChild("GearFx"))
local Hands = require(Client:WaitForChild("Controllers"):WaitForChild("HandsController"))
local Kit = require(Client:WaitForChild("Kit"))
local Overtime = require(Client:WaitForChild("GearFxOvertime"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Stamp = require(Client:WaitForChild("GearFxStamp"))
local Stapler = require(Client:WaitForChild("GearFxStapler"))
local Wrap = require(Client:WaitForChild("GearFxWrap"))

local GearShow = {}

export type Event = { kind: string, what: string, by: number, at: Vector3, when: number, level: number, [string]: any }

local V = Vector3.new
local WRAP, CLIP, RUN, INK = Color3.fromHex("BFE4FF"), Color3.fromHex("C9CDD2"), Color3.fromHex("FF8A3C"), Color3.fromHex("6B46C1")
-- Sounds that stand in until the real ones are there. Left: the name the real one will get.
local SOUNDS = {
	BwWrap = { "PassageWhoosh", 1.5 }, BwTug = { "MapUnfold", 1.6 }, BwPop = { "OrbPop", 0.9 }, BwPip = { "OrbPop", 1.9 },
	GsShoot = { "NetThrow", 1.3 }, GsHook = { "LeverPull", 1.4 }, GsTwang = { "LeverPull", 1.9 }, GsPull = { "PassageWhoosh", 1.2 }, GsDrop = { "LeverPull", 2.2 },
	OtPunch = { "LeverPull", 1.2 }, OtInhale = { "PassageWhoosh", 1.8 }, OtGo = { "PassageWhoosh", 1.35 }, OtTick = { "LeverPull", 2 }, OtRip = { "MapUnfold", 1.4 }, OtPant = { "ProblemYawn", 1.3 },
	StUp = { "MapUnfold", 1.2 }, StCreak = { "CeilingCreak", 1 }, StSlam = { "BearSlam", 0.85 }, StGrind = { "StatueScrape", 1.2 }, StPeel = { "MapUnfold", 0.9 }, StSnap = { "OrbPop", 0.7 }, StTick = { "OrbPop", 1.6 }, StBounce = { "OrbPop", 0.5 },
} :: { [string]: { any } }

local function now(): number
	return workspace:GetServerTimeNow()
end

local function sound(name: string, at: Vector3, volume: number, far: number)
	local row = SOUNDS[name]
	Sfx.at(at, row[1], volume, far, row[2])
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
Overtime.Step = function(strength)
	Hands.Jab(strength)
end

-- What lies in the hand for a moment. Everybody sees it, in the first person it lies in your own hand. Plain for as long as the model is not
-- there ---------------------------------------------------------------------------------------------------------------------------------
local MODELS = { BubbleWrap = "GearWrapRoll", GrapplingStapler = "GearStapler", Overtime = "GearCard", Stamp = "GearStampHand" } :: { [string]: string }
local HANDS = {
	BubbleWrap = function(base: Part)
		base.Size, base.Color, base.Material = V(0.9, 1.1, 0.9), WRAP, Enum.Material.SmoothPlastic
		base.Shape = Enum.PartType.Cylinder
	end,
	GrapplingStapler = function(base: Part)
		base.Size, base.Color, base.Material = V(0.45, 0.5, 1.7), RUN, Enum.Material.Metal
	end,
	Overtime = function(base: Part)
		base.Size, base.Color, base.Material = V(0.6, 0.9, 0.12), Kit.IVORY, Enum.Material.SmoothPlastic
	end,
	Stamp = function(base: Part)
		base.Size, base.Color, base.Material = V(0.7, 1, 0.7), INK, Enum.Material.Wood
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
	if not ready then
		make(part)
	end
	part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, true
	part.CFrame = grip.CFrame * CFrame.new(0, -0.5, -0.5)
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

-- The moments --------------------------------------------------------------------------------------------------------------------------

GearShow.List = {
	BubbleWrap = { Cast = Wrap.Cast, Pop = Wrap.Pop, Off = Wrap.Off },
	GrapplingStapler = { Pull = Stapler.Pull, Loot = Stapler.Loot, Snag = Stapler.Snag },
	Overtime = { Cast = Overtime.Cast, Off = Overtime.Off },
	Stamp = { Cast = Stamp.Cast, Bounce = Stamp.Bounce, Off = Stamp.Off },
} :: { [string]: { [string]: (Event) -> () } }

local HOLDS = { BubbleWrap = 1.1, GrapplingStapler = 1, Stamp = 1.1 } :: { [string]: number }

function GearShow.Play(event: Event)
	local act = GearShow.List[event.kind] and GearShow.List[event.kind][event.what]
	if not act then
		return
	end
	local player = Players:GetPlayerByUserId(event.by)
	if player and event.kind ~= "Overtime" and (event.what == "Cast" or event.what == "Pull" or event.what == "Loot" or event.what == "Snag") and player ~= Players.LocalPlayer then
		GearShow.Hand(player, event.kind, HOLDS[event.kind])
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
		Wrap.Gone(player)
		Overtime.Gone(player)
	end)
	task.spawn(Fx.ready)
	while true do
		local clock = now()
		for _, player in Players:GetPlayers() do
			Wrap.Watch(player, clock)
			Overtime.Watch(player, clock)
		end
		local map = workspace:FindFirstChild("ContractMap")
		for _, part in if map then map:GetChildren() else {} do
			local till = part:GetAttribute("Flinch")
			if till and till > clock and flinched[part] ~= till then
				flinched[part] = till
				Stamp.Giant(part :: BasePart)
			end
		end
		task.wait(0.1)
	end
end

return GearShow
