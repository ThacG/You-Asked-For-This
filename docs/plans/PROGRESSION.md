# Progression: levels, index, numbers, awards, contract of the day

The rules are pure modules in src/common/shared, the same in the lobby, in runs and in the tutorial. All balance is in there and nowhere else. Nothing in here can be bought with money or Robux. Suite `progression` covers the rules, `career` the saving.

| Module | What it is | For screens |
| --- | --- | --- |
| Levels | Experience, 100 levels, golden stars, ranks, rewards | `state(xp)`, `reward(step)`, `Ranks`, `stands(level)`, `shown(id)` |
| Index | Every entry and page, prizes, bonuses | `Pages`, `Rows[id]`, `prize(id)`, `Milestones`, `PageSell`, `Mutating` |
| Stats | Every number of a profile, its words and format | `List`, `Groups`, `text(id, value)` |
| Awards | 37 friendly crew awards | `Rows[id]` with name and line |
| Daily | The contract of the day from the date | `sheet(day)`, `day(time)`, `left(time)`, `Rewards` |

## Levels

Level n begins at `50 * (n - 1) ^ 1.8` experience. The hours assume about 1,300 experience an hour: contracts of the usual difficulty, a few side jobs, one failure in five. They are an estimate and not measured with real players yet.

| Level | Rank | Experience | Hours | Brings |
| --- | --- | --- | --- | --- |
| 2 | Intern | 50 | first contract | $60 |
| 5 | | 610 | 0.5 | $75, biscuit, wake-up call |
| 10 | Trainee | 2,610 | 2 | $100, title, lamps, 8 stands |
| 20 | Junior | 10,020 | 8 | $150, title, lamps, 10 stands |
| 30 | Employee | 21,440 | 16 | $200, title, lamps, 11 stands |
| 40 | Senior | 36,550 | 28 | $250, title, lamps, 13 stands |
| 50 | Team leader | 55,120 | 42 | $300, title, lamps, 15 stands |
| 60 | Manager | 77,000 | 59 | $350, title, lamps, 17 stands |
| 70 | Director | 102,070 | 79 | $400, title, lamps, 19 stands |
| 80 | Vice president | 130,230 | 100 | $450, title, lamps, 20 stands |
| 90 | Partner | 161,390 | 124 | $500, title, lamps, 22 stands |
| 100 | The Boss | 195,480 | 150 | $550, title, lamps, 24 stands |
| each star | | 3,600 more | 2.8 more | $500, a biscuit |

- **Something new to buy at every level from 2 to 50 and at most of them up to 99.** Looks carry a level in `Shop.From`, items and abilities in `Gear.luau` with one more for each improvement. After level 50 twelve levels bring money only, never two in a row. What is not reached is grey and says its level, what somebody owns stays theirs. The bar with the level names the next thing (`Shop.ahead`). The suites `gear` and `looks` check that.
- Items and abilities begin at level 2 with the bubble wrap for $250: the first contract brings level 2, and one or two runs the money. Overtime follows at level 3 for $400, the stamp at 8 for $900, the stapler at 10 for $1,200. An estimate from the usual pay, not measured with players.
- Every level brings `50 + 5 * level` money, all of them together $30,195. Levels 5, 15, 35, 55, 75 and 95 bring supplies, 25, 45, 65 and 85 a decoration. Decorations that still need a model (`Shop.Waiting`) are owned at once and show as coming soon.
- What somebody owns already is paid out in money. Supplies without room on the shelf, too.
- Stands: how many things an office shows, 6 for an intern.
- Experience: a contract brings `100 * 2 ^ ((difficulty - 4.5) / 3)`, 15% more for each depth after the first up to three times, at least 60 when it was done and a third when it was missed. A side job brings 30, the first try of a day 50 to 200, a new entry of the index 20 to 300. Nothing else brings any: time clock and tutorial pay money and things only (Thac, 1 January 2027).
- Somebody who played before there were levels begins with 100 for each contract, 30 for each lost run and 50 for each depth, at most level 50. Once.

## Index

