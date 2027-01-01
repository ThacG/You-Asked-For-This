--!strict
-- What items and abilities look and sound like. The server tells every screen one event for each moment:
--   { kind = "Stamp", what = "Cast", by = UserId, at = Vector3, when = time of the server, level = 1 to 3, ... }
-- and GearShow.List[kind][what] plays it. Everything in here is a stand-in from plain parts and sounds that exist already. The real effects
-- of docs/plans/ABILITY_EFFECTS.md replace one function after the other, without anything else having to change. What lasts (the wrap, the
-- running, the panting) hangs on attributes of the player, so that somebody who comes later sees it too.
-- Calm effects: nothing in here flashes or shakes the camera, and the rest is halved.
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Client = script.Parent
local Fx = require(Client:WaitForChild("Fx"))
local Kit = require(Client:WaitForChild("Kit"))
local Props = require(Client:WaitForChild("Props"))
local Rules = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("GearRules"))
local Sfx = require(Client:WaitForChild("Sfx"))
local Ui = require(Client:WaitForChild("Ui"))

local GearShow = {}

export type Event = { kind: string, what: string, by: number, at: Vector3, when: number, level: number, [string]: any }

local V = Vector3.new
local WRAP, CLIP, RUN, INK = Color3.fromHex("BFE4FF"), Color3.fromHex("C9CDD2"), Color3.fromHex("FF8A3C"), Color3.fromHex("6B46C1")
-- Sounds that stand in until the real ones are there. Left: the name the real one will get.
local SOUNDS = {
	BwWrap = { "PassageWhoosh", 1.5 }, BwPop = { "OrbPop", 0.9 },
	GsShoot = { "NetThrow", 1.3 }, GsHook = { "LeverPull", 1.4 }, GsPull = { "PassageWhoosh", 1.2 },
	OtPunch = { "LeverPull", 1.2 }, OtGo = { "PassageWhoosh", 1.35 }, OtPant = { "ProblemYawn", 1.3 },
	StUp = { "CeilingCreak", 1 }, StSlam = { "BearSlam", 0.85 }, StPeel = { "MapUnfold", 0.9 },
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

local function plain(size: Vector3, color: Color3, shape: Enum.PartType?): Part
	local part = Props.plain(size, color, shape)
	part.CanCollide, part.CanTouch, part.CanQuery, part.Anchored, part.CastShadow = false, false, false, true, false
	part.Parent = workspace
	return part
end

local function tween(part: Instance, seconds: number, goal: { [string]: any }, style: Enum.EasingStyle?, way: Enum.EasingDirection?)
	TweenService:Create(part, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, way or Enum.EasingDirection.Out), goal):Play()
end

-- Runs act every frame for some seconds. Ends by itself when it returns false.
local function every(seconds: number, act: (number) -> boolean?, done: () -> ())
	local began = os.clock()
	local link: RBXScriptConnection
	link = RunService.Heartbeat:Connect(function()
		local t = (os.clock() - began) / seconds
		if t >= 1 or act(t) == false then
			link:Disconnect()
			done()
		end
	end)
end

-- Stand-in models for the hand. Everybody sees them for a moment, in the first person they lie in your own hand -------------------------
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
	local part = Instance.new("Part")
	part.Name = "GearStandIn"
	make(part)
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

-- A chain from a hand to something that may move.
local function chain(from: () -> Vector3?, to: (number) -> Vector3?, seconds: number)
	local rope = plain(V(0.14, 0.14, 1), CLIP)
	rope.Material = Enum.Material.Metal
	every(seconds, function(t)
		local a, b = from(), to(t)
		if not a or not b then
			return false
		end
		local far = (b - a).Magnitude
		if far > 0.2 then
			rope.Size, rope.CFrame = V(0.14, 0.14, far), CFrame.lookAt(a, b) * CFrame.new(0, 0, -far / 2)
		end
		return nil
	end, function()
		rope:Destroy()
	end)
end

-- The moments --------------------------------------------------------------------------------------------------------------------------

local shadows: { [string]: Instance } = {} -- stamps on their way, by who and where

local function key(event: Event): string
	return `{event.by} {math.round(event.at.X)} {math.round(event.at.Z)}`
end

