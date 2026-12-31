--!strict
-- Who has which gamepass right now. Nothing is saved: a free trial or a refund ends by itself, because Roblox is asked again every
-- minute (it remembers the answers, so that costs little). When Roblox does not answer, the last answer of this visit counts.
-- Passes that were a gift stand in the profile instead. Perks brings them here, and from then on they count like any other.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local Passes = require(game:GetService("ReplicatedStorage").Common.Passes)
local Vault = require(script.Parent.Vault)

local PassDesk = {}

type Desk = { owns: { [string]: boolean }, bought: { [string]: number }, asking: { [string]: boolean }, checked: boolean, gifts: { [string]: boolean }? }
local desks: { [Player]: Desk } = {}
local GRACE = 180 -- after a purchase Roblox may go on answering "no" for a while

PassDesk.Every = 60

-- The only line that asks Roblox. Tests put a pretend version here.
function PassDesk.ask(userId: number, number: number): boolean
	return MarketplaceService:UserOwnsGamePassAsync(userId, number)
end

local function pretend(id: string): boolean -- Studio only: the Workspace attribute DevPasses, "All" or a list of our names
	local list = if Vault.IsStandIn then workspace:GetAttribute("DevPasses") else nil
	return type(list) == "string" and (list == "All" or table.find(string.split(list, ","), id) ~= nil)
end

local function of(player: Player): Desk
	local desk = desks[player]
	if not desk then
		desk = { owns = {}, bought = {}, asking = {}, checked = false }
		desks[player] = desk
	end
	return desk
end

-- Asks again for everything. Yields. Returns whether something is different now.
function PassDesk.check(player: Player): boolean
	local desk = of(player)
	local changed = false
	for _, pass in Passes.List do
		local has = desk.owns[pass.id] == true
		if pretend(pass.id) then
			has = true
		elseif pass.number ~= 0 then
			local ok, answer = pcall(PassDesk.ask, player.UserId, pass.number)
			if ok then
				has = answer or os.clock() - (desk.bought[pass.id] or -math.huge) < GRACE
			end
		else
			has = false
		end
		if has ~= (desk.owns[pass.id] == true) then
			desk.owns[pass.id], changed = has, true
		end
	end
	desk.checked = true
	return changed
end

-- Every pass with true or false. Empty for somebody who is not here.
function PassDesk.owned(player: Player): { [string]: boolean }
	local desk, list = desks[player], {}
	for _, pass in if desk then Passes.List else {} do
		list[pass.id] = desk.owns[pass.id] == true or (desk.gifts ~= nil and desk.gifts[pass.id] == true)
	end
	return list
end

-- Whether Roblox and the profile have both been asked.
function PassDesk.known(player: Player): boolean
	local desk = desks[player]
	return desk ~= nil and desk.checked and desk.gifts ~= nil
end

-- Which passes somebody has as a gift, out of their profile.
function PassDesk.gifted(player: Player, gifts: { [string]: boolean })
	if player.Parent then
		of(player).gifts = gifts
	end
end

-- Opens Roblox's own window. Returns why not, or nil.
function PassDesk.prompt(player: Player, id: any): string?
	local pass = Passes.get(id)
	if not pass then
		return "NoSuchItem"
	elseif pass.number == 0 then
		return "Soon"
	elseif PassDesk.owned(player)[pass.id] then
		return "Has"
	elseif not PassDesk.known(player) then -- nobody pays for something that may be waiting in their profile
		return "Busy"
	end
	local ok = pcall(MarketplaceService.PromptGamePassPurchase, MarketplaceService, player, pass.number)
	return if ok then nil else "Failed"
end

-- How long to wait before each try after a purchase. Roblox may need a moment until it says yes.
PassDesk.Tries = { 0, 2, 5, 10, 20 }
PassDesk.pause = task.wait -- tests put a pretend version here

-- The window closed. The signal alone is not believed, because a player's device can send it: Roblox's server is asked. Yields.
-- Counts at once, also when a trial began. When Roblox never says yes, the check every minute is the second chance.
function PassDesk.finished(player: Player, number: number, bought: boolean): string?
	local pass = Passes.byNumber(number)
	if not pass or not bought or not player.Parent then
		return nil
	end
	local desk = of(player)
	if desk.asking[pass.id] then
		return nil
	end
	desk.asking[pass.id] = true
	local granted: string? = nil
	for _, seconds in PassDesk.Tries do
		if seconds > 0 then
			PassDesk.pause(seconds)
		end
		if not player.Parent or desks[player] ~= desk then
			break
		end
		local ok, has = pcall(PassDesk.ask, player.UserId, pass.number)
		if ok and has == true then
			desk.owns[pass.id], desk.bought[pass.id] = true, os.clock()
			granted = pass.id
			break
		end
	end
	desk.asking[pass.id] = nil
	return granted
end

function PassDesk.forget(player: Player)
	desks[player] = nil
end

-- changed: called with the player, and the pass they have just bought if that is why.
function PassDesk.start(changed: (Player, string?) -> ())
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, number, bought)
		local id = PassDesk.finished(player, number, bought)
		if id then
			changed(player, id)
		end
	end)
	task.spawn(function()
		while true do
			task.wait(PassDesk.Every)
			for _, player in Players:GetPlayers() do
				if desks[player] and desks[player].checked and PassDesk.check(player) then
					changed(player)
				end
			end
		end
	end)
end

return PassDesk
