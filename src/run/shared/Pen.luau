--!strict
-- The red pen: one in every contract. Whoever holds it crosses out a line of the running contract and writes another word, and then it is
-- empty. Pure rules, shared by the server, which decides, and the paper on the screen. What a new word does to the contract is in Rewrite.
local Pen = {}

Pen.Name = "Pen" -- its row in Tools
Pen.Kind = "ToolPen" -- what it is called in a pocket
Pen.Seconds = 20 -- to choose a line and write
Pen.Grace = 0.6 -- the last press may still be on its way
Pen.Arrives = 10 -- seconds until the new monster is there
Pen.Waits = 8 -- and so much longer when nowhere is far enough from everybody
Pen.Far = 60 -- studs from everybody
Pen.Starts = 5 -- seconds until the new problem starts
Pen.Last = 60 -- nothing is rewritten in the last seconds of a contract
Pen.Longer = 4 -- and so much longer when it is stamped
Pen.Shown = 7 -- how long everybody sees the corrected contract
Pen.Lines = { "Target", "Place", "Monster", "Twist" }
Pen.Titles = { Target = "THING", Place = "PLACE", Monster = "MONSTER", Twist = "PROBLEM" } :: { [string]: string }

-- What the server knows about the contract when somebody wants to write.
export type Facts = { left: number, leaving: boolean?, daily: boolean?, extra: boolean?, quick: boolean?, plain: boolean? }

-- May this contract be written on at all? Nil means yes, otherwise it is the name of a notice.
function Pen.closed(facts: Facts): string?
	if facts.daily then
		return "PenDaily"
	elseif facts.extra or facts.quick or facts.plain then
		return "PenNot"
	elseif facts.leaving or facts.left < Pen.Last then
		return "PenLate"
	end
	return nil
end

-- And this line? where: as ContractService.Target says it. locked: it sits behind a lock.
function Pen.refuses(blank: any, where: string?, locked: boolean?): string?
	if blank == "Place" then
		return "PenRent"
	elseif blank == "Target" and where == "Carried" then
		return "PenCarried"
	elseif blank == "Target" and where == "Aboard" then
		return "PenAboard"
	elseif (blank == "Monster" or blank == "Twist") and where == "Aboard" then -- the work is done, so nobody is paid more for what never meets them
		return "PenDone"
	elseif blank == "Target" and locked then
		return "PenLocked"
	elseif not table.find(Pen.Lines, blank) then
		return "PenNot"
	end
	return nil
end

return Pen