281 entries on 24 pages today: 24 general items, 4 special ones, six for each of 17 places, 32 mutations, 37 monsters, 13 objectives, 32 problems, 37 secrets. All of it is read from Items, Mutations, Difficulty, Finds and Nerve. Left out and not counted: everything in Unfinished, which now also names the items without an uploaded model (written by gate.py), and trophies while the tools are off. When more becomes ready, pages grow by themselves. Prizes stay, but a page that is not full any more stops helping until it is.

| Entry | Opens when |
| --- | --- |
| Item, trophy, mutation | It came home in a finished run: from their own hands or locker, or out of the crew cargo if they were the first to pick it up |
| Monster | They finished a contract with it, done or missed, also as company |
| Objective, problem | They did a contract with it |
| Secret | The crew found it while they were there |

| Rarity | Common | Uncommon | Rare | Epic | Legendary | Mythic |
| --- | --- | --- | --- | --- | --- | --- |
| Experience and money | 20, $10 | 30, $20 | 50, $40 | 90, $80 | 150, $150 | 300, $300 |

- What has no rarity of its own gets one from its difficulty: up to 3 common, 4 uncommon, 5 and 6 rare, 7 epic, 8 and 9 legendary, 10 mythic.
- **Each full page:** +2% on everything sold, at most +30%. On top of Good manners.
- **Full page of a place:** a find there is one rarity better 10% more often.
- **25, 50, 75, 100% of the mutations:** every mutation is 6, 12, 18, 25% likelier.
- **25, 50, 75, 100% of everything:** title Curious Colleague, title Walking Catalogue with Archive lamps, tiny filing cabinet (needs a model), title Knows Everything with a paper trail.
- A map is shared, so the best bonus aboard counts for the whole crew, once. The better price stays each player's own.

## Contract of the day

Place, monster, objective, thing, problem and seed follow from the date in UTC, `Daily.sheet(day)`. Only finished words, only what fits together, never the place or objective of yesterday. It is one contract on depth 1, then the capsule goes home.

- **As many tries as anybody likes.** The best one counts for the board: 1,000 for doing it, 5 for each second left up to 1,500, and what they brought home up to 1,500.
- The first try of a day that was played to its end, done or missed, gives the reward and keeps the streak. Walking out does not count.
- Rewards by streak: $60, $80, $100, $130, $160, $200, $300 with 50 to 200 experience, supplies on days 3, 5 and 7. After day 7 it stays at the last one.
- Every missed day costs one day of the streak, never all of it.
- A run that began before midnight counts for its own day for three more hours.

## Time clock

`TimeCard`, suite `timecard`. Not the streak of the contract of the day: this one is for being here.

**Punch:** one stamp for each day in UTC, by coming to the lobby. Seven fill a card, then a new one begins. A missed day takes nothing away, the card waits.

| Stamp | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Reward | $50 | 2 batteries | $80 | 3 energy bars | $130 | 3 biscuits | $200 and a gift |

- Each full card adds 10% money to the stamps after it, up to 50%.
- Gifts of the first five cards: morning lamps, title Clocked In, lunch break light, ink stamp trail, title Part of the Furniture. After that two boxes of doughnuts. They only come from here.

**Overtime:** eight parcels for the time played on this day, lobby and runs together.

| Minutes | 5 | 10 | 20 | 30 | 45 | 60 | 90 | 120 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Reward | $15 | $25 | Batteries | $50 | 2 energy bars | $80 | 2 biscuits | $120 |

- Time stands still after five minutes without a step or a press. Asking for `Clock`, `Mine` or `Daily` is no press, because a screen may do that by itself.
- The time of a run counts when the run is over, each part for the day it was played on.
- A parcel that was ready and not opened is handed over on the next day they play, with the first stamp or save, so nobody has to hurry. It then stands in `career.fresh`.
- Half an hour a day brings about $228 with supplies at shop price, an estimated 20% of everything somebody gets in a day. The other $890 are a guess from the pay table: $600 from runs, the contract of the day, levels and the index. Measure it with real players.

**Saving:** `profile.clock`, one change for each press together with the reward. Time is kept by visit and by run, so a second delivery counts nothing. It is saved when a parcel gets ready, when a day ends, every ten minutes and on leaving.

**Trying it in Studio:** before Play set `DevPlayed` on Workspace to begin with that many minutes. `DevDay` moves the date by that many days and may be changed while playing.

## For the screens: remotes in the lobby

