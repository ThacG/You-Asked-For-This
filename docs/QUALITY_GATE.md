# Quality gate

Set up on 30 December 2026 after a question from Thac. Every model and every place gets a rating before it goes into the game. Below the target it is done again.

| | Judged on, 0 to 10 each | Target |
| --- | --- | ---: |
| Model | recognise, match, detail, surface, clean | 8. Landmarks 9, small things in the background 7. |
| Place | recognise, match, landmarks, life, light, ground, play | 8 |

The rating is the average, but never more than one point above the weakest mark. One bad side cannot hide behind four good ones.

| Mark | The question |
| --- | --- |
| recognise | Does somebody who has not read the name know what it is, also when it is small and far away? |
| match | Same shape, proportions and colours as the picture? For a place: from the same camera? |
| detail | Bevels, joints, small parts and an outline that is not a plain box? |
| surface | Real material with wear, and the right shine? |
| clean | Good from every side in the Blender MCP? Nothing floats, cuts through, is open or shaded wrongly? |
| landmarks | Does every direction show something you can name and find again? |
| life | Traces of people, clutter, movement and sound, and no empty stretches? |
| light | Sky, sun, colour and mood like in the picture? |
| ground | Real ground with edges that look natural? |
| play | Played from start to end: paths readable, camera free, things to do, smooth on the test computer? |

## What no rating can make up for

The script measures these itself:

- Model: no picture, too many triangles (landmark 20,000, normal 8,000, small and repeated 3,000), faces that look the wrong way, loose pieces in the air, no baked surface, or changed since its rating
- Place: no picture, fewer than three captures from the game, or one of its models has not passed

## The loop

1. `python scripts/quality/gate.py compare Desert Saguaro` puts the picture beside the model, large and as small as it is from far away. Look at the model from every side in the Blender MCP too.
2. `python scripts/quality/gate.py rate Desert Saguaro recognise=9 match=8 detail=8 surface=8 clean=9 fault="thorns too small"`. Name the faults first, then give the marks. Below 9 the script asks for at least one fault.
3. Below the target: fix the named faults, build, compare and rate again.
4. After three tries, build it another way, such as sculpted instead of put together, or in Asset Studio.
5. `python scripts/quality/gate.py check` shows what passes and what is left.

## Where it locks

| | Lock |
| --- | --- |
| Models | Both stage scripts leave out every model that has not passed. `--trial` takes them along, only to look at them in the private test place. |
| Places | src/run/shared/Unfinished.luau, written by the script. Outside Studio nobody can type or roll a place on that list. |

The marks are in assets/quality, one file per place, with every try. A place gets its file when its model sheet is drawn.

The 13 places and all creatures that were finished before the gate are not rated. They stay until they are built again from a picture, and need to pass then.

**What it cannot do:** the agent that builds also rates, so it can be too kind. That is why the measured part counts more than any mark. Thac and Mint have the last word: a verdict from them is entered with `by=Thac` and replaces the rating.
