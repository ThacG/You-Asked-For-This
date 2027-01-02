# Upper floors inside one building

Every map has the floors its real counterpart has. Buildings made of rooms (school, hospital, hotel) get real storeys in the maze. These three places have an upper floor inside one building instead. The rules are in `src/run/server/Shop/Decks.luau`.

| Place | Floors | Building | What is up there |
| --- | --- | --- | --- |
| Castle | 3 | Keep: hall on the ground, chamber at 18 studs, treasury at 34 | 3 spots worth 1.3 times, 3 spots worth 1.6 times |
| City | 2 | Diner: terrace on the roof at 14. Launderette: a flat at 14. Every town has both. | 3 spots each, worth 1.3 times |
| Supermarket | 2 | Staff loft over a locked store in the warehouse, floor at 8.2 | 3 spots, worth 1.3 times |

116 of 120 tested supermarkets had room for a loft. The others stay as they were.

## Steps

- A flight is at least 5 studs wide and at most 45 degrees steep. People walk on an invisible ramp, and the space under it is filled.
- There are 7 studs of room over the head everywhere on the way.
- Rails, walls and the parapet keep people in. An invisible pane closes the open side of the loft steps, so nobody jumps from there over the shop walls.

## What a monster does

- **Whoever fits comes up.** A body of 4 or less in `Kinds` and up to 8.2 studs high uses doors, stairs, ramps, upper floors and roofs of single buildings, the loft as well. That is most monsters of the usual size. The dinosaur, the goose, the dragon and everything big stay on the ground, and so do the gingerbread man, tornado, crocodile, elephant, baby, crab, troll and loaf.
- `src/run/server/Upstairs.luau` probes each kind of building once, from its solid boxes, one stud at a time: the height of the step, support on both sides, room over the head and beside the body. The result joins the walking grid as a layer, so one search covers both. Nobody casts a ray while hunting. `mind.up`, `person.up` and every point of a way carry the height over the ground. No `up` means the ground.
- The climb goes at 0.8 of the pace, each step is heard, at most two come up after the same crew, and up there every attack is a plain reach of the hand, because there is no room to leap or shoot. After a catch it leaves, so a dead end can be survived. It also loses interest sooner.
- **Hands do not go through floors.** `Siege.touches` decides: not more than 7.5 studs times the size higher than a monster on the ground, 6 upstairs, and never through a floor or a wall.
- **Who cannot get there never stands at the wall.** `src/run/server/Creatures/Siege.luau`: it waits 8 to 15 studs from the way they have to come out, animals walk round the building, after 8 to 15 seconds it gives up, does not mind them for 12 seconds, and comes back some other time. Somebody easier to reach takes its mind off at once. Big ones may break walls meanwhile, by the usual rules. Who can throw or shoot that far still does.
- Two seconds without getting anywhere, and a hunter takes another way and avoids that spot for six. This holds for every hunter, everywhere.
- **No search holds up the server.** `src/run/server/Turns.luau` lets a search pause and go on in the next step, and all hunters together get 3 ms a step. Meanwhile a hunter keeps its old way or sets out straight ahead, see `Creatures/Thought.luau`. Long loops in a brain call `Turns.pause()`. The suites `pace-city` and `pace-castle` measure it with 14 hunters. The houses of a place are probed in small slices before its map is built, see `Ahead.luau`.
- Whoever lost somebody on the stairs goes all the way to where they were. The time for looking around begins there, and the way may take 15 seconds longer at most.
- The thing to catch never runs upstairs, so it can always be fetched.
- Marked strikes have their own heights in `Giant.hits`. Most end at 14 studs, so they still reach the loft and only just miss the two houses. Zap, Wrap, Gulp, Beam and Breath have no limit and reach every floor.
- A monster big enough to break the building breaks the upper floor with it. Its solids go in the same moment, people and monsters fall to the ground and the loot lands there too.
- The platforms in the trees of the jungle have no stairs and stay out of reach on purpose.

## Loot

The spots are in `map.upper`, not in `map.loot`. Problems, traps and objectives use `map.loot` as free ground, and the ground under the loft is a closed store. `map.worth(at)` gives the higher value. `map.deck(x, z, y)` gives the floor somebody stands on, or nil on the ground.

## Adding one

1. Model the floor, the opening and the steps. The opening has to lie fully inside the outline of the floor, otherwise the floor closes it.
2. Add the solids with a ramp and the fill under it in the `solids.py` of the place, then run `scripts/open_pieces.py`. For roofs, stairs and walls nobody lists there, `python scripts/quality/solid_fit.py Piece` finds the boxes and writes them to `scripts/blender/more_solids.json`, which also takes boxes written by hand. `python scripts/quality/solid.py Piece` compares model and boxes, and the suite `solid` walks the stairs.
3. Add a row to `Decks.Rows` with its floors, loot and lamps.
4. Run the suites `decks`, `upstairs` and `routes-<place>`, and the one of the place. The last ones play hunters against somebody on every floor.
