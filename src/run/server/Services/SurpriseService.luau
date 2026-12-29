--!strict
-- Makes head office's surprises happen on whatever map is there: when is decided in Surprises, which ones suit the place in Fit.
-- It only uses what every map has: free spots on the floor, a way to place things and the capsule. Clients draw it, see SurpriseController.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Body = require(script.Parent.Parent.Body)
local CapsuleService = require(script.Parent.CapsuleService)
local CreatureService = require(script.Parent.CreatureService)
local Fit = require(ReplicatedStorage.Run.Fit)
local Ledger = require(script.Parent.Parent.Ledger)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local SmashService = require(script.Parent.SmashService)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local Surprises = require(script.Parent.Parent.Surprises)

local SurpriseService = {}

type Zone = { part: BasePart, at: Vector3, radius: number, lands: number, hurts: number, why: string }
type Job = { map: any, sheet: any, spots: { Vector3 }, plan: { Surprises.Planned }, random: Random, base: number, need: number?, enough: boolean, zones: { Zone }, state: Surprises.State?, waves: { number }, item: any?, beepAt: number, beeps: number, fixture: Instance?, stompAt: number }
local job: Job?

SurpriseService.Hit = nil :: ((Player, number, string) -> ())? -- set by ContractService: who, how much health, and the notice

local SHADOW = { Rubble = 1.7, Parcel = 4, Foot = 2.1, Club = 1.8 } -- how long the floor warns before something lands
local ROOM = 14 -- nothing falls this close to the capsule
local GENERATOR = 0.62 -- the big one from the shop, in a size that stands anywhere

local function tell(reason: string, detail: any?)
	for _, player in Players:GetPlayers() do
		StateService.Tell(player, reason, detail)
	end
end

local function outside(): { BasePart }
	local list = {}
	for _, player in Players:GetPlayers() do
		local root = Body.root(player)
		if root and not CapsuleService.Contains(root.Position) then
			table.insert(list, root)
		end
	end
	return list
end

local function flat(a: Vector3, b: Vector3): number
	return ((a - b) * Vector3.new(1, 0, 1)).Magnitude
end

local function floorOf(at: Vector3): Vector3
	return Vector3.new(at.X, CapsuleService.Threshold.Y, at.Z)
end

-- A free spot that is a walk away from everybody, but not at the other end of the world.
local function spot(now: Job, near: number, far: number): Vector3
	local best, bestScore = nil, math.huge
	for _, free in now.spots do
		local at = now.map.place(free).Position
		local close = math.huge
		for _, root in outside() do
			close = math.min(close, flat(root.Position, at))
		end
		if close == math.huge then
			close = flat(CapsuleService.Threshold.Position, at)
		end
		local score = math.max(0, near - close) + math.max(0, close - far) + now.random:NextNumber(0, 12) + (if flat(CapsuleService.Threshold.Position, at) < 40 then 60 else 0)
		if score < bestScore then
			best, bestScore = at, score
		end
	end
	return floorOf(best or (CapsuleService.Threshold * CFrame.new(0, 0, 40)).Position)
end

-- Something is about to land here. The part only carries the facts, clients draw the shadow and whatever falls.
local function zone(now: Job, kind: string, at: Vector3, radius: number, hurts: number, why: string)
	if flat(at, CapsuleService.Threshold.Position) < ROOM + radius or CapsuleService.Contains(at + Vector3.yAxis * 2) then
		return
	end
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Zone", Vector3.new(radius * 2, 0.1, radius * 2), 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CFrame = CFrame.new(at)
	local lands = workspace:GetServerTimeNow() + (SHADOW :: any)[kind]
	part:SetAttribute("Kind", kind)
	part:SetAttribute("Radius", radius)
	part:SetAttribute("Lands", lands)
	part.Parent = now.map.folder
	table.insert(now.zones, { part = part, at = at, radius = radius, lands = lands, hurts = hurts, why = why })
end

