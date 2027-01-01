--!strict
-- Pure party rules for one capsule. The caller supplies the clock, the players and the friend answer.
-- Phases: Open -> Setup -> Filling -> Sealing -> Launching -> Open
local Modes = require(game:GetService("ReplicatedStorage").Common.Modes)
local Party = {}

export type Phase = "Open" | "Setup" | "Filling" | "Sealing" | "Launching"
export type Access = "Public" | "Friends" | "Private"
export type Rules = { MaxPlayers: number, SetupTime: number, BoardTime: number, FullTime: number, SealTime: number }
export type Party = { rules: Rules, phase: Phase, host: any, members: { any }, max: number, access: Access, endsAt: number?, invited: { [any]: boolean }, serial: number, daily: boolean, mode: string, story: number? } -- serial: goes up when a party ends, so that nothing meant for it reaches the next one

function Party.new(rules: Rules): Party
	return { rules = rules, phase = "Open", host = nil, members = {}, max = rules.MaxPlayers, access = "Public", endsAt = nil, invited = {}, serial = 1, daily = false, mode = "Endless" }
end

function Party.reset(party: Party)
	party.phase, party.host, party.members = "Open", nil, {}
	party.mode, party.story = "Endless", nil
	party.max, party.access, party.endsAt, party.daily = party.rules.MaxPlayers, "Public", nil, false
	party.invited = {}
	party.serial += 1
end

function Party.has(party: Party, player: any): boolean
	return table.find(party.members, player) ~= nil
end

-- friend: true, false, or nil when the check failed. Only used for friends-only parties. An invitation opens any party.
function Party.enter(party: Party, player: any, now: number, friend: boolean?): (boolean, string?)
	if Party.has(party, player) then
		return true, nil
	elseif party.phase == "Open" then
		party.phase, party.host, party.members = "Setup", player, { player }
		party.endsAt = now + party.rules.SetupTime
		return true, nil
	elseif party.phase == "Setup" then
		return false, "Setup"
	elseif party.phase ~= "Filling" then
		return false, "Leaving"
	elseif #party.members >= party.max then
		return false, "Full"
	elseif party.access == "Private" and not party.invited[player] then
		return false, "Private"
	elseif party.access == "Friends" and friend ~= true and not party.invited[player] then
		return false, if friend == nil then "CheckFailed" else "Friends"
	end
	table.insert(party.members, player)
	if #party.members == party.max then
		party.endsAt = math.min(party.endsAt or math.huge, now + party.rules.FullTime)
	end
	return true, nil
end

-- Returns false when the player was not in the party. A capsule that is already flying finishes its flight.
function Party.leave(party: Party, player: any): boolean
	local at = table.find(party.members, player)
	if not at then
		return false
	end
	table.remove(party.members, at)
	if #party.members == 0 and party.phase ~= "Launching" then
		Party.reset(party)
	elseif party.host == player then
		party.host = party.members[1] -- whoever has waited longest
	end
	return true
end

function Party.create(party: Party, player: any, max: any, access: any, now: number, daily: any?, modeId: any?, studio: boolean?, story: number?): boolean -- daily: the contract of the day instead of their own words. story: a chapter this host may play, already checked
	if party.phase ~= "Setup" or party.host ~= player then
		return false
	elseif type(max) ~= "number" or max % 1 ~= 0 or max < 1 or max > party.rules.MaxPlayers then
		return false
	elseif access ~= "Public" and access ~= "Friends" and access ~= "Private" then
		return false
	end
	local mode = Modes.find(modeId, (studio and modeId == "Monster") or (modeId == "Story" and story ~= nil))
	if not mode or max < mode.from or max > mode.to or (daily == true and not mode.form) then
		return false
	end
	party.mode, party.story = mode.id, if mode.id == "Story" then story else nil
	party.phase, party.max, party.access, party.daily = "Filling", max, access, daily == true
	party.endsAt = now + (if max == 1 then party.rules.FullTime else party.rules.BoardTime)
	return true
end

-- Opens the door for one guest. Who may be asked how often is decided in Invites.
function Party.invite(party: Party, player: any, guest: any): boolean
	if party.phase ~= "Filling" or party.host ~= player or party.invited[guest] or Party.has(party, guest) or #party.members >= party.max then
		return false
	end
	party.invited[guest] = true
	return true
end

-- The invitation ran out or was turned down.
function Party.uninvite(party: Party, guest: any)
	party.invited[guest] = nil
end

function Party.seal(party: Party, now: number)
	party.phase, party.endsAt = "Sealing", now + party.rules.SealTime
end

function Party.startNow(party: Party, player: any, now: number): boolean
	if party.phase ~= "Filling" or party.host ~= player or (party.mode == "Monster" and #party.members < 2) then
		return false
	end
	Party.seal(party, now)
	return true
end

-- Call often. "expired" means the host ran out of time, "launch" means the doors are shut and the trip begins.
function Party.tick(party: Party, now: number): string?
	if not party.endsAt or now < party.endsAt then
		return nil
	elseif party.phase == "Setup" then
		Party.reset(party)
		return "expired"
	elseif party.mode == "Monster" and #party.members < 2 then
		Party.reset(party)
		return "expired"
	elseif party.phase == "Filling" then
		Party.seal(party, now)
		return "sealed"
	elseif party.phase == "Sealing" then
		party.phase, party.endsAt = "Launching", nil
		return "launch"
	end
	return nil
end

return Party