`ReplicatedStorage.Office.Career`, a RemoteFunction. `InvokeServer(action, ...)` returns `{ ok, reason?, ... }`. Reasons have words in OfficeText.Reasons. Up to 12 requests in 5 seconds, then `Busy`.

| Action | Answer |
| --- | --- |
| `"Mine"` | `career`, see below |
| `"Seen", rev` | Clears `career.fresh` after it was shown. rev: `career.fresh.rev` of what was shown. When something newer came in between, nothing is cleared and all of it shows again |
| `"Page", id` | `page = { id, open = { { id, count, best, day } }, locked = { rank, ... } }`. Locked ones have only their rarity, never a name |
| `"Stash", from?` | `items = { { i, k, v, m?, lock?, s? } }, next?, total, value`. Newest first, 1,000 at a time. Ask again with `next` until it is nil. `value` comes with the first page only. Sort and filter on the client |
| `"Lock", numbers, on` | Locked things cannot be sold. Up to 5,000 numbers |
| `"Show", i, stand` | Puts a thing on a stand of their office, 1 to `career.stands`. `false` takes it away. What stands there cannot be sold |
| `"Profile", userId` | `profile`, see below. For everybody in this server or on a board. `Private` when they do not want it |
| `"Clock"` | `day, left, card = { at, stamped, full }, played, parcels = { { need, state = "wait" / "ready" / "open", reward } }, rewards`. Seconds, also `need`. rewards: the seven of this card, with its extra money |
| `"Punch"` | `reward, instead?, clock`. The stamp of today. Else `Stamped` |
| `"Parcel", n` | `reward, instead?, clock`. Else `TooSoon` or `Opened` |
| `"Daily"` | `day, left, sheet, streak, next, done, best, tries`. next: the reward of the next first try. done: today's was given |

`career = { rev, xp, level, stars, rank, into, need, stands, index = { have, of, pages = { [id] = { have, of } } }, bonus = { sell, mutation, luck }, streak, tutorial, fresh? }`

`fresh = { rev, xp, money, entries = { id }, items = { id }, awards = { id }, daily? }`: everything since it was last shown. xp is what they had before, so a bar can fill from there.

`profile = { id, name, level, stars, rank, title?, stats = { [id] = value }, awards = { [id] = count }, shown = { { s, k, v, m? } }, index = { have, of } }`

- `ReplicatedStorage.Office.News` also sends `"Career", career` whenever something changed.
- Player attributes in both places: `Level`, `Stars`, `Rank` (id in Levels.Ranks). In the lobby also `Shown`, a JSON list of `{ s, k, v, m? }`: what stands in their office, for everybody to see.
- For the button of the time clock, in the lobby only: `ClockReady`, how many stamps and parcels can be taken now, and `ClockNext`, the server time (`workspace:GetServerTimeNow()`) at which the next parcel is ready. It is nil after the last one, and moves on with the time while they are asleep. `ClockPunch` is true while the stamp of today waits.
- `reward = { money, xp, supplies = { [id] = count }?, item = id? }`, one picture each: money is 0 when it is a supply, and only stamp 7 has two. `instead`: money that came on top because a supply had no room on the shelf. `clock`: the same as the answer of `"Clock"`, also when it was refused.
- Setting `ClockCard`, attribute `SetClockCard`: whether the card shows by itself once a day.
- Selling stays on `ReplicatedStorage.Stall`: `"Sell", numbers`, now up to 5,000. `"Open"` and `"Sold"` send only the 60 newest things and as a last argument how many there are.
- `Office.Boards`: rows of `Find` have `item = { k, v, m? }`. New boards: `Daily` (today) and `DailyBefore` (yesterday).
- Hosting a contract of the day: a fourth argument, `RoomState.Request:FireServer("Create", max, access, true)`. The state of the pad then has the attribute `Daily`. The server takes the date itself.
- Setting `Profile`, section Players: who may see the profile, `Everybody`, `Friends` or `Nobody`. The office is always open.
- Items of the shop with `earned` are never for sale. Show them only to those who own them.

On the result screen of a run the state `Ending` gets `awards = { [userId as text] = { id, ... } }` and `daily`, the day, when it was a contract of the day. And `News "Career"` follows as soon as everything is saved.

## For the tutorial

