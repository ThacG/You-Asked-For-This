# Quality gate

Set up on 30 December 2026 after a question from Thac. Everything gets a rating before it goes into the game: pictures, models, places, screens, effects, animations, sounds and music. Below the target it is done again. The concept art is rated first, because a weak picture makes a weak model.

**All ratings on one page, worst first: [ratings](RATINGS.md).** The scripts write it again after each new mark. What is older than the gate has one mark from a first look there. When Thac or Mint gives a mark, enter it with `python scripts/quality/ratings.py mark Places/Beach 3 "no sea" by=Thac`. It counts more than any other mark. For something new to do again, start at the top of that page.

| | Judged on, 0 to 10 each | Target |
| --- | --- | ---: |
| Concept art, for places, models, creatures, effects and screens | recognise, brief, style, design, build, clean | 8 |
| Model | recognise, match, detail, surface, clean | 8. Landmarks 9, small things in the background 7. |
| Place | recognise, match, landmarks, life, light, ground, play | 8 |
| Finished screen | match, readable, devices, touch, clean | 8 |
| Finished effect | match, story, timing, readable, clean | 8 |
| Animation | weight, poses, timing, contact, clean | 8 |
| Sound | recognise, loud, real, clean, and scary for what has to frighten | 8 |
| Music | A person listens. No script and no AI can say whether a tune is good. | 8 |

The rating is the average, but never more than one point above the weakest mark. One bad side cannot hide behind four good ones.

| Mark | The question |
| --- | --- |
| recognise | Does somebody who has not read the name know what it is, also when it is small and far away? |
| brief | Everything the brief or the story asks for is in the picture? An effect shows its big moment and its colour jobs? |
| style | Belongs to the same game as the [lobby concept](../assets/previews/Lobby_Concept_v4A.png)? |
| design | Something of its own, a clear focus and a strong outline? Not the first idea everybody would have? |
| build | Can it be built in Roblox and within our limits? Do the parts fit together from every side? |
| match | Same shape, proportions and colours as the picture? For a place: from the same camera? |
| detail | Bevels, joints, small parts and an outline that is not a plain box? |
| surface | Real material with wear, and the right shine? |
| clean | Good from every side in the Blender MCP? Nothing floats, cuts through, is open or shaded wrongly? For a picture: no garbled letters, nothing cut off, every model of a sheet alone and whole? |
| landmarks | Does every direction show something you can name and find again? |
| life | Traces of people, clutter, movement and sound, and no empty stretches? |
| light | Sky, sun, colour and mood like in the picture? |
| ground | Real ground with edges that look natural? |
| play | Played from start to end: paths readable, camera free, things to do, smooth on the test computer? |

## What no rating can make up for

The script measures these itself, apart from the first:

- Not for all ages: anything against [all ages](ALL_AGES.md) fails, however good it looks. This one is judged by whoever rates, and the suite `ages` checks the words.
- Concept art: not rated, or drawn over since its rating
- Model: no picture, a picture that has not passed, too many triangles (landmark 20,000, normal 8,000, small and repeated 3,000), faces that look the wrong way, loose pieces in the air, no baked surface, or changed since its rating
- Place: no picture, a picture that has not passed, fewer than three captures from the game, or one of its models has not passed

## The loop for concept art

Nothing is built after a picture before it has passed.

1. Look at the picture in full size, beside the brief and the lobby concept. Name what is weak first, then give the marks:
   `python scripts/quality/gate.py art Concept_Farm_A.png kind=map recognise=9 brief=8 style=8 design=6 build=8 clean=9 fault="no landmark" change="put a tall red barn with a broken roof on the hill in the middle"`. The kind is map, models, creature, effect or screen.
2. Below the target the script insists on `change`: what the next drawing has to do differently, as something one can point at. It prints the text for the next drawing. Give that to the drawing AI together with the failed picture, so everything that was good stays.
3. Save the new picture under a new name and rate it with `after=Concept_Farm_A.png`. The failed one is kept, marked as redone.
4. After three tries, begin with a new idea or with the other drawing AI.

An effect gets a picture of its big moment, or a strip of its beats. Its BRIEF.md names that picture, and `check` lists every effect whose picture is missing or has not passed. The eight effects made before this rule are exempt until they are redone.

## The loop for models and places

1. `python scripts/quality/gate.py compare Desert Saguaro` puts the picture beside the model, large and as small as it is from far away. Look at the model from every side in the Blender MCP too.
2. `python scripts/quality/gate.py rate Desert Saguaro recognise=9 match=8 detail=8 surface=8 clean=9 fault="thorns too small"`. Name the faults first, then give the marks. Below 9 the script asks for at least one fault.
3. Below the target: fix the named faults, build, compare and rate again.
4. After three tries, build it another way, such as sculpted instead of put together, or in Asset Studio.
5. `python scripts/quality/gate.py check` shows what passes and what is left.

