--!strict
-- What screens get to see of a profile: their own way up, and what others may know about somebody. Reads only, never changes anything.
-- docs/plans/PROGRESSION.md describes both tables.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Index = require(ReplicatedStorage.Common.Index)
local Levels = require(ReplicatedStorage.Common.Levels)
local Profile = require(script.Parent.Profile)
local Daily = require(ReplicatedStorage.Common.Daily)
local Settings = require(ReplicatedStorage.Common.Settings)
local Shop = require(ReplicatedStorage.Common.Shop)
local Stats = require(ReplicatedStorage.Common.Stats)

local Career = {}

function Career.state(profile: Shop.Profile): Levels.State
	return Levels.state(profile.xp or Levels.start(profile.stats))
end

function Career.view(profile: Shop.Profile): { [string]: any }
	local view: any = Career.state(profile)
	local have, of = Index.count(profile.index)
	local pages, more = {}, 0 -- more: how many places they have not been to. Which ones is a secret
	for _, page in Index.Pages do
		if Index.known(profile.index, profile.stats.places, page.id) then
			local mine, all = Index.count(profile.index, page.id)
			local one: any = { have = mine, of = all }
			if page.place then -- for its card on the page of the maps: how often they worked there and the rarest thing they have from it
				one.times = math.floor(tonumber((profile.stats.places or {})[page.place]) or 0)
				for _, entry in page.entries do -- they are sorted by rarity
					one.face = if profile.index[entry] then entry else one.face
				end
			end
			pages[page.id] = one
		else
			more += 1
		end
	end
	local ahead = Shop.ahead(profile, 1)[1] -- what the shop sells them next, for the bar with the level
	view.soon = if ahead then { name = ahead.item.name, level = ahead.level } else nil
	view.rank = Levels.Ranks[view.rank].id
	view.rev, view.stands, view.index = profile.rev, Levels.stands(view.level), { have = have, of = of, pages = pages, more = more }
	view.bonus, view.streak, view.tutorial, view.fresh = Index.bonus(profile.index), Daily.standing(Daily.clean(profile.daily), Daily.day(os.time())), profile.tutorial, profile.fresh
	return view
end

-- May this player look at that one? friend: whether they are friends, only asked when it matters.
function Career.may(profile: Shop.Profile, friend: () -> boolean): boolean
	local who = Settings.all(profile.settings).Profile
	return who == "Everybody" or (who == "Friends" and friend())
end

-- Without anything that is nobody's business: no receipts, no gifts, no settings.
function Career.public(userId: number, name: string, profile: Shop.Profile, coins: number, shown: { any }, passes: { [string]: boolean }): { [string]: any }
	local state = Career.state(profile)
	local have, of = Index.count(profile.index)
	return {
		id = userId, name = name, level = state.level, stars = state.stars, rank = Levels.Ranks[state.rank].id, title = Shop.worn(profile, passes).Title,
		stats = Stats.view(profile, Profile.earned(profile, coins)), awards = profile.awards, shown = shown, index = { have = have, of = of },
	}
end

return Career
