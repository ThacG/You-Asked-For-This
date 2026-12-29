--!strict
-- Head office's paper desk: turns what the crew wrote into a job that exists. Pure rules, the caller brings the modules.
-- A word the game knows is printed and delivered. One it does not know is printed too, and replaced. A missing one is picked by the dice.
local Desk = {}

export type Word = { word: string, id: string?, by: string? } -- as checked by the server. No id: nothing real goes by that name.
export type Line = { blank: string, word: string?, by: string?, id: string, swap: boolean? } -- blank "Office": a problem head office added

function Desk.new(Contract: any, Config: any, Blanks: any): any
	return {
		share = Blanks.deal,
		compose = function(seed: number, depth: number, crew: number, words: { [string]: Word }): any
			local random = Random.new(seed * 31 + depth)
			local lines: { Line }, real = {}, {}
			for _, blank in Blanks.Order do
				local wrote = words[blank]
				local word, id = Blanks.dice(blank, random)
				real[blank] = if wrote and wrote.id then wrote.id else id
				table.insert(lines, {
					blank = blank, id = real[blank], word = string.upper(if wrote then wrote.word else word),
					by = if wrote then wrote.by else nil, swap = if wrote and not wrote.id then true else nil,
				})
			end
			local sheet = Contract.sheet(Config, seed, depth, crew, { target = real.Target, location = real.Place, twist = real.Twist })
			for i = 2, #sheet.twists do
				table.insert(lines, { blank = "Office", id = sheet.twists[i] })
			end
			sheet.lines = lines
			return sheet
		end,
	}
end

-- Checks one form. known: words the game has. new: the others, which have to go through Roblox's text filter before anyone sees them.
function Desk.read(Blanks: any, asks: { [string]: any }, id: any, raw: any): ({ [string]: Word }, { { blank: string, word: string } })
	local known, new = {}, {}
	if type(raw) ~= "table" then
		return known, new
	end
	for _, blank in Blanks.Order do
		if asks[blank] == id then
			local word = Blanks.clean(raw[blank])
			local thing, ours = Blanks.match(blank, word)
			if word ~= "" and thing then
				known[blank] = { word = ours, id = thing } -- in our spelling, so it is never text a player made up
			elseif word ~= "" then
				table.insert(new, { blank = blank, word = word })
			end
		end
	end
	return known, new
end

return Desk
