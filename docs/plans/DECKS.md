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

- Monsters are planned on the ground and never climb. They still know where somebody upstairs is, so they come and stand below.
- A bite is measured on the ground plan only. **Without a height check it goes through the floor.** The check belongs where `CreatureService` handles `"Hit"`: nobody higher than 7.5 studs, times the size of the monster, is hit from below. Until that line is in, nobody is safe up there.
- Marked strikes have their own heights in `Giant.hits`. Most end at 14 studs, so they still reach the loft and only just miss the two houses. Zap, Wrap, Gulp, Beam and Breath have no limit and reach every floor.
- Monsters that live underground (`Hunter.High`), the crocodile, the frog and Ginger already check the height themselves.
- Up there is a dead end, so the way back leads past whoever waits. It is not marked as sheltered, and the clock of the contract keeps running.
- A monster big enough to break the building breaks the upper floor with it. Its solids go in the same moment, people fall to the ground and the loot lands there too.
- The planner only knows walls, so the middle of a house has to stay free for a body of 2 studs. The suite `city` checks this.

## Loot

The spots are in `map.upper`, not in `map.loot`. Problems, traps and objectives use `map.loot` as free ground, and the ground under the loft is a closed store. `map.worth(at)` gives the higher value. `map.deck(x, z, y)` gives the floor somebody stands on, or nil on the ground.

## Adding one

1. Model the floor, the opening and the steps. The opening has to lie fully inside the outline of the floor, otherwise the floor closes it.
2. Add the solids with a ramp and the fill under it in the `solids.py` of the place, then run `scripts/open_pieces.py`. For roofs, stairs and walls nobody lists there, `python scripts/quality/solid_fit.py Piece` finds the boxes and writes them to `scripts/blender/more_solids.json`, which also takes boxes written by hand. `python scripts/quality/solid.py Piece` compares model and boxes, and the suite `solid` walks the stairs.
3. Add a row to `Decks.Rows` with its floors, loot and lamps.
4. Run the suites `decks` and the one of the place.
