--!strict
-- The words of the shop, the boards and the invitations, for every answer the server can give.
local OfficeText = {}

OfficeText.Sections = { Gear = "GEAR", Supplies = "SUPPLIES", Capsule = "CAPSULE", Style = "STYLE", Office = "OFFICE", Passes = "GAME PASSES" }
OfficeText.Soon = "COMING SOON"
OfficeText.Boards = { Depth = "DEEPEST DEPTH", Money = "MOST MONEY", Contracts = "MOST CONTRACTS", Find = "MOST EXPENSIVE FIND", Daily = "CONTRACT OF THE DAY", DailyBefore = "YESTERDAY'S CONTRACT", Before = "YESTERDAY" }
OfficeText.Circles = { Global = "EVERYBODY", Friends = "FRIENDS" }
OfficeText.Stats = { depth = "Deepest depth", contracts = "Contracts", objectives = "Objectives", bestRun = "Best run", bestFind = "Best find", runs = "Runs", wins = "Safe returns" }

-- Why something did not work. In the order of docs/plans/LOBBY_SYSTEM.md.
OfficeText.Reasons = {
	Money = "Not enough money yet.",
	Owned = "You have all of it already.",
	Full = "Your shelf is full of these.",
	Locked = "Not yet. A record is missing.",
	Soon = "Coming soon.",
	Level = "Not yet. Your level has to be higher.",
	Quest = "Not yet. Its quest comes first.",
	PassOnly = "Comes with a game pass.",
	Earned = "Not for sale. This one has to be earned.",
	Private = "They keep their numbers to themselves.",
	Gone = "They have left the building.",
	Stamped = "Today is stamped already. See you around!",
	Opened = "This parcel is open already.",
	TooSoon = "This parcel is still being packed.",
	NoStand = "There is no such stand in your office yet.",
	NoPage = "This page is missing.",
	Changed = "The shelf has changed. Have another look.",
	NotYours = "That is not yours yet.",
	NoSuchItem = "The shop does not know this.",
	Busy = "One moment, please.",
	Failed = "The register is stuck. Nothing was taken. Please try again.",
	Has = "You have this pass already.",
	Empty = "Nobody is on this list yet.",
	GiftSelf = "That is you. Gifts are for somebody else.",
	GiftHas = "They have this pass already.",
	GiftNobody = "Nobody works here under that name.",
	GiftAsk = "Roblox did not answer. Nothing was charged. Please try again.",
	GiftBusy = "Somebody is giving them this right now.",
	GiftWait = "Your last gift may still be on its way. Please try again in five minutes.",
	GiftMaybe = "Roblox did not answer. Your gift may still arrive, so please wait a minute.",
	GiftShut = "This gift is not for sale yet.",
	GiftName = "Type a username or a user ID.",
	NoOffice = "Every office is taken. You get the next free one.",
	NoneThere = "They have no office here right now.",
	Closed = "The offices are closed today.",
	Seated = "Stand up first. Jump!",
	Aboard = "Not now. Your capsule is waiting.",
	NoCharacter = "You need both feet on the ground first.",
	TooFar = "Come a little closer.",
	Taken = "Somebody sits there already.",
	LikeSelf = "That is your own office. We like it too.",
	Liked = "You liked this one today. Come back tomorrow!",
} :: { [string]: string }

-- To the host, about somebody they asked. %s is the guest.
OfficeText.Asked = {
	Open = "%s is thinking about it.",
	Joined = "%s is on the way!",
	Declined = "%s has other plans right now.",
	Expired = "%s did not answer.",
	Gone = "%s left before answering.",
	Off = "%s takes no invites at the moment.",
	FriendsOnly = "%s only takes invites from friends.",
	Cooling = "%s said no a moment ago. Give them a minute.",
	Aboard = "%s is in a crew already.",
	TooMany = "%s has a full mailbox.",
	Full = "Every seat is taken.",
	CheckFailed = "The friend list is out to lunch. Please try again.",
	NotNow = "Invites go out while the capsule is waiting.",
} :: { [string]: string }

-- To the guest, when a card goes away. %s is the host.
OfficeText.Closed = {
	Expired = "The invite from %s ran out.",
	Gone = "The crew of %s is gone.",
	Full = "Too late, the capsule of %s is full.",
	Aboard = "",
	Joined = "",
	Declined = "",
	NoCharacter = "You need both feet on the ground first.",
} :: { [string]: string }

OfficeText.Ask = { title = "YOU ARE INVITED", line = "%s saved you a seat on %r.", yes = "JOIN", no = "NOT NOW" }

