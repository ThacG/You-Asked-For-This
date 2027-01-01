--!strict
-- The red pen in the middle of a contract: the old monster, problem or thing goes with everything that belonged to it, and the new one
-- comes. What may be written is in Pen and Rewrite, who writes in PenService. ContractService gives what only it knows, see Host.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CreatureService = require(script.Parent.CreatureService)
local CurseService = require(script.Parent.CurseService)
local GiantService = require(script.Parent.GiantService)
local Guard = require(script.Parent.Parent.Guard)
local JobService = require(script.Parent.JobService)
local Pen = require(ReplicatedStorage.Run.Pen)
local ProblemService = require(script.Parent.ProblemService)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local RunText = require(ReplicatedStorage.Run.RunText)
local Shine = require(script.Parent.Parent.Maps.Shine)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local StrikeService = require(script.Parent.StrikeService)

local RewriteService = {}

-- twists: the problems that go on right now, which are not always those on the paper. times: how often something was rewritten.
type Scene = { map: any, sheet: any, twists: { string }, times: number, monsterAt: number?, monsterBy: number, twistAt: number? }
local scene: Scene?
RewriteService.Host = nil :: any -- Twists, Weigh, Extend, Left and Become of ContractService

function RewriteService.Load(map: any, sheet: any)
	scene = { map = map, sheet = sheet, twists = table.clone(sheet.twists), times = 0, monsterAt = nil, monsterBy = 0, twistAt = nil }
end

function RewriteService.Unload()
	scene = nil
end

-- How many words of this contract were rewritten.
function RewriteService.Times(): number
	return if scene then scene.times else 0
end

local function seed(now: Scene): number
	return now.sheet.seed + now.times * 1009
end

local function outside(now: Scene): boolean
	return now.sheet.monster ~= nil and now.sheet.monster.form == "Outside"
end

-- The monster ------------------------------------------------------------------------------------------------------------------------

local function monsterOut(now: Scene, clock: number)
	Guard.run("Lift", CurseService.Lift)
	Guard.run("Strikes", StrikeService.Clear, "Monster")
	Guard.run("Giant", GiantService.Leave)
	Guard.run("Dismiss", CreatureService.Dismiss)
	Guard.run("Curses", CurseService.Arrive, nil, Random.new(seed(now))) -- whoever head office sent goes on
	Guard.run("Jobs", JobService.Renew, if outside(now) then nil else now.sheet.monster.id)
	now.map.folder:SetAttribute("MonsterSize", nil)
	now.monsterAt, now.monsterBy = clock + Pen.Arrives, clock + Pen.Arrives + Pen.Waits
end

local function monsterIn(now: Scene, clock: number)
	now.monsterAt = nil
	local monster = now.sheet.monster
	now.map.folder:SetAttribute("MonsterSize", monster.size)
	if outside(now) then -- it comes over the far edge of the map
		GiantService.Load(now.map, now.sheet)
		GiantService.Open(clock)
	else
		CreatureService.Bring(monster, seed(now), nil, { far = Pen.Far })
	end
	CurseService.Arrive(monster, Random.new(seed(now) + 77))
	for _, player in Players:GetPlayers() do
		StateService.Tell(player, "PenArrived", RunText.name(monster.id))
	end
end

-- The problem ------------------------------------------------------------------------------------------------------------------------

-- From now on exactly these go on.
local function switch(now: Scene, list: { string }, clock: number)
	local host, folder, before = RewriteService.Host, now.map.folder, now.twists
	local function change(id: string): boolean?
		local was, is = table.find(before, id) ~= nil, table.find(list, id) ~= nil
		return if was == is then nil else is
	end
	now.twists = list
	Guard.run("Clear", ProblemService.Clear)
	Guard.run("Strikes", StrikeService.Clear, "Twist")
	folder:SetAttribute("Slippery", table.find(list, "Slippery") ~= nil)
	folder:SetAttribute("Blackout", table.find(list, "Blackout") ~= nil)
	folder:SetAttribute("Dark", if table.find(list, "Blackout") then true else now.map.dusk)
	folder:SetAttribute("Echoes", table.find(list, "Echoes") ~= nil)
	local wet = change("Slippery")
	if wet ~= nil and now.map.shine then
		Guard.run("Shine", Shine.set, folder, wet, now.map.shine[1], now.map.shine[2])
	end
	if change("LowGravity") and now.map.seal then
		Guard.run("Seal", now.map.seal)
	end
	CreatureService.Retwist(host.Twists(list))
	local double = change("Double")
	if double ~= nil and not now.monsterAt then
		if outside(now) then
			GiantService.Leave()
			GiantService.Load(now.map, { monster = now.sheet.monster, twists = list, seed = now.sheet.seed, spec = now.sheet.spec, depth = now.sheet.depth })
			GiantService.Open(clock)
		elseif double then
			CreatureService.Bring(now.sheet.monster, seed(now), nil, { far = Pen.Far, twins = true })
		else
			CreatureService.Dismiss(true)
		end
	end
	local late = change("Overtime")
	if late ~= nil then
		host.Extend(host.Left(clock) * ((if late then RunConfig.OvertimeTime else 1 / RunConfig.OvertimeTime) - 1))
	end
	ProblemService.Load(now.map, { twists = list, seed = now.sheet.seed }, now.map.loot)
	ProblemService.Open(clock)
	host.Weigh(list) -- last, because it knows their size
end

-- Everything -------------------------------------------------------------------------------------------------------------------------

-- The sheet says already what was written. blank: the line.
function RewriteService.Apply(blank: string, clock: number)
	local now = scene :: Scene
	now.times += 1
	StorageService.Retag(now.sheet)
	if blank == "Monster" then
		monsterOut(now, clock)
	elseif blank == "Twist" then
		local others = {}
		for i = 2, #now.sheet.twists do -- head office's own go on
			table.insert(others, now.sheet.twists[i])
		end
		now.twistAt = clock + Pen.Starts
		switch(now, others, clock)
	elseif blank == "Target" then
		RewriteService.Host.Become(seed(now))
	end
end

-- Is everything there that was written?
function RewriteService.Ready(): boolean
	return scene ~= nil and scene.monsterAt == nil and scene.twistAt == nil
end

function RewriteService.Step(clock: number)
	local now = scene
	if not now then
		return
	end
	if now.monsterAt and clock >= now.monsterAt and (clock >= now.monsterBy or outside(now) or CreatureService.Lonely(Pen.Far)) then
		monsterIn(now, clock)
	end
	if now.twistAt and clock >= now.twistAt then
		now.twistAt = nil
		switch(now, table.clone(now.sheet.twists), clock)
	end
	if now.sheet.due and RewriteService.Ready() then
		now.sheet.due = nil
	end
end

return RewriteService
