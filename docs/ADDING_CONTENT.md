# Adding a word that the game understands

For whoever adds a target, a monster, a problem or a place, person or agent. One rule comes before all others.

**Everything is unique.** A new entry changes what the crew does. Other numbers, another model and another voice are not enough. Before building, finish the sentence "Only this one ...". The rule suite `run` fails when two targets share a trick or two monsters share an attack.

| New | Needs | Its own thing goes in |
| --- | --- | --- |
| Something to catch | A row in Creatures/Pets, PetArt, Fit.Targets, Contract.targets, Blanks and RunText (Pets, TargetTips), its wish in Wishes, models, sounds only if none fits | A row in Tricks. How it runs belongs in Pets, what it does to the crew in TrickService, the looks in TrickController |
| Monster | A row in Creatures/Kinds, Fit, Blanks, CrowdArt and RunText (its lines, MonsterTips, Notices), models, sounds | A new attack in Creatures/Moves, or a new way to hunt in Hunter, and its own row in Kinds.Hurts. What a hit leaves behind goes in CurseService, what flies through the air in CurseController, the pose in Rigs (style.cast) |
| Problem | A row in Problems, Blanks and RunText (Twists, Signals) | ProblemService for what must be fair, ProblemController for the screen |
| Place | A row in Backrooms/Themes, Styles, Places and Furniture, in Fit, Blanks, Contract.places, RunText.PlaceTips and MoodController.MOODS, a set of models in ShopDress | One mechanic that no other place has, such as the moving walls of the back office |

- **Review every new place against every problem and vice versa.** Enter its ID in the reviewed lists in `tests/meets.luau`. Check the actual floor, cover, sight, movement, weather, timing and local hazards before accepting the ordinary rule. Add each exception to the test's row list and to `src/run/shared/Meets.luau`, keyed by problem then place. Give it a contract line of at most 60 characters, a difficulty change (zero for wording alone) and its numbers. A place never disqualifies a problem in Fit. Keep shared motion deterministic, decisions on the server and temporary art in MeetController. Update the clashes table in [game rules](GAME_RULES.md). The Index picks up rows automatically when both words are live. Run `meets` and the affected place and problem suites, including closing and the following contract.
- **Every word needs its difficulty from 1 to 10 in src/run/shared/Difficulty.luau.** It sets the pay. Judge it for one person with nothing bought, beside its neighbours in the list. The suite `difficulty` fails without it. Copy it into the table in [game rules](GAME_RULES.md) too.
- **Every place needs its number of floors** in `Places.Floors` (src/run/shared/Places.luau), the number that makes sense for the real thing. More floors mean more time. The suite `places` fails without it. Places made of rooms get whole floors above or below from `Storeys.Levels` (src/run/server/Storeys.luau): give the place its levels there, a `Flight<Place>` staircase model and a suite `storeys-<place>`. Open land gets its floors inside its buildings. See "Floors and time" in [game rules](GAME_RULES.md).
- The number also acts in play, see "Traps and hard things" in [game rules](GAME_RULES.md). A new place needs its puddle row in `Traps.Puddle`. A target whose own trick gets it out of your arms goes into `Toughness.Own`.
- Everything is for [all ages](ALL_AGES.md). The suite `ages` fails on words that are not.
- What is special about a place runs in PlaceService or PlaceActs on the server, and in PlaceController or SightsController on the client. Its numbers are in Places, its buttons and boxes in Backrooms/Gadgets.
- A place outdoors has `tops` in its Styles row: no ceiling, lamps on wires, and those models along every wall. The forest shows how.
- A new place stays out of the live game until it has passed the [quality gate](QUALITY_GATE.md). Leave src/run/shared/Unfinished.luau to the script. The same goes for anything whose models are not uploaded yet: write it into scripts/publish/waiting.py, which holds back both its files and the word.
- Every new sound gets a row with `scripts/quality/sounds.py add` and has to pass. A new place needs its own track in assets/.local/Music with the name of its id, or it stays without music.
- The first tip in RunText explains what is special. A tip has at most 48 letters.
- Only the server decides damage, ownership and who holds what. Clients draw.
- Nothing dangerous within the safe zone in front of the doors. Giant.safe checks it.
- Pair every danger with a warning people can see and hear. Flashes fade softly and are weaker with reduced motion.
- Names of characters and brands that belong to somebody else may be understood as a word (`meant` in Blanks), but they are never printed and never copied.
- Test with `sh scripts/luau/test.sh`, then look at it in Studio beside a player.

## Adding a house or anything to climb

Monsters find their way by the solid boxes alone, so a house needs no list of its own. What the boxes have to keep to:

- A door at least 5.8 studs wide and 7 high, with 8 studs of open ground before it. Narrower doors only let people in, and then the house is a safe place. Decide that, do not let it happen.
- Stairs at least 2.5 studs wide, 5 for bigger monsters, at most 45 degrees, with 7 studs of room over the head. A ramp goes over the steps, or no step is higher than 1.4.
- Floors meet the top of the stairs without a gap of more than 0.3 studs, and the opening is free of rails.
- A model people walk into stands in `land.houses`, so that its whole ground floor is probed. Everything else needs a box that begins low enough to step on.
- Nothing on a roof or upper floor may be needed for a task unless people get up there without a tool.
- When it breaks, its folder gets the attribute `Broken`. Then nobody climbs it any more, see `Upstairs.fall`.
- A monster that should not climb goes into `GROUNDED` in CreatureService, when its body would fit.

