# Loading sequence plan

**Status: the loading screen follows Thac's reference and works in Studio. The film was rebuilt on 29 December 2026 with six sounds and effects, because Thac saw things pass through the capsule doors.**

## What is built

This section wins over anything below that disagrees.

![Loading screen](../../assets/previews/Loading_Desktop.jpg)

- **Loading screen:** the start of **every** place. A random picture fills the screen. The DoubleG icon, title, bar, hint and Skip are separate Roblox UI on top of it.
- **The bar is real.** The first 40% is what the game needs to run. The rest is pictures, meshes and sounds, counted one by one.
- **Skip** works once the needed part is ready, and drops only the rest.
- **Hints** crossfade every 5 seconds. They are in src/common/first/Loading/Hints.luau.
- **Cinematic:** only after a teleport into a run, once the loading screen is done. Not when joining the lobby or going deeper.
- **The film is 11.4 seconds:** the doors slam, the screen wakes, the capsule blasts off the boss's desk, tears a hole into space, drifts, lands beside the shop on its moon, and the doors open into light.
- **The doors stay shut until the last shot.** Loose items and the camera never reach them.
- After the film the crew writes its first contract inside the landed capsule. The clock starts once everyone has seen the film, and the real doors open after the contract is read out.

![The landing](../../assets/previews/Film_Landing.jpg)

**To see it:** open `assets/.local/CapsuleRun/CapsuleRun_Work.rbxlx` and press Play. In Studio, K shows the loading screen for ten seconds and L plays the film.

The three pictures were uploaded on 29 December 2026 with Thac's approval, as 92524182953050, 120061748386035 and 125666372062178. If one fails to load, the screen uses a plain red and navy background. The DoubleG icon is uploaded as asset 80922005758859, as Thac asked. Picture 1 is Thac's reference with the text removed, and it still shows a lift instead of a capsule. Pictures 2 and 3 are photos of our lobby.

| Check in Studio | Result |
| --- | --- |
| Desktop and iPhone 13 size | Everything fits, and Skip is a full thumb high |
| Skip, crossfade, hand-over to the film | Work |
| Time on Thac's PC | 8.9 seconds the very first time, 4 seconds on a repeat |
| New film in real time | 60 fps, worst frame 19 ms, clean hand-over, no errors |
| New film: Skip, respawning, reduced shaking | Camera, prompts and UI came back each time |
| First film: a script error, reduced flashing | Everything came back. **Not repeated with the new film.** |
| Not tested | Real teleports, a really slow connection, two or more players, a tablet, a real phone, a controller |

The low effects option waits for the Flare step. The old prototype in the cloud place does not have the loading screen, because the default Rojo project was left alone.

## The original plan

Two stages: a light 2D screen that appears at once, then a short cinematic inside the capsule. The same cinematic is reused when a party launches from the lobby.

## Decisions made

| # | Question | Approved answer |
| --- | --- | --- |
| 1 | Is the 8.4 second cut below right? | Yes. It can be trimmed after the rough version. |
| 2 | Should people see the full cinematic every time they join? | Full the first time, then Skip appears as soon as the lobby is ready |
| 3 | Is a text logo fine for now? | Yes. The project has no logo image yet. |
| 4 | May six new sounds be made with ElevenLabs? | Yes, after the rough version works. They cost a few credits and stay on this PC until uploads are approved. |

## When each part plays

| Moment | What plays |
| --- | --- |
| Joining the game | Stage 1, then the full cinematic, ending in the lobby |
| Launching from the lobby | Shots 1 to 4 in the lobby, a still card during the teleport, then shots 4 to 6 in the run server |
| Going deeper | No camera takeover. The real capsule window shows shots 4 and 5 while players walk around. |
| Returning | Shots 4 to 6 only |

Players still in the lobby see the existing launch effect from outside, unchanged.

## Stage 1: instant screen

It runs from ReplicatedFirst, replaces the Roblox loading screen and uses no images.

- **Logo:** YOU ASKED FOR THIS! as a stamped company form on dark charcoal.
- **Counter:** a mechanical counter that reads PARTS CHECKED 06 / 14. It counts the real files Stage 2 needs, one at a time. No percentage and no fake progress.
- **Notices:** a new one every 3 seconds. Examples: "Please keep all limbs you wish to keep inside the capsule." "Your seat is also your flotation device. Do not test this." "The dinosaur has been spoken to."

It shows for at least 1.5 seconds so it never just blinks past, and at most 12 seconds. Missing files are skipped.

## Stage 2: shot by shot

8.4 seconds in total.

