--!strict
-- What everybody's strip may show: the task once somebody has seen it, where colleagues are and who is down, and what was pointed out.
-- It comes from here because people and parts far away do not exist on a client while the map is streamed. Before the target has been
-- seen a client only hears a rough direction, see Seeking. The strip itself is CompassController.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")


local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CarryService = require(script.Parent.CarryService)
local CreatureService = require(script.Parent.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local JobService = require(script.Parent.JobService)
local Pings = require(script.Parent.Parent.Pings)
local Seeking = require(script.Parent.Parent.Seeking)
local Shop = require(game:GetService("ReplicatedStorage").Common.Shop)
local StateService = require(script.Parent.StateService)

local CompassService = {}

local EVERY = 0.35 -- seconds between two looks around
local hunt: Seeking.Hunt? = nil
local lookedAt = 0
local told: string? = nil

local function place(at: Vector3): Seeking.Place
	return { x = at.X, y = at.Y, z = at.Z }
end

function CompassService.Unload()
	hunt, lookedAt, told = nil, 0, nil
	Pings.clear()
	StateService.Set("Compass", nil)
	for _, player in Players:GetPlayers() do
		player:SetAttribute("CompassZone", nil)
		player:SetAttribute("CompassJob", nil)
	end
end

function CompassService.Open(now: number)
	CompassService.Unload()
	hunt = Seeking.new(Random.new(), now) -- never from the seed of the map, because clients know that one
end

-- Something told the crew where it is.
function CompassService.Reveal(at: Vector3)
	if hunt then
		Seeking.reveal(hunt, place(at))
	end
end

-- target: the thing out there, or nil when it is carried, aboard or no business of this contract. open: everybody may know where it is,
-- because somebody had it already. folder: the map, which knows when the lights are out.
function CompassService.Step(crew: { Player }, now: number, target: Vector3?, open: boolean, folder: Instance?)
	local mine = hunt
	if not mine or now - lookedAt < EVERY then
		return
	end
	lookedAt = now
	local mates: { Seeking.Mate }, list = {}, {}
	for _, player in crew do
		local root = Body.root(player)
		local character = player.Character
		local body = root or (if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil)
		if not player.Parent or not body or CapsuleService.Contains(body.Position) then
			continue
		end
		local at = body.Position
		if root and target then
			local x, z = Floor.map(at)
			table.insert(mates, { x = at.X, y = at.Y, z = at.Z, sees = not open and CreatureService.Sees({ x = x, z = z }) })
		end
		table.insert(list, { id = player.UserId, x = math.round(at.X), y = math.round(at.Y), z = math.round(at.Z), d = if not root and not CarryService.Saved(player) then true else nil })
	end
	if target and open then
		Seeking.reveal(mine, place(target))
		mine.since = now
	else
		local dark = folder ~= nil and (folder:GetAttribute("Dark") == true or folder:GetAttribute("PowerCut") == true)
		Seeking.step(mine, now, if target then place(target) else nil, mates, if dark then Seeking.Dark else Seeking.Far, CreatureService.Doubles() > 0)
	end
	for _, player in Players:GetPlayers() do
		local root = if table.find(crew, player) then Body.root(player) else nil
		local rank = player:GetAttribute("PerkCompass") or 0 -- the compass is bought in the lobby, see Shop.Strip
		local zone = if root and rank >= Shop.Strip.Task then Seeking.zone(mine, player.UserId, place(root.Position)) else nil
		local text = if zone then `{zone.way},{zone.half},{zone.level}` else nil
		if player:GetAttribute("CompassZone") ~= text then
			player:SetAttribute("CompassZone", text)
		end
		local job = if root and rank >= Shop.Strip.Jobs then JobService.Nearest(root.Position) else nil
		local way = if job then `{math.round(job.X)},{math.round(job.Y)},{math.round(job.Z)}` else nil
		if player:GetAttribute("CompassJob") ~= way then
			player:SetAttribute("CompassJob", way)
		end
	end
	local known = mine.known
	local pings = {}
	for _, ping in Pings.live(now) do
		table.insert(pings, { x = math.round(ping.x), y = math.round(ping.y), z = math.round(ping.z), e = math.ceil(ping.till) })
	end
	local text = HttpService:JSONEncode({
		task = if known then { x = math.round(known.x), y = math.round(known.y), z = math.round(known.z), sure = mine.fresh } else nil,
		crew = list, pings = pings,
	})
	if text ~= told then
		told = text
		StateService.Set("Compass", text)
	end
end

return CompassService
