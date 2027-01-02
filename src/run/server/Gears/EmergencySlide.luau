--!strict
-- The emergency slide out of its little case: it unrolls from the feet of whoever kicks it to where they look, up to thirty studs, over a gap,
-- up to an edge or down from one. While it has air it is a real floor for everybody. Downhill people slide, see GearController. Small
-- monsters slip on it, each of them once. Large ones have claws and giants have soles, and either of them lets the air out.
-- It never lies at the capsule, and both ends have a way home, so nobody gets stuck where it took them.
local CapsuleService = require(script.Parent.Parent.Services.CapsuleService)
local CreatureService = require(script.Parent.Parent.Services.CreatureService)
local Floor = require(script.Parent.Parent.Floor)
local GiantService = require(script.Parent.Parent.Services.GiantService)
local Reach = require(script.Parent.Reach)
local Rules = require(game:GetService("ReplicatedStorage").Run.GearRules)

local EmergencySlide = {}

local UP, FLAT = Vector3.yAxis, Vector3.new(1, 0, 1)
local WIDE, THICK, TOP = 5, 0.5, 0.45 -- of what one walks on, and how high it lies over both ends
local HIPS, LOUD = 3, 34

type Slide = { player: Player, from: Vector3, to: Vector3, begins: number, stops: number, grade: any, level: number, mark: Part, floor: Part?, met: { [any]: boolean } }
local slides: { Slide } = {}

local function away(i: number)
	local one = table.remove(slides, i) :: Slide
	one.mark:Destroy()
	if one.floor then
		one.floor:Destroy()
	end
end

function EmergencySlide.use(ask: Reach.Ask): string?
	local grade = ask.grade
	local from, to, why = Reach.slide(ask.root.Position, ask.way, grade.range)
	if why or not from or not to then
		return why or "GearFar"
	end
	for _, share in { 0, 0.25, 0.5, 0.75, 1 } do
		if not Reach.safe(from:Lerp(to, share), 2) then
			return "GearHome"
		end
	end
	local far = (to - from).Magnitude
	for at = 2, far, 3 do -- room for a whole body all along it
		if not Reach.free(from:Lerp(to, math.min(1, at / far)) + UP * (HIPS + 0.6)) then
			return "GearRoom"
		end
	end
	if not Reach.home(to) or not Reach.home(from) or CapsuleService.Contains(to + UP * HIPS) then
		return "GearRoom"
	end
	local begins = ask.now + grade.begins
	local mark = Reach.lay("Slide", CFrame.lookAt(from, to), { From = ask.now, Begins = begins, Until = begins + grade.lasts, Long = far, Fast = grade.slide, By = ask.player.UserId, Level = ask.level })
	table.insert(slides, { player = ask.player, from = from, to = to, begins = begins, stops = begins + grade.lasts, grade = grade, level = ask.level, mark = mark, floor = nil, met = {} })
	Reach.tell("EmergencySlide", "Cast", ask.player, from, begins, ask.level, { from = ask.now, to = to, stops = begins + grade.lasts })
	return nil
end

-- From here on it holds somebody.
local function swells(one: Slide)
	local floor = Instance.new("Part")
	floor.Name, floor.Size = "SlideFloor", Vector3.new(WIDE, THICK, (one.to - one.from).Magnitude + 0.8)
	floor.CFrame = CFrame.lookAt(one.from, one.to) * CFrame.new(0, 0, -(one.to - one.from).Magnitude / 2) + UP * (TOP - THICK / 2)
	floor.Transparency, floor.Anchored, floor.CanCollide, floor.CanTouch, floor.CanQuery, floor.CastShadow = 1, true, true, false, false, false
	floor.Material = Enum.Material.Rubber
	floor.Parent = one.mark.Parent
	one.floor = floor
	CreatureService.Noise("Clatter", one.to, LOUD)
end

-- flat: somebody trod the air out of it
local function ends(one: Slide, now: number, flat: boolean)
	local i = table.find(slides, one)
	if i then
		away(i)
		Reach.tell("EmergencySlide", "Off", one.player, one.from, now, one.level, { to = one.to, flat = flat })
	end
end

local function touch(one: Slide, now: number)
	for _, beast in Reach.beasts() do
		local kind = beast.beast.mind.kind
		if beast.prey or one.met[beast.beast] or (type(kind) == "table" and (kind.walls or kind.under)) then
			continue
		end
		local off, up = Rules.beside(one.from, one.to, beast.at - UP * HIPS)
		if off < WIDE / 2 + 1 and up > -2.5 and up < 3 then
			if beast.power >= 3 then
				ends(one, now, true)
				return
			end
			one.met[beast.beast] = true
			Reach.stun(beast, one.player, "Slip", one.grade.daze)
			Reach.tell("EmergencySlide", "Slip", one.player, beast.at, now, one.level, { body = beast.beast.model })
		end
	end
	for _, share in { 0.1, 0.5, 0.9 } do
		local x, z = Floor.map(one.from:Lerp(one.to, share))
		if GiantService.Flinch(x, z, 3, 0.4) then
			ends(one, now, true)
			return
		end
	end
end

function EmergencySlide.step(now: number)
	for _, one in table.clone(slides) do
		if now >= one.stops then
			ends(one, now, false)
		elseif now >= one.begins then
			if not one.floor then
				swells(one)
			end
			touch(one, now)
		end
	end
end

-- It stays when whoever put it there goes down. Only one that is still rolled up goes with them.
function EmergencySlide.drop(player: Player, now: number)
	for _, one in table.clone(slides) do
		if one.player == player and now < one.begins then
			ends(one, now, true)
		end
	end
end

function EmergencySlide.clear()
	for i = #slides, 1, -1 do
		away(i)
	end
end

return EmergencySlide
