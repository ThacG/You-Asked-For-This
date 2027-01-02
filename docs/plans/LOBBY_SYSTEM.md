# Lobby system

Levels, index, stash, profiles and the contract of the day have [their own page](PROGRESSION.md). Shop, gamepasses, leaderboards, invites, settings and the saved profile. This page is the interface between the rules (server, shared data) and whoever draws the screens or reads an effect.

**Status:** rules, screens and the link to the run are built and tried in Studio with one player. Real purchases, gifts and invitations need the published game.

| What | Where |
| --- | --- |
| Goods, prices, perk limits | `ReplicatedStorage.Common.Shop` |
| Gamepasses | `ReplicatedStorage.Common.Passes` |
| Settings and graphics levels | `ReplicatedStorage.Common.Settings` |
| Words for every refusal and notice | `ReplicatedStorage.Lobby.OfficeText` |
| Saved profile, live attributes, passes, boards, end of a run | `ServerScriptService.Common`: `Profile`, `Perks`, `PassDesk`, `Boards`, `Ending` |
| Lobby remotes | `src/lobby/server/Services`: `ShopService`, `BoardService`, `RoomService` (invites) |
| Rules of invites | `src/lobby/server/Invites.luau` |

## What a screen needs

Everything lives in `ReplicatedStorage.Office` (a Folder the server makes, so use WaitForChild), and the invites in `ReplicatedStorage.RoomState.Invite`.

| Object | Kind | Place | For |
| --- | --- | --- | --- |
| `Office.Shop` | RemoteFunction | Lobby | Buying, wearing, packing, gamepasses |
| `Office.Boards` | RemoteFunction | Lobby | Leaderboards |
| `Office.Settings` | RemoteEvent, client to server | Both | One changed setting |
| `Office.News` | RemoteEvent, server to client | Both | Fresh profile, bought pass, used supply |
| `RoomState.Invite` | RemoteEvent, both ways | Lobby | Invitations |

A RemoteFunction always answers with a table. `ok` says whether it worked, `reason` why not. Wrap the call in pcall anyway. Every reason has its words in `OfficeText.Reasons[reason]`.

### The profile

What `Office.Shop` returns and `Office.News` sends:

```lua
type View = {
	cash: number,                       -- money that can be spent
	earned: number,                     -- all money ever earned
	owned: { [string]: number },        -- item ID -> level (1 for looks)
	supplies: { [string]: number },     -- supply ID -> how many at home
	kit: { [string]: string },          -- item slot "1" or "2" -> supply or active item that comes along on the next run. An older `bag` is turned into it once
	skills: { [string]: string },       -- ability slot -> ability. There are none yet
	equipped: { [string]: string },     -- slot -> item ID, only what is really worn
	passes: { [string]: boolean },      -- pass ID (our name) -> has it now
	credits: { [string]: number },      -- pass number as text -> paid gifts that could not be delivered and may go to somebody else for free
	stats: { depth: number, contracts: number, objectives: number, bestRun: number, runs: number, wins: number },
}
```

### Office.Shop

| Call | Answer |
| --- | --- |
| `InvokeServer("Open")` | `{ ok = true, view = View }` |
| `InvokeServer("Buy", itemId, have)` | `{ ok, reason?, view }` |
| `InvokeServer("Wear", slot, itemId or false)` | `{ ok, reason?, view }`. `false` takes it off. |
| `InvokeServer("Item", slot 1 or 2, id or false)` | `{ ok, reason?, view }`. A supply or an active item |
| `InvokeServer("Skill", slot 1 or 2, abilityId or false)` | `{ ok, reason?, view }`. Slot 2 from level 20 |
| `InvokeServer("Pass", passId)` | `{ ok, reason? }`. The server opens Roblox's own purchase window. The result comes as News. |
| `InvokeServer("GiftList")` | `{ ok, reason?, view, people }`. Everybody else in this server, each `{ id, name, display, has }` |
| `InvokeServer("GiftFind", text)` | `{ ok, reason?, view, person }`. A user name or a user ID, also of somebody who is not in the game. At most 6 a minute. |
| `InvokeServer("Gift", passNumber, userId)` | `{ ok, reason?, view }`. Uses a credit if there is one, otherwise opens Roblox's purchase window. At most 10 a minute. |

