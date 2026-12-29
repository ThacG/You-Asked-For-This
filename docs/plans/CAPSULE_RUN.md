# Capsule run plan

**Status: approved by Thac on 29 December 2026, with every suggested answer below.** Steps 1 to 5 are built. The [test page](../testing/CAPSULE_RUN_TEST.md) explains how to play it, what was checked and which rules were added while building.

A party picks a capsule in the lobby. That capsule carries them to every contract, keeps their loot, and is their safe room until they return or fail.

## Decisions made

| # | Question | Approved answer |
| --- | --- | --- |
| 1 | The lobby capsules are too small inside for four players. May the run version be 1.5 times bigger outside, with one shared room inside? | Yes. See [the capsule](#the-capsule). |
| 2 | Who owns the loot when the crew returns? | Your locker is yours. Cargo is split equally. |
| 3 | What happens to players who are outside when the capsule leaves? | They drop what they carry and wake up in their seat. If nobody is aboard, the crew fails. |
| 4 | What if a whole crew quits in the middle of a contract? | The run waits 10 minutes for them at the last safe room, then counts as failed. If our server or Roblox closed it, the loot is banked instead. |
| 5 | The run needs its own place inside the same game. May one be created? | Yes, but only at step 2. The lobby then moves into the start place, because every player arrives there first. |
| 6 | May the elevator items below be retired? | Yes. Retired means unused, not deleted. |

## The loop

1. The party launches from the lobby.
2. One contract at depth 1. The capsule is where players start and where they must get back to.
3. The doors close. Players store loot in lockers or cargo.
4. The crew votes for 30 seconds: **RETURN** or **GO DEEPER**. The screen shows the loot at risk, the next bonus and what gets harder.
5. **RETURN** banks everything and flies to the lobby. **GO DEEPER** adds 1 depth and offers three contracts. Then back to step 2.

A tie or no votes means RETURN. Votes can be changed until time runs out, and the vote ends early once everyone has voted. A player who leaves no longer counts.

If the crew fails, unbanked loot is lost and each player gets a small consolation reward. Banked items are never touched.

## The capsule

![Interior plan](../../assets/previews/CapsuleInterior_Plan.png)

| Feature | Every capsule |
| --- | --- |
| Inside | 22 wide, 14 deep and 11 high, in studs |
| Door | 10 wide and 9 high |
| Seats | 4 |
| Personal lockers | 4, with 4 slots each. Only the owner can open theirs. |
| Shared cargo | 12 slots, all visible on two shelves |
| Free floor | 207 square studs, about 52 per player with four aboard |
| Back wall | Contract board, window and status screen (depth, danger, loot at risk), with the big control below |

The same room is used in all five capsules, so none is better than another. Only the outside changes.

**Does it fit?** Checked against the real models at 1.5 times their lobby size. A wall counts as hidden when the capsule's shape covers it.

| Capsule | Side walls hidden | Result |
| --- | --- | --- |
| Stapler | 100% | Fits. Use this one first. |
| Tape dispenser | 100% | Fits |
| Lunchbox | 88 to 100% | Fits with a small trim piece |
| Snow globe | 88% | The glass would show the room, so its snowy hill must grow to cover it |
| Alarm clock | 55% | The round base is too narrow. It needs a wider stand. |

The window shows a painted sky with moving clouds, or a small modelled car park when parked. It is not a view of the real map. Several capsules have solid walls there, and this way every crew sees the same thing. The open door gives the real view.

The capsule never moves in the run server. Maps are loaded around it and the window sells the travel. Moving a room with players inside causes falling and jitter.

## How it works

**One teleport, as you preferred.** The crew teleports once from the lobby into a private server, and contract maps load and unload there. This suits the project, because the supermarket is small and already built by a script. The limit is memory: only one map may be loaded at a time. A very large future map could need its own place.

**Nothing important travels with the player.** Before launch, the lobby server saves a run record under a new run ID. The private server gets that same ID from Roblox and looks the record up itself. Teleport data from the player is ignored.

| Saved run record | Contents |
| --- | --- |
| Identity | Run ID, capsule type, crew and seats |
| Progress | Depth, damage, contracts done, next contract seed |
| Items | Every item with its value and its single location |
| Status | Running, returned, failed or closed by the server |

It is saved at launch, at each safe room and at the end. A rejoining player gets the same seat and locker.

**Why items cannot be copied.** Each item has one ID and exactly one location: the world, a hand, a locker slot, a cargo slot, banked or lost. Moving an item changes that location, so two copies cannot exist. Banking writes a receipt with the run ID into the player's save, and a second attempt with the same receipt does nothing.

| Problem | What happens |
| --- | --- |
| Teleport fails | Retry up to five times, then the crew returns to the lobby pad with a message |
| A player arrives late | The run waits up to 40 seconds, then starts. Late players appear in the capsule. |
| A player disconnects | Carried items drop where they stood. Their locker stays theirs. They can rejoin while the run lasts. |
| The server crashes | The lobby finds the unfinished record and banks the loot from the last safe room |
| Storage is full | The item stays in the player's hands and the shelf says FULL |

**Code layout.** This extends what exists and follows the same service and controller pattern as the lobby.

| Module | Job | Based on |
| --- | --- | --- |
| Capsules, in src/common | ID, name and look of each capsule, and the shared room | Names in RoomConfig |
| RunConfig, in src/run | All depth, time, storage and reward numbers | New |
| Run | Rules for phases, votes, depth and failing. No Roblox objects, so it can be tested alone. | Pattern of Party.luau |
| Ledger | Rules for items and storage, also testable alone | New |
| Contract, in src/shared | Contract rules | Contract.lua, extended |
| RunDirector | Moves the run along, checks requests, saves and pays | Pattern of RoomService |
| CapsuleService, StorageService, ContractService, StateService | Connect the rules to the world and the screens | Parts of Shift.server.lua |
| Vault, Records, Bank, in src/common | Saved runs and player money | New |
| Flight, in src/common | One teleport for a group, with retries | New |
| TravelService and ReturnService, in src/lobby | Launch, rejoin and late pay | Replaces the stub |

The server checks every storage, vote and reward request for owner, distance, phase and rate.

## Depths

Starting values. All of them live in RunConfig.

| Depth | Reward | What gets harder |
| --- | --- | --- |
| 1 | x1 | Normal rules |
| 2 | x1.5 | One more threat, 10% less time |
| 3 | x2 | One random twist |
| 4 | x3 | Smarter creatures and an extra objective, with extra time for it |
| 5 and up | +0.25 per depth, at most x4.5 | Two twists and a rare boss or disaster |

- An item's value is set by the depth where it was found. Going deeper never changes loot you already have, so the choice stays easy to understand.
- Time is never cut by more than 20% in total.
- Every contract has a measured solo time. A combination is rejected if it leaves less than 1.5 times that.
- Threats and loot scale with crew size. Creature health does not go up with depth.

**First two twists:** low gravity, and a talking objective that comments on everything and gives your position away. Both work the same on phones. Swapped controls comes later, because it must be fair on touch.

## Elevator references

Nothing gets deleted.

| Reuse as it is | For |
| --- | --- |
| Button press animation (DGPress) | Pressing RETURN or GO DEEPER |
| Dispatch Authorised effect | The control confirming a vote |
| Lift panel model | The base for the control, with new labels |
| Return-and-extract rules in Contract.lua | The capsule as the extraction point |

| Convert | Change |
| --- | --- |
| Shift.server.lua | The green lift block, its doors, spawn, extraction zone and "Return to the green lift!" |
| README, AGENTS, DESIGN, PROJECT_CONTEXT, UI_STYLE, TASKS | Lift wording becomes capsule wording |
| HUD idea 1, the lift panel | Becomes the capsule dashboard |
| "Submit one blank in the lift" idea | Happens at the contract board |

| Retire | Why |
| --- | --- |
| Elevator lab place, its scripts and the two-client rehearsal | The lift interaction is no longer needed. The files stay for reference. |
| The rehearsal section in QA and setup notes for that lab | Same reason |

Left alone: the old Dispatch lobby briefs and concepts, past entries in the decision log, and the book on the boss's desk called LIFT ETIQUETTE, which is now a better joke. LIFT in the launch effect code means lift-off.

## Build order

Your order, with what proves each step.

| Step | Work | Proof |
| --- | --- | --- |
| 1 | Capsule data, run rules, one grey-box capsule using the stapler | Rule tests pass. Four avatars walk, sit and turn inside. |
| 2 | Lobby to run server with the same capsule rebuilt | Look, crew and seats match on arrival |
| 3 | Seats, lockers and cargo | Storage tests and copying attempts |
| 4 | One supermarket contract, extraction, voting and banking | A complete run from launch to lobby |
| 5 | Depths 1 to 3 with the two twists | **Stop for your playtest** |
| 6 | Loading cinematic with the capsule | See the [loading plan](LOADING_SEQUENCE.md) |

The supermarket has nothing to collect today, so step 4 adds about eight simple loot items.

## Risks

| Risk | Plan |
| --- | --- |
| The camera clips walls in a small room | Test in step 1 on a phone first. Fallback: limit zoom inside the capsule. |
| Phones slow down | The capsule and one map share the budget. Measure at step 2. |
| Two places can drift apart | Both use the same shared code from the repository |
| Voting to return is always the safe choice | Watch this in your playtest and tune rewards |
| Quitting to dodge a failure | Covered by decision 4 |
| Private file limits | The run record and saved items need a published place. In local files a memory-only stand-in is used and clearly labelled. |

## Testing

Roblox now lets Studio test teleports between places of the same game, so less needs publishing than the request assumed. Private server IDs are still empty in Studio's normal test mode.

| Can be tested in Studio | Needs a published private test |
| --- | --- |
| Run, vote, item and banking rules | Private server finding its own record |
| Solo runs, full storage, copying attempts, bad requests | Rejoining after a disconnect or crash |
| Two to four players, if the PC has enough memory | Real teleport time and failures |
| Phone layouts in the device simulator | Speed and touch on real phones |
| Teleport flow, once both places exist | Saves between lobby and run |

A four-player test on Thac's PC needs about 10 GB of free memory. On 29 December 2026 it ran out and froze.
