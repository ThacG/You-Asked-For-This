--!strict
-- Undo: whoever presses is back where they were some seconds ago, with the health they had then, and with what fell out of their pockets
-- since, if it still lies around. What they gained in the meantime stays. Ten times a second it is written down where everybody with this
-- ability stands. The way back is free by nature, because they have just come along it. Monsters go and look at the undone place.
local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Ledger = require(script.Parent.Parent.Ledger)
local Players = game:GetService("Players")
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)
local StorageService = require(script.Parent.Parent.Services.StorageService)

local CtrlZ = {}

local UP = Vector3.yAxis
local HIPS = 3
local KEEPS = 9 -- seconds that are written down, a little more than the best grade goes back
local LOUD = 30
local LEAST = 4 -- studs or points of health, below that there is nothing to undo

type Cast = { player: Player, hit: number, grade: any, level: number, then_: number }
local logs: { [Player]: { Rules.Step } } = {}
local casts: { Cast } = {}

local function wears(player: Player): boolean
	return player:GetAttribute("Skill1") == "CtrlZ" or player:GetAttribute("Skill2") == "CtrlZ"
end

-- May somebody stand there again? Gives the floor.
local function stands(step: Rules.Step): Vector3?
	local feet = Reach.ground(step.at.Position + UP, 9)
	if feet and Reach.free(feet + UP * HIPS) and not CapsuleService.Contains(feet + UP * HIPS) and Reach.home(feet) then
		return feet
	end
	return nil
end

-- The oldest moment since then that somebody can go back to, as its place in the list.
local function back(player: Player, since: number): (number?, Vector3?)
	for i, step in logs[player] or {} do
		if step.when >= since then
			local feet = stands(step)
			if feet then
				return i, feet
			end
		end
	end
	return nil
end

function CtrlZ.use(ask: Reach.Ask): string?
	if ask.player:GetAttribute("Carrying") then
		return "GearArms" -- or the target would be at the door at once
	elseif ask.player:GetAttribute("Promoted") then -- a giant does not fit where a person stood
		return "GearNot"
	end
	local index, feet = back(ask.player, ask.now - ask.grade.back)
	local humanoid = Body.humanoid(ask.player)
	local log = logs[ask.player]
	if not index or not feet or not humanoid then
		return "GearUndo"
	elseif (feet + UP * HIPS - ask.root.Position).Magnitude < LEAST and log[index].health - humanoid.Health < LEAST then
		return "GearUndo"
	end
	local hit = ask.now + ask.grade.begins
	table.insert(casts, { player = ask.player, hit = hit, grade = ask.grade, level = ask.level, then_ = log[index].when })
	Reach.tell("CtrlZ", "Cast", ask.player, ask.root.Position - UP * HIPS, hit, ask.level, { from = ask.now, to = feet, path = Rules.steps(log, index, 8) })
	return nil
end

local function undo(one: Cast, now: number)
	local root, humanoid = Body.root(one.player), Body.humanoid(one.player)
	local index, feet = nil :: number?, nil :: Vector3?
	if root and humanoid and Reach.able(one.player, now) and not one.player:GetAttribute("Carrying") then
		index, feet = back(one.player, one.then_)
	end
	if not root or not humanoid or not index or not feet then -- it is ready again, and nobody has moved
		if Reach.Again then
			Reach.Again(one.player, "CtrlZ")
		end
		Reach.tell("CtrlZ", "Off", one.player, if root then root.Position else Vector3.zero, now, one.level)
		return
	end
	local log = logs[one.player]
	local step, from = log[index], Reach.ground(root.Position, 14) or root.Position - UP * HIPS
	local path = Rules.steps(log, index, 8)
	local gains = math.max(0, math.min(humanoid.MaxHealth, step.health) - humanoid.Health)
	Reach.put(one.player, feet)
	humanoid.Health += gains
	local found = 0
	for _, id in step.has do -- lost since then, and still lying somewhere
		local lies = StorageService.At(id)
		if lies and not CapsuleService.Contains(lies) and not StorageService.Weight(id) then
			local item = Ledger.get(StorageService.Ledger(), id)
			if item and StorageService.Pocket(one.player, item, Ledger.grab) then
				found += 1
			end
		end
	end
	logs[one.player] = nil -- what is undone cannot be undone
	Reach.tell("CtrlZ", "Undo", one.player, from, now, one.level, { to = feet, path = path, heals = gains, found = found })
	CreatureService.Noise("Clatter", from, LOUD)
end

local wrote = 0
function CtrlZ.step(now: number)
	if now - wrote >= 0.1 or now < wrote then
		wrote = now
		for _, player in Players:GetPlayers() do
			local root, humanoid = Body.root(player), Body.humanoid(player)
			if not wears(player) then
				logs[player] = nil
			elseif root and humanoid and humanoid.Health > 0 and Reach.able(player, now) then
				local log = logs[player] or {}
				logs[player] = log
				local has = {}
				for _, item in StorageService.Pockets(player.UserId, function()
					return true
				end) do
					table.insert(has, item.id)
				end
				table.insert(log, { when = now, at = root.CFrame, health = humanoid.Health, has = has })
				while log[1] and now - log[1].when > KEEPS do
					table.remove(log, 1)
				end
			end
		end
	end
	for i = #casts, 1, -1 do
		local one = casts[i]
		if one and now >= one.hit then
			table.remove(casts, i)
			undo(one, now)
		end
	end
end

function CtrlZ.drop(player: Player, now: number)
	logs[player] = nil
	for i = #casts, 1, -1 do
		if casts[i].player == player then
			local one = table.remove(casts, i) :: Cast
			Reach.tell("CtrlZ", "Off", player, Vector3.zero, now, one.level)
		end
	end
end

function CtrlZ.clear()
	table.clear(casts)
	table.clear(logs)
end

return CtrlZ
