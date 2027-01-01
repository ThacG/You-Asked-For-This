--!strict
-- The red pen of a contract: where it lies, who writes with it, and what becomes of the word. The rules are in Pen and Rewrite, the word
-- itself goes the way of the form, see PaperService, and what changes on the map is in RewriteService.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Blanks = require(ReplicatedStorage.Run.Blanks)
local Contract = (require :: any)(ReplicatedStorage.Contracts.Contract)
local ContractService = require(script.Parent.ContractService)
local Depth = require(script.Parent.DepthService)
local DepthMap = require(script.Parent.Parent.DepthMap)
local LootArt = require(ReplicatedStorage.Run.LootArt)
local PaperService = require(script.Parent.PaperService)
local Pen = require(ReplicatedStorage.Run.Pen)
local Rewrite = require(script.Parent.Parent.Rewrite)
local RewriteService = require(script.Parent.RewriteService)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local StateService = require(script.Parent.StateService)
local StorageService = require(script.Parent.StorageService)
local ToolService = require(script.Parent.ToolService)
local WordService = require(script.Parent.WordService)
local World = require(script.Parent.DepthWorld)

local PenService = {}
PenService.Written = nil :: ((any, string) -> ())? -- the sheet and the line, after a word was rewritten

-- Who has the contract unfolded: which pen it is, until when, and whether their word is being read right now.
type Session = { item: number, endsAt: number, busy: boolean }
local sessions: { [Player]: Session } = {}
local ctx: any

local function clock(): number
	return workspace:GetServerTimeNow()
end

local function stop(player: Player, why: string?)
	if sessions[player] then
		sessions[player] = nil
		player:SetAttribute("PenUntil", nil)
		if why then
			StateService.Tell(player, why)
		end
	end
end

function PenService.Reset()
	for player in table.clone(sessions) do
		stop(player)
	end
	ctx = nil
end

-- One in every contract that may be rewritten, as far from the capsule as anything can lie.
local function lay(context: any)
	PenService.Reset()
	local sheet = context.sheet
	if World.dev("Pen") == "Off" or Pen.closed({ left = math.huge, daily = sheet.daily ~= nil, extra = sheet.extra ~= nil, quick = sheet.quickTime ~= nil }) then
		return
	end
	local site = DepthMap.take(context.sites, true)
	if not site then -- everything is taken, so it lies beside something
		for _, spot in context.sites.spots do
			site = if not site or spot.walk > site.walk then spot else site
		end
	end
	if not site then
		return
	end
	ctx = context
	local item = StorageService.Spawn(Pen.Kind, 0, context.map.place(Vector3.new(site.x, LootArt.height(Pen.Kind) / 2, site.z)))
	ToolService.Lend(item.id, Pen.Name)
end

-- Is this very pen in their hand, and are they free to write?
local function holds(player: Player, id: number): boolean
	local item = StorageService.Held(player)
	return ctx ~= nil and World.ready(ctx, player) and item ~= nil and item.id == id and item.kind == Pen.Kind and not player:GetAttribute("Carrying")
end

local function closed(now: number): string?
	local sheet = ctx.sheet
	return Pen.closed({ left = ContractService.Left(now), leaving = select(2, ContractService.EndsAt()), daily = sheet.daily ~= nil, extra = sheet.extra ~= nil, quick = sheet.quickTime ~= nil })
end

-- Somebody presses the button of the pen in their hand, and the contract unfolds.
local function open(player: Player, id: number)
	if not ctx or sessions[player] or not ContractService.IsOpen() or not holds(player, id) then
		return
	end
	local now = clock()
	local why = closed(now)
	if why then
		StateService.Tell(player, why)
		return
	end
	sessions[player] = { item = id, endsAt = now + Pen.Seconds, busy = false }
	player:SetAttribute("PenUntil", now + Pen.Seconds)
end

-- Is it still their paper? Otherwise it is folded up.
local function going(player: Player, session: Session): boolean
	if sessions[player] ~= session then
		return false
	elseif not ContractService.IsOpen() or not holds(player, session.item) then
		stop(player)
		return false
	end
	local why = closed(clock())
	if why then
		stop(player, why)
		return false
	end
	return true
end

-- What speaks against this line right now. The paper stays unfolded, so that they may choose another one.
local function refuses(player: Player, blank: string): boolean
	local why = Pen.refuses(blank, ContractService.Target(), Depth.Locked())
	if why then
		StateService.Tell(player, why)
	end
	return why ~= nil
end

function PenService.Close(player: Player)
	stop(player)
end

-- blank: the line they crossed out. raw: what they wrote. Nothing of it is believed.
function PenService.Write(player: Player, blank: any, raw: any, run: any)
	local session = sessions[player]
	if not session or session.busy or PaperService.Busy(player) then
		return
	end
	local now = clock()
	if now > session.endsAt + Pen.Grace then
		stop(player, "PenTime")
		return
	elseif not table.find(Pen.Lines, blank) or type(raw) ~= "string" or not going(player, session) or refuses(player, blank) then
		return
	elseif Blanks.clean(raw, blank) == "" then
		StateService.Tell(player, "PenEmpty")
		return
	end
	session.busy = true
	local words, others = PaperService.Read(player, { [blank] = player.UserId }, { [blank] = raw }, session.endsAt - now, run, "PenCensored")
	session.busy = false
	-- All sorts of things happen while a word is being read.
	if not going(player, session) or refuses(player, blank) or not words[blank] then
		return
	end
	local sheet, plan = ctx.sheet, ctx.map.plan
	local times = RewriteService.Times()
	local new, why = Rewrite.plan(sheet, blank, words[blank], RunConfig, Contract.twists, Blanks.dice, #(plan and plan.storeys or {}), times)
	if not new then
		StateService.Tell(player, why :: string)
		return
	end
	local item = StorageService.Held(player)
	stop(player)
	StorageService.Discard(item :: any)
	now = clock()
	Rewrite.print(sheet, new, times + 1, now)
	RewriteService.Apply(blank, now)
	WordService.Count(others)
	if PenService.Written then
		PenService.Written(sheet, blank)
	end
end

function PenService.Step(now: number)
	for player, session in table.clone(sessions) do
		if player.Parent ~= Players then
			sessions[player] = nil
		elseif session.busy then -- they were in time, the filter takes as long as it takes
			if not holds(player, session.item) then
				stop(player)
			end
		elseif now > session.endsAt + Pen.Grace then
			stop(player, "PenTime")
		else
			going(player, session)
		end
	end
end

Depth.Pen = lay
ToolService.Write = open

return PenService