## Screens, effects and animations

Rated once they run in the game, from captures of the game: two for a screen, on different devices, and three for an effect or an animation, at different moments.

`python scripts/quality/gate.py made screen HUD picture=Concept_HUD_A.jpg match=9 readable=9 devices=9 touch=9 clean=9 shot=assets/previews/Screen_HUD_Desktop.jpg shot=assets/previews/Screen_HUD_Phone.jpg fault="..."`

| Mark | The question |
| --- | --- |
| devices | Does it fit a small phone, a tablet, a desktop and a console, with the right button shown for each? |
| touch | Can a thumb and a controller reach and press everything? |
| story, timing | Does the effect tell its brief, with a build-up, a hit and an end one can read at normal speed? |
| weight, poses | Does the body move as if it weighed something, through poses that are clear as an outline? |
| contact | Do feet stand and hands touch without sliding or cutting through? |

## Sounds and music

A program on this computer, CLAP, listens to every file and says how well it fits the words of its brief compared with other sounds. It is free and has no limit. Setup is in its script, scripts/quality/ears.py.

1. Write down what it should sound like: `python scripts/quality/sounds.py add BearRoar kind=sound words="a grizzly bear roaring" kin="a cow mooing; a lion roaring" scary=1`. The kin are what it must not be mistaken for.
2. `python scripts/quality/sounds.py hear BearRoar` measures and rates it. It names what is wrong, such as too quiet, or closer to a cow than to a bear.
3. `python scripts/quality/hearing.py tape OUT BearRoar` packs the sound onto a tape, and `hearing.py rate OUT/tape1` lets gpt-6.3-astra listen to it once through Codex (scripts/quality/astra.py). That costs no ElevenLabs credits. Its mark comes with what is good and what to improve. **This is the rating that counts.** `hearing.py save OUT/tape1 OUT/tape1.answer.txt` enters it.
4. Below the target: change what the judge named. Draw new takes in ElevenLabs, or layer and level them with scripts/audio/mix.py, then do steps 2 and 3 again.
5. Somebody who listened gives the last word: `python scripts/quality/sounds.py ear BearRoar 9 "deep and close" by=Thac`.

**What the judge can hear:** `codex exec` and every Codex older than 0.180 leave sound out without a word. The app server of a newer one sends it on, and the VS Code extension brings one along. **One hearing of 8 or more is enough** (Thac, 1 January 2027, because three were too strict). Never hear an unchanged file again to get a better mark. What one hearing is worth: on 1 January 2027 two hearings of the same file differed by up to half a mark, and of 60 sounds that had passed with a single lucky mark only 24 passed the average of three.

**The limit** (Thac, 1 January 2027): a sound gets at most 10 finished versions, from at least three really different ideas. When three in a row do not beat the best one, stop earlier and count the limit as reached. Then the best take goes into the game with the mark it really got: `python scripts/quality/sounds.py limit Name tries=10`, or `tries=7 stopped` with the real number when it ended earlier. It counts for that one file only. Nothing in the game may be silent: no sound without a file, even if the best one is weak.

**Making a sound without credits:** `python scripts/audio/astra_make.py jobs.json FOLDER` lets Astra build sounds in code from takes we have. It hears its own result, and a second Astra that knows nothing judges every round. `scripts/audio/finish.py` brings a take to the volume of the file in use and closes loops. `hearing.py put` takes what passed into the game and keeps the old file.

`python scripts/quality/sounds.py` lists everything. Sounds made before this rule are marked OLD and stay until they are replaced. Never use Thac's Google plan to listen to files in bulk. That used up a whole week of drawings on 30 December 2026.

## Where it locks

| | Lock |
| --- | --- |
| Concept art | A model or place whose picture has not passed counts as failed itself, whatever its own marks are. |
| Models | Both stage scripts leave out every model that has not passed. `--trial` takes them along, only to look at them in the private test place. |
| Sounds | Both stage scripts leave out every new or changed sound that has not passed. |
| Places | src/run/shared/Unfinished.luau, written by the script. Outside Studio nobody can type or roll a place on that list. |

The marks are in assets/quality, one file per place, Pictures.json for concept art, Made.json for screens, effects and animations and Sounds.json for sound, with every try. A place gets its file when its model sheet is drawn.

The 13 places and all creatures that were finished before the gate are not rated. They stay until they are built again from a picture, and need to pass then.

**What it cannot do:** the agent that builds also rates, so it can be too kind. That is why the measured part counts more than any mark. Thac and Mint have the last word: a verdict from them is entered with `by=Thac` and replaces the rating.
