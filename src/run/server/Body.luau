--!strict
-- Small questions about a player's character, asked by several services.
local Body = {}

function Body.root(player: Player): BasePart?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
		return root
	end
	return nil
end

function Body.humanoid(player: Player): Humanoid?
	return if Body.root(player) then (player.Character :: Model):FindFirstChildOfClass("Humanoid") else nil
end

function Body.exposed(player: Player): BasePart?
	return if player:GetAttribute("AwayTill") then nil else Body.root(player)
end

function Body.full(player: Player): boolean
	return player:GetAttribute("AwayTill") ~= nil or player:GetAttribute("Promoted") ~= nil
end

function Body.near(player: Player, position: Vector3, reach: number): boolean
	local root = Body.root(player)
	return not player:GetAttribute("AwayTill") and not player:GetAttribute("LunchBy") and root ~= nil and (root.Position - position).Magnitude <= reach
end

-- Their own device moves somebody again as soon as the seat lets go of them, and for a moment it still believes they are where the seat is.
-- Measured in Studio: whoever is put somewhere else in the same step is back at the seat .2 seconds later. So this puts them there again.
local function hold(character: Model, root: BasePart, from: Vector3)
	local to = character:GetPivot()
	if (to.Position - from).Magnitude < 4 then
		return
	end
	for _ = 1, 6 do
		task.wait(0.1)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not root.Parent or not humanoid or humanoid.SeatPart or humanoid.Health <= 0 then
			return
		end
		local back = (root.Position - from).Magnitude
		if back < 15 and back < (root.Position - to.Position).Magnitude then
			character:PivotTo(to)
		end
	end
end

-- Call before moving a character by script. Whoever still sits is welded to the seat and would take it along.
function Body.unseat(character: Model)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	local weld = seat and seat:FindFirstChild("SeatWeld")
	if weld then
		weld:Destroy()
		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root then
			task.defer(hold, character, root, root.Position) -- by then it is where the caller wants it
		end
	end
	if humanoid then
		humanoid.Sit = false
	end
end

-- Several things can keep somebody from jumping at once: caramel, ice, detention. Each has a name, and only when the last one lets go
-- do they jump again, as high as Body.jump said last.
local held: { [Humanoid]: { high: number, why: { [string]: boolean } } } = setmetatable({}, { __mode = "k" }) :: any

function Body.hold(humanoid: Humanoid, why: string)
	local row = held[humanoid] or { high = humanoid.JumpHeight, why = {} }
	held[humanoid] = row
	row.why[why] = true
	humanoid.JumpHeight = 0
end

function Body.free(humanoid: Humanoid, why: string)
	local row = held[humanoid]
	if not row then
		return
	end
	row.why[why] = nil
	if next(row.why) == nil then
		held[humanoid] = nil
		humanoid.JumpHeight = row.high
	end
end

function Body.jump(humanoid: Humanoid, high: number)
	local row = held[humanoid]
	if row then
		row.high = high
	else
		humanoid.JumpHeight = high
	end
end

return Body
