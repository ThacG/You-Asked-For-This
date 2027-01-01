--!strict
local Modes = {}
export type Mode = {
	id: string, name: string, line: string, from: number, to: number, unfinished: boolean?,
	form: boolean, small: boolean, longest: number?, deeper: boolean, pay: { number }?,
	board: number?, ballot: number?, reveal: number?, travel: number?,
}

Modes.Endless = { id = "Endless", name = "Endless", line = "Write a contract and keep going.", from = 1, to = 4,
	form = true, small = false, deeper = true } :: Mode
Modes.Quick = { id = "Quick", name = "Quick shift", line = "Vote for one short contract.", from = 1, to = 4,
	form = false, small = true, longest = 360, deeper = false, pay = { 1, 2, 3 },
	board = 6, ballot = 10, reveal = 2, travel = 3 } :: Mode
Modes.List = { Modes.Endless, Modes.Quick,
	{ id = "Monster", name = "Monster shift", line = "Take turns as the monster.", from = 2, to = 4,
		form = false, small = false, deeper = false, unfinished = true },
	{ id = "Story", name = "Story", line = "Play one chapter after the other.", from = 1, to = 4, -- only where there are chapters, see common/server/Chapters
		form = false, small = false, deeper = false, unfinished = true },
} :: { Mode }

function Modes.find(id: any, studio: boolean?): Mode?
	for _, mode in Modes.List do
		if (id == mode.id or (id == nil and mode == Modes.Endless)) and (studio or not mode.unfinished) then
			return mode
		end
	end
	return nil
end

return Modes