| Shot | Time | What the player sees | Camera | Light and sound | Effect |
| --- | --- | --- | --- | --- | --- |
| 1. Doors slam | 0.0 to 1.2 | Inside the capsule. The doors slam shut and a mug hops on its shelf. | Low, facing the door, one small jolt | Warm to dim. Heavy door slam. | None |
| 2. It wakes up | 1.2 to 2.4 | The status screen needle twitches. The lamp flickers twice. | Close on the screen, slow push in | Only the lamp flickers, never the whole screen. Engine cough. | **Sparks** from the control |
| 3. Up, then down | 2.4 to 3.6 | The capsule shoots off the desk, hangs still for a moment, then drops. Pens and paper float. | Outside for the launch, then inside for the float | Lift-off blast, half a second of silence, then wind | Reuses the launch fire |
| 4. Between worlds | 3.6 to 6.4 | Strange places pass the door gap: a giant supermarket aisle, an office underwater, a freezer of chickens in ties, a car park on the moon | Fixed on the gap, slight sway | Each world has its own colour. Whoosh for each. | **Reality tear** between worlds |
| 5. Brakes | 6.4 to 7.4 | Everything on the shelf flies forward | Leans forward, one shake | Long squeal, then a small, polite ding | None |
| 6. Arrival | 7.4 to 8.4 | The doors open into bright light and drifting paper | Glides out and blends into the player's own camera | Mint light, music of the new place | **Arrival burst** |

**If loading is slow,** shot 4 repeats. Its last world leads back into its first, so there is no visible cut. **If loading is done early,** a Skip button appears and jumps to shot 6.

## Crossing to another place

Roblox does not run scripts on the screen shown during a teleport, so nothing can move there. That gap gets a still card that matches shot 4: doors shut, room name and "PLEASE HOLD ON. THEN HOLD ON MORE." The new place shows the same card first, then carries on with shot 4. How long the gap lasts can only be measured in a published test.

## What it needs

| Item | Source | Status |
| --- | --- | --- |
| Capsule interior | The grey-box room from the [capsule plan](CAPSULE_RUN.md) | To build. A simple stand-in is used until then. |
| Capsule outside | Existing lobby models | Ready on this PC |
| Four small worlds | Simple shapes, seen for 0.7 seconds each | To build |
| Launch fire, smoke and torn edges | Capsule launch effect | Ready |
| Lift-off sound | Existing Blast sound | Ready |
| Door slam, engine cough, wind, whoosh, brakes, ding | ElevenLabs | To make, 6 sounds |

**Three Flare effects,** added only after the rough version is approved: sparks, reality tear and arrival burst. All three start from textures the launch effect already uses.

**No uploads.** Models, textures and sounds only show on this PC until uploads are approved. The rough version therefore uses plain parts and runs without any of them.

## Rules it follows

- **Nobody gets stuck.** Stage 1 ends after 12 seconds. The whole sequence ends after 45 seconds, whatever is still loading.
- **Everything is put back.** One cleanup restores the camera, controls, lighting and UI. It runs after finishing, skipping, a timeout, a respawn or an error.
- **A failed teleport** opens the doors back in the lobby: "The capsule came back. Nobody knows why."
- **The server never waits for the cinematic.** It starts a contract once players have really loaded, using Roblox's own signal for that, with a time limit.
- **Light on the phone.** The set is small, exists only on the player's device and is removed afterwards.

| Option | Effect |
| --- | --- |
| Reduce shaking | No shake or lean. On by default when the player's Roblox reduced motion setting is on. |
| Reduce flashing | The lamp dims once and worlds fade into each other |
| Low effects | No Flare, flat pictures for the worlds, one light. Chosen automatically on slow devices, or by hand. |

Flicker stays below three flashes per second in every version, and the full screen never flashes.

## Build order after approval

1. Rough version with plain parts, simple light and the real timing. **Stop for your review.**
2. Sounds.
3. The three Flare effects.
4. The real capsule, once step 1 of the capsule plan exists.
5. The teleport crossing, once both places exist.

## Testing

| Case | How |
| --- | --- |
| Fast loading | Everything ready at once. Skip must appear and work at any moment. |
| Slow loading | Added delay and the Studio network simulator. Shot 4 must loop cleanly. |
| Missing files | Broken file names. Stage 1 must carry on. |
| Respawning | Reset the character during each shot. Camera and controls must return. |
| Teleporting | Studio can now test this between places of one game. The real gap needs a published private test. |
| Phones | Device simulator for layout. A real phone for speed. |

## Risks

| Risk | Plan |
| --- | --- |
| The cinematic makes joining slower | The lobby loads behind it. Measure joining with and without it. |
| It gets boring on repeat | Skip, the short version when returning, and new notices |
| Blocking controls needs a Roblox setting that scripts cannot change | Thac turns on one Workspace setting. Until then, players are held in place instead. |
