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

- Every level brings `50 + 5 * level` money, all of them together $30,195. Levels 5, 15, 35, 55, 75 and 95 bring supplies, 25, 45, 65 and 85 a decoration. Decorations that still need a model (`Shop.Waiting`) are owned at once and show as coming soon.
- What somebody owns already is paid out in money. Supplies without room on the shelf, too.
- Stands: how many things an office shows, 6 for an intern.
- Experience: a contract brings `100 * 2 ^ ((difficulty - 4.5) / 3)`, 15% more for each depth after the first up to three times, at least 60 when it was done and a third when it was missed. A side job brings 30. The index and the first try of a day bring some, too.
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

## For the screens: remotes in the lobby

`ReplicatedStorage.Office.Career`, a RemoteFunction. `InvokeServer(action, ...)` returns `{ ok, reason?, ... }`. Reasons have words in OfficeText.Reasons. Up to 12 requests in 5 seconds, then `Busy`.

| Action | Answer |
| --- | --- |
| `"Mine"` | `career`, see below |
| `"Seen", rev` | Clears `career.fresh` after it was shown. rev: `career.rev` of what was shown, so nothing newer gets lost |
| `"Page", id` | `page = { id, open = { { id, count, best, day } }, locked = { rank, ... } }`. Locked ones have only their rarity, never a name |
| `"Stash", from?` | `items = { { i, k, v, m?, lock?, s? } }, next?, total, value`. Newest first, 1,000 at a time. Ask again with `next` until it is nil. Sort and filter on the client |
| `"Lock", numbers, on` | Locked things cannot be sold. Up to 5,000 numbers |
| `"Show", i, stand` | Puts a thing on a stand of their office, 1 to `career.stands`. `false` takes it away. What stands there cannot be sold |
| `"Profile", userId` | `profile`, see below. For everybody in this server or on a board. `Private` when they do not want it |
| `"Daily"` | `day, left, sheet, streak, next, done, best, tries`. next: the reward of the next first try. done: today's was given |

`career = { rev, xp, level, stars, rank, into, need, stands, index = { have, of, pages = { [id] = { have, of } } }, bonus = { sell, mutation, luck }, streak, tutorial, fresh? }`

`fresh = { xp, money, entries = { id }, items = { id }, awards = { id }, daily? }`: everything since it was last shown. xp is what they had before, so a bar can fill from there.

`profile = { id, name, level, stars, rank, title?, stats = { [id] = value }, awards = { [id] = count }, shown = { { s, k, v, m? } }, index = { have, of } }`

- `ReplicatedStorage.Office.News` also sends `"Career", career` whenever something changed.
- Player attributes in both places: `Level`, `Stars`, `Rank` (id in Levels.Ranks). In the lobby also `Shown`, a JSON list of `{ s, k, v, m? }`: what stands in their office, for everybody to see.
- Selling stays on `ReplicatedStorage.Stall`: `"Sell", numbers`, now up to 5,000. `"Open"` and `"Sold"` send only the 60 newest things and as a last argument how many there are.
- `Office.Boards`: rows of `Find` have `item = { k, v, m? }`. New boards: `Daily` (today) and `DailyBefore` (yesterday).
- Hosting a contract of the day: `daily = true` in the options of the form. The server takes the date itself.
- Setting `Profile`, section Players: who may see the profile, `Everybody`, `Friends` or `Nobody`. The office is always open.
- Items of the shop with `earned` are never for sale. Show them only to those who own them.

On the result screen of a run the state `Ending` gets `awards = { [userId as text] = { id, ... } }`, and `News "Career"` follows as soon as everything is saved.

## For the tutorial

A third place of its own with exactly the name **Tutorial**. `Atlas.find(Atlas.Tutorial)` finds it. It needs src/common like the other two.

`ServerScriptService.Common.Lesson`: `read(userId)`, `offer(userId)`, `begin(userId)`, `finish(userId)`. All yield. `finish` returns true only the first time and gives $150 and 50 experience then. State: `profile.tutorial = { offered, begun, done, paid }`. Nothing else in that place writes progress.
