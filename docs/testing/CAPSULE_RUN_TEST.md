# Capsule run test

> **Newer results are in the [supermarket plan](../plans/SUPERMARKET_SLICE.md).** This page covers the first version, with the old shop and one item per player.

**Verdict from Thac, 29 December 2026: not enjoyable yet. The map is too small and the threats follow a fixed path.** The [supermarket plan](../plans/SUPERMARKET_SLICE.md) answers both, and its modelled shop, chicken and dinosaur are ready to play in CapsuleRun_Work.rbxlx. The rules below are for the old shop. The capsule, storage and voting stay.

## Play it

1. Open `assets/.local/CapsuleRun/CapsuleRun_Lab.rbxlx` in Studio and press Play.
2. You start in your seat. Jump to stand up. A loading screen and a short film play first, and the door opens about 11 seconds after you arrive.
3. Pick up loot with E. Press E at your locker or a cargo shelf to put it away, or to open the shelf when your hands are empty. G drops what you carry.
4. Catch the bird at the far end, get back inside and press LEAVE.
5. Vote RETURN or GO DEEPER, with the buttons on screen or on the control under the window. Depth 3 is the last one for now. Surprises arrive on the way, and a line under the clock says what to do.

To play with several people, use Studio's Server & Clients test and set the DevCrew attribute on Workspace to the number of players first. DevSeed set to any number repeats the same contracts.

**Things to judge**

- Is going deeper tempting, or is RETURN always the obvious choice?
- Is there enough time to grab loot, and enough pressure?
- Is the capsule a place you are glad to reach?
- Is the room comfortable, and is the camera fine?

## Rules that were not in the plan

These came up while building. Say which ones to change.

| Situation | What happens now |
| --- | --- |
| Time runs out with the job unfinished, but you are aboard | You are sent home. Loot is banked, there is no contract pay and no going deeper. |
| A trolley or microwave hits you | You lose 35 of 100 health, drop your item and are sent back a stretch |
| You go down | You wake up in your seat after 12 seconds. If the whole crew is down at once, the run fails, so alone one knockout ends it. |
| Pressing LEAVE | Works once the job is done. The doors shut after 10 seconds, or 3 when everyone is aboard. |
| Capsule damage | Changes only the status screen |
| Someone left the game before the run ended | They still get their locker. Cargo and contract pay are split between the players present. |
| Contract offers | Gone since 30 December 2026. The crew [writes the contract](../plans/SUPERMARKET_SLICE.md). |
| More threats | More loot to grab |
| Crew members | Walk through each other, so nobody can block the door |

## What was checked in Studio

| Area | Result |
| --- | --- |
| Rules without players | 56 run tests, 16 saving and teleport tests, and the 16 older contract tests pass |
| One player | Storage 31 of 31, including full shelves and malformed requests. Down, missed, left outside and depths 1 to 3 all pass. |
| Two simulated players | 50 of 50 in three runs: racing for one item, going down while carrying, tied votes, leaving mid-vote, disconnecting inside and outside with an item, rejoining the same seat, everyone leaving, crew wipe, and no item existing twice. A fourth run failed two checks at one pickup. A later run logged a trolley hit at the same step, which explains it. |
| Server closing mid-contract | Pays what is aboard. This test found and fixed a crash that would have blocked the payment. |
| Lobby launch, with pretend teleports | All tries fail: the crew returns beside the pad with a message and the unused run is closed. Rejoin, late pay after a crash, and consolation after a timeout work. |
| Screen sizes | 11 phone, tablet and desktop sizes: nothing cut off or overlapping, text at least 12 px, buttons at least 44 px. The whole loop was played by clicking buttons at iPhone 7 size. |
| Camera in the room | 3,000 views through Roblox's own camera code. This found and fixed a black view behind the wall screens. In fewer than 1 in 100 views something thin can still cover part of the picture, mostly at the open door. |
| Solo time | 11 seconds on foot for the job alone, 75 seconds allowed at depth 1 |
| Code checker | No errors or warnings |

## What still needs a published private test

Publishing needs Thac's approval. Until then these are built but unproven.

- The real teleport from lobby to run and back, its loading time and its failures
- The private server finding its saved run, and real saves between the two places
- Rejoining after a real disconnect, crash or update
- Three and four real players
- Real phones and a real controller, including frame rate
