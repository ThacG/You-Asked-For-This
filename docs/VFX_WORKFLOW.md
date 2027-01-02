# VFX workflow

Read the installed Flare skill, buyer guide and effect contract. Every important effect starts with a story in its `BRIEF.md`, written after the [Kler Builds Story Method](https://flare.klerbuilds.com/guides/story-method/), before any texture, mesh or code. Plain feedback, such as dust under a foot, needs one line in a table instead.

## Story first

Do not ask for an effect. Tell a short story and give every beat a time.

1. **The story.** Two to four sentences: who does what, what it does to the world, how it ends. One idea only. Then the feelings in order.
2. **Format.** Length, size next to an avatar, who sees it, who keeps the camera. In a run the player always keeps the camera and the controls.
3. **Colour jobs.** Each colour means one thing. One colour is saved for the big moment and stays out of every earlier beat. The game's own colours keep their meaning: mint is safe, yellow is the objective, red is immediate danger, blue is information. What a player does never wears a warning: no red edges on an ability or an item (Thac, 2 January 2027).
4. **Beats with times.** An attack or another short effect, under about 4 seconds, uses the three beats marked "short". Anything longer uses all seven.

| Beat | Short | What happens |
| --- | --- | --- |
| 1 Trigger | Yes | One small, clear action and the first sign that something is wrong |
| 2 The world changes | | Ground, light, dust and creatures react |
| 3 The main object is built | | Pieces arrive one at a time with weight: swing in, overshoot, lock. Something new at least every second |
| 4 Held breath | | Complete stillness. No drift and no flicker, long enough to feel uncomfortable |
| 5 Buildup | Yes | Visible pressure. Each hit comes harder and sooner than the last. Ends on one short pull inward |
| 6 The break | Yes | At least five times harder than anything before it. One very brief flash, then the damage is shown clearly |
| 7 The world comes back | | Damage ages and heals. Ends on one small, quiet detail that echoes beat 1 |

## Then the picture

Draw the big moment, or a strip of the beats, from the story. Save it as assets/previews/Concept_Effect_A.png with the name of the effect, and name it in the `BRIEF.md`. Rate it with `kind=effect` in the [quality gate](QUALITY_GATE.md). If it fails, say what is weak and what has to change, and draw it again. Textures, meshes and code start after it has passed.

## Rules for every beat

**The game comes first.** Beats 1 and 5 together are the warning, and their length is the `warn` time of the attack in `Creatures/Kinds.luau`. Beat 6 starts at the moment the server decides the hit, never earlier or later. The marked danger area on the floor stays readable through every beat.

**What must be true.** The main object is the star and its surface changes while it lives: it lights up, cracks, burns or decays. It is never one picture that is moved, turned or faded. Openings and energy have real depth. Trails are twisted and frayed. Every spark, crack and speck of dust has a visible cause. The caster and every player stay findable. There are dark, empty areas around the bright parts.

**Avoid.** Paper where nothing in the story is paper. Large shapes cut out of a few wide sheets: a wing needs hundreds of slim feathers in layers, softly shaded. Plain spheres, domes, perfect rings and evenly spaced copies. A flat circle as the main attraction. Default particles and generic lightning. A finished object that just hangs there spinning. Long white-outs and constant shake.

**Judging.** Watch a recording at normal speed, never only still frames. A note says first what to keep, then the one or two weakest things in plain words, with the moment they happen, and asks for one change that can be pointed at on screen. Flare's fresh-eyes critic rounds follow the same form.

**Rounds after the first version.** Taken from two videos by Kler Builds that were heard and watched in full on 2 January 2027.

1. Record it at normal speed. Nobody who built it judges it.
2. A fresh critic gets the recording and lists what is wrong, Astra through Codex or a new agent. At most three rounds. If the mark stands still, stop: a person has to say what is wrong.
3. Every note says what to fix and what to leave alone. Only that one thing is rebuilt, every other picture, model and time stays the same file.
4. Before it goes in, ask: **is this just one picture moving around?** The main thing has to be real geometry or a series of different pictures that cool, crack, tear or soak while it lives.
5. Then these: no thin stringy beams but thick torn ones, no flat spinning circle on the floor but uneven ribbons or slabs running outward with dark gaps, a third of the particles if the figure is hard to find, thin haze around the body, visible cracks before anything bursts, and a body that reacts.

**What Flare 2.0 adds.** Use these where they fit the story, never as decoration:

| Tool | For |
| --- | --- |
| `gasfire.lit_reel` with `gasfire.dye`, cold smoke lit from a chosen side | Tornado, dust storm, volcano, smoke of the capsule, steam |
| `gasfire.bake`, burning gas | Campfires, dragon breath, explosions, engines |
| `haze`, mist and dust around something that glows | Crystals, treasures, portals, lamps in the dark |
| Scale up to buildings | Kaiju and giants |

Flare sets "anime" as its art direction by default. Ours is in the [art direction](ART_DIRECTION.md) and goes into every brief. Our own [quality gate](QUALITY_GATE.md) decides, not Flare's score.

Limits: at most 14 effect parts alive at once per place, nothing drawn past 130 studs, reduced motion halves the particles and drops flash and shake. Name cancellation and who cleans up. Sound gets named slots with exact times.

## Dispatch Authorised

A worn control hesitates, carries electricity along its seams and confirms a safe departure. The origin is the fourth button. Keep the expanding signal under one stud and within 45 studs of the viewer. No camera changes or persistent emitters.

| Seconds after contact | Response |
| --- | --- |
| 0–0.15 | Depress and briefly warm the button in yellow |
| 0.15–0.40 | Run a small blue pulse up the seams |
| 0.40–0.70 | Confirm with mint, a check and the next floor |
| 0.70–1.10 | Expand a local ring and fade it out |

Use the server timeline to align local presentation. Stop frame connections and destroy the effect folder on expiry, cancellation or removal. Reset the button, number and doors. Test a second activation immediately and after cooldown.

## Local checks

Run the installed launcher with `bake`, `inspect $effect --sheet $sheet`, `preview` and `install $effect --preview` using the local effect directory. Inspect file counts, warnings and visual results. The generated install payload must be applied to the identified private Edit session. Verify the result in Studio. Test removal via the matching uninstall payload and inspect for leftovers. These payloads and runtimes stay local.

Preview resources live in Studio's version-specific content directory. A Studio upgrade may require restaging them. A multiplayer release requires explicit approval, a suitable creator and Assets API read/write permissions for the intended account or group. The owner configures access privately. Never transfer credentials through chat or source control.
