--!strict
-- How the number of the thing that was written changes how hard its job is, see Difficulty. 4 and 5 are the usual game. One function,
-- and everything that gets harder reads from it.
local Difficulty = require(script.Parent.Difficulty)

local Toughness = {}

export type Tough = {
	of: number,
	live: number, -- how fast it runs, how far it sees you and how long until it tires
	slips: number?, -- seconds in one pair of arms until it wriggles
	carry: number, -- share of the carrying speed
	more: number, -- this many more of whatever a task counts
	far: boolean, -- task spots lie further from the capsule, with traps around them where the place has traps
	near: boolean, -- and for the easy ones they lie close
}

local LIVE = { 0.85, 0.9, 0.95, 1, 1, 1.09, 1.18, 1.24, 1.3, 1.35 }
local CARRY = { 1, 1, 1, 1, 1, 0.95, 0.9, 0.87, 0.83, 0.8 }

Toughness.Wriggles = 2 -- seconds it wriggles before it jumps down
Toughness.Settles = 1 -- standing still for this long at the end calms it
Toughness.Still = 1.5 -- studs a second that count as standing still
Toughness.Longer = 10 -- seconds of guarding for each one more
-- Their own trick already gets them out of your arms, or nobody carries them at all.
Toughness.Own = { Flops = true, Hot = true, Heat = true, Ball = true, Follow = true, Trust = true, Slow = true, Cross = true, Key = true } :: { [string]: boolean }

function Toughness.at(number: number): Tough
	local of = math.clamp(math.floor(number + 0.5), 1, 10)
	return {
		of = of, live = LIVE[of], carry = CARRY[of],
		slips = if of >= 7 then 13 elseif of >= 6 then 18 else nil,
		more = if of >= 8 then 2 elseif of >= 6 then 1 else 0,
		far = of >= 6, near = of <= 2,
	}
end

function Toughness.of(target: string): Tough
	return Toughness.at(Difficulty.List.Target[target] or 4)
end

export type Arms = { who: any, held: number, calm: number, wriggles: boolean }

function Toughness.arms(): Arms
	return { who = nil, held = 0, calm = 0, wriggles = false }
end

-- One step of the thing in somebody's arms. Returns "Wriggle" when it begins, "Settle" when they calmed it, "Jump" when it gets down.
function Toughness.hold(arms: Arms, tough: Tough, who: any, still: boolean, dt: number): string?
	if arms.who ~= who then
		arms.who, arms.held, arms.calm, arms.wriggles = who, 0, 0, false
	end
	local after = tough.slips
	if who == nil or not after then
		return nil
	end
	arms.held += dt
	if not arms.wriggles then
		if arms.held >= after - 1e-6 then
			arms.wriggles, arms.calm = true, 0
			return "Wriggle"
		end
		return nil
	end
	arms.calm = if still then arms.calm + dt else 0
	if arms.held < after + Toughness.Wriggles - 1e-6 then
		return nil
	end
	local settled = arms.calm >= Toughness.Settles - 1e-6
	arms.held, arms.calm, arms.wriggles = 0, 0, false
	if settled then
		return "Settle"
	end
	arms.who = nil
	return "Jump"
end

return Toughness