A third place of its own with exactly the name **Tutorial**. `Atlas.find(Atlas.Tutorial)` finds it. It needs src/common like the other two.

`ServerScriptService.Common.Lesson`: `read(userId)`, `offer(userId)`, `begin(userId)`, `finish(userId)`. All yield. `finish` returns true only the first time and gives $150 then. State: `profile.tutorial = { offered, begun, done, paid }`. Nothing else in that place writes progress.

`reach(userId, room)` writes down how many of its six rooms are finished, as `room` in the same table. `finish` takes it away again, so the next tour begins at the door.

**The place itself** is src/tutorial, built with tutorial.project.json or `sh scripts/publish/pack.sh tutorial`. Suite `tutorial` covers the rules, the words and the service.

| Part | Where |
| --- | --- |
| What is learned when, and the clock | src/tutorial/shared/Steps.luau |
| Measures of the course, its things and their stand-ins | Course.luau and Pieces.luau beside it |
| The wind-up dinosaur and the chicken | Toy.luau and Hen.luau beside it |
| The service and a player's copy of the course | src/tutorial/server, LessonService and Stage |
| All words, also of the card in the lobby | src/common/shared/TutorialText.luau |
| The boss talking, for every place | src/lobby/client/BossTalk.luau, timing in src/common/shared/Typing.luau |
| The card in the lobby and the row in the settings | TutorialService and TutorialController in src/lobby |

- Everybody is alone in a copy of their own, 1,400 studs from the next. The server only builds what is solid, the client draws the rest.
- A Model in ReplicatedStorage.CoursePieces takes the place of the stand-in with the same name. Its pivot is the middle of its underside.
- `~~words~~` in a line are typed and deleted again. Hints and cards show only what is left.
- ServerScriptService.Extras.Talk is an optional module that returns other lines under the same keys, see src/common/server/Talk.luau. Without it nothing changes.
- In Studio, the Workspace attribute `DevRoom` (1 to 6) starts in that room. `DevTour` shows the card in a lobby without a tutorial place.

## How it is saved

| Store | Entry | What is new |
| --- | --- | --- |
| `Profiles` | `User_<id>` | `xp`, `rewarded` (last level that was paid out), `extra` (money given in the lobby), `index`, `awards`, `best`, `daily`, `tutorial`, `clock`, `fresh`, `visit`, `likes` (of the office: `{ n, day, from }`, see Likes), more in `stats` |
| `Players` | `User_<id>` | Things in the stash may have `lock` and `s`, the stand they are on. No limit of 60 any more |
| `TopFind2` | ordered | Best finds of the first finder. `TopFind` stays as it is and is not read any more |
| `TopDaily0`, `TopDaily1` | ordered | Even and odd days, `day * 10000 + score`. A day reads only its own range, so nothing has to be deleted |

- **One finished run is one change.** Experience, levels with their rewards, entries, awards, numbers and the contract of the day are written together with the receipt of the run, or not at all. A second delivery finds the receipt.
- What happened is counted in Tally on the run server and travels in the record of the run, so a rejoin, a new server or a crash neither loses nor doubles it. After a crash the state of the last finished contract counts. When nobody came back, experience counts and nothing came home.
- **Size:** the largest profile that can be made today has 19,000 letters: every entry, every award, large numbers. Roblox allows 4,194,304. A thing in the stash takes about 50, so 5,000 of them are 250,000. At 3,400,000 letters, about 70,000 things, the cheapest ones are sold for their full value. Locked and shown ones go last.
- **Limit of Roblox that comes first:** 4 MB written in a minute for each entry. Somebody with 20,000 things may sell or lock about four times a minute before Roblox makes them wait.

**Money** is now `coins + extra - spent`. An old server knows nothing of `extra` and shows too little money. It never takes any away.

**Publishing:** both places together, and restart the old servers. An old lobby still sells everything above 60 things when a run is paid there, for its full value and without looking at locks. An old server also pays runs without experience. Everything new in an entry stays, which suite `career` tests with the old code itself.

**Way back:** the older version reads the same entries and ignores what it does not know. Only the stash above 60 things is turned into money then.

## Trying it in Studio

`DevDaily` on Workspace, set to true before pressing Play, makes the run a contract of the day. Saves are a stand-in there and are gone when the test stops. Analytics send nothing.