-- The names on the buttons around the edges of the lobby.
OfficeText.Hud = { Shop = "SHOP", Stuff = "INVENTORY", Index = "INDEX", File = "PROFILE", Clock = "TIME CLOCK", Daily = "DAILY", Invite = "INVITE", Ready = "READY!" } :: { [string]: string }

-- The time clock: a stamp a day, and parcels for the time played today.
OfficeText.Clock = {
	Title = "TIME CLOCK",
	Day = "DAY %d",
	Punch = "PUNCH IN",
	Done = "SEE YOU TOMORROW",
	Again = "NEW DAY IN %s",
	Heading = "OVERTIME",
	Today = "TODAY %s",
	Minutes = "%d MIN",
	Open = "OPEN",
	Next = "NEXT PARCEL IN %s",
	All = "That was every parcel for today. Thank you!",
	Ready = "A parcel is waiting for you.",
	Punched = "Stamped! %s",
	Opened = "Inside: %s",
	Loading = "Looking for your card...",
}

-- The contract of the day.
OfficeText.Daily = {
	Title = "CONTRACT OF THE DAY",
	Everybody = "The same one for everybody. Try as often as you like.",
	Rows = { Place = "PLACE", Monster = "MONSTER", Task = "JOB", Twist = "PROBLEM" },
	Reward = "TODAY'S FIRST TRY",
	Done = "DONE FOR TODAY",
	Streak = "DAYS IN A ROW",
	Best = "YOUR BEST TODAY",
	Tries = "TRIES",
	Left = "NEW ONE IN %s",
	Play = "PLAY IT",
	Walk = "Step on any capsule and choose DAILY.",
}

-- The memo after a run, with everything that is new.
OfficeText.Memo = {
	Title = "WHILE YOU WERE OUT",
	To = "TO:",
	Level = "LEVEL",
	Up = "LEVEL UP!",
	Promoted = "PROMOTED!",
	From = "from level %d",
	New = "NEW FOR YOU: %d",
	Nothing = "Quiet day.\nThe plant is fine.",
	Point = "Point at one to see what it is.", Tap = "Tap one to see what it is.",
	Entry = "New in your index: %s",
	Quest = "Quest done! The shop now sells you: %s",
	Daily = "Contract of the day! Days in a row: %d",
	More = "The rest is in your index and in the shop.",
	Fine = "NICE!",
}

-- The hall with the sixteen offices. Nothing is said about the end of the hall.
OfficeText.Hall = {
	Door = "THE OFFICES", Open = "OPEN", Line = "please knock. or do not.", -- on the sign in the drawer
	Enter = "My office", EnterAt = "Office hall",
	Exit = "Leave", ExitAt = "Back to the desk",
	Like = "Like it", LikeAt = "%s's office", LikeEmpty = "Empty office",
	Sit = "Sit down", SitAt = "Office chair",
	Call = "Call the lift", Up = "Go up", Down = "Go down", Lift = "Lift",
	Home = "MY OFFICE", Back = "TO THE PLAZA",
	Number = "OFFICE %d",
	Empty = "VACANT",
	Level = "LEVEL %d",
	Likes = "%d LIKES", LikesOne = "1 LIKE", LikesNone = "NO LIKES YET",
	Moved = "Office %d is yours now!",
	Thanks = "%s's office has one more like now.",
	Got = "%s likes your office!",
}

-- Everything one owns, and selling it at the buyer.
OfficeText.Stuff = {
	Title = "MY LOOT",
	SellTitle = "SELL STUFF",
	Things = "THINGS",
	Search = "mug, epic, golden",
	Orders = { Price = "PRICE", Rarity = "RARITY", New = "NEW", Name = "A-Z" },
	Empty = "Nothing in here yet.\nBring something home!",
	None = "Nothing like that\nin this box.",
	Loading = "Looking through the box...",
	Lock = "LOCK",
	Unlock = "UNLOCK",
	Show = "SHOW IN OFFICE",
	Hide = "TAKE IT DOWN",
	Office = "MY OFFICE",
	Locked = "Locked. Unlock it in MY LOOT first.",
	Shown = "It stands in your office. Take it down first.",
	Common = "ALL COMMON",
	All = "ALL",
	Clear = "NONE",
	Sell = "SELL",
	Busy = "COUNTING...",
	Pick = "Pick what goes.",
	Sold = "%d sold for %s. The raccoon is happy.",
	NoStand = "All %d stands of your office are taken.",
	Up = "It stands in your office now.",
	Down = "Back in the box.",
	Failed = "That did not work. Nothing is lost. Please try again.",
	Old = "Something old",
}

