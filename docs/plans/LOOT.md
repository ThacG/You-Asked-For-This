# Loot that does something

Thac, 2 January 2027: "what about unique loot interaction for both general and map related loot, I told you to study loot from games like repo/lethal company/deadly delivery".

Implemented and tested on the pretend server. Nobody has seen it in Studio yet. The numbers and words of every kind stand in [LootLife.luau](../../src/run/shared/LootLife.luau), and what a player has to know in the [game rules](../GAME_RULES.md#loot-that-does-something).

## What other games do

Several pages (the Fandom wikis, Game8, Destructoid, Droid Gamers) could not be opened from here. What is said about them comes from the extracts of a search, not from the whole page. We take over principles, and no item, name, picture or sound.

| Game | What its loot does | Source |
| --- | --- | --- |
| R.E.P.O. | Loses value with every knock. Some things have a will of their own: one loses value with each hop, one must stay upright, one screams, one turns its carrier round and calls monsters when held too long. The large pieces need two or more people | [Gamer Blurb](https://gamerblurb.com/articles/repo-all-valuables-and-loot), [esports.gg](https://esports.gg/guides/repo/every-treasure-in-r-e-p-o-and-their-value), [Destructoid](https://www.destructoid.com/repo-tips-to-make-money/), [Sportskeeda](https://www.sportskeeda.com/esports/all-valuable-items-repo) |
| Lethal Company | Horns are scrap and a tool at once: they call monsters that hunt by ear, towards you or away from you. Large finds take both hands. The best piece of a building changes the place once it is taken, so the crew takes it last. A hive is worth a lot, and what lives in it follows the thief | [Gamer Tweak](https://gamertweak.com/all-items-list-lethal-company), [Twinfinite](https://twinfinite.net/guides/how-to-get-use-the-air-horn-in-lethal-company/), [Prima Games](https://primagames.com/?p=231391), [The Nerd Stash](https://thenerdstash.com/how-to-get-a-bee-hive-in-lethal-company), [Game8](https://game8.co/games/Lethal-Company/archives/439009) |
| Deadly Delivery | The loot is food. Four pockets, so many trips to the lift. Some monsters eat what lies about. Heavy food slows you, and cooked food is a help instead of money | [Guide](https://deadlydelivery.pages.dev/guide), [items](https://deadlydelivery.pages.dev/items), [Destructoid](https://www.destructoid.com/deadly-delivery-all-monsters-guide/), [Blox Informer](https://bloxinformer.com/wikis/deadly-delivery/album/) |

## Principles

1. **Use it or sell it.** A thing that helps costs money each time. The crew argues about it, and that is the game.
2. **Loot makes noise, and noise is a tool.** The same ring that gives you away sends a monster somewhere else.
3. **Loot changes how you move.** Slower, louder, floating, further apart. Everybody sees who carries what.
4. **The story is told afterwards.** "He ate the beans and then hid in the cupboard." So effects are seen and heard by everybody near.
5. **One thing, one habit.** It is understood after the first time, without a text.
6. **Ours is milder.** No thing is lost at once, except for two that cost less than ten dollars and say EAT or SCATTER. No habit takes health or ends a run. Colleagues may slide on a puddle and that is all.

## Rules of the build

- One row for each kind in LootLife, one service for all habits, one step five times a second. A new kind needs only a row.
- A kind has either a button (`use`) or a habit that is told by its prompt (`hint`), never both. The button is the one tools have. It says what it does, how often, and what it costs. A press that costs $25 or more asks once more.
- A press that would do nothing (nobody is tired, nobody is hurt, nothing in sight) costs nothing and says so.
- Uses count for the whole contract. Dropping, storing or handing over does not bring them back. The next contract does, but the price stays down.
- What gains value does so ten times in its life at most, and that number is saved with the thing.
- What makes monsters stumble is limited to a few times, because each stumble costs them nerve and the last one gives a trophy.
- The mythic piece of a place keeps its catch and gets nothing else. The weights of a lock do nothing.

## Things of a place

The first round did the epic piece of each place, the second one the other four kinds, and the button is not the point of them: 52 of the 115 have none.

- **The place is the other half.** Sixteen conditions stand in `LootLife.When`: on a belt, on a ride, on a vine, in the waves, in a current, just over the lava, while the ship leans, in the cold, in a sugar rush, with a monster near, beside a colleague, running, walking, sneaking, standing still, in the air. A thing that likes one of them grows dearer meanwhile. So the question is never only "carry it home?" but "carry it home now, or go round once more?".
- **The trait stays and belongs to it.** Loud things call, warn or chase away. Glowing ones show something: the way, a monster, the best find. Round ones roll, and most of them roll into somebody. Fragile ones are never thrown, because they would break. They want to be carried somewhere.
- **Nothing gets cheaper by itself.** What the place does to a thing is always a gain that somebody may leave.
- **A warning without a sound** is a light that turns red. A warning with one is heard by people only.

## Left out

- Loot that only two can carry: with one player on the server it would be out of reach.
- Loot that takes health, or that wakes monsters for good: that would punish whoever does not know it yet.
- The mythic piece of each place and the lost collar stud of the hotel. 30 of 174 things of places stay plain.

## New sounds worth having

Everything uses sounds that are already in the game. These moments would deserve their own: the stapler hopping after you, the trolley of the prison rattling along (a loop), the parachute opening, the cash register, the applause machine, the lava lamp bubbling, a tin and a pineapple rolling, the curling stone with the fish, the winch, the camel spitting, the hug of the plush, the sign being put up.
