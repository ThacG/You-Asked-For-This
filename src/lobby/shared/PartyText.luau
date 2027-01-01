--!strict
-- Every word of the capsule party UI and the capsule signs.
local PartyText = {
	Mode = "MODE",
	Chapter = "CHAPTER %d", Going = "GO ON", Loading = "LOOKING...",
	Title = "CREW UP!",
	CrewSize = "Dear Boss, how many of us are going?",
	WhoCanJoin = "Who may join?",
	Create = "CREATE PARTY  »",
	Daily = "CONTRACT OF THE DAY", -- the note on the side of the form
	DailyChip = "DAILY",
	Back = "Leave",
	Leave = "LEAVE",
	Start = "START NOW",
	Host = "HOST",
	You = "YOU",
	EmptySeat = "Empty seat",
	Invite = { seat = "Invite", title = "INVITE", send = "INVITE", sent = "INVITED", none = "Nobody else is free right now." },
	GuestHint = "The host can start early.",
	Access = {
		Public = { title = "PUBLIC", line = "Anybody can walk in" },
		Friends = { title = "FRIENDS ONLY", line = "Only your friends can walk in" },
		Private = { title = "PRIVATE", line = "Only people you invite" },
	},
	-- shown above the clock, and instead of it once the doors move
	Phase = {
		Filling = { title = "LEAVES IN", line = "" },
		Sealing = { title = "DOORS", line = "SHUT" },
		Launching = { title = "OFF", line = "WE GO" },
	},
	HoldOn = "Please hold on. Then hold on more.",
	-- after a disconnect, while the old run is still going
	Return = { title = "YOUR CREW IS STILL OUT THERE", line = "%s kept your seat warm. Mostly.", rejoin = "REJOIN", stay = "STAY", small = "RUN STILL ON" },
	-- the raccoon on the plaza that pays for what crews bring home
	Buyer = {
		crate = "BROUGHT HOME", receipt = "RACCOON & SONS", total = "TOTAL", sell = "SELL", busy = "COUNTING...", all = "MARK ALL", none = "UNMARK ALL",
		more = "and %d more kinds", purse = "Yours: %s", hint = "Tap what you want to sell.", pick = "Nothing marked yet", empty = "Nothing here. Go and bring something!",
		sold = "%d sold for %s. A pleasure, as always.", failed = "The register is stuck. Please try again.",
	},
}

export type Tone = "Refused" | "Info"
type Notice = { title: string, line: string, tone: Tone }

-- %s is the host's name, or the amount of money. %r is the capsule's name.
PartyText.Notices = {
	Full = { title = "FULL UP", line = "Every seat is taken. Breathing in will not help.", tone = "Refused" },
	Friends = { title = "FRIENDS ONLY", line = "%s has a list. You are not on it yet.", tone = "Refused" },
	Private = { title = "INVITE ONLY", line = "Ask %s nicely. Snacks help.", tone = "Refused" },
	Invited = { title = "YOU ARE INVITED", line = "%s saved you a seat on %r. Walk up to its pad.", tone = "Info" },
	Leaving = { title = "ALREADY LEAVING", line = "The door is shut. Please wave politely.", tone = "Refused" },
	CheckFailed = { title = "LIST NOT FOUND", line = "The friend list is out to lunch. Trying again.", tone = "Refused" },
	Setup = { title = "HOLD ON", line = "%s is still filling in the form.", tone = "Info" },
	AllBusy = { title = "ALL CAPSULES BUSY", line = "Every capsule has a crew right now. Try again in a moment.", tone = "Refused" },
	Expired = { title = "FORM EXPIRED", line = "Paperwork waits for no one. Walk up to the pad to try again.", tone = "Info" },
	TripMissing = { title = "TEST LAUNCH DONE", line = "The trip to the job is not built yet.", tone = "Info" },
	TripFailed = { title = "ENGINE TROUBLE", line = "The capsule would not leave. Nothing was lost. Try again.", tone = "Refused" },
	Goods = { title = "HOME SAFE", line = "%s things of yours wait at the buyer on the plaza.", tone = "Info" },
	RunOver = { title = "RUN OVER", line = "Everybody has left that run, so there is no way back in.", tone = "Info" },
	PaidLate = { title = "BACK PAY", line = "$%s from your last run is in the bank.", tone = "Info" },
} :: { [string]: Notice }

function PartyText.clock(seconds: number): string
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

return PartyText