`have` is what the screen shows before the press: the level or count, `view.owned[id] or 0` for gear and looks, `view.supplies[id] or 0` for supplies. If it no longer fits, the answer is `Changed` with a fresh view, so a double press buys once. After a refusal simply draw the new view.

Reasons: `Money`, `Owned` (highest level), `Full` (9 of a supply), `Level` (see `Shop.from(item, have)`), `Locked` (a record is missing, see `item.needs`), `Soon` (not for sale yet), `PassOnly`, `Changed`, `NotYours`, `NoSuchItem`, `Busy` (the last request still runs, or too many), `Failed` (Roblox did not answer, nothing was taken), `Has` (pass is owned already). For gifts: `GiftSelf`, `GiftHas`, `GiftNobody`, `GiftName` (nothing usable typed), `GiftAsk` (Roblox did not answer, so nothing was charged), `GiftBusy` (somebody is giving them this pass right now), `GiftShut` (not for sale yet), `GiftWait` (the last gift of this pass was for somebody else and is less than 5 minutes old, its receipt may still come), `GiftMaybe` (a credit was sent but Roblox gave no answer, it may still arrive).

Useful for drawing, all pure: `Shop.List`, `Shop.Sections` (`Shop.Tabs` says which of them share the page of another: items and abilities stand on the page of the gear), `Shop.get(id)`, `Shop.Waiting[id]` (draw as COMING SOON), and with the view `Shop.next(view, id)` for the price of the next level (nil when finished) and `Shop.refuse(view, view.cash, id, have)` for the reason a button is grey.

```lua
type Item = {
	id: string, section: string, name: string, text: string,
	price: { number },            -- one number per level
	levels: { string }?,          -- "+10% sprint", one per level
	crew: boolean?,               -- helps the whole crew
	slot: string?,                -- looks: one of Shop.Slots, such as Title, Trail, Steps, Cheer or Glow
	color: string?, color2: string?, -- hex, color can be "Rainbow"
	words: string?,               -- what a title says
	level: number?, better: { number }?, -- the level it asks for, and the one for each improvement
	needs: { stat: string, at: number }?, -- show as "depth 5"
	pass: string?,                -- comes with this gamepass, never sold for money
}
```

The gamepasses belong in their own tab. Draw `Passes.List` (`name`, `text`, `robux`, `number`). `number == 0` means COMING SOON. Otherwise ask `MarketplaceService:GetProductInfo(number, Enum.InfoType.GamePass)` on the client for the real price, because Roblox may give each player their own. The icon is `IconImageAssetId` from the same answer.

Money can also be read at `player.leaderstats.Cash.Value`. It is what can be spent.

### Office.News

| Event | Payload |
| --- | --- |
| `"View"` | `View`. After a sale at the buyer, a finished run, a bought pass. |
| `"Pass"` | pass ID. Bought or trial started: celebrate. |
| `"Used"` | supply ID. In a run: the biscuit was eaten, the wake-up call rang. |
| `"Gift"` | `{ pass, from }`, to the receiver. The lobby shows the card. Away or in a run, it waits for the next lobby visit. |
| `"Gifted"` | `{ pass, to }`, to the giver: it arrived. |
| `"GiftKept"` | `{ pass }`, to the giver: paid, but not deliverable. It is a credit now. |

### Gifts

Roblox cannot sell a pass to somebody else, so every pass has a developer product at the same price (`gift` in `Passes.luau`). `GiftDesk` keeps the promise that no paid gift is lost and none counts twice:

1. The choice is saved with the buyer **before** the purchase window opens.
2. The receipt claims it by its `PurchaseId`, puts the pass into the receiver's profile and only then tells Roblox that it is done. A receipt that comes twice changes nothing.
3. If the receiver got the pass in the meantime, the gift becomes a credit for somebody else.