local function land(now: Job, clock: number)
	for i = #now.zones, 1, -1 do
		local one = now.zones[i]
		if clock >= one.lands and one.hurts > 0 then
			for _, player in Players:GetPlayers() do
				local root = Body.root(player)
				if root and flat(root.Position, one.at) <= one.radius and math.abs(root.Position.Y - one.at.Y) < 14 and SurpriseService.Hit then
					SurpriseService.Hit(player, one.hurts, one.why)
				end
			end
			one.hurts = 0
			CreatureService.Noise("Clatter", one.at, 45)
			SmashService.Crush(one.at, one.radius)
		end
		if clock >= one.lands + 3 then
			one.part:Destroy()
			table.remove(now.zones, i)
		end
	end
end

local function sign(part: BasePart, words: string)
	local gui = Instance.new("BillboardGui")
	gui.Name, gui.Size, gui.StudsOffsetWorldSpace, gui.AlwaysOnTop = "Marker", UDim2.fromOffset(132, 30), Vector3.new(0, part.Size.Y / 2 + 3, 0), true
	local label = Instance.new("TextLabel")
	label.Size, label.BackgroundColor3, label.TextColor3 = UDim2.fromScale(1, 1), Color3.fromHex("FFC93A"), Color3.fromHex("202440")
	label.Text, label.TextSize, label.FontFace = words, 18, Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0, 8), label
	label.Parent, gui.Parent = gui, part
end

local function button(part: BasePart, object: string, action: string, hold: number, reach: number, act: (Player) -> ())
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText, prompt.ActionText, prompt.HoldDuration = object, action, hold
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.Parent = reach, false, part
	prompt.Triggered:Connect(function(player)
		if Body.near(player, part.Position, reach + 4) then
			act(player)
		end
	end)
end

local function drop(now: Job)
	if now.fixture then
		now.fixture:Destroy()
		now.fixture = nil
	end
end

local function publish(now: Job?)
	local state = now and now.state
	if state and state.now then
		StateService.SetTable("Surprise", { id = state.now.id, step = state.step, ends = state.ends })
	else
		StateService.Set("Surprise", nil)
	end
end

local finish: (Job, string, string?) -> ()

local starts: { [string]: (Job, number) -> () } = {}
local ends: { [string]: (Job) -> () } = {}

function starts.PowerCut(now: Job)
	now.map.folder:SetAttribute("PowerCut", true)
	CreatureService.Dark(true)
	local at = CFrame.new(spot(now, 45, 110)) * CFrame.Angles(0, now.random:NextInteger(0, 3) * math.pi / 2, 0)
	local model = Instance.new("Model")
	model.Name = "Generator"
	local core = Instance.new("Part")
	core.Name, core.Size, core.CFrame, core.Color, core.Material = "Core", Vector3.new(9.2, 9, 5.4) * GENERATOR, at * CFrame.new(0, 4.5 * GENERATOR, 0), Color3.fromHex("E0A030"), Enum.Material.SmoothPlastic
	core.Anchored, core.CanCollide, core.CanTouch, core.CanQuery = true, false, false, false
	core.Parent, model.PrimaryPart = model, core
	local pieces = ReplicatedStorage:FindFirstChild("ShopPieces")
	for _, ready in if pieces then pieces:GetChildren() else {} do
		if ready.Name == "Generator" and ready:IsA("BasePart") then
			local skin = ready:Clone()
			skin.Size *= GENERATOR
			skin.CFrame = at * CFrame.new(ready:GetAttribute("Centre") * GENERATOR)
			skin.Parent, core.Transparency = model, 1
		end
	end
	local lamp = Instance.new("PointLight") -- the one thing that still glows
	lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows, lamp.Parent = Color3.fromHex("FFC93A"), 26, 2.4, false, core
	sign(core, "GENERATOR")
	button(core, "Generator", "Restart", 2, 10, function()
		if job == now and now.state and now.state.now and now.state.now.id == "PowerCut" then
			CreatureService.Noise("Clatter", core.Position, 90)
			finish(now, "PowerCut", "Repaired")
		end
	end)
	model.Parent = now.map.folder
	now.fixture = model
end

function ends.PowerCut(now: Job)
	now.map.folder:SetAttribute("PowerCut", nil)
	CreatureService.Dark(false)
	for _, player in Players:GetPlayers() do -- or somebody would stay in the dark without a button to change it
		player:SetAttribute("TorchOff", nil)
	end
	drop(now)