GearShow.List = {
	BubbleWrap = {
		Cast = function(event)
			sound("BwWrap", event.at, 0.5, 40)
		end,
		Pop = function(event)
			sound("BwPop", event.at, 0.9, 90)
			Props.burst(event.at, WRAP, if Ui.calm() then 6 else 14, 5)
		end,
		Off = function(event)
			Props.puffs(event.at, 1, 0.2)
		end,
	},
	GrapplingStapler = {
		Pull = function(event)
			local hook, seconds = event.hook :: Vector3, math.max(0.1, event.stops - now())
			sound("GsShoot", event.at, 0.6, 60)
			sound("GsHook", hook, 0.6, 60)
			sound("GsPull", event.at, 0.4, 50)
			local own = event.by == event.who
			chain(function()
				return hand(event.by)
			end, function()
				local root = body(event.who)
				return if own then hook elseif root then root.Position else nil
			end, seconds)
			if own then
				Fx.Punch(hook, true)
			end
		end,
		Loot = function(event)
			sound("GsShoot", event.at, 0.6, 60)
			sound("GsHook", event.at, 0.4, 40)
			local seconds = math.max(0.1, event.stops - now())
			chain(function()
				return hand(event.by)
			end, function(t)
				return event.at:Lerp(event.to, t)
			end, seconds)
		end,
		Snag = function(event)
			sound("GsShoot", event.at, 0.6, 60)
			Fx.Punch(event.at, true)
			chain(function()
				return hand(event.by)
			end, function()
				return event.at
			end, 0.3)
		end,
	},
	Overtime = {
		Cast = function(event) -- the punch of the time card. Running and panting hang on the attributes, see GearShow.Start
			sound("OtPunch", event.at, 0.6, 40)
			task.delay(math.max(0, event.when - now()), function()
				local root = body(event.who)
				if root then
					sound("OtGo", root.Position, 0.6, 60)
					Props.puffs(root.Position - V(0, 3, 0), 2, 0.5)
				end
			end)
		end,
		Off = function() end,
	},
	Stamp = {
		Cast = function(event) -- a shadow that gets darker, and then the whole stamp
			local radius, name = event.radius :: number, key(event)
			local folder = Instance.new("Folder")
			folder.Name, folder.Parent = "GearStamp", workspace
			if shadows[name] then
				shadows[name]:Destroy()
			end
			shadows[name] = folder
			Debris:AddItem(folder, math.max(0, event.when - now()) + 6)
			local flat = CFrame.new(event.at + V(0, 0.12, 0)) * CFrame.Angles(0, 0, math.pi / 2)
			local shade, rim = plain(V(0.1, 1, 1), Color3.fromHex("241436"), Enum.PartType.Cylinder), plain(V(0.06, radius * 2, radius * 2), INK, Enum.PartType.Cylinder)
			shade.Transparency, rim.Transparency, rim.Material = 0.55, 0.45, Enum.Material.Neon
			shade.CFrame, rim.CFrame, shade.Parent, rim.Parent = flat, flat, folder, folder
			local left = math.max(0.05, event.when - now())
			tween(shade, left, { Size = V(0.1, radius * 2, radius * 2), Transparency = 0.25 }, Enum.EasingStyle.Linear)
			sound("StUp", event.at, 0.6, 90)
			task.wait(math.max(0, left - 0.22))
			if not folder.Parent then
				return
			end
			local high = math.clamp((event.high or 40) - 2, 6, 45)
			local base, handle = plain(V(3, radius * 1.9, radius * 1.9), INK, Enum.PartType.Cylinder), plain(V(high * 0.5, radius * 0.6, radius * 0.6), Color3.fromHex("8A5A3B"), Enum.PartType.Cylinder)
			local function at(part: Part, over: number): CFrame
				return flat + V(0, over + part.Size.X / 2, 0)
			end
			base.Parent, handle.Parent, handle.Material = folder, folder, Enum.Material.Wood
			base.CFrame, handle.CFrame = at(base, high * 0.5), at(handle, high * 0.5 + 3)
			tween(base, 0.2, { CFrame = at(base, 0) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
			tween(handle, 0.2, { CFrame = at(handle, 3) }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
			task.wait(0.21)
			if not folder.Parent then
				return
			end
			sound("StSlam", event.at, 1, 160)
			for i = 1, if Ui.calm() then 4 else 8 do
				local turn = i * math.pi * 2 / (if Ui.calm() then 4 else 8)
				Fx.Step(event.at + V(math.sin(turn), 0, math.cos(turn)) * radius, 0.7)
			end
			shade.Color, shade.Transparency = INK, 0.3
			rim.Transparency = 1
			local sign = Instance.new("SurfaceGui")
			sign.Face, sign.CanvasSize, sign.LightInfluence, sign.Adornee, sign.Parent = Enum.NormalId.Right, Vector2.new(400, 400), 0.5, shade, shade
			local words = Instance.new("TextLabel")
			words.BackgroundTransparency, words.Size, words.Position, words.Rotation, words.Text, words.TextScaled = 1, UDim2.fromScale(0.86, 0.3), UDim2.fromScale(0.07, 0.35), -12, "APPROVED", true
			words.TextColor3, words.FontFace, words.Parent = Kit.IVORY, Kit.HEAVY, sign
			task.wait(0.45)
			sound("StPeel", event.at, 0.5, 70)
			for _, part in { base, handle } do
				tween(part, 0.5, { CFrame = part.CFrame + V(0, high * 0.6, 0), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			end
			task.wait(3)
			if folder.Parent then
				tween(shade, 0.8, { Transparency = 1 })
				tween(words, 0.8, { TextTransparency = 1 })
			end
			task.wait(0.9)
			folder:Destroy()
			if shadows[name] == folder then
				shadows[name] = nil
			end
		end,
		Bounce = function(event)
			Props.puffs(event.at - V(0, 2.5, 0), 1, 0.5)
		end,
		Off = function(event)
			local folder = shadows[key(event)]
			if folder then
				shadows[key(event)] = nil
				folder:Destroy()
			end
		end,
	},
} :: { [string]: { [string]: (Event) -> () } }

local HOLDS = { BubbleWrap = 1.1, GrapplingStapler = 1, Overtime = 0.8, Stamp = 1.1 } :: { [string]: number }

function GearShow.Play(event: Event)
	local act = GearShow.List[event.kind] and GearShow.List[event.kind][event.what]
	if not act then
		return
	end
	local player = Players:GetPlayerByUserId(event.by)
	if player and (event.what == "Cast" or event.what == "Pull" or event.what == "Loot" or event.what == "Snag") and player ~= Players.LocalPlayer then
		GearShow.Hand(player, event.kind, HOLDS[event.kind])
	end
	task.spawn(act, event)
end

-- What lasts ---------------------------------------------------------------------------------------------------------------------------

local wraps: { [Player]: Part } = {}
local function wrap(player: Player)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local old = wraps[player]
	if old and (not player:GetAttribute("Wrapped") or not old.Parent or not root or not old:IsDescendantOf(player.Character :: Model)) then
		old:Destroy()
		wraps[player], old = nil, nil
	end
	if not old and root and player:GetAttribute("Wrapped") then
		local ball = Props.plain(V(5.4, 6.6, 5.4), WRAP, Enum.PartType.Ball)
		ball.Name, ball.Material, ball.Transparency = "GearWrap", Enum.Material.SmoothPlastic, 0.72
		ball.CanCollide, ball.CanTouch, ball.CanQuery, ball.Anchored, ball.Massless, ball.CastShadow = false, false, false, false, true, false
		ball.Size = Vector3.one * 6.4
		ball.CFrame = root.CFrame
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = root, ball, ball
		ball.Parent = player.Character
		wraps[player] = ball
	end
end

function GearShow.Start()
	Players.PlayerRemoving:Connect(function(player)
		if wraps[player] then
			wraps[player]:Destroy()
			wraps[player] = nil
		end
	end)
	local breath: { [Player]: number } = {}
	while true do
		local clock = now()
		for _, player in Players:GetPlayers() do
			wrap(player)
			local legs, root = Rules.legs(player, clock), body(player.UserId)
			if legs ~= 1 and root then
				if legs > 1 and root.AssemblyLinearVelocity.Magnitude > 6 then
					Props.puffs(root.Position - V(0, 3, 0), 1, 0.35)
				elseif legs < 1 and clock > (breath[player] or 0) then
					breath[player] = clock + 1.3
					sound("OtPant", root.Position, 0.35, 35)
				end
			end
		end
		for player in breath do
			if not player.Parent then
				breath[player] = nil
			end
		end
		task.wait(0.2)
	end
end

return GearShow
