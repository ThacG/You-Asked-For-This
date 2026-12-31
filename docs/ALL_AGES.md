# All ages

Anyone from five years up should be able to play. Roblox shows a game to Kids (5 to 8) only when it is rated Minimal or Mild, and to Select (9 to 15) up to Moderate. The source is Roblox's own pages on [content ratings](https://create.roblox.com/docs/production/promotion/content-ratings) and [Kids and Select](https://create.roblox.com/docs/production/publishing/kids-and-select).

## The rules

| Subject | Fine | Never |
| --- | --- | --- |
| Violence | Bonks, throws, cartoon knock-downs, a crew mate carried home | Wounds, players shooting or stabbing, suffering, finishing somebody off |
| Blood | Nothing | Any blood, also as a stain, a sign or a joke |
| Fear | Silly monsters, a chase, a warning before every attack, dark rooms with a torch | A sudden face or scream without a warning, disfigured bodies, long helpless dread, real horror |
| Alcohol, tobacco, drugs | Juice, soda, coffee, a witch's potion | Bottles that read as wine, beer or rum, bars, breweries, smoking, pills, syringes |
| Gambling | A dice button that picks a word | Casinos, cards, slot machines, bets, paid random items |
| Toilet humour | A living toilet that flushes | Anything that shows what it is for |
| Language | "Heck", puns, corporate jokes | Swearing, insults about people |
| Romance | Nothing | Everything else |
| Real life | Offices, shops, holidays | War, terror, crime methods, politics, religion as a joke |

- Players write words. Roblox's filter checks them, and the words in src/run/shared/Ages.luau are replaced by the dice.
- `lune run scripts/luau/test ages` reads every word and name in the code. It cannot see pictures, models or sounds, so look and listen yourself.
- A new mechanic with shop items, private servers, player drawings, an AI that talks to players or shared recordings changes the questionnaire. Ask Thac before building one.

## The questionnaire

It has to be answered again whenever an answer changes. Filled in by Thac on 31 December 2026:

- Violence yes: against humans and non-humans, fantastical, animated, unrealistic reactions, "often and close up", direct. No blood, no gore.
- Fear yes: scary often, horrifying not often. This is the answer most likely to raise the rating.
- Crude humour yes, toilet jokes only.
- Sexuality, gambling, language, alcohol, tobacco, drugs no.
- Digital purchases yes, since the shop and the passes. No paid random items.
- Players can communicate, block and report, and chat is moderated.
- AI interaction yes, limited. It sorts typed words and never speaks to players.
