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

function Body.near(player: Player, position: Vector3, reach: number): boolean
	local root = Body.root(player)
	return root ~= nil and (root.Position - position).Magnitude <= reach
end

-- Call before moving a character by script. Whoever still sits is welded to the seat and would take it along.
function Body.unseat(character: Model)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local seat = humanoid and humanoid.SeatPart
	local weld = seat and seat:FindFirstChild("SeatWeld")
	if weld then
		weld:Destroy()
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
