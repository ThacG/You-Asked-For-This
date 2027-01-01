--!strict
-- Bubble wrap around yourself or the colleague you look at. The next hit costs nothing: it pops loudly, throws whoever was inside back and
-- startles what stands beside them. Giants only flinch.
local Players = game:GetService("Players")

local Body = require(script.Parent.Parent.Body)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)

local BubbleWrap = {}

local LOUD = 45 -- how far the pop is heard
local worn: { [Player]: { hits: number, stops: number, grade: any, level: number, by: Player } } = {}

local function off(player: Player, now: number, say: boolean)
	local one, root = worn[player], Body.root(player)
	worn[player] = nil
	player:SetAttribute("Wrapped", nil)
	if one and say then
		Reach.tell("BubbleWrap", "Off", one.by, if root then root.Position else Vector3.zero, now, one.level, { who = player.UserId })
	end
end

function BubbleWrap.use(ask: Reach.Ask): string?
	local mate = Rules.pick(Reach.mates(ask.player, ask.now), ask.from, ask.way, ask.grade.reach, 9, function(one)
		return Reach.clear(ask.from, one.at)
	end)
	local player = if mate then mate.player else ask.player
	local old = worn[player]
	if old and old.hits >= ask.grade.hits and old.stops - ask.now > 10 then
		return "GearWrapped"
	end
	worn[player] = { hits = ask.grade.hits, stops = ask.now + ask.grade.lasts, grade = ask.grade, level = ask.level, by = ask.player }
	player:SetAttribute("Wrapped", ask.grade.hits)
	Reach.tell("BubbleWrap", "Cast", ask.player, if mate then mate.at else ask.root.Position, ask.now, ask.level, { who = player.UserId, stops = ask.now + ask.grade.lasts })
	return nil
end

-- A hit is about to hurt somebody. True when the wrap takes it. away: where the blow pushes.
function BubbleWrap.pops(player: Player, away: Vector3?): boolean
	local one, root = worn[player], Body.root(player)
	if not one or not root then
		return false
	end
	local now = workspace:GetServerTimeNow()
	one.hits -= 1
	local flat = if typeof(away) == "Vector3" then away * Vector3.new(1, 0, 1) else Vector3.zero
	flat = if flat.Magnitude > 0.1 then flat.Unit else -root.CFrame.LookVector
	Reach.tell("BubbleWrap", "Pop", one.by, root.Position, now, one.level, { who = player.UserId, push = flat * 30 + Vector3.yAxis * 26, left = one.hits })
	Reach.flatten(root.Position, one.grade.near, player, "Bubble", one.grade.flat, 0.6, false)
	CreatureService.Noise("Clatter", root.Position, LOUD)
	if one.hits <= 0 then
		off(player, now, false)
	else
		player:SetAttribute("Wrapped", one.hits)
	end
	return true
end

function BubbleWrap.step(now: number)
	for player, one in worn do
		if now >= one.stops or not Body.root(player) then
			off(player, now, true)
		end
	end
end

function BubbleWrap.drop(player: Player, now: number)
	if worn[player] then
		off(player, now, player.Parent == Players)
	end
end

function BubbleWrap.clear()
	for player in worn do
		player:SetAttribute("Wrapped", nil)
	end
	table.clear(worn)
end

return BubbleWrap