Whether somebody has a pass is asked at Roblox and in their profile. Without an answer the gift is refused, never guessed. Roblox may remember "does not have it" for some minutes, so a pass that was bought directly just before can slip through the check. Everybody present is read again every 5 minutes, so a lost message does not keep a gift away. Known limit: a receipt more than 5 minutes late can reach a newer receiver of the same pass, because Roblox does not say who a receipt was for. The second payment is then a credit. A server without this code cannot deliver a gift, so **both places have to be live and the old servers closed before the products go on sale**. Keep the products off the store page: bought there, nobody was chosen, and they become a credit.

### Office.Settings

`FireServer(id, value)`. The client may apply it at once. The server checks it, sets the attribute `"Set" .. id` on the player and saves a few seconds later. Several changes per second are fine: at most 20 in 2 seconds count, so send a slider when it is let go, or at most 5 times per second.

Read a setting anywhere with `Settings.of(player, "Music")`, which gives the default until the server has loaded the profile. Follow changes with `player:GetAttributeChangedSignal("SetMusic")`. Draw the screen from `Settings.Sections` and `Settings.List`:

```lua
type Setting = {
	id: string, section: string, name: string, text: string, default: any,
	kind: "Percent" | "Number" | "Switch" | "Choice",
	place: "Both" | "Run" | "Lobby",   -- show it in both places, say where it works
	min: number?, max: number?, step: number?,
	options: { { id: string, name: string } }?,
}
```

### Office.Boards

`InvokeServer(board, circle)` with board `"Depth"`, `"Money"`, `"Contracts"` or `"Find"` (the most expensive single thing somebody was the first to pick up and that came home, its rows have `item = { k, v, m? }`), and `"Daily"` or `"DailyBefore"`, the contract of the day for today and yesterday. `"Money"` is what somebody can spend now and also goes down. It is written when a run ends, when they join the lobby, at most every 15 seconds while they shop and once more when they leave. The other three only go up and circle `"Global"` or `"Friends"`:

```lua
{ ok = true, at = 1735600000, me = 1234,   -- when it was read, and my own score
  rows = { { rank = 1, id = 123, name = "Mint", score = 14, you = false }, ... } } -- at most 25
```

Reasons: `Busy`, `Failed`, `Empty` (nobody yet). Global lists are read every 3 minutes, a friends list at most every 2 minutes per player.

For boards that hang in the world: the attributes `BoardDepth`, `BoardMoney`, `BoardContracts` and `BoardFind` on `ReplicatedStorage.Office` hold the ten best as JSON, `[{"r":1,"i":123,"n":"Mint","s":14}]`. They are missing until something was read.

### RoomState.Invite

The host still asks with `RoomState.Request:FireServer("Invite", userId)`. Everything else goes through `RoomState.Invite`.

| Direction | Payload |
| --- | --- |
| To the guest: `"Ask", card` | `card = { id = 7, from = "Thac", fromId = 123, room = 2, capsule = "LATE AGAIN", access = "Private", members = 2, max = 4, endsAt = server time }`. Open for 30 s. Several can be open, 3 at most. |
| To the guest: `"Close", id, reason` | Take the card away. `Expired`, `Gone` (party left or ended), `Full`, `Aboard` (they are in a party now), `Joined`, `Declined` |
| To the host: `"State", guestId, state, untilTime?` | `Open`, `Joined`, `Declined`, `Expired`, `Gone` for the button beside the name. After `Declined`, `untilTime` says when they can be asked again (60 s). |
| To the host: `"State", guestId, "Refused", reason` | Nothing was sent. `Off` (takes no invites), `FriendsOnly`, `Cooling`, `Open` (still thinking), `Aboard`, `TooMany`, `Full`, `CheckFailed`, `NotNow` |
| Guest to server: `FireServer("Answer", id, true or false)` | Accept brings the character onto the deck. If that is impossible, `"Close"` or `"Sorry", id, "NoCharacter"` comes back and the card stays. |

A guest who simply touches the pad while the card is open has accepted. The pads have invisible walls: touching joins, only the request `"Leave"` lets somebody out, see `fence` in RoomService. The old notice `Invited` is no longer sent. Server time is `workspace:GetServerTimeNow()`.

## Attributes

On every player, set by the server in both places. Never trust them from a client.