end

function starts.Quake(now: Job, clock: number)
	now.waves = { clock + 0.4, clock + 3.4, clock + 6.4 }
end

function ends.Quake(now: Job)
	table.clear(now.waves)
end

function starts.Jam(now: Job)
	CapsuleService.SetDoors(false)
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "Jam", Vector3.new(8, 8, 1), 1
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
	part.CFrame = CapsuleService.Threshold * CFrame.new(0, 4.5, 0)
	sign(part, "JAMMED")
	button(part, "Capsule door", "Force open", 3, 12, function()
		if job == now and now.state and now.state.now and now.state.now.id == "Jam" then
			CreatureService.Noise("Clatter", part.Position, 70)
			finish(now, "Jam", "Forced")
		end
	end)
	part.Parent = now.map.folder
	now.fixture = part
end

function ends.Jam(now: Job)
	CapsuleService.SetDoors(true)
	drop(now)
end

function starts.Parcel(now: Job, clock: number)
	local at = (now.item :: any).at :: Vector3
	local value = math.floor(RunConfig.Loot.Parcel.value * RunConfig.depth(now.sheet.depth).reward + 0.5)
	local item, body = StorageService.Spawn("Parcel", value, CFrame.new(at + Vector3.yAxis * (LootArt.height("Parcel") / 2 - 0.05)))
	if body then
		sign(body, "PARCEL")
	end
	now.item, now.beepAt = { at = at, item = item }, clock + 3
end

