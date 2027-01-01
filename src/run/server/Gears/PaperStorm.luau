--!strict
-- Paper whirls around whoever uses it, and nothing that hunts sees them: the client draws the flock, and the lists of CreatureService and
-- GiantService leave them out. Noises are still heard, and everything that hits a whole area still hits. A monster that is a player sees
-- paper and no name. If it strikes where somebody is, the flock flies apart. In the capsule and in the hands of something it ends, too.
local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)

local PaperStorm = {}

local ALL = { "PaperFrom", "PaperUntil", "PaperHit" }
local on: { [Player]: { ends: number, level: number } } = {}

local function off(player: Player)
	on[player] = nil
	for _, name in ALL do
		player:SetAttribute(name, nil)
	end
end

local function stop(player: Player, now: number, what: string)
	local one, root = on[player], Body.root(player)
	if one then
		off(player)
		Reach.tell("PaperStorm", what, player, if root then root.Position else Vector3.zero, now, one.level, { who = player.UserId })
	end
end

function PaperStorm.use(ask: Reach.Ask): string?
	local player, grade = ask.player, ask.grade
	local from = ask.now + grade.begins
	local stops = from + grade.lasts
	player:SetAttribute("PaperHit", nil)
	player:SetAttribute("PaperUntil", stops)
	player:SetAttribute("PaperFrom", from)
	on[player] = { ends = stops, level = ask.level }
	Reach.tell("PaperStorm", "Cast", player, ask.root.Position, from, ask.level, { who = player.UserId, from = ask.now, stops = stops })
	return nil
end

function PaperStorm.step(now: number)
	for player, one in on do
		local root = Body.root(player)
		if now >= one.ends then
			off(player)
		elseif player:GetAttribute("PaperHit") then
			stop(player, now, "Torn")
		elseif not root or CapsuleService.Contains(root.Position) or Rules.held(player, now) then
			stop(player, now, "Off")
		end
	end
end

function PaperStorm.drop(player: Player, now: number)
	stop(player, now, "Off")
end

function PaperStorm.clear()
	for player in on do
		off(player)
	end
end

return PaperStorm
