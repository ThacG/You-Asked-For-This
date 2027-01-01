--!strict
-- The excuse form after a failed contract: who writes, what the boss stamps, and what is remembered. The rules are in Excuse. What was typed goes
-- through the text filter before anything else sees it, and nowhere but into this one answer: never to GuessService or WordService.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local TextService = game:GetService("TextService")

local Excuse = require(ReplicatedStorage.Run.Excuse)
local Perks = require(ServerScriptService.Common.Perks)
local Profile = require(ServerScriptService.Common.Profile)
local RunConfig = require(ReplicatedStorage.Run.RunConfig)
local StateService = require(script.Parent.StateService)
local Tally = require(script.Parent.Parent.Tally)
local Vault = require(ServerScriptService.Common.Vault)

local ExcuseService = {}

-- Wait: the doors shut. Write: two people fill in a half each. Read: filter and AI. Stamps: everybody watches.
type Desk = { stage: "Wait" | "Write" | "Read" | "Stamps", at: number, turn: number, truth: Excuse.Truth, form: Excuse.Form?, busy: boolean, left: string, right: string, verdict: Excuse.Verdict? }
local desk: Desk?
local store = Vault.open("Excuses") -- a short name of an excuse -> how funny it was, so that the same one always gets the same answer
local laughs: { [string]: number } = {}
local told: { [number]: { string } } = {} -- excuses of whoever is here, in case their profile could not be saved
local mind: any

ExcuseService.FilteredAt = {} :: { [number]: number } -- RunDirector's list: when each player last sent a text to the filter

-- What happened out there, for the stamp IT FITS. Key in Excuse -> what Tally counts, and from how much on it is worth a word.
local FACTS: { [string]: { any } } = {
	Down = { "Down", 1 }, Break = { "Break", 1 }, Hurt = { "Hurt", 1 }, Jump = { "Jump", 3 }, Still = { "Still", 20 }, Walk = { "Walk", 150 }, Alone = { "Alone", 30 }, Photo = { "Photo", 1 },
	Tool = { "Tool", 1 }, Heavy = { "Heavy", 5 }, Dropped = { "Drop", 1 },
}

local function clock(): number
	return workspace:GetServerTimeNow()
end

local function publish()
	local now = desk :: Desk
	local form, verdict = now.form, now.verdict
	StateService.SetTable("Excuse", {
		stage = now.stage, at = now.at, asks = form and form.asks, sent = form and form.sent,
		left = verdict and now.left, right = verdict and now.right, stamps = verdict and verdict.stamps, accepted = verdict and verdict.accepted, line = verdict and verdict.line, -- nobody sees the other half before
	})
end

function ExcuseService.Reset()
	desk = nil
	StateService.Set("Excuse", nil)
end

-- late: the doors shut before the job was done. turn: another number, other writers.
function ExcuseService.Begin(sheet: any, late: boolean, turn: number)
	local facts = if late then { "Late" } else {}
	for fact, row in FACTS do
		if Tally.since(row[1]) >= row[2] then
			table.insert(facts, fact)
		end
	end
	desk = { stage = "Wait", at = clock(), turn = turn, truth = Excuse.truth(sheet, facts), form = nil, busy = false, left = "", right = "", verdict = nil }
	publish()
end

function ExcuseService.EndsAt(): number?
	return if desk and desk.stage == "Write" then (desk.form :: Excuse.Form).endsAt else nil
end

local function pause(id: number): number -- seconds until the filter takes another text from them
	return math.max(0, (ExcuseService.FilteredAt[id] or -math.huge) + RunConfig.WriteAgain - clock())
end

-- One form with all of a player's halves.
function ExcuseService.Take(player: Player, raw: any)
	local now = desk
	if now and now.stage == "Write" and Excuse.hand(now.form :: Excuse.Form, player.UserId, raw) then
		publish()
	end
end

-- What may be shown of what one player wrote. One text for all of it. A word that does not pass is gone.
local function pass(id: number, form: Excuse.Form): { [string]: string }
	local out, words, player = {}, {}, Players:GetPlayerByUserId(id)
	local said = false
	for _, half in Excuse.Halves do
		local text = if form.asks[half] == id then form.raw[half] or "" else ""
		if text ~= "" and not Excuse.allowed(text) then
			said = true
		elseif text ~= "" then
			for _, word in string.split(text, " ") do
				table.insert(words, { half = half, word = word })
			end
		end
	end
	if #words > 0 then
		local list = {}
		for _, one in words do
			table.insert(list, one.word)
		end
		ExcuseService.FilteredAt[id] = clock()
		local ok, text = pcall(function()
			return TextService:FilterStringAsync(table.concat(list, " "), id):GetNonChatStringForBroadcastAsync()
		end)
		local passed = if ok then string.split(text, " ") else {}
		for i, one in words do
			local word = passed[i]
			if #passed == #words and not string.find(word, "#", 1, true) and Excuse.clean(word) == word and word ~= "" then
				out[one.half] = if out[one.half] then `{out[one.half]} {word}` else word
			else
				said = true
			end
		end
	end
	if said and player then
		StateService.Tell(player, "ExcuseCensored")
	end
	return out
