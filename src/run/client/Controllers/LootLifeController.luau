--!strict
-- What everybody near hears and sees of the habits of loot, see shared/LootLife. The server has done everything already: this only shows it.

local Client = script.Parent.Parent
local Fx = require(Client:WaitForChild("Fx")) :: any
local Sfx = require(Client:WaitForChild("Sfx")) :: any
local State = require(Client:WaitForChild("State")) :: any

local LootLifeController = {}
local MINT, RED = Color3.fromHex("4FD6A0"), Color3.fromHex("F0455A")
local LASTS = 5 -- seconds that something shines through the walls

local shows = {} :: { [string]: (Vector3, Vector3, boolean) -> () } -- where, which way, and whether somebody aims it
function shows.Confetti(at, way)
	Fx.Confetti(at, (way + Vector3.yAxis * 0.6).Unit)
end
function shows.Sparkle(at, way, aimed)
	Fx.Sparkle(at + Vector3.yAxis + (if aimed then way * 6 else Vector3.zero)) -- in front of whoever holds it up, not in their eyes
end
function shows.Heal(at)
	Fx.Heal(at)
end
function shows.Punch(at, way)
	Fx.Punch(at + way * 2, true)
end
function shows.Smell(at)
	Fx.Hot(at, 0.3)
end

-- Something heavy or round goes over the floor: chips where it runs, and a bang where it stops.
local function rolls(from: Vector3, to: Vector3, hit: boolean)
	local long = (to - from).Magnitude
	for share = 0.2, 1, 0.2 do
		Fx.Step(Vector3.new(from.X, to.Y, from.Z):Lerp(to, share), 0.4)
		task.wait(long / 200)
	end
	Sfx.at(to, if hit then "GateBonk" else "LootThud", 0.6, 70)
	if hit then
		Fx.Punch(to + Vector3.yAxis * 2, true)
	end
end

-- Shines through the walls for a moment, only for whoever asked. The thing may have gone by then, or may not be streamed in.
local function mark(body: Instance, colour: Color3)
	local glow = Instance.new("Highlight")
	glow.DepthMode, glow.FillColor, glow.OutlineColor, glow.FillTransparency = Enum.HighlightDepthMode.AlwaysOnTop, colour, colour, 0.6
	glow.Adornee, glow.Parent = body, workspace.CurrentCamera
	task.delay(LASTS, glow.Destroy, glow)
end

local function act(what: any)
	if type(what) ~= "table" or typeof(what.at) ~= "Vector3" then
		return
	end
	local at, way = what.at, if typeof(what.way) == "Vector3" and what.way.Magnitude > 0.1 then what.way else Vector3.zAxis
	if what.sound then
		Sfx.at(if typeof(what.from) == "Vector3" then what.from else at, what.sound, if what.quiet then 0.35 else 0.75, if what.quiet then 50 else 110)
	end
	if what.show and shows[what.show] then
		shows[what.show](at, way, what.way ~= nil)
	end
	if typeof(what.from) == "Vector3" then
		Fx.Sparkle(what.from)
	end
	if typeof(what.to) == "Vector3" then
		task.spawn(rolls, at, what.to, what.hit == true)
	end
	for _, spot in what.spots or {} do
		Fx.Sparkle(spot + Vector3.yAxis)
	end
	for _, body in what.marks or {} do
		if typeof(body) == "Instance" and body:IsDescendantOf(workspace) then
			mark(body, if body:GetAttribute("Item") then MINT else RED)
		end
	end
end

function LootLifeController.Start()
	State.Notice.OnClientEvent:Connect(function(reason: string, what: any)
		if reason == "LootAct" then
			act(what)
		end
	end)
end

return LootLifeController