function starts.Bonus(now: Job)
	local have = Ledger.risk(StorageService.Ledger()) - now.base
	local extra = (RunConfig.BonusLoot.Base + RunConfig.BonusLoot.Mate * math.max(1, #Players:GetPlayers())) * RunConfig.depth(now.sheet.depth).reward
	now.need = math.ceil((math.max(0, have) + extra) / 10) * 10
end

function finish(now: Job, id: string, notice: string?)
	local state = now.state
	if state and state.now and state.now.id == id then
		Surprises.stop(state, workspace:GetServerTimeNow())
	end
	if ends[id] then
		ends[id](now)
	end
	publish(now)
	if notice then
		tell(notice)
	end
end

-- What is lying around and could still be brought home.
local function loose(): number
	local total = 0
	for _, item in StorageService.Ledger().items do
		total += if item.place == "World" then item.value else 0
	end
	return total
end

local function beep(now: Job, clock: number)
	local parcel = now.item and now.item.item
	if not parcel or clock < now.beepAt then
		return
	end
	local at = StorageService.Where(parcel)
	if not at or CapsuleService.Contains(at) then -- safe aboard, or gone
		now.item = nil
		if now.state and now.state.now and now.state.now.id == "Parcel" then
			finish(now, "Parcel")
		end
		return
	end
	now.beepAt = clock + 4
	now.beeps += 1
	StateService.Set("Beep", at + Vector3.yAxis * (now.beeps % 2) * 0.01) -- a little different every time, so that it counts as news
	CreatureService.Noise("Beep", at, 85)
end

function SurpriseService.Unload()
	local now = job
	if now and now.state and now.state.now and now.state.now.id == "PowerCut" then
		CreatureService.Dark(false)
	end
	job = nil
	publish(nil)
	StateService.Set("Bonus", nil)
	StateService.Set("Beep", nil)
end

-- spots: free places on the floor, in map space. Workspace attribute for testing: DevSurprise, "Off" or the ones to come, such as "Jam Quake".
function SurpriseService.Load(map: any, sheet: any, spots: { Vector3 })
	SurpriseService.Unload()
	local plan = Surprises.plan(sheet.seed, sheet.depth, sheet.seconds, Fit.Rows.Places[sheet.spec.location].has, sheet.twists)
	local wanted = workspace:GetAttribute("DevSurprise")
	if type(wanted) == "string" then
		plan = {}
		for id in string.gmatch(wanted, "%a+") do
			if Surprises.Kinds[id] then
				table.insert(plan, { id = id, at = 6 + #plan * 5 })
			end
		end
	end
	local giant = sheet.monster ~= nil and sheet.monster.form == "Outside"
	job = {
		map = map, sheet = sheet, spots = spots, plan = plan, random = Random.new(sheet.seed + 41), base = Ledger.risk(StorageService.Ledger()), need = nil, enough = false,
		zones = {}, state = nil, waves = {}, item = nil, beepAt = 0, beeps = 0, fixture = nil, stompAt = if giant then 0 else math.huge,
	}
end

function SurpriseService.Open(clock: number, seconds: number)
	local now = job
	if now then
		now.state = Surprises.new(now.plan, clock, seconds)
		now.stompAt += clock + 18 -- a moment to look around first
	end
end

-- caught: the target is not where it was, so the lights are out anyway. leaving: the doors are about to shut.
function SurpriseService.Step(clock: number, caught: boolean, leaving: boolean)
	local now = job
	local state = now and now.state
	if not now or not state then
		return
	end
	local current = state.now
	if current and ((current.id == "Jam" and leaving) or (current.id == "PowerCut" and caught)) then
		finish(now, current.id)
	end
	local event, id = Surprises.step(state, clock, function(want)
		if leaving or #outside() == 0 then
			return false
		elseif want == "PowerCut" then
			return not caught
		elseif want == "Jam" then
			return not CreatureService.Hunting()
		elseif want == "Bonus" then
			return loose() > 160 * RunConfig.depth(now.sheet.depth).reward
		end
		return true
	end)
	if event == "warn" then
		tell("Surprise", id)
		if id == "Parcel" then
			local at = spot(now, 45, 110)
			now.item = { at = at }
			zone(now, "Parcel", at, 5, RunConfig.Rubble, "Rubble")
		end
		publish(now)
	elseif event == "start" then
		starts[id :: string](now, clock)
		publish(now)
	elseif event == "stop" then
		finish(now, id :: string, if id == "PowerCut" then "PaidBill" elseif id == "Jam" then "Forced" else nil)
	end

	if now.waves[1] and clock >= now.waves[1] then
		table.remove(now.waves, 1)
		for _, root in outside() do
			local side = now.random:NextNumber(0, 6.28)
			zone(now, "Rubble", floorOf(root.Position), 5, RunConfig.Rubble, "Rubble")
			zone(now, "Rubble", floorOf(root.Position + Vector3.new(math.cos(side), 0, math.sin(side)) * now.random:NextNumber(11, 18)), 5, RunConfig.Rubble, "Rubble")
		end
	end
	if clock >= now.stompAt then
		-- Rage stomps more often, and two of them have two feet: one on somebody, one beside.
		now.stompAt = clock + now.random:NextNumber(12, 20) / ((1 + 0.15 * (now.sheet.depth - 1)) * (if table.find(now.sheet.twists, "Rage") then RunConfig.Rage else 1))
		local list = outside()
		if #list > 0 then
			local at, side = list[now.random:NextInteger(1, #list)].Position, now.random:NextNumber(0, 6.28)
			if now.random:NextNumber() < 0.3 then -- now and then it is only the tail
				zone(now, "Club", floorOf(at), 7, RunConfig.Club, "Club")
			else
				zone(now, "Foot", floorOf(at), 9, RunConfig.Stomp, "Stomp")
			end
			if table.find(now.sheet.twists, "Double") then
				zone(now, "Foot", floorOf(at + Vector3.new(math.cos(side), 0, math.sin(side)) * 26), 9, RunConfig.Stomp, "Stomp")
			end
		end
	end
	land(now, clock)
	beep(now, clock)
	if now.need then
		local have = Ledger.risk(StorageService.Ledger()) - now.base
		StateService.SetTable("Bonus", { have = math.max(0, have), need = now.need })
		if have >= now.need and not now.enough then
			tell("BonusReady")
		end
		now.enough = have >= now.need
	end
end

-- After the loot outside is swept away: did the crew bring what head office asked for? Then this share comes on top of the pay.
function SurpriseService.Bonus(): number
	local now = job
	return if now and now.need and Ledger.risk(StorageService.Ledger()) - now.base >= now.need then RunConfig.BonusPay else 0
end

return SurpriseService
