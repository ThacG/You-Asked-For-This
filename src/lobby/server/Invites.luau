--!strict
-- Pure rules for invitations into a capsule party. The caller supplies the clock, the players and what it knows about them.
-- Every invitation ends exactly once: Joined, Declined, Expired, Gone (the party or the host), Full or Aboard (the guest found another crew).
local Invites = {}

export type Invite = { id: number, host: any, guest: any, room: number, party: number, endsAt: number } -- party: which party of this room
export type Rules = { Lasts: number, Rest: number, Most: number }
export type Book = { rules: Rules, open: { Invite }, count: number, rest: { [any]: { [any]: number } } } -- rest: host -> guest -> until when

Invites.Rules = { Lasts = 30, Rest = 60, Most = 3 } -- seconds open, seconds of peace after a no, cards on one screen

function Invites.new(rules: Rules?): Book
	return { rules = rules or Invites.Rules, open = {}, count = 0, rest = {} }
end

function Invites.between(book: Book, host: any, guest: any): Invite?
	for _, invite in book.open do
		if invite.host == host and invite.guest == guest then
			return invite
		end
	end
	return nil
end

-- wish: the guest's own setting. friend: true, false, or nil when Roblox did not say. aboard: the guest is in a party already.
-- Returns the invitation, or nil and why not, and for Cooling until when.
function Invites.ask(book: Book, now: number, host: any, guest: any, room: number, party: number, wish: string, friend: boolean?, aboard: boolean): (Invite?, string?, number?)
	local rest = book.rest[host] and book.rest[host][guest]
	if host == guest or aboard then
		return nil, "Aboard"
	elseif Invites.between(book, host, guest) then
		return nil, "Open"
	elseif rest and now < rest then
		return nil, "Cooling", rest
	elseif wish == "Nobody" then
		return nil, "Off"
	elseif wish == "Friends" and friend ~= true then
		return nil, if friend == nil then "CheckFailed" else "FriendsOnly"
	end
	local cards = 0
	for _, invite in book.open do
		cards += if invite.guest == guest then 1 else 0
	end
	if cards >= book.rules.Most then
		return nil, "TooMany"
	end
	book.count += 1
	local invite = { id = book.count, host = host, guest = guest, room = room, party = party, endsAt = now + book.rules.Lasts }
	table.insert(book.open, invite)
	return invite, nil
end

-- The open invitation with this number, if it belongs to this guest and has not run out.
function Invites.find(book: Book, now: number, id: any, guest: any): Invite?
	for _, invite in book.open do
		if invite.id == id and invite.guest == guest and now < invite.endsAt then
			return invite
		end
	end
	return nil
end

-- Takes it off the table. After a no the same host has to wait before asking the same guest again. false: it was gone already.
function Invites.close(book: Book, invite: Invite, now: number, how: string): boolean
	local at = table.find(book.open, invite)
	if not at then
		return false
	end
	table.remove(book.open, at)
	if how == "Declined" or how == "Expired" or how == "Gone" then
		local list = book.rest[invite.host] or {}
		book.rest[invite.host] = list
		list[invite.guest] = now + book.rules.Rest
	end
	return true
end

-- Everything that has to be closed now, and how. alive says whether the party of an invitation still takes people: nil for yes, or
-- "Gone" or "Full".
function Invites.due(book: Book, now: number, alive: (Invite) -> string?): { { invite: Invite, how: string } }
	local list = {}
	for _, invite in book.open do
		local how = if now >= invite.endsAt then "Expired" else alive(invite)
		if how then
			table.insert(list, { invite = invite, how = how })
		end
	end
	return list
end

-- Somebody left the server. Returns what was open with them.
function Invites.forget(book: Book, player: any): { Invite }
	local list = {}
	for at = #book.open, 1, -1 do
		local invite = book.open[at]
		if invite.host == player or invite.guest == player then
			table.insert(list, invite)
			table.remove(book.open, at)
		end
	end
	book.rest[player] = nil
	for _, guests in book.rest do
		guests[player] = nil
	end
	return list
end

return Invites