-- The two other pages of the inventory: what was bought, and the abilities.
OfficeText.Kit = {
	Items = "MY ITEMS", Skills = "ABILITIES", Things = "THINGS", Along = "COMES ALONG ON THE NEXT RUN", Slot = "SLOT %d", Empty = "EMPTY", Level = "LEVEL %d",
	Quest = "QUEST", QuestFirst = "QUEST FIRST", OrQuest = "Or: %s",
	Filters = { All = "ALL", Supplies = "FOR RUNS", Gear = "GEAR", Looks = "LOOKS" },
	Grade = "GRADE %d", Again = "Full again in every contract.", Never = "Once in a run. Then it is gone until the next run.", Uses = "%d IN EACH CONTRACT", Once = "ONLY ONCE IN A RUN", Wait = "READY AFTER %d SECONDS",
	None = "Nothing like that yet.\nThe staff shop has plenty.", Shop = "TO THE SHOP", Have = "YOU HAVE %d", OneEach = "One is used up each run.", Works = "ALWAYS ON", Out = "ALL USED UP",
	Put = "TAKE ALONG", Away = "LEAVE AT HOME", Wear = "USE IT", Off = "TAKE OFF", Into = "INTO SLOT %d",
	NoSkills = "No abilities yet.\nThe staff shop sells the first one from level 3.", SkillText = "Abilities get a slot of their own. They never take one from your loot or your items.",
	Full = "Both slots are taken. Press the slot it should go into.",
}

-- The index. Count: what is counted on the right page, by the letter of an entry in Index.
OfficeText.Index = {
	Title = "INDEX",
	Unknown = "???",
	Rarity = "RARITY",
	Kind = "KIND",
	Price = "PRICE",
	Best = "BEST",
	Worth = "VALUE",
	Chance = "CHANCE",
	Prize = "PRIZE",
	Wish = "It has a wish. Nobody has found it out yet.",
	Count = { I = "FOUND", T = "FOUND", M = "FOUND", B = "MET", C = "DONE", O = "DONE", P = "SURVIVED", X = "PLAYED", F = "SEEN", G = "USED" },
	How = {
		I = "Bring it home to find out.", T = "Bring it home to find out.", M = "Bring home something odd like this.", B = "Meet it on a contract.",
		C = "Finish a contract about it.", O = "Do a contract with it.", P = "Survive a contract with it.", X = "Play a problem where it works differently.", F = "Look closer out there.",
		G = "Get one, then use it out there.",
	},
	Sales = "FULL PAGE\n%s SALES",
	Full = "PAGE FULL!\n%s SALES",
	Bonus = "YOUR BONUS: %s",
	NoBonus = "Fill a page for a better price on everything.",
	Loading = "Turning the page...",
	Maps = "Maps",
	Visited = "VISITED",
	Things = "ITEMS",
	Favourite = "FAVOURITE",
	Elsewhere = "Work somewhere new to open its card.",
	Everywhere = "You have been everywhere. Twice, says your shoe.",
}

-- The staff file: the numbers of one player.
OfficeText.File = {
	Title = "STAFF FILE",
	Read = "Staff file", -- on the prompt beside a colleague
	Visit = "VISIT",
	Numbers = "NUMBERS",
	Awards = "AWARDS",
	NoAwards = "No awards yet.\nEvery run brings one.",
	Private = "This file is locked away.",
	Loading = "Opening the drawer...",
	Level = "LEVEL",
	None = "None yet",
	Star = "GOLDEN STARS",
}

-- Giving a game pass to somebody. The reasons why something did not work are in Reasons.
OfficeText.Gift = {
	Title = "WHO IS IT FOR?",
	Box = "Username or user ID",
	Find = "FIND",
	Finding = "Looking through the files...",
	Loading = "Looking around the office...",
	Alone = "It is just you in here right now. Type a name in the box up there!",
	Here = "IN THIS SERVER",
	Again = "TRY AGAIN",
	Has = "HAS IT",
	Nobody = "NOBODY YET",
	Pick = "Choose somebody.",
	Already = "They have this pass already.",
	Ready = "They get it right away.",
	Paid = "Already paid. Just send it!",
	Give = "GIVE",
	Send = "SEND",
	Sending = "SENDING...",
	SendingLine = "Tying the bow...",
	Window = "ONE MOMENT",
	WindowLine = "Roblox is asking you now.",
	WayLine = "Thank you! Paid and on its way.",
	Sent = "SENT!",
	SentLine = "They have it now. Kind of you!",
	Another = "GIVE ANOTHER",
	Kept = "They have it already. Your gift is kept. Send it to somebody else!",
	Ok = "OK",
	CardFrom = "A gift from",
	CardYours = "All yours now!",
	CardSent = "Your gift is with",
	CardSentLine = "Kind of you!",
	CardKept = "Not sent yet",
	CardKeptName = "KEPT FOR YOU",
	CardKeptLine = "Send it in the shop.",
	Somebody = "Somebody kind",
}

return OfficeText
