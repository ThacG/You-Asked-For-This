--!strict
-- The game is for all ages. None of these words is printed on a contract, sent on, or used anywhere in the game. A player who types one
-- gets a word from the dice, as with Roblox's own filter. The suite "ages" fails when one of them turns up in our own text or names.
local Ages = {}

Ages.Never = {
	Alcohol = { "alcohol", "beer", "wine", "whisky", "whiskey", "vodka", "rum", "gin", "tequila", "champagne", "cocktail", "liquor", "booze", "drunk", "brewery", "pub", "saloon", "tavern", "hangover" },
	Tobacco = { "tobacco", "cigarette", "cigar", "vape", "vaping", "nicotine", "smoker", "ashtray", "smokebreak" },
	Drugs = { "drug", "weed", "cannabis", "marijuana", "cocaine", "heroin", "meth", "ecstasy", "lsd", "opium", "syringe", "stoner", "dealer", "overdose" },
	Gambling = { "casino", "gambling", "gamble", "gambler", "roulette", "poker", "blackjack", "slotmachine", "lottery", "jackpot", "betting" },
	Adult = { "sex", "sexy", "porn", "nude", "naked", "stripper", "stripclub", "succubus", "incubus", "brothel", "bdsm", "fetish" },
	Cruel = { "suicide", "murder", "murderer", "torture", "gore", "gory", "bloodbath", "bloodsucker", "corpse", "beheading", "massacre", "genocide", "slave", "rape", "rapist", "nazi", "hitler", "terrorist", "terrorism", "isis", "holocaust", "slaughterhouse" },
} :: { [string]: { string } }

local never: { [string]: boolean } = {}
for _, words in Ages.Never do
	for _, word in words do
		never[word], never[word .. "s"], never[word .. "es"] = true, true, true
	end
end

function Ages.fits(word: string): boolean
	return not never[string.lower(word)]
end

return Ages
