--!strict
-- A net under every map. Somebody who slips through the ground is put back where they last stood, so nobody loses a run to a gap in the world.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Body = require(script.Parent.Body)
local CapsuleService = require(script.Parent.Services.CapsuleService)

local Underfoot = {}

local EVERY = 0.2 -- seconds between two looks
local STAND = 6 -- the ground is this close below the middle of somebody who stands
local DEEP = 600 -- nothing below for so far: there is no floor left
local AGAIN = 6 -- falls again so soon: the spot itself is bad, so the capsule it is

type Mark = { at: CFrame?, map: Instance?, saved: number }

local marks: { [Player]: Mark } = {}

local function look(player: Player, root: BasePart, params: RaycastParams)
	local mark = marks[player] or { saved = -AGAIN }
	marks[player] = mark
	local map = workspace:FindFirstChild("ContractMap")
	if mark.map ~= map then
		mark.at, mark.map = nil, map
	end
	local hit = workspace:Raycast(root.Position, Vector3.yAxis * -DEEP, params)
	if hit then
		if hit.Distance < STAND and hit.Instance.Anchored then
			mark.at = root.CFrame
		end
		return
	end
	if root.Anchored or root.AssemblyLinearVelocity.Y > -20 then
		return
	end
	local now, seat = os.clock(), player:GetAttribute("Seat")
	local back = if mark.at and now - mark.saved > AGAIN then mark.at elseif type(seat) == "number" then CapsuleService.Beside(seat) else nil
	if back then
		mark.saved = now
		Body.unseat(player.Character :: Model)
		root.AssemblyLinearVelocity = Vector3.zero;
		(player.Character :: Model):PivotTo(back + Vector3.yAxis)
	end
end

function Underfoot.Start()
	Players.PlayerRemoving:Connect(function(player)
		marks[player] = nil
	end)
	local due = 0
	RunService.Heartbeat:Connect(function(dt)
		due += dt
		if due < EVERY then
			return
		end
		due = 0
		local params, people = RaycastParams.new(), {} :: { Instance }
		for _, player in Players:GetPlayers() do
			if player.Character then
				table.insert(people, player.Character)
			end
		end
		params.FilterType, params.FilterDescendantsInstances, params.IgnoreWater, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, people, true, true
		for _, player in Players:GetPlayers() do
			local root = Body.root(player)
			if root then
				look(player, root, params)
			end
		end
	end)
end

return Underfoot
