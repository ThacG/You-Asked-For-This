--!strict
-- What the graves of the graveyard trade, and what is written on the stones. Lay one thing down, and three seconds later there is another
-- one: a rarity better, or something new of the same rarity. Never worse, because nothing in this game is a bet (docs/ALL_AGES.md). What it
-- costs is the bell, which every hunter hears. Only for things that were found, never for anything that was paid for. The odds are the ones
-- on the sign. Pure rules, OpenActs runs them.
local Items = require(game:GetService("ReplicatedStorage").Common.Items)

local Trades = {}

Trades.Better = 0.5
Trades.Sign = { "ONE TRADE EACH", `{math.round(Trades.Better * 100)}% ONE RARITY BETTER`, "ELSE SOMETHING AS GOOD" }

export type Outcome = "Up" | "Same"
export type Grave = { state: "Open" | "Busy" | "Done", item: number?, rank: number?, kind: string?, owner: any?, due: number? }

-- Nil when the stone takes it, or else what the player reads.
function Trades.refuses(kind: string): string?
	local row = Items.Rows[kind]
	if not row or Items.rank(kind) == 0 or row.alone or string.sub(kind, 1, 4) == "Tool" or string.sub(kind, 1, 6) == "Trophy" then
		return "TradeNo"
	end
	return if row.heavy then "TradeHeavy" else nil
end

function Trades.roll(random: any, rank: number): (number, Outcome)
	if rank < #Items.Rarities and random:NextNumber() < Trades.Better then
		return rank + 1, "Up"
	end
	return rank, "Same"
end

-- Something of exactly this rarity that fits into one hand, and not what was laid down if there is anything else. ready: has it a model?
function Trades.pick(random: any, rank: number, place: string, before: string?, ready: ((string) -> boolean)?): string
	local function find(strict: boolean): { string }
		local list = {}
		for kind, row in Items.Rows do
			local home = Items.Home[kind]
			if Items.rank(kind) == rank and not Trades.refuses(kind) and (home == nil or home == place) and (not strict or (kind ~= before and (not ready or ready(kind)))) then
				table.insert(list, kind)
			end
		end
		table.sort(list)
		return list
	end
	local list = find(true)
	if #list == 0 then
		list = find(false)
	end
	return list[random:NextInteger(1, #list)]
end

function Trades.new(count: number): { Grave }
	local list: { Grave } = {}
	for i = 1, count do
		list[i] = { state = "Open" }
	end
	return list
end

-- The first who lays something down has the grave. Everybody after that is too late, for the whole contract.
function Trades.lay(grave: Grave, item: number, kind: string, owner: any, due: number): boolean
	if grave.state ~= "Open" or Trades.refuses(kind) then
		return false
	end
	grave.state, grave.item, grave.kind, grave.rank, grave.owner, grave.due = "Busy", item, kind, Items.rank(kind), owner, due
	return true
end

-- True once, when the time is up.
function Trades.finish(grave: Grave, clock: number): boolean
	if grave.state ~= "Busy" or clock < (grave.due or 0) then
		return false
	end
	grave.state = "Done"
	return true
end

-- Nobody lies here. It is all office equipment, and things that were said once too often.
Trades.Epitaphs = {
	"HERE LIES THE COFFEE MACHINE. 9 TO 5.", "OUT OF OFFICE. FOR EVER.", "THE LAST STAPLER. IT WAS A GOOD ONE.", "THIS COULD HAVE BEEN AN EMAIL.",
	"MY LUNCH. YOU KNOW WHO YOU ARE.", "THE PRINTER. PC LOAD LETTER.", "CASUAL FRIDAY. GONE TOO SOON.", "REST IN PAPERS.",
	"THE GOOD CHAIR. IT SQUEAKED WITH PRIDE.", "HERE LIES MY MOTIVATION. MONDAY.", "THE OFFICE PLANT. IT WAS NOBODY'S TURN.", "FREE WI-FI. 2009 TO 2010.",
	"THE THIRD MEETING. IT HAD NO END.", "A PEN THAT WORKED.", "THE LIFT. IT IS TAKING A BREAK.", "THE COPY MACHINE. IT JAMMED ONCE TOO OFTEN.",
	"BEST BEFORE: YESTERDAY.", "THE SPREADSHEET. FINAL. FINAL 2. FINAL 3.", "THE BISCUIT TIN. ALWAYS EMPTY.", "ON HOLD. YOUR CALL IS IMPORTANT TO US.",
}
Trades.Stones = { GraveRound = true, GraveBroken = true, GraveLeaning = true, GraveDouble = true, GraveObelisk = true } :: { [string]: boolean }

return Trades