Run `routes-<place>`, `upstairs` and `ahead`. The last one says when a house is missing in `Ahead.Own`. Every line has to say reaches or waits. `pushes` means that something stands at a wall, `bites the air` that a hand went through a floor.

## Optional modules

ServerScriptService.Extras may hold modules called `Talk`, `Run` and `Lobby`. They lie outside Git, [extras.py](../scripts/publish/extras.py) packs them, and the game builds, runs and passes its tests without them.

- The game calls them through [Extras.luau](../src/common/server/Extras.luau). A missing module, a missing function or an error in one changes nothing.
- Hooks of `Run`: Start, Arrive, Depart, Read, Swap, Phase, Kind, Build, Map, Load, Open, Struck, Step, Close, Unload. Hooks of `Lobby`: Start, Arrive, Depart, Step, Page, Leaves, Sold, Launch, Room.
- Things and rewards of their own get kinds that begin with `X_`, see [Rows.luau](../src/common/shared/Rows.luau). They never stand in one of our lists, so nothing can roll or sell them by accident.
- Clients only draw what the server sends at that moment: [Notes.luau](../src/common/server/Notes.luau) for a line, a paper or a sound, and attributes and tags on models.
- `Build` may return a map of its own, as [Supermarket.luau](../src/run/server/Maps/Supermarket.luau) does. `Phase` is called with `leaving` before the map is built. If it returns true, the trip may be longer: it can move `run.endsAt`, and the clock of the contract only starts when the doors open.
- A sheet with `extra.free` has nothing to do in it: no clock, LEAVE works from the start, and nobody can lose anything. With `extra.idle` as well it counts as no contract.
- `Notes.reel` plays a short film on the devices of some players, as data that the server sends at that moment. Its fields are in [Reel.luau](../src/common/shared/Reel.luau). Everybody can skip it. In Studio the attribute `CinematicAt` on the player freezes it at one second.
- The tags `OwnDoor` (a door that only some players see open) and `Figure` (somebody with a body of their own) are explained in Notes.luau. `MemoNote` on a player is a line by hand on their memo.
- The attribute `Prop` on a player names a part in their character that shows in their own hands without being an item. A paper with `beside` lies at the left, so that the buttons of the vote stay free. The attribute `Air` of a map is its own light as JSON, with `sky` and `bounce`, see [Weather.luau](../src/run/client/Weather.luau).
- If a map cannot be built three times, its sheet turns into an ordinary contract.
- Tests: `reel` checks the rules of films, `extras` uses made-up modules. Modules that bring a tests folder are tested as `extras-<name>`.

## Anything that moves

The server writes 10 to 30 positions a second, and its words arrive after a frame has been drawn. Without help a thing jerks, and a camera that follows it jerks far worse.

- **An anchored part the server moves in steps:** give it the tag `Glide`. GlideController draws it evenly, a moment late.
- **A way that is known from its first moment** (a lift, a pull, a throw): `Trip.start` and `Trip.stop` in src/run/shared/Trip.luau. Every screen draws it exactly.
- **A ride with a rule of its own, or somebody who is held:** the client places it with `RunService:BindToRenderStep` at `Camera - 5`. Never in PreRender: the camera has already looked by then.
- **Only reading such a position:** `Steps.follow` in src/run/client/Steps.luau. Easing always uses `1 - math.exp(-rate * dt)`.
- The suite `carried` lets the words of the server arrive in the middle of a frame. A new ride belongs in there.

## Traps found the hard way

- **Never use a rounded number as a text key.** `math.round(-0.3)` prints as `-0`, which is another key than `0`. That filled half of the middle of every cavern with rock, from the door of the capsule on. Use a whole number as the key, such as `cell` in [Rock.luau](../src/run/server/Maps/Rock.luau), or add 0 first.
- **A map can fail only in the published game.** Some checks run only outside Studio, such as whether the models are uploaded. To see them, replace `RunService:IsStudio()` with `(false)` in all scripts of ServerScriptService.Run in a private test place, load every place with a few seeds and look at the errors. This is how the mansion on depth 2 was found.
- **A new place needs its own sign that it closes**, a row in `CUES` in MoodController. Without it the supermarket announcement plays.
- **Nothing solid in front of the capsule.** Keep the width of the door free for the whole first room, in every place and for several seeds.
- **The name of a problem is also an attribute on the map folder.** A place must not use the same name for something of its own. The volcano's level is called `LavaLevel`, because `Lava` is the problem.
- **A monster** also needs its row in Nerve.List (weakness, trophy), a snack in Jobs.Snacks, and a place in `CALM` in SmallPrint.luau if it never chases anybody. **A place** without machines is left out of Maintenance there. A target that does not move like an animal goes into `LOOSE` in Lock.luau.
- **Everything the round does each step goes through `Guard.run`** in [Guard.luau](../src/run/server/Guard.luau). A rule that fails is reported once by its name, and the clock, the doors and LEAVE go on.
