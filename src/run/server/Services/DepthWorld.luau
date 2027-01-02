--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Body = require(script.Parent.Parent.Body)
local DepthMap = require(script.Parent.Parent.DepthMap)
local Run = game:GetService("ReplicatedStorage").Run
local Config = require(Run.RunConfig)
local Pieces = require(Run.DepthPieces)
local State = require(script.Parent.StateService)
local Workload = require(Run.Workload)
local Access = require(script.Parent.Parent.DepthAccess)
local World = {}
World.Phase = function(): string?
	return nil
end
World.Member = function(_p: Player): boolean
	return false
end

function World.dev(name: string): string?
	local value = RunService:IsStudio() and workspace:GetAttribute("Dev" .. name)
	return if type(value) == "string" then value else nil
end

-- In Studio the Workspace attribute DevDepth says "Off" or "On". Players never see it without its models.
function World.on(): boolean
	local wish = World.dev("Depth")
	return wish == "On" or wish ~= "Off" and Config.DepthOn and (RunService:IsStudio() or Pieces.model("ToolCabinet") ~= nil)
end

-- Nothing without a floor plan, as in the first shop, and nothing when a map could not be built otherwise, see RunDirector.
function World.new(map: any, sheet: any)
	if not World.on() or not map.calm or not map.plan or sheet.bare then
		return nil
	end
	local level = Workload.level(sheet.hard, sheet.depth)
	return {
		map = map,
		sheet = sheet,
		sites = DepthMap.new(map.layout, map.plan, map.loot, sheet.seed),
		level = level,
		load = Workload.plan(level, sheet.seed),
		crew = math.clamp(#Players:GetPlayers() - (if sheet.shift then 1 else 0), 1, 4),
		open = false,
		live = true,
		access = Access.new(),
		parts = {} :: { BasePart },
	}
end

function World.tell(reason: string, detail: any?)
	for _, p in Players:GetPlayers() do
		State.Tell(p, reason, detail)
	end
end

-- Plants close to a thing go, or tall grass hides it.
local function weed(ctx: any, part: BasePart)
	local clutter = ctx.map.folder:FindFirstChild("Litter")
	local room = math.max(part.Size.X, part.Size.Z) / 2 + 3.5
	for _, plant in if clutter then clutter:GetChildren() else {} do
		local away = plant:GetPivot().Position - part.Position
		if away.X * away.X + away.Z * away.Z < room * room then
			plant:Destroy()
		end
	end
end

function World.part(ctx: any, id: string, site: any, size: Vector3, label: string?, hex: string?): BasePart
	local part = Pieces.make(id, size, Color3.fromHex(hex or "FFCA38"))
	part:PivotTo(if typeof(site) == "CFrame" then site else ctx.map.place(Vector3.new(site.x, size.Y / 2, site.z)) * CFrame.Angles(0, site.turn or 0, 0))
	part:SetAttribute("DepthLabel", label)
	part.Parent = ctx.map.folder
	table.insert(ctx.parts, part)
	weed(ctx, part)
	return part
end

-- Somebody of the crew who is on their feet, while the contract runs. Their hands may be full of anything, see ready.
function World.there(ctx: any, p: Player): boolean
	return ctx.live
		and ctx.open
		and World.Phase() == "Contract"
		and workspace:GetServerTimeNow() < ctx.deadline
		and p.Parent == Players
		and World.Member(p)
		and Body.root(p) ~= nil
end

function World.ready(ctx: any, p: Player): boolean
	return World.there(ctx, p)
		and not (p:GetAttribute("Swallowed") or p:GetAttribute("Frozen") or p:GetAttribute("Hidden") or p:GetAttribute("Flight") or p:GetAttribute("Whirled") or p:GetAttribute("Turtle"))
end

-- quick: how long this very person has to hold it, when a tool makes them faster. Their own screen shows the short ring, see ToolController.
function World.guard(ctx: any, part: BasePart, prompt: ProximityPrompt, act: (Player) -> (), before: boolean?, quick: ((Player) -> number)?)
	local function need(p: Player): number
		return if quick then math.min(quick(p), prompt.HoldDuration) else prompt.HoldDuration
	end
	local function valid(p: Player): boolean
		if not ctx.live or not prompt.Enabled or not part:IsDescendantOf(workspace) or prompt.Parent ~= part or not Body.near(p, part.Position, 10) then
			return false
		end
		if before then
			return not ctx.open and World.Phase() == "Travel" and p.Parent == Players and World.Member(p) and Body.root(p) ~= nil
		end
		return World.ready(ctx, p)
	end
	prompt.PromptButtonHoldBegan:Connect(function(p)
		if valid(p) then
			Access.begin(ctx.access, p, prompt, p.Character, os.clock())
			local hold, seconds = ctx.access.holds[p], need(p)
			hold.selection = prompt.ObjectText
			if seconds < prompt.HoldDuration - 0.05 then -- done after the short time, whatever ring their screen shows
				task.delay(seconds, function()
					if ctx.access.holds[p] == hold and valid(p) and Access.accept(ctx.access, p, prompt, p.Character, os.clock(), seconds) then
						act(p)
					end
				end)
			end
		end
	end)
	prompt.PromptButtonHoldEnded:Connect(function(p)
		Access.ended(ctx.access, p, prompt, os.clock(), need(p))
	end)
	prompt.Triggered:Connect(function(p)
		local hold = ctx.access.holds[p]
		if hold and hold.key == prompt and hold.selection ~= prompt.ObjectText then
			Access.cancel(ctx.access, p, prompt)
			return
		end
		if valid(p) and Access.accept(ctx.access, p, prompt, p.Character, os.clock(), need(p)) then
			act(p)
		end
	end)
end

-- Done with it: it stays where it stands, but there is nothing more to do there. lamp: the one that is on from now on.
function World.done(part: BasePart, lamp: string?)
	if lamp then
		Pieces.light(part, lamp)
	end
	part:SetAttribute("DepthLabel", nil)
	part:SetAttribute("MainJob", nil)
	for _, item in part:GetChildren() do
		if item:IsA("ProximityPrompt") then
			item:Destroy()
		end
	end
end

function World.prompt(ctx: any, part: BasePart, what: string, action: string, seconds: number, act: (Player) -> (), before: boolean?, quick: ((Player) -> number)?): ProximityPrompt
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText, prompt.ActionText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = what, action, seconds, 8, false
	World.guard(ctx, part, prompt, act, before, quick)
	prompt.Parent = part
	return prompt
end
function World.code(ctx: any, part: BasePart, label: string, digits: { number }, progress: (number) -> (), alarm: (Player) -> (), sites: { any }?)
	local jobs = require(game:GetService("ReplicatedStorage").Run.Jobs)
	local at, signs = 1, {}
	for i, digit in digits do
		local site = if sites then sites[i] else DepthMap.take(ctx.sites, false, 0.5)
		local sign = World.part(ctx, "CodeSign", site, Vector3.new(2, 3, 0.5), label .. " clue")
		sign:SetAttribute("MainJob", sites ~= nil)
		local clue = `{label} • {jobs.Symbols[i]} = {digit}`
		World.prompt(ctx, sign, clue, "Read", 0, function(p)
			State.Tell(p, "Clue", clue)
		end)
		table.insert(signs, sign)
	end
	local buttons = {}
	for digit = 1, 3 do
		local prompt = World.prompt(ctx, part, label .. " • Star", tostring(digit), 0, function(p)
			if not digits[at] then
				return
			end
			if digits[at] == digit then
				at += 1
			else
				at = 1
				alarm(p)
			end
			for _, button in buttons do
				button.Enabled = digits[at] ~= nil
				button.ObjectText = label .. " • " .. (jobs.Symbols[at] or "Open")
			end
			if not digits[at] then
				for _, sign in signs do
					sign:Destroy()
				end
			end
			progress(at - 1)
		end)
		prompt.KeyboardKeyCode = ({ Enum.KeyCode.E, Enum.KeyCode.R, Enum.KeyCode.F })[digit]
		prompt.GamepadKeyCode = ({ Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonB })[digit]
		prompt.UIOffset = Vector2.new(0, (digit - 2) * 74)
		table.insert(buttons, prompt)
	end
end
return World