| Attribute | Meaning |
| --- | --- |
| `ProfileReady` | true once the saved profile has been read |
| `PerkSprint` 1 to 1.5 | how much longer a sprint lasts |
| `PerkRefill` 1 to 1.5 | how much faster the breath comes back |
| `PerkQuiet` 1 down to 0.8 | how far footsteps carry |
| `PerkTorch` 1 to 1.5 | range of the headlamp |
| `PerkWake` 1 down to 0.6 | how long a downed player stays down |
| `PerkCarry` 1 to 1.15 | walking speed with full arms |
| `PerkHands` 0 or 1 | extra pockets |
| `PerkHaggle` 1 to 1.1 | what the buyer pays (done, in StallService) |
| `PerkCompass` 0 to 4 | what the strip below the clock shows, 0 for no strip, see [the compass](#looks-by-level) |
| `CompassJob` | in a run, only for who has the best compass: where that side job is, as "x,y,z" |
| `Item1`, `Item2`, `ItemLeft1`, `ItemLeft2` | in a run: what lies in the item slots, and 0 once it is used up |
| `Skill1`, `Skill2`, `ItemGrade1`, `SkillGrade1` and so on | in a run: the abilities, and how far each thing is improved |
| `ReadyItem1`, `ReadySkill1` and so on | in a run: when it works again, in the time of the server |
| `Wrapped`, `Pulled`, `OverFrom`, `OverUntil`, `PantUntil` | in a run: bubble wrap around them, in the air on a chain, running and panting. See `GearRules` |
| `PaperFrom`, `PaperUntil` | in a run: from when and until when a flock of paper hides them, in the time of the server |
| `PaperHit` | in a run: when a player who is the monster struck the flock apart |
| `Stuck` | in a run: until when they stand in glue, in the time of the server |
| `BagBiscuit`, `BagWakeCall`, `BagSpareTool` | in a run: 1 while the supply is still there |
| `EquipTitle`, `EquipTrail`, `EquipTorch`, `EquipSteps`, `EquipCheer`, `EquipMug`, `EquipOfficeWall`, `EquipOfficeFloor`, `EquipOfficeDesk`, `EquipOfficeLamp` | ID of the item worn, look it up with `Shop.get` |
| `PassCrewCoffee` and so on | true while the pass is owned |
| `Set...` | every setting, see `Settings.List` |

On `ReplicatedStorage.Office`: `CabinGlow`, `CabinDesk`, `CabinWall`, the item that dresses the capsule for this crew, and the three boards.

## The hall with the offices

Rules in `Offices` (src/lobby/shared) and `Likes` (src/common/shared), service `OfficeService`, drawing in `OfficeHallController`, the way there in `Hall.luau` on the client. Suite `offices`. The model is `workspace.OfficeHall`, see its [brief](../maps/OfficeHall/BRIEF.md). Without it in the place nothing of this starts and the sign keeps saying WORKSHOP.

| On | Attributes |
| --- | --- |
| `ReplicatedStorage.Office` | `Hall` is true when the hall is there |
| `OfficeHall.Office1` to `Office16` | `Owner` (user ID, nil: vacant), `Likes` |
| `OfficeHall.LiftL`, `LiftR` | `Up`, `Since` (server time it set off), `Home` and `Rise`. Every client moves the car itself |

What stands in an office comes from the player: `Shown`, `Level`, `Stars`.

- RemoteFunction `Office.Hall`: `"Home"`, `"Visit", userId` and `"Leave"`, at most 6 in 4 seconds. Answer `{ ok, reason }`, reasons in `OfficeText.Reasons`: NoOffice, NoneThere, Closed, Seated, Aboard, NoCharacter, Gone, Busy, Failed.
- `News "Hall", what, more`: `Moved` with the number of the office, `Thanks` and `Got` with a name, or a reason.
- Liking, sitting and the lifts are prompts that the server answers. `RoomService.Holds(player)` says whether somebody is in a crew or at a deck. Whatever moves people in the lobby has to ask it first.
- `Shop.Room` lists the slots of an office. An item there has a `picture` or else a `material` in its `color`. Without the uploaded picture the material shows.

## Server functions

```lua
Perks.start("Lobby" | "Run")                 -- once per server
Perks.pack(player, runId)                    -- run: takes what is in the item slots along. Yields. As often as you like for the same run.
Perks.use(player, "WakeCall"): boolean       -- run: true when it was still there. Does not yield, saves in the background.
Perks.flush(players)                         -- before a teleport: unsaved settings are written now. Yields, 5 s at most.
Perks.refresh(player)                        -- reads the profile again and tells the client. Yields.
Ending.settle(userId, runId, total, goods, summary): boolean -- statistics, pay and leaderboards of one finished run, once per run
Ending.summary(record, total, goods): Summary?  -- { depth, contracts, objectives, value, won }
Profile.read / buy / equip / item / settings / finish / pack / use -- every change is one atomic save
Boards.post(userId, stats)                   -- used by Ending and on joining the lobby
```

## How it is saved

Two stores, one key per player (`User_<id>`), so Roblox can delete a player's data by the template `User_{UserId}`.

- **`Players`** belongs to Bank: coins, receipts, stash. Coins only ever go up, so this is all the money somebody ever earned.
- **`Profiles`** is new: `spent`, things, settings, statistics. **Money to spend = coins plus extra minus spent.** `extra` is what levels, the index and the contract of the day gave. Buying changes one key only, so the money and the thing are saved together or not at all. An old server that knows nothing of the shop can go on paying and never wipes a purchase. Going back to an older version loses nothing: the profile waits.
- Every change reads the newest state and writes it in one step (UpdateAsync). Lobby and run can take turns in any order. Nothing is kept in memory and written back later, except settings, which are written after 4 seconds, on leaving and before a teleport.
- A purchase carries a ticket. If Roblox saved it but the answer got lost, the next try sees the ticket and does not charge again.
- Statistics carry the run ID as a receipt, like the pay.
- Studio uses memory only. The Workspace attributes `DevCoins` (number), `DevLevel` (1 to 100, lifts whoever arrives to this level with all its rewards), `DevQuests` (such as `LunchBreak:2,Promotion:12`, how far they are) and `DevPasses` ("All" or a list like "NightShift,GoldBadge") help with testing there.

## What has to be connected

The server sets every value. These places have to read it. Lines are from 31 December 2026 and move while others work on the same files.

### Perks and supplies in a run

| Attribute | Where | What to change |
| --- | --- | --- |
| start | new `src/run/server/Services/OfficeService.luau` | `return { Start = function() require(game:GetService("ServerScriptService").Common.Perks).start("Run") end }` |
| pack | `RunDirector.Arrive`, after `player:SetAttribute("Seat", ...)` | `task.spawn(Perks.pack, player, current.id)` |
| pay | `RunDirector.finish`, instead of `pcall(Bank.pay, id, current.id, entry.total, entry.goods)` | `pcall(Ending.settle, id, current.id, entry.total, entry.goods, Ending.summary(record, entry.total, entry.goods))` |
| flush | run `TravelService.ToLobby`, before Flight.send | `Perks.flush(players)`, or a setting changed in the last seconds of a run shows late in the lobby |
| `PerkSprint`, `PerkRefill` | `GaitService.luau`, the loop in Start: `TICK / RunConfig.Energy.Lasts` and `TICK / RunConfig.Energy.Back` | divide the first by PerkSprint, multiply the second by PerkRefill |
| `PerkCarry` | `GaitService.luau` apply() and `GaitController.luau` set(): `RunConfig.Speed.Carry` | times PerkCarry in both |
| `PerkQuiet` | `CreatureService.luau` people(): add `quiet = player:GetAttribute("PerkQuiet")`, and `Creatures/Brain.luau` footsteps() | `loud * (person.quiet or 1)`, keep the comparison for `sprint` on the plain value |
| `PerkTorch`, `EquipTorch` | `MoodController.luau` drawHeadlamps(): `light.Range`, `light.Color` | `58 * PerkTorch` and the item's colour, set in the loop, not only when it is made |
| `PerkWake`, `BagWakeCall` | `RunDirector.luau` down(): `RunConfig.DownTime` | `if Perks.use(player, "WakeCall") then 4 else DownTime * PerkWake`, only while a contract is open |
| `PerkHands` | `Ledger.luau` pocket() and move(), `StorageService.luau` Select() and Lose(), `HudController.luau` (LEFT, the row of bays, the wheel), `ShelfController.luau` (POCKETS, crate) | slots per player, `RunConfig.HandSlots + PerkHands`. Give the ledger a `hands: { [who]: number }` |
| `BagSpareTool` | `ToolService.Open` | as the doors open, if a pocket is free |
| Biscuit | nothing | done in Perks: heals 45 when health falls below 35 |
| `CabinGlow` | `CapsuleService.luau` room(): the two `Lamp` parts and their SurfaceLight | colour of the item, also when the attribute changes |
| `CabinDesk`, `CabinWall`, `EquipMug` | `CapsuleService.luau` dress(), lobby | need models first, see `Shop.Waiting` |
| `EquipTitle` | a client in both places | label over the head within sight, `Shop.get(id).words` and `.color`, not over your own |
| `EquipSteps`, `EquipCheer` | `FlairShow.luau` in Common.Client, started by Obey | drawn by every device for itself, in both places |
| `EquipTrail` | nothing | the server makes a Trail with the tag `StyleTrail` in both places |

Take an ID out of `Shop.Waiting` once it can be seen or felt. Nothing in that list can be bought.

### Looks by level

`Shop.From` holds the level of every look for sale, and the suite `looks` checks the spread: from level 2 to 50 each level brings something, above that never two in a row bring nothing. To add one: a line in `Shop.List`, its level in `Shop.From`, and for footprints or confetti its shape in `Flair.luau`.

- A look with `color = "Rainbow"` runs through all colours as a trail, lamps of the capsule or a headlamp. Capsule lamps with a `color2` change slowly between two.
- New rooms have only a `material`. As soon as a picture is uploaded, its name as the last argument of `room(...)` is enough.
- Prices after level 50 add up to about what is earned on the way from 50 to 100 (1,800 an hour, an estimate).

**The compass (2 January 2027).** The strip below the clock is bought, nobody has it at the start (Thac). Four levels: the way home, the crew, the task, side jobs, see `Shop.Strip`. Who is down is on every compass. It was never on sale before, so nobody has to be paid back. The server finds the zone of the target and the side job and tells them only to who can see them (`CompassService`).

### Keys

Nothing names a key or a button in code. `src/common/client/Keys.luau` knows what each player has chosen: `Keys.attach(action, "KeyDrop")` for an InputAction, `Keys.code("PadDrop")` to compare, `Keys.name` and `Keys.sign` for labels, `Keys.follow(draw)` to draw them again. Prompts keep E, F and R and X, Y and B on the server, every client puts its own there. A setting of the kind Key is for keyboards, Pad for controllers and Spot for a thumb button, which `Thumbs.place` puts where it belongs and `ThumbView` moves. Layout is where the other parts of the run screen lie, see [move the screen](../art/UI_STYLE.md#move-the-screen). To add one: a line in `Settings.List`. A controller has 13 buttons to choose from and each has exactly one job, so a new action there has to share one.

Items and abilities: Z, B, V and H on a keyboard, held to aim and let go to use. On a controller the button that raises the camera is held (`PadAim`), and then L1, R1, R2 and R3 stand for the four slots. On a phone the slots themselves are pressed. `GearController` does all of it. In Studio the Workspace attribute `DevGear` fills the slots, such as `BubbleWrap,GrapplingStapler:3,Overtime,Stamp:2`.

### Settings

| Setting | Files that must read it |
| --- | --- |
| Music | run `MusicController` step() (`voice.player.Volume`), lobby `SoundController` Start() (Music) |
| Effects | run `Sfx.luau` make(), play(), at() and the loops that set their own volume: `MoodController` (hum, heartbeat), `SandController` and `SightsController` (loops), `PlaceController`; lobby `SoundController` player() except Music, `StallController`. Easiest: one AudioFader in front of the AudioDeviceOutput in Sfx, and a factor in Sfx.at. **Not** `ProblemMusic` in ProblemController: in FREEZE the players must hear it, so keep it at 40 or more. |
| Creatures | run `CreatureController` speak(), `KaijuController`, `BeastController` |
| Captions | run `CreatureController` speak(): name, kind of sound and side, shown by a small label |
| Graphics | `Settings.look(Settings.of(me, "Graphics"), touch, UserSettings().GameSettings.SavedQualityLevel.Value)` gives the switches. **lamps**: run `MoodController` drawHeadlamps() (`light.Shadows`), `SceneryController` (daylight), `ProblemController`, `Props.lamp`; lobby Lighting.GlobalShadows. In a run leave GlobalShadows alone, or the sun shines into every room. **particles**: `Fx` emit(), `OutdoorController` few(), `SandController` few(), `PlaceController`, `CurseController`, `PyramidController`, `SightsController`. **mirror**: `MirrorController` enter(), besides the touch check. **extras**: `TrafficController`, `SceneryController` (window rocks), `OutdoorController` (gulls), lobby `AmbientController`. **post**: every PostEffect in Lighting except the colour of the player's own brightness. Terrain grass cannot be switched by a script. |
| Pace | lobby `Obey.pace()`, started by `SettingsController`: walking speed in the lobby and the offices, 10 to 50, 24 at first (Thac: the lobby was too slow). Never in a run or the tutorial |
| Field | run `CameraController` eyes(): instead of `VIEW.Field` |
| Bright | both: a ColorCorrectionEffect of its own in Lighting, `Brightness = (value - 100) / 100 * 0.12` |
| Dot | run `CameraController` choose() (`dot.Visible`) |
| Calm | everywhere `GuiService.ReducedMotionEnabled` is read, as `ReducedMotionEnabled or Settings.of(me, "Calm")`. One helper in lobby `Ui.luau`, which a run uses too, saves 25 changes. |
| NoFlash | run `MoodController` drawLamps() (flicker), `TrickController` flash(), `SurpriseController` (Zap, Beep), `SightsController` (RED), `Fx` (Flash), `PlaceController` (bell) |
| Shake | run `MoodController.Thump()`: strength times the share, `SurpriseController` (rumble) goes through it |
| Bob | run `CameraController` eyes(), `HandsController` (calm) |
| Text | lobby `Ui.fit` and `Kit.fit` (`scale.Scale` times `Settings.TextScale[...]`, but never wider than the screen) |
| Compass | run `CompassController` draw() |
| Hints | run `HudController`: the line with tips. Warnings and problems stay. |
| ScreenTouch, ScreenKeys | run `Layer`, written by `ThumbView`. No rows of their own: one row in Comfort opens the editor |
| Mouse | both: `UserInputService.MouseDeltaSensitivity = value / 100` |
| Pad | run `CameraController` eyes(): turn the camera by the right stick times `(value - 100) / 100` on top of Roblox's own |
| Sprint, Sneak | run `GaitController` bind(): with `Toggle`, `hold.Pressed` calls toggle(name) and `hold.Released` does nothing |
| Invites | done on the server in RoomService. A screen may grey out a guest by `SetInvites == "Nobody"`. |
| Trails | both: `CollectionService:GetTagged("StyleTrail")`, `trail.Enabled = false` on this client unless it is your own (attribute `Owner`). `FlairShow` leaves out footprints and confetti of others |

## For Thac on the Creator page

1. **Gamepasses:** Monetization, Passes, Create. Names, texts and prices are in `src/common/shared/Passes.luau`. Icons are 512 x 512 and are cut to a circle. **The five passes exist since 31 December**, their numbers are in `number`. **On sale since 1 January 2027.** Their five gift products exist but are off sale until both places are live with the gift code, see [gifts](#gifts).
2. **Leaderboard in Roblox's own player list:** Leaderboard, Create, ordered data store `TopDepth`, key `User_{UserId}`, then make it active. Only one can be active.
3. **Deleting data on request:** Data Stores Manager, RTBF Deletion, template `User_{UserId}`, scope global. It covers `Players`, `Profiles`, `TopDepth`, `TopMoney`, `TopContracts`, `TopFind`. **Done by Thac on 31 December.**
4. **Questionnaire:** purchases change from no to yes. There are no paid random items. **Done by Thac on 31 December.**
5. Publish the lobby and the run together. If only one is new, nothing breaks, but bought gear does not work in the old one.
