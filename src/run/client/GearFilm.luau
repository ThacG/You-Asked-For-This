--!strict
-- The short films of the strongest abilities. Only whoever uses it sees them. Whatever ends one, the camera, the controls, the own body and the
-- screens go back to them. The attribute GearFilm tells CameraController to stay away. Never InCinematic, which turns the map to night.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Fx = require(script.Parent:WaitForChild("GearFx"))

local GearFilm = {}

export type Side = { way: Vector3, far: number }
local LAST = "GearFilmBody"
local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local AROUND = { -0.45, 0.45, -1, 1, -1.7, 1.7, 2.6, -2.6, 0 }

local eyes: CFrame?, controls: any, by: string? = nil, nil, nil
local hidden: { ScreenGui } = {}

-- Does this one have the camera?
function GearFilm.on(name: string): boolean
	return by == name
end

-- The own body is hidden from the own eyes, but not in the film. Called every frame. Roblox lets it fade in slowly after the camera has moved,
-- so the film has the last word, see begin.
local shown = false
local function body(seen: boolean)
	local character = Players.LocalPlayer and Players.LocalPlayer.Character
	for _, part in if character then character:GetDescendants() else {} do
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = if seen then 0 else 1
		end
	end
end

-- Takes the camera. False when something else has it.
function GearFilm.begin(name: string): boolean
	local me, camera = Players.LocalPlayer, workspace.CurrentCamera
	if not me or not camera or by or camera.CameraType == Enum.CameraType.Scriptable or me:GetAttribute("InCinematic") then
		return false
	end
	by, eyes = name, camera.CFrame
	local screens = me:FindFirstChildOfClass("PlayerGui")
	for _, gui in if screens then screens:GetChildren() else {} do
		if gui:IsA("ScreenGui") and gui.Enabled then
			gui.Enabled = false
			table.insert(hidden, gui)
		end
	end
	me:SetAttribute("GearFilm", true)
	pcall(function()
		RunService:BindToRenderStep(LAST, Enum.RenderPriority.Last.Value + 1, function()
			if shown then
				body(true)
			end
		end)
	end)
	pcall(function()
		controls = (require :: any)((me :: any).PlayerScripts:FindFirstChild("PlayerModule")):GetControls()
		controls:Disable()
	end)
	return true
end

function GearFilm.to(at: Vector3, look: Vector3, field: number)
	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType, camera.CFrame, camera.FieldOfView = Enum.CameraType.Scriptable, CFrame.lookAt(at, look), field
		camera.Focus = CFrame.new(look)
	end
end

function GearFilm.body(seen: boolean)
	shown = seen
	body(seen)
end

-- Where the own eyes look when the film is over, if that is not where they looked before.
function GearFilm.wake(name: string, at: Vector3, look: Vector3)
	if by == name and (look - at).Magnitude > 0.1 then
		eyes = CFrame.lookAt(at, look)
	end
end

-- Already in the own eyes, while Roblox still moves the view there. About 0.3 seconds of this before cut, or one sees the inside of the head.
function GearFilm.home()
	local camera = workspace.CurrentCamera
	if camera and eyes then
		camera.CFrame, camera.FieldOfView, camera.Focus = eyes, 60, eyes * CFrame.new(0, 0, -2)
	end
	Players.LocalPlayer:SetAttribute("GearFilm", nil)
	GearFilm.body(false)
end

function GearFilm.cut(name: string)
	if by ~= name then
		return
	end
	shown = false
	pcall(function()
		RunService:UnbindFromRenderStep(LAST)
	end)
	local camera = workspace.CurrentCamera
	if camera then
		camera.CameraType = Enum.CameraType.Custom
		camera.CFrame = eyes or camera.CFrame
	end
	Players.LocalPlayer:SetAttribute("GearFilm", nil)
	for _, gui in hidden do
		gui.Enabled = true
	end
	table.clear(hidden)
	if controls then
		controls:Enable()
	end
	by, eyes, controls = nil, nil, nil
end

-- From where a picture of the film is taken: the first direction with enough room and nobody in front of the lens, or the one with the most.
-- turns: which directions, in radians from face. alone: the film moves whoever stands there out of the way itself.
function GearFilm.side(from: Vector3, face: Vector3, far: number, high: number, turns: { number }?, alone: boolean?): Side
	local best: Side = { way = face, far = 2 }
	local map = workspace:FindFirstChild("ContractMap")
	for _, turn in turns or AROUND do
		local way = CFrame.Angles(0, turn, 0):VectorToWorldSpace(face)
		local hit = Fx.ray(from, way * far + UP * high)
		local free = if hit then math.max(2, hit.Distance - 2) else far
		for _, body in if map and not alone then map:GetChildren() else {} do
			if body:IsA("Model") and body:GetAttribute("Creature") then
				local gap = (body:GetPivot().Position - from) * FLAT
				local along = gap:Dot(way)
				if along > 0.4 and along < far + 4 and (gap - way * along).Magnitude < 4.5 then
					free = math.min(free, far * 0.45)
				end
			end
		end
		if free > best.far + 0.5 then
			best = { way = way, far = free }
		end
		if free >= far then
			break
		end
	end
	return best
end

return GearFilm
