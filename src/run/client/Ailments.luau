--!strict
-- What giant heads, hiccups and sticky litter do to this screen and this body, called by ProblemController. The server decides when, see
-- AilmentService. Here are the hop, the sounds, the sign and the narrow doors that a big head does not pass upright.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GaitController = require(script.Parent:WaitForChild("Controllers"):WaitForChild("GaitController"))
local Rules = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("Ailments"))
local RunText = require(ReplicatedStorage:WaitForChild("Run"):WaitForChild("RunText"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))

local Ailments = {}

local player = Players.LocalPlayer
local due: { [Player]: number } = {} -- hops that were heard already
local clung: { [Player]: number } = {}
local bonked, rattleAt = -math.huge, 0

local function hop(who: Player, root: BasePart)
	Sfx.at(root.Position, "RabbitSqueak", 0.7, 60, 1.15 + math.random() * 0.25)
	if who ~= player then
		return
	end
	local humanoid = (who.Character :: Model):FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 and not humanoid.Sit and not who:GetAttribute("Frozen") and humanoid.FloorMaterial ~= Enum.Material.Air then
		humanoid:ChangeState(Enum.HumanoidStateType.Freefall)
		local pace = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(pace.X, Rules.Hiccup.hop, pace.Z)
	end
end

-- Every frame of a contract. The sign for this moment, if there is one, with how much of its time is left.
function Ailments.draw(folder: Instance?): (string?, number)
	if not folder or not folder:GetAttribute("OpenAt") then
		table.clear(due)
		table.clear(clung)
		return nil, 0
	end
	local text, share = nil :: string?, 1
	local now = workspace:GetServerTimeNow()
	local rattles = os.clock() > rattleAt
	for _, who in Players:GetPlayers() do
		local root = who.Character and who.Character.PrimaryPart
		if not root then
			continue
		end
		local at = who:GetAttribute("Hiccup") :: number?
		if at and at ~= due[who] then
			if now >= at then
				due[who] = at
				if now - at < 0.5 then
					hop(who, root)
				end
			elseif who == player then
				text, share = RunText.Ailments.Hiccup, math.clamp((at - now) / Rules.Hiccup.warn, 0, 1)
			end
		end
		local count = (who:GetAttribute("Clung") :: number?) or 0
		local before = clung[who] or 0
		if count ~= before then
			Sfx.at(root.Position, if count > before then "SlimeSquish" else "LootThud", 0.6, 45, 1.2)
			clung[who] = count
		elseif count > 0 and rattles and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude > 9 then
			Sfx.at(root.Position, "SkeletonRattle", 0.08 * count, 40, 1.5 + math.random() * 0.3)
		end
	end
	if rattles then
		rattleAt = os.clock() + 0.8
	end
	if os.clock() - bonked < 1.2 then
		text, share = RunText.Ailments.Door, 1
	end
	return text, share
end

-- The walk with a big head in front of a narrow door. Nil when nothing is in the way.
function Ailments.walk(root: BasePart, move: Vector3): Vector3?
	local size = player:GetAttribute("HeadSize") :: number?
	local map = workspace:FindFirstChild("ContractMap")
	local marks = map and map:FindFirstChild("Ailments")
	if not size or size < Rules.Head.door or not marks then
		return nil
	end
	local ducked = GaitController.Low() > 0.5
	for _, mark in marks:GetChildren() do
		if mark.Name ~= "HeadDoor" or not mark:IsA("BasePart") then
			continue
		end
		local at = mark.CFrame:PointToObjectSpace(root.Position)
		if math.abs(at.Y) < 7 and Rules.bars(size, ducked, at.X, -at.Z, mark:GetAttribute("Wide") :: number) and move:Dot(mark.CFrame.LookVector) > 0.05 then
			if os.clock() - bonked > 1.5 then
				Sfx.at(root.Position + Vector3.yAxis * 2, "GateBonk", 0.45, 30, 1.3)
				bonked = os.clock()
			end
			return Rules.barred(move, mark.CFrame.LookVector)
		end
	end
	return nil
end

return Ailments
