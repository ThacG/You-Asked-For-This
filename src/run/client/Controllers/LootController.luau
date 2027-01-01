--!strict
-- Gives everything with a mutation its look in the world, and lets a great find sparkle. The server marks such items with the tag Mutated.
-- Surfaces are painted from far away, effects only run on the few nearest ones. What lies in your own hand belongs to HandsController.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Client = script.Parent.Parent
local Common = ReplicatedStorage:WaitForChild("Common")
local Fx = require(Client:WaitForChild("Fx")) :: any
local HandsController = require(script.Parent:WaitForChild("HandsController")) :: any
local Motion = require(Client:WaitForChild("Motion")) :: any
local MutationLook = require(Common:WaitForChild("Client"):WaitForChild("MutationLook")) :: any
local Sfx = require(Client:WaitForChild("Sfx")) :: any

local LootController = {}
local PAINT, DRESS = 150, 50 -- studs
local MOST, TOUCH, LIT = 8, 5, 3 -- how many items have effects, the same on a phone, and how many of them may shine

local me = Players.LocalPlayer
local dressed: { [BasePart]: { stop: () -> (), lit: boolean } } = {}

local function undress(body: BasePart)
	local now = dressed[body]
	if now then
		dressed[body] = nil
		now.stop()
	end
end

local function look()
	local eye = workspace.CurrentCamera.CFrame.Position
	local mine = me.Character
	local near: { { body: BasePart, far: number, list: { string } } } = {}
	for _, body in CollectionService:GetTagged("Mutated") do
		if not body:IsA("BasePart") or not body:IsDescendantOf(workspace) then
			continue
		end
		local far = (body.Position - eye).Magnitude
		if far < PAINT then
			local list = MutationLook.of(body)
			MutationLook.paint(body, list) -- also what streamed in since the last time
			if far < DRESS and not (mine and body:IsDescendantOf(mine) and HandsController.On()) then
				table.insert(near, { body = body, far = far, list = list })
			end
		end
	end
	table.sort(near, function(a, b)
		return a.far < b.far
	end)
	local most = if UserInputService.PreferredInput == Enum.PreferredInput.Touch then TOUCH else MOST
	local keep: { [BasePart]: boolean } = {}
	for i = 1, math.min(most, #near) do
		keep[near[i].body] = true
	end
	local lights = 0
	for body, now in dressed do
		if not keep[body] then
			undress(body)
		elseif now.lit then
			lights += 1
		end
	end
	for i = 1, math.min(most, #near) do
		local one = near[i]
		if not dressed[one.body] then
			local lit = lights < LIT
			lights += if lit then 1 else 0
			dressed[one.body] = { stop = MutationLook.dress(one.body, one.list, { light = lit, float = one.body.Anchored and not Motion.On(one.body) }), lit = lit }
		end
	end
end

local function celebrate(player: Player)
	player:GetAttributeChangedSignal("Found"):Connect(function()
		local character = player.Character
		local root = character and character.PrimaryPart
		if root and player:GetAttribute("Found") then
			Fx.Sparkle(root.Position + Vector3.yAxis * 2)
		end
	end)
	player:GetAttributeChangedSignal("FoundSound"):Connect(function()
		local character = player.Character
		local root = character and character.PrimaryPart
		local rank, odd = string.match(tostring(player:GetAttribute("FoundSound")), "^(%d+),(%d+)")
		if root and rank then
			local level = tonumber(rank) :: number
			if level >= 4 then
				Sfx.at(root.Position, if level == 4 then "FindEpic" elseif level == 5 then "FindLegendary" else "FindMythic", 0.7, 70)
			end
			if odd ~= "0" then
				task.delay(if level >= 4 then 0.8 else 0, Sfx.at, root.Position, "MutationSparkle", 0.6, 60)
			end
		end
	end)
end

function LootController.Start()
	Motion.Started = undress -- what hovers over its place would fight with whatever carries it. It is dressed again in a moment
	Motion.Start()
	Players.PlayerAdded:Connect(celebrate)
	for _, player in Players:GetPlayers() do
		celebrate(player)
	end
	for _, name in { "Graphics", "Calm", "NoFlash" } do
		me:GetAttributeChangedSignal("Set" .. name):Connect(function()
			for body in table.clone(dressed) do
				undress(body)
			end
			HandsController.Redress()
		end)
	end
	while true do
		look()
		task.wait(0.25)
	end
end

return LootController
