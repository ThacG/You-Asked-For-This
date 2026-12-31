--!strict
-- The lift of the hotel. There are several doors and one cabin. Whoever presses inside rides along, and it never goes where they pressed.
-- Rules only: who stands where comes in as answers, what happened goes out as a list of events. The server runs it, the clients draw it.
local Lift = {}

Lift.Shut = 1.4 -- seconds the gate takes to close, and people can still jump in
Lift.Ride, Lift.Heavy = 5, 8 -- how long a ride takes, and with the target or something heavy in it
Lift.Rest = 10 -- after a ride the gate stands open and the button does nothing
Lift.Patience = 4 -- so long somebody can hold the gate open. Then it closes and pushes them in or out
Lift.Loud = 60 -- how far its bell is heard
Lift.Dizzy = 3 -- seconds a hunter that rode along sees stars
Lift.Extra = 25 -- how long it stays on the floor that is not on the dial
Lift.Reach = 4.6 -- half of the cabin, from its middle

export type Mode = "Open" | "Shutting" | "Riding"
export type Rules = {
	doors: number, at: number, goal: number, mode: Mode, clock: number, left: number, rests: number, held: number, trips: number,
	extra: boolean, random: Random,
}
-- Shut: the gate begins to close. Gone: it moves, everybody inside comes along. Bell and Here: it arrived at a door. Extra: at the secret floor.
export type Event = { kind: "Shut" | "Gone" | "Bell" | "Here" | "Extra", door: number }

-- extra: there is a floor that is not on the dial, and one ride ends there. Door 0 is that floor.
function Lift.new(doors: number, seed: number, extra: boolean?): Rules
	return {
		doors = doors, at = 1, goal = 1, mode = "Open", clock = 0, left = 0, rests = 0, held = 0, trips = 0,
		extra = extra == true and doors > 1, random = Random.new(seed),
	}
end

-- Where a ride from here may end: anywhere but here.
function Lift.choose(rules: Rules): number
	if rules.at == 0 then
		return rules.random:NextInteger(1, rules.doors)
	elseif rules.extra and rules.trips >= 1 and (rules.trips >= 3 or rules.random:NextNumber() < 0.5) then -- never the first ride, at the latest the fourth
		return 0
	end
	local goal = rules.random:NextInteger(1, rules.doors - 1)
	return if goal >= rules.at then goal + 1 else goal
end

-- Somebody presses. door: where they stand, inside: in the cabin and not in front of it.
function Lift.press(rules: Rules, door: number, inside: boolean): (boolean, string?)
	if rules.mode ~= "Open" then
		return false, "LiftMoves"
	elseif rules.rests > 0 then
		return false, "LiftRests"
	elseif inside then
		if door ~= rules.at then
			return false, nil
		end
		rules.goal = Lift.choose(rules)
	elseif door == rules.at or door < 1 or door > rules.doors then
		return false, if door == rules.at then "LiftHere" else nil
	else
		rules.goal = door -- called from outside it does come. It has manners
	end
	rules.mode, rules.left, rules.held = "Shutting", Lift.Shut, 0
	return true, if inside then "LiftGoes" else "LiftComes"
end

-- blocked: somebody stands in the gate. heavy: the target or something heavy is in the cabin.
function Lift.step(rules: Rules, dt: number, blocked: boolean, heavy: boolean): { Event }
	local events: { Event } = {}
	rules.clock += dt
	if rules.mode == "Open" then
		rules.rests = math.max(0, rules.rests - dt)
		if rules.at == 0 and rules.rests == 0 then -- it does not wait up there for ever
			rules.goal = Lift.choose(rules)
			rules.mode, rules.left, rules.held = "Shutting", Lift.Shut, Lift.Patience
			table.insert(events, { kind = "Shut", door = 0 } :: Event)
		end
	elseif rules.mode == "Shutting" then
		if blocked and rules.held < Lift.Patience then
			rules.held += dt
			rules.left = Lift.Shut
			return events
		end
		if rules.left == Lift.Shut then
			table.insert(events, { kind = "Shut", door = rules.at } :: Event)
		end
		rules.left -= dt
		if rules.left <= 0 then
			rules.mode, rules.left = "Riding", if heavy then Lift.Heavy else Lift.Ride
			table.insert(events, { kind = "Gone", door = rules.goal } :: Event)
		end
	else
		rules.left -= dt
		if rules.left <= 0 then
			rules.mode, rules.at, rules.trips = "Open", rules.goal, rules.trips + 1
			if rules.at == 0 then
				rules.extra, rules.rests = false, Lift.Extra
				table.insert(events, { kind = "Extra", door = 0 } :: Event)
			else
				rules.rests = Lift.Rest
				table.insert(events, { kind = "Bell", door = rules.at } :: Event)
				table.insert(events, { kind = "Here", door = rules.at } :: Event)
			end
		end
	end
	return events
end

-- Is somebody in the cabin? x and z from its middle, the gate towards +Z.
function Lift.inside(x: number, z: number): boolean
	return math.abs(x) < Lift.Reach and math.abs(z) < Lift.Reach
end

-- And in the gate itself?
function Lift.gate(x: number, z: number): boolean
	return math.abs(x) < 4 and z >= Lift.Reach and z < Lift.Reach + 2.6
end

return Lift
