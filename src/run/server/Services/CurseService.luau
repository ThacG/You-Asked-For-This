--!strict
-- What is left of an attack after it landed: a frog that was a colleague, somebody who wakes up in another room, a vampire that feels
-- better, loot in a pirate's chest. Who attacks whom is decided in Creatures/Hunter and Moves, the numbers are in Kinds.
local Players = game:GetService("Players")

local Body = require(script.Parent.Parent.Body)
local CreatureService = require(script.Parent.CreatureService)
local Kinds = require(script.Parent.Parent.Creatures.Kinds)
local ProblemService = require(script.Parent.ProblemService)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)

local CurseService = {}

type Chest = { part: BasePart, x: number, z: number, count: number }
local map: any
local chest: Chest?

function CurseService.Unload()
	map, chest = nil, nil
	CreatureService.Chest = nil
	for _, player in Players:GetPlayers() do
		player:SetAttribute("Frog", nil)
	end
end

-- monster: from Fit. random: so that the chest is somewhere else every time.
function CurseService.Load(new: any, monster: any, random: Random)
	CurseService.Unload()
	map = new
	if not monster or monster.id ~= "Pirate" or monster.form == "Outside" then
		return
	end
	local best, most = nil, -math.huge
	for _, spot in new.loot do -- somewhere at the back
		local score = math.min(110, math.sqrt(spot.X ^ 2 + spot.Z ^ 2)) + random:NextNumber(0, 30)
		if score > most then
			best, most = spot, score
		end
	end
	if best then
		local part = Instance.new("Part")
		part.Name, part.Size, part.Transparency = "Chest", Vector3.new(3, 2, 2), 1
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, true, false, false
		part.CFrame = new.place(Vector3.new(best.X, 1, best.Z)) * CFrame.Angles(0, random:NextNumber(0, 6.28), 0)
		part:AddTag("PirateChest")
		part.Parent = new.folder
		chest = { part = part, x = best.X, z = best.Z, count = 0 }
		CreatureService.Chest = { x = best.X, z = best.Z }
	end
end

-- He found something, and it is his now. Or is it?
local function loot(id: number)
	local mine = chest
	if mine and mine.count < Kinds.Chest.most then
		mine.count += 1
		local turn = mine.count * 2.4
		StorageService.Return(id, (mine.part.CFrame * CFrame.Angles(0, turn, 0) * CFrame.new(0, -1, -2.6 - mine.count * 0.12)).Position)
		mine.part:SetAttribute("Count", mine.count)
	end
	if mine and mine.count >= Kinds.Chest.most then
		CreatureService.Chest = nil -- full
	end
end

-- Somebody was hit, and survived it.
function CurseService.Struck(player: Player, why: string)
	local now = workspace:GetServerTimeNow()
	local root = Body.root(player)
	if not map or not root then
		return
	elseif why == "Frogged" then
		player:SetAttribute("Frog", now + Kinds.Frog.lasts)
		ProblemService.Resize(player, Kinds.Frog.size)
	elseif why == "Drained" then
		CreatureService.Feed()
	elseif why == "Abducted" then
		local spot = ProblemService.Elsewhere(root.Position)
		if spot then
			(player.Character :: Model):PivotTo(CFrame.new(spot.X, root.Position.Y + 0.2, spot.Z) * root.CFrame.Rotation)
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end
end

function CurseService.Step(now: number)
	for _, player in Players:GetPlayers() do
		local over = player:GetAttribute("Frog")
		if over and now >= over then
			player:SetAttribute("Frog", nil)
			ProblemService.Resize(player, 1)
			StateService.Tell(player, "Unfrogged")
		end
	end
end

function CurseService.Start()
	CreatureService.Loot = loot
	StorageService.Barred = function(player)
		return if player:GetAttribute("Frog") then "FrogHands" else nil
	end
end

return CurseService
