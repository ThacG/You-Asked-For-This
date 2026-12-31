--!strict
-- Carries your own body along: the currents under water, the syrup river. The walking body brakes against every velocity and every
-- force it did not make itself (measured in Studio: 12 studs a second became 3), so it is moved a little each frame instead, and never
-- into anything solid. Your own steps come on top of it. Call it before physics.
local EDGE = 0.4 -- studs kept to whatever is in the way

local Drift = {}

local params = RaycastParams.new()
params.FilterType, params.RespectCanCollide = Enum.RaycastFilterType.Exclude, true

function Drift.push(root: BasePart, way: Vector3, dt: number)
	local step = way * Vector3.new(1, 0, 1) * math.min(dt, 0.1)
	local far = step.Magnitude
	if far < 0.001 then
		return
	end
	params.FilterDescendantsInstances = { root.Parent :: Instance }
	local size = Vector3.new(root.Size.X, root.Size.Y, root.Size.X)
	local hit = workspace:Blockcast(CFrame.new(root.Position), size, step.Unit * (far + EDGE), params)
	if hit then -- along it, not into it
		local away = hit.Normal * Vector3.new(1, 0, 1)
		if away.Magnitude < 0.3 then
			return
		end
		step -= away.Unit * math.min(0, step:Dot(away.Unit))
		if step.Magnitude < 0.001 or workspace:Blockcast(CFrame.new(root.Position), size, step.Unit * (step.Magnitude + EDGE), params) then
			return
		end
	end
	root.CFrame += step
end

return Drift