end

-- How funny it is, from 0 to 2. Nil when nobody knows in time.
local function laugh(short: string, left: string, right: string): number?
	local answer: number?, known, late, open = laughs[short], false, false, true
	if answer then
		return answer
	end
	task.spawn(function()
		local read, old = pcall(store.read, short)
		if read and type(old) == "number" and not late then
			answer, known = math.clamp(math.floor(old), 0, 2), true
		elseif not late then
			local ok, text = pcall(function()
				if not mind then
					mind = Instance.new("TextGenerator") :: any
					mind.Name, mind.SystemPrompt, mind.Temperature, mind.TopP, mind.Seed = "ExcuseReader", Excuse.Brief, 0, 0.1, 7
					mind.Parent = script
				end
				return mind:GenerateTextAsync({ UserPrompt = Excuse.ask(left, right), MaxTokens = 10 }).GeneratedText
			end)
			if ok and not late then
				answer = Excuse.points(text)
			end
		end
		open = false
	end)
	local stop = os.clock() + RunConfig.ExcuseThink
	while open and os.clock() < stop do
		task.wait(0.05)
	end
	late = true
	if answer then
		laughs[short] = answer
	end
	if answer and not known then -- whatever counted this time counts from now on. A boss who said nothing decides nothing for next time
		task.spawn(pcall, store.change, short, function(old)
			return if type(old) == "number" then nil else laughs[short]
		end)
	end
	return answer
end

local function remember(short: string)
	for _, player in Players:GetPlayers() do
		told[player.UserId] = Excuse.remember(told[player.UserId], short)
		task.spawn(function()
			local ok, profile = pcall(Profile.excuse, player.UserId, short)
			if ok then
				Perks.update(player, profile)
			end
		end)
	end
end

local function judge(now: Desk)
	local form = now.form :: Excuse.Form
	local texts: { [any]: { [string]: string } } = {}
	local open = 0
	for _, half in Excuse.Halves do
		local id = form.asks[half]
		if not texts[id] then
			texts[id], open = {}, open + 1
			task.spawn(function()
				local ok, text = pcall(pass, id, form)
				texts[id] = if ok then text else {}
				open -= 1
			end)
		end
	end
	while open > 0 do
		task.wait(0.05)
	end
	local left, right = texts[form.asks.Left].Left or "", texts[form.asks.Right].Right or ""
	local key = Excuse.key(left, right)
	local short = Excuse.short(key)
	local used: { [string]: boolean } = {}
	for _, player in Players:GetPlayers() do
		for _, list in { told[player.UserId] or {}, (Perks.profile(player) :: any).excuses or {} } do
			for _, old in list do
				used[old] = true
			end
		end
	end
	local points = if key == "" or Excuse.orders(left, right) then 0 else laugh(short, left, right)
	if desk ~= now then
		return -- the run is over
	end
	now.left, now.right, now.verdict = left, right, Excuse.judge(left, right, now.truth, used, points)
	if key ~= "" then
		remember(short)
	end
	now.stage, now.at = "Stamps", clock()
	publish()
end

-- Call often. here: who is aboard. Returns whether it was accepted, once everybody has seen the answer.
function ExcuseService.Step(here: { Player }): boolean?
	local state, now = desk, clock()
	if not state then
		return false
	end
	local ids = {}
	for _, player in here do
		table.insert(ids, player.UserId)
	end
	if #ids == 0 then
		return nil
	end
	if state.stage == "Wait" and now >= state.at + RunConfig.ExcuseWait then
		state.form = Excuse.open(ids, state.turn, now + (if #ids > 1 then RunConfig.ExcuseTime else RunConfig.ExcuseAlone), function(id)
			return pause(id) <= RunConfig.ExcuseTime
		end)
		state.stage = "Write"
		publish()
	elseif state.stage == "Write" or (state.stage == "Read" and not state.busy) then
		local form = state.form :: Excuse.Form
		if Excuse.keep(form, ids, now + RunConfig.ExcuseMore) then
			state.stage = "Write"
			publish()
		elseif state.stage == "Write" and Excuse.done(form, now, RunConfig.ExcuseGrace) then
			state.stage = "Read"
			publish()
		end
		if state.stage == "Read" and pause(form.asks.Left) <= 0 and pause(form.asks.Right) <= 0 then
			state.busy = true
			task.spawn(function()
				local ok, problem = pcall(judge, state)
				if not ok and desk == state then
					warn("[ExcuseService] the boss could not read it:", problem)
					state.verdict = Excuse.judge("", "", state.truth, {}, 0)
					state.stage, state.at = "Stamps", clock()
					publish()
				end
			end)
		end
	elseif state.stage == "Stamps" and now >= state.at + #Excuse.Stamps * RunConfig.ExcuseStep + RunConfig.ExcuseRest then
		return (state.verdict :: Excuse.Verdict).accepted
	end
	return nil
end

return ExcuseService
