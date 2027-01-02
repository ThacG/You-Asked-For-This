# Ability and item effects

A plan from 2 January 2027 for section 18 of the [big update](BIG_UPDATE.md). **Twelve are built since:** bubble wrap, glue bottle, grappling stapler, desk fan, inflatable boss, letter opener, emergency slide, revolving doors, Overtime, the stamp, paper storm and swap shift. What was really built stands in their briefs, vfx/Gear*/BRIEF.md, and the marks in [ratings](../RATINGS.md#effects). For the others the times, sizes and budgets below are proposals. Each effect still gets its own BRIEF.md, a picture that passes and its marks, as in the [VFX workflow](../VFX_WORKFLOW.md). Target 9, never below 8.5.

## What the study showed

- **Seen:** titles of all 34 videos on the channel's video and shorts pages, descriptions and chapters of 10 of them, 12 covers, 30 stills on flare.klerbuilds.com, its front page, both update pages, the beginner guide and the Story Method, and the guides of Flare 2.0 itself. **Sources:** [Channel](https://www.youtube.com/@KlerBuilds) · [Full workflow](https://www.youtube.com/watch?v=Gxi1sEUyLd0) · [Seven effects by Opus 5.6](https://www.youtube.com/watch?v=1WkLtkcp-7M) · [Opus against Astra](https://www.youtube.com/watch?v=H_xTWdPIbH0) · [Flare](https://flare.klerbuilds.com/) · [Story Method](https://flare.klerbuilds.com/guides/story-method/) · [Beginner guide](https://flare.klerbuilds.com/guides/roblox-vfx-with-claude/) · [Flare 2.0](https://flare.klerbuilds.com/updates/2.0/) · [Flare 1.7](https://flare.klerbuilds.com/updates/1.7/)
- **Watched in full on 2 January 2027:** the full workflow and Opus against Astra, with sound, by Astra and Claude Code. What they taught is in [rounds after the first version](../VFX_WORKFLOW.md#rounds-after-the-first-version). Measured there: the lead-in is five to eight times as long as the hit, the hit itself takes 0.1 to 0.3 s from nothing to full size, the floor follows a little later than the flash, the figure can be seen again 0.5 to 1 s after the peak, and something cools down for about a second longer. Check every beat list below against these numbers before it is built.
- **Why the stills look so good:** one object of real geometry with its own outline (clock, crystals, shrine) and several times the caster's height. One colour family, nearly black surroundings, white only in the hottest tenth. The floor always answers with slabs, cracks or glowing seams. Beams have a white core inside torn strands of different length. Haze fills the air, small bits float at several depths, and the caster stays a plain, readable shape.
- **Why the takes get good:** the first takes are much weaker. His two rounds of notes ask for more scale, haze, small particles and details, and a reaction of the body. His example for beginners stops everything for 0.1 s before the release. "The Last Second" has 534 meshes and 36 pictures, but that is a cutscene on an empty stage. We cannot afford that in a run, and our maps are bright, full and seen in the first person.

| What makes it look good | Flare 2.0 tool |
| --- | --- |
| Solid pieces that break, shards, slashes, cracks | `geo` (voronoi_fracture, arc_slash, sweep_ribbon, crater_slab), `branches` for cracks, own meshes |
| Ink, toner and dust that really flow | `sim.bake_fluid_flipbook` with `cel_steps` for comic bands, `shader.bake_flipbook` |
| Steam and heavy smoke with a lit side, burning paper | `gasfire.lit_reel` + `dye`, `gasfire.bake` |
| Torn energy and ribbons that bend and rip | `surface.bands`, `shader.bake_shader` for scrolling textures, beams |
| Air around a glow, slashes that follow a swing, paths round pillars | `haze`, `wake`, `routing` |
| A hole with real depth | `rift`. Needs "Allow Mesh / Image APIs" in the experience settings, so nothing here depends on it |

**What holds our own effects below that.** They pass the gate with 8.2 to 8.7 and tell good stories. Judged from our captures, briefs and code:

- The big moment is mostly a flat picture that faces the camera. The hit of the capsule run is one yellow star, the crash eight dust clouds and a crack picture on an unbroken floor.
- The main thing does not change while it lives. It grows and fades. Only the capsules in the lobby have a real character.
- Light rarely reaches the room. The dragon's fire leaves the grass beside it dark, the crash has no light of its own.
- Few sizes. Big soft clouds and small chips, little in between. CapsuleLaunch fills its lower half with cream smoke of one brightness, and much of the joke is hidden behind it.
- No held breath before hits in a run, and no frame that freezes the hit. Tornado is the nearest to the goal: lit side, dark side, debris, floor skirt. It lacks a floor that breaks.

## What makes an effect insane

Check on a recording at normal speed, in a dark corridor and in the bright desert.

1. **Outline.** At the peak, filled with one colour and as small as a thumbnail, it still says what it is.
2. **One star.** One object is at least three times as big as the next. It is a mesh, not a picture.
3. **The star changes.** Its surface cracks, tears, soaks or burns at least twice while it lives.
4. **Still before the hit.** Everything stops for 0.08 to 0.25 s. Nothing drifts.
5. **Inward, then out.** The last thing before the hit is a pull towards the centre.
6. **Hit in two frames.** From nothing to full size in 0.06 s or less, overshoot, settle. Nothing big moves at one steady speed.
7. **Impact frame.** One drawn ink frame of at most 0.06 s, once per cast, never white.
8. **Three sizes.** Large forms, middle pieces and fine specks at the same moment, unevenly spread.
9. **The world answers.** Floor, nearest wall and loose things react within 0.05 s after the hit, strongest in the direction of the blow.
10. **Light lands.** Floor, walls and bodies change brightness, and the light comes from the brightest thing.
11. **Colour script.** At most three colours plus ink. One of them appears for the first time at the hit. Full brightness covers less than a tenth of the picture.
12. **Dark pockets.** Caster, monster, marked area and the way home can be found in every frame.
13. **Everything has a cause.** You can point at what threw each scrap, spark and drop.
14. **An end that ages.** Three layers leave at different times, and the last detail echoes the first beat as a small joke.

## Rules for all ten

- **Times.** 0 is the cast the server accepted. **HIT** is the moment the server decides. The server sends both, every client draws to them. Only the caster's own hands may begin earlier. A refused cast shows a jammed rubber stamp on the slot, nothing in the world.
- **First person.** The player keeps camera and controls. Hands play a pose with a clear outline. The middle 60% of the view stays open. At most one push of the camera per cast, 0.2 s, and the view widens by 6 degrees at most.
- **Our material.** Ink, paper, staples, punched cards, toner, receipts, red tape. Energy colours are **carbon-copy violet** (#6B3FD4) and **highlighter orange** (#FF8A3C), warm ivory for the hottest core, charcoal for ink. Mint, yellow, red and blue keep their meaning.
- **Nobody is hurt for real.** Monsters are flattened, stuck, stamped and blown away like cartoons. Staples and tape hold clothes and shadows, never pierce a body.
- **Reduced.** "Less motion": no push, no speed lines, half the particles, the star still lands on HIT. "Fewer flashes": no impact frame, no light jump, the same moment as a dark outline. Phones: half the particles, no second smoke layer.
- **Budget** per cast is written as parts / particles alive on a computer / beams / lights. Lights have no shadows. Textures are 512 unless the star needs 1024, all effects together at most 24 new pictures. Every cast sits in one folder, and leaving, a knock-down, a new contract or the end of the cast removes it and gives back camera, light and speed.
- **Code.** We write our own Luau in src/run/client and use Flare to bake the art. Flare's own modules may run in the game but never lie in this repository. Glass hides particles and a see-through floor is drawn over them, so Fx's matt floor comes first.

## The eleven abilities

### 1. Overtime · 10.3 s, attached, one avatar wide, trail 14 studs

You slam your time card into a clock that is not there. The day gets longer, and you run on receipts and spite. Then the clock wants it back.

| Time | Beat | What happens | Sound slot |
| --- | --- | --- | --- |
| 0 | Trigger | The card slams into a brass punch clock in your left hand, chads spray | OtPunch 0 |
| 0.15 | Buildup | You crouch, scraps slide towards your heels, one still moment from 0.25 | OtInhale 0.15 |
| 0.35 HIT | Break | Speed on. Two punched tapes crack out behind your shoulders, the floor keeps two skid marks and a fan of toner | OtGo 0.35 |
| 0.35–6.35 | Run | Each step throws chads and a smoky ink footprint. The tapes fray every two seconds and smoulder orange in the last two | OtTick from 4.35 |
| 6.35 | Back | Speed off. The tapes rip and fall. Panting until 10.35 with two steam puffs per breath, and one last chad lands on your nose | OtRip 6.35, OtPant |

- **Colour and light:** Ivory tape, ink, orange only when it burns out. No red, because nobody is in danger. Loose paper within 5 studs turns after you. A weak orange light at the heels in the last two seconds.
- **You see:** pumping hands, ink speed lines in the outer fifth of the view, shorter and rougher near the end. **Others see:** a leaning runner with two long, unequal ribbons and a low dark wake.
- **Reduced:** no speed lines, one tape, a clock on the slot shows the time. **Budget:** 5 / 60 / 4 / 1. **Flare:** `surface.bands` for the tapes, `shader` for speed lines, `lit_reel` for steam.

### 2. Stamp of approval · 3.2 s, stamp 14 studs wide and 20 high

Head office has looked at the problem. A wooden stamp as big as a house comes down, twists once to be sure and leaves. What lies under it is approved.

| Time | Beat | What happens | Sound slot |
| --- | --- | --- | --- |
| 0 | Trigger | You raise a small stamp. A red, dashed frame marks the real area on the floor | StUp 0 |
| 0.25 | Buildup | A square shadow darkens from the edges. Dust and small loot tremble and lean inward. The wet rubber face slides out of a blot of ink above. **Still from 0.72:** it hangs, and one drop of ink stands in the air | StCreak 0.25, silence 0.72 |
| 0.90 HIT | Break | Down in 0.06 s, stretched, then squashed. Impact frame, the floor sinks a hand deep, eight slabs rise around it, ink shoots out of four uneven gaps. **1.15:** It twists twice by 6 degrees and grinds the slabs | StSlam 0.90, StGrind 1.15 |
| 1.55 | Back | It lifts, strings of ink stretch and snap. The print APPROVED shines wet, dries, flakes. A flat monster gets a small mint tick on its back | StPeel 1.55 |

- **Colour and light:** Red only for the frame until HIT, violet stamping ink appears first at HIT, mint only for the tick. The nearest wall gets ink spray as high as it stands close. The shadow is the light: The area darkens by half, then one ivory rim light along the floor at HIT.
- **You see:** your fist lands at the same moment, and the handle fills the upper half of the view for 0.3 s only. **Others see:** a tower with a turned wooden handle that reads from across the map. Colleagues in the area bounce on a springy ring of ink at HIT. **Low rooms:** under 24 studs only the lower part and a short handle come out of the ceiling blot, so nothing cuts through the roof.
- **Reduced:** no push, no impact frame, slabs rise slowly. **Budget:** 14 / 110 / 4 / 1. **Flare:** own stamp mesh, `geo.crater_slab` and `voronoi_fracture`, `sim` with comic bands for ink, `shader` for wet to dry.

### 3. Paper storm · 7 s, column 9 wide and 12 high

Every form you ever filled in comes to protect you. They fly like a flock, not like a whirlwind. When nobody is looking for you any more, they simply stop working.

| Time | Beat | What happens | Sound slot |
| --- | --- | --- | --- |
| 0 | Trigger | You throw a stack of paper up. The sheets hang above you | PsThrow 0 |
| 0.35 | Buildup | They fold into birds one after the other and tilt towards you. Still for 0.1 s | PsFold 0.35 |
| 0.60 HIT | Break | Hidden now. Two flocks dive, cross and close around you, with a slap of wind over the floor | PsWrap 0.60 |
| 0.6–6.0 | Lives | The flocks pass through each other, tear and refold. Gaps open and close, but only darkness shows inside | PsFlock loop |
| 6.0 | Back | Visible now. Every sheet stops dead for 0.2 s, then all drop flat. One has a doodle of the monster | PsDrop 6.2 |

- **Colour and light:** Ivory outside, charcoal inside, a few blue carbon sheets as information: that is where you went in. Papers and curtains within 8 studs flap in turn. No glow, but a moving shadow on the floor.
- **You see:** a calm eye. Sheets cross only the edges, one brushes past each second, and a soft paper border says that you are hidden. **Others see:** a ragged, leaning flock with wings at its outline, never your feet or name tag.
- **Reduced:** a slow, closed paper cocoon without crossing sheets. **Budget:** 12 flock meshes / 90 / 0 / 0. **Flare:** own bird and sheet meshes in clumps of 12, `shader.bake_flipbook` for folding sheets, `sim` for the slap of dust.

### 4. Swap shift · 1.4 s, as tall as each body, works up to giants

Two punch cards trade names, and the world believes the cards. Both of you are folded flat, pulled past each other and opened again in the wrong place.

| Time | Beat | What happens | Sound slot |
| --- | --- | --- | --- |
| 0 | Trigger | You flick a card, blue corner marks close around the target | SwFlick 0 |
| 0.15 | Buildup | Ink outlines creep up both bodies from the floor. **Still from 0.37:** both are flat black cut-outs | SwInk 0.15, silence 0.37 |
| 0.45 HIT | Break | Places traded. Both cut-outs are torn to strips that shoot past each other on two different curves. **0.57:** The strips slap together, the body pops out with an overshoot, scraps fly on in the old direction | SwTear 0.45, SwPop 0.57 |
| 0.9–1.4 | Back | A paper outline stays standing at each old place, then folds over. Two punched holes click shut | SwClick 1.2 |

- **Colour and light:** Charcoal and ivory, violet only inside the strips from HIT, blue for the marks. A dent of dust in the shape of the arriving feet, deeper under a giant. A short violet light at both ends.
- **You see:** a violet ink wipe from left to right over the whole view for 0.08 s exactly at HIT, then your hands unfold. **Others see:** two crossing bundles of strips, the size of the bodies.
- **Reduced:** the wipe becomes a fade of 0.2 s, no flight of strips. **Budget:** 10 / 60 / 8 / 2. **Flare:** `geo.sweep_ribbon`, `shader` for tearing edges, `branches` for the rising ink.

### 5. Hundred-hit shift (anime) · 3.6 s, up to six monsters within 40 studs

You uncap the fountain pen. For one second you are everywhere and nothing happens, which is the frightening part. Then you put the cap back on.

| Time | Beat | What happens | Sound slot |
| --- | --- | --- | --- |
| 0 | Trigger | The cap is pulled, colours near you fade to paper | HhCap 0 |
| 0.35–1.43 | Buildup | Six blinks, 0.18 s apart. Each leaves an ink double in another pose and a thin, empty stroke on the monster. **Still from 1.43:** you stand behind the last one with your back to it. Doubles and monsters stand still for 0.6 s. **2.03:** The cap clicks on | HhDash 1 to 6, rising, silence 1.43, HhClick 2.03 |
| 2.05 HIT | Break | All strokes fill and burst at once, outwards from the last to the first within 0.12 s. Impact frame, and six crescents of ink as high as the monsters | HhBurst 2.05 |
| 2.4–3.6 | Back | The doubles run down like wet ink. Ink rain. A receipt floats past: 100 | HhRain 2.4 |

- **Colour and light:** Charcoal strokes on ivory, violet first at HIT. No red at all, so it never looks like blood. Each crescent cuts a seam into floor and walls that lifts tiles along it. Lamps dim by a third until HIT.
- **You see:** the view glides to each place in 0.06 s and keeps your own viewing direction, no turning. **Others see:** six frozen drawings of you between the monsters, and a clear line of travel.
- **Reduced:** the view stays where you began and changes once at 1.43 with a fade. **Budget:** 24 / 120 / 6 / 2. **Flare:** `geo.arc_slash`, `sim` with comic bands for strokes, `branches` for seams, `wake` only if the last swing keeps its keys.

### 6. Going up · 8 s, platform 9 wide, shaft up to 24 high

Somebody pressed the button three floors down. The building delivers the lift anyway, with the wrong music.

| Time | Beat | What happens | Sound slot |
| --- | --- | --- | --- |
| 0 | Trigger | You press a brass button that pops out of the floor. Yellow stripes frame the platform | GuDing 0 |
| 0.2 | Buildup | Three bumps from below, each higher and sooner. Tiles jump, dust shoots from the joints. **Still from 0.62:** the tiles lie flat again | GuBump 0.2, 0.42, 0.56, silence 0.62 |
| 0.70 HIT | Break | The lift bursts out with the floor on its roof, slabs slide off to one side, scissor arms and cables unfold. **1.6:** It stops too hard, everybody hops a little, the gate rattles open | GuBurst 0.70, GuStop 1.6, GuMusic |
| 7.0–8.0 | Back | It sinks, jerks, sinks. The last tile is pushed on crooked | GuDown 7.0, GuTile 7.9 |

- **Colour and light:** Ivory and worn steel, yellow frame because you can use it, warm lamp inside. The sparks are orange. Slabs keep lying until it goes down. The cabin lamp swings once and throws the moving pattern of the gate on the walls.
- **You see:** the floor indicator counting in front of you, dust falling past the edge, never a wall in your face. **Others see:** a chunky cage on folding arms, a landmark for the whole room.
- **Reduced:** one bump, a softer stop. **Budget:** 18 / 90 / 2 / 1. **Flare:** own lift mesh, `geo.voronoi_fracture` for the tiles, `lit_reel` for dust from the joints.

### 7. Fire drill · 7 s, rings out to 45 studs

It is only a drill, but nobody told the monsters. The bell shakes itself off the wall, the ceiling rains, and everything with claws leaves in an orderly line.

| Time | Beat | What happens | Sound slot |
| --- | --- | --- | --- |
| 0 | Trigger | Your elbow breaks the little pane, cardboard bits fly | FdGlass 0 |
| 0.3 | Buildup | Five bells swell up on walls or posts one after another. Pipes knock towards the middle. **Still from 0.70:** a single drop falls | FdPipe 0.3, FdDrop 0.70 |
| 0.80 HIT | Break | Monsters turn and leave. The bells hammer, drawn sound arcs hit the walls, sprinklers open from the inside out | FdBell 0.80 |
| 0.9–5.5 | Lives | Curtains of rain with gaps, splashes, flames die with steam. A paper figure on a stick leads each monster out | FdRain loop |
| 5.5–7 | Back | One sprinkler after the other dries, a bell falls off and rings once more | FdLast 6.6 |

- **Colour and light:** Water pale blue-grey, ivory figures, red only as the painted bells. No mint arrows, because mint leads to the capsule. The floor gets darker and shiny in growing patches and dries in the same order. Lamps pulse slowly, at most twice a second.
- **You see:** drops on the outer edge of the view, the bell still shaking in your hand. **Others see:** rain in clear bands, and monsters with umbrellas over their heads.
- **Outdoors:** the sprinklers rise from the ground like in a garden. **Reduced:** steady lamps, thin rain, no arcs. **Budget:** 12 / 150 / 10 / 1. **Flare:** `shader` for water curtains and sound arcs, `lit_reel` for steam, own bells.

### 8. Ctrl+Z · 1.9 s, path of the last six seconds

You do not run back. The world takes back what you did, one clumsy step after another, and files the mistake.

| Time | Beat | What happens | Sound slot |
| --- | --- | --- | --- |
| 0 | Trigger | Two keys appear under your fingers and are pressed. Dust around you stops in the air | CzKeys 0 |
| 0.12 | Buildup | Your path shows as up to eight pale copies of you, the newest first. **Still from 0.50:** all copies look at you | CzTrail 0.12, silence 0.50 |
| 0.60 HIT | Break | You are back with the old health. The copies fold into each other like a fanned deck, from the newest to the oldest. **0.85:** The last copy closes around you. Dust and scraps fly backwards into their places | CzSnap 0.60, CzIn 0.85 |
| 1.2–1.9 | Back | A dotted outline stays at the undone place, crumples itself and hops towards a bin that is not there | CzCrumple 1.3 |

- **Colour and light:** Blue for the path, because it is information. Mint for a heartbeat where you arrive. Ivory paper. Footprints vanish backwards along the path. A soft blue light runs along it once.
- **You see:** a stack of your last views as framed paper pictures at the edges, and a wipe of 0.08 s at HIT. **Others see:** a fan of blue paper copies that closes towards one point.
- **Reduced:** three copies, fade of 0.2 s. **Budget:** 10 / 50 / 2 / 1. **Flare:** `shader` for halftone copies that dissolve, `geo.sweep_ribbon` for the dotted path, own crumpled paper.

### 9. Final deadline (anime) · charge 0.6 to 3 s, beam 0.9 s, end 2.2 s

You gather every late form in the room between your hands until the paper begins to glow. It does not want to be held. You let go, and the deadline passes through everything. Times from the release R. Charge steps at 1, 2 and 3 s make the ball 1.5, 2.6 and 4 studs and the beam 4, 7 and 10 wide.

| Time | Beat | What happens | Sound slot |
| --- | --- | --- | --- |
| 0 | Trigger | Two sheets crumple between your palms | FdlCrumple 0 |
| 0.2 to R | Buildup | Strips of paper are torn from all sides and wind around a dark core. Violet light leaks through its creases. Each step is a knock, a tighter ball and a wider ring of lifted dust. **Still from R:** the ball shrinks to a third. All strips stand still, light goes out | FdlStep 1, 2, 3 s, FdlSuck R |
| R+0.25 HIT | Break | The server draws the line once. Ivory core, torn violet strands, burning receipts around it with orange tips, thrown out in 0.06 s. Impact frame, one ring of paper at each wall it breaks. **R+0.25–1.15:** The beam bucks, frays and gets thinner in three jerks. Calendar pages tear off along it | FdlBeam R+0.25, FdlRoar loop |
| R+1.15–3.4 | Back | A furrow cools from orange to black, tiles stand on edge, sheets burn out. A single stamp mark at the end: LATE | FdlAsh R+1.3 |

- **Colour and light:** Ink and violet while charging, orange for the first time at HIT, ivory only in the core. The marked lane on the floor is red from the first step, since colleagues fly too. Lamps within 30 studs lean and dim while it charges. The beam lights floor and walls with three lights along it. Each broken wall keeps a torn, smouldering rim.
- **You see:** the ball below the crosshair, at most a quarter of the view high, both hands shaking harder. The beam starts low right and leaves the crosshair free. **Others see:** a small dark figure, the strips from the whole room, then a crooked spear of light.
- **Reduced:** no shaking, the beam grows over 0.15 s and holds steady. **Budget:** 24 / 180 / 14 / 4. **Flare:** `surface.bands` and `shader` for strands, `gasfire.bake` for burning paper, `haze` around the ball, `geo` for tiles and furrow.

### 10. Promotion · 10.5 s, about six times your height under open sky

The letter says you have grown with your tasks. The company means it. The suit holds, the floor does not.

| Time | Beat | What happens | Sound slot |
| --- | --- | --- | --- |
| 0 | Trigger | You open the letter, a brass badge pins itself on. A red frame shows where you will stand | PrLetter 0 |
| 0.3 | Buildup | Two growth jolts to 1.5 and 2.5 times. Each with a pause, a stretched tie and cracks that race outwards. **Still from 0.85:** you look up. Dust hangs | PrGrow 0.3, 0.6, silence 0.85 |
| 1.00 HIT | Break | Full size in 0.15 s, overshoot, knees give in. Ring of slabs, loose things jump, a tie as long as a bus whips round | PrBoom 1.00 |
| 1.0–9.0 | Lives | Each step sinks a hand deep and pushes dust out to one side. Torn clouds of paper drift at knee height and show how big you are | PrStep each step |
| 7.5 | Warning | Buttons pop off, the badge blinks slowly | PrButton 7.5, 8.1, 8.6 |
| 9.0–10.5 | Back | You shrink like a balloon, zigzag, and land. The tie comes down last and covers you | PrShrink 9.0, PrTie 10.2 |

- **Colour and light:** Your own clothes, brass badge, ivory dust. Red only for the frame and for where a foot lands. Everything that can break does, as with the [giants](../GAME_RULES.md). Shadow before light: The area goes dark at HIT.
- **You see:** the view rises smoothly with your eyes. Clouds of paper below, your shoes when you look down, a red print under the next step. **Others see:** the same avatar with heavy, slower steps and a long shadow.
- **Indoors:** see the question below. **Reduced:** one smooth growth, no camera push on steps. **Budget:** 20 / 120 / 2 / 0. **Flare:** `geo.crater_slab`, `branches` for cracks, `lit_reel` for ankle dust, own tie mesh.

### 11. Lunch break (anime) · 6.2 s, everything within 45 studs

Wished for by Thac on 2 January 2027. You press the crown of a pocket watch. Somewhere a gong strikes noon, and the whole world goes to lunch, in the middle of whatever it was doing. You do not.

| Time | Beat | What happens | Sound slot |
| --- | --- | --- | --- |
| 0 | Trigger | Watch in the left hand, the lid jumps open, one tick | LbTick 0 |
| 0.15 | Buildup | Hands of light turn backwards around you, faster and faster, along the rim of a clock face that grows on the floor. Dust and scraps are drawn in. Ticks get closer. **Still from 1.00:** the hands point at twelve, no sound, all colours pale a little | LbWind 0.15, silence 1.00 |
| 1.15 HIT | Break | The dial stands up behind you, three times your height, and its glass cracks once across. A wall of ivory light as thin as paper races outwards, 45 studs in 0.25 s. What it passes turns **steel blue and ivory** and stops. The floor follows 0.1 s later with Roman numerals that burn in and cool | LbGong 1.15, LbFreeze 1.25 |
| 1.4 to the end | Lives | Dust, drops and scraps hang in the air, and move aside when you walk through them. Each of your steps leaves a footprint in colour that fades. What you touch gets its colour back. The big hand creeps over the dial and the crack grows with every second | LbHum loop, LbTick each second |
| The last 1 s | Warning | The dial splits in more and more pieces, colours leak out of the cracks | LbCrack |
| The end | Back | The glass bursts into a dozen large pieces that fall **inwards**, colours rush back from the edge to you, and every shove you gave lands in the same instant. Everybody who was frozen holds half a sandwich for two seconds | LbBurst, LbMunch |

- **Rules:** 4, 5 or 6 seconds within 45 studs, again after 110, 100 or 90. Monsters, colleagues, thrown things, vehicles and the hazards of a place stop. Giants and huge monsters only slow down to a quarter. Nobody who stands still can be hurt. You can walk, carry, take the target out of a monster's hands and shove once each, and the shove lands at the end. The clock of the contract goes on. Not within 16 studs of the capsule and not in the last 20 seconds. Two of them never run at the same time in one place.
- **Colour and light:** Brass for watch and dial, ivory for light, steel blue only from HIT. You are the one coloured thing in the picture. A tint over the whole view alone is not enough, because you would lose your colours too: monsters, people and loot get their own flat colour, and the rest of the world comes from the tint outside.
- **You see:** the watch in your hand as the timer. **Others see:** they stand still, their own view goes blue, and a blurred figure in colour moves through it. Their camera stays free, and they can read who did it.
- **Reduced:** the colours change without a wall of light, no cracks, a plain ring shows the edge. **Budget:** 30 / 90 / 6 / 2. **Flare:** `geo.voronoi_fracture` for the glass, `geo.sweep_ribbon` for the hands, `shader` for the wall of light and the burning numerals.

## Wished for by Thac on 2 January 2027

Thac picked these out of a list of famous anime moves. Only the idea of the move is taken. Names, look, sounds and joke are ours: no names, symbols, costumes, poses or sayings of a series, also not in the shop text. Each one gets its full beat list, brief and picture before it is built, as above. They follow the lessons of the [film study](../VFX_WORKFLOW.md#rounds-after-the-first-version): one peak, a still moment before it, colours held back until it.

**Abilities**

| Name | Joke | What you see | Rules | Differs from |
| --- | --- | --- | --- | --- |
| **Personal space** · level 26 | "Please keep your distance" | You lift a flat hand. Still. A dent runs through the floor in a ring, dust stands as a wall, loose things hang for a blink and are then gone outwards. A bare circle stays, as if swept | 26, 30, 34 studs, again after 70, 62, 55 s. Monsters fly and lie for 2 s, giants slide back 10 studs, huge ones only lean. Colleagues fly without harm. Loose things and thin walls break. Hazards such as rolling rocks turn round | Stamp hits one place in front. Fire drill makes monsters leave and pushes nobody |
| **Sticky note** · level 34 | Yellow notes with "Back in 1 min" | The note slaps on and its corner flaps. On the jump your body folds flat like paper, a yellow streak like a tear in the air runs to the note, and there you unfold out of it. The old place keeps a falling paper figure | 2, 3, 3 notes, 120 studs, each jump 12 s, new notes at once. Notes stick to walls, loot, vehicles, monsters and colleagues and move along. Arrival beside it, on free ground only. Not with the target in hand, not out of the contract | Swap shift changes places with somebody you see |
| **Firm handshake** · level 38 | A performance review | You roll up a sleeve. All sound goes. One plain straight punch, and only then the air: a tunnel of wind with torn rings, grooves in the ground, roofs peel, clouds open at its end. Your sleeve is gone | 60, 80, 110 studs long, 14 wide, again after 95, 88, 80 s. One body in front of the fist takes all of it: flies to the end of the tunnel and lies 5 s, giants 15 studs and 2 s. The rest in the tunnel is blown along. Breaks everything that can break. Colleagues in it fly, without harm | Hundred-hit is many small ones. Deadline is light and has to be charged |
| **Out of office** · level 44 | The automatic reply | A swirl turns round one eye of the helmet and pulls you in until only an outline of ink and grid lines is left, with a hole through it. Monsters reach through you and look at their hand | 4, 5, 6 s, again after 85, 78, 70 s. Through monsters, props and walls inside the map. Whoever is inside something at the end is put at the nearest free place. Nothing can be picked up meanwhile. Looking at a loose thing while casting files it away: it is gone from the world and comes out with the next cast. Never the target, a colleague or a monster. Whatever is filed away at the end of the contract counts as left behind | Paper storm only hides you |
| **Conflict of interest** · level 48 | Approved and declined at the same time | In one hand a red form with a seal, in the other a blue one. They pull at the room from two sides, then touch: all colours leave, a still black and white moment, and a violet ball as tall as a house rolls off without a sound. Behind it there is a clean round cut through everything, with edges that still glow | Ball 9, 11, 13 studs wide, 90 studs far, 40 studs a second, again after 130, 120, 110 s. Props, loot, walls and roofs in its way are gone, and lost loot is lost pay: it says how much. Monsters are sent to the far edge of the map and come back after 20 s, giants after 8 s, huge ones lose 6 s. Colleagues are thrown aside, without harm. The target is never erased, it is thrown aside too. It ends before the capsule | Deadline pushes and scorches, this one deletes |

**Items**

| Name | Joke | What you see | Rules |
| --- | --- | --- | --- |
| **Triple espresso** · level 12 | A paper cup with far too many warnings. A pill is out, see [all ages](../ALL_AGES.md) | One gulp, the eyes go wide, hair and straps stand up, steam out of the ears, a short trail of coffee brown ink. At the end a yawn that bends the whole body | 1, 2, 2 cups. 15, 15, 18 s without getting out of breath and 30% faster, then 6, 5, 4 s at 70% speed and without running. Does not add up with Overtime: the faster one counts |
| **Staff entrance** · level 36 | The sign says "Staff only" | A grey office door falls flat from above, stands up and dusts itself off. Light from the capsule falls out of the gap, you see its inside. At the end it locks itself, and the handle comes off | 1, 1, 2 doors. Open after 2 s for 10, 12, 14 s, in both directions, for everybody, monsters too. Loot for two goes through only when both carry. The target may go through, but then the door closes behind it. Not in the last 20 s, not where the ceiling is too low |
| **Immortality clause** · level 48 | Small print that nobody has read | A contract with a glowing orange seal on your back. When you go down everything stops for a blink, the contract unrolls round you, signs itself and burns up as a pair of paper wings that carry you back on your feet | Once in a run for each player, by itself. Up with full health. 20, 25, 30 s: 20% faster, no getting out of breath, blows take half. Monsters near you stumble back 12 studs. Does not work when the capsule leaves. Shown to the crew, so that nobody runs to help for nothing |
| **Notice of termination** · Mythic, by quest | A dismissal letter with four carbon copies | A black clipboard with a form. You write a name, the letters burn in violet one after the other. A stamp of a clock with 40 seconds hangs over the one it means, for the whole crew to see. At zero everything round it goes quiet, a cardboard box falls into its arms with a plant and a mug, it hangs its head, waves and walks out through a door that was not there. Only its mug stays | Once in a run for each player. The name is picked from the kinds of monster that were met in this contract, or typed: it has to be a kind that is there. The nearest of that kind is meant. After 40 s it is out for this contract and nothing takes its place. Until then it is as dangerous as ever. Big and huge ones, the target and colleagues who play a monster are immune, and then the form is not used up. Nobody dies, they are let go |

**Shared with what exists.** Personal space and Firm handshake use the shove of bodies, the broken floor and the dust. Sticky note and Out of office use the safe place search of Swap shift. Staff entrance is a pair of Revolving doors with one fixed end. Conflict of interest uses the crescent cut of the letter opener.

## The ten items

| Item | Better with an effect? |
| --- | --- |
| Bubble wrap | Yes, small. The foil breathes and catches the light. On the hit the bubbles burst as a wave from the point of impact, with drawn pop stars and scraps that bounce |
| Glue bottle | Yes, mostly surface. The puddle swells, shines and pulls strings on every foot. Strings that snap tell you when you are free |
| Grappling stapler | Yes. Clip after clip hooks in along the path, the chain whips, goes tight and throws sparks at the wall. A staple mark stays |
| Desk fan | Yes, quiet. Ink wind lines and carried scraps show reach and direction, with no glow. This is information the player needs |
| Inflatable boss | Yes. Creases vanish while it swells, seams strain, then a burst into rubber rags and a long raspberry of air. The last rag wears the moustache |
| Emergency slide | Little. Dust and a slap where each segment unrolls, squeaks with small scuffs. The model does the rest |
| Revolving doors | Yes. A thin sheet of turning shadow between the wings, paper sucked in at one side and out at the other. Blue seams belong together |
| Company magnet | Yes. Iron filings draw the field lines in the air and on the floor, loot trembles before it flies. No lightning |
| Letter opener of legend (anime) | Yes, in full, with its own brief. 1.2 s: drawn 0, still 0.25, HIT 0.35. A crescent 12 studs wide with an ivory edge and torn violet paper behind it. Cut walls slide apart along one clean line half a second later. `geo.arc_slash`, `wake` |
| Forbidden stapler scroll (anime) | Yes, in full, with its own brief. 3.5 s: scroll 0, ink seals write themselves 0.3, still 1.2, HIT 1.4. Staples the size of doors rain down unevenly and hold shadows to the floor. Seals are torn forms with signatures, not a round magic circle |

## Shared pieces

Build once, with a size, a seed and a colour. Nothing below may be the star of an effect.

| Piece | What it is | First needed by | Used again by |
| --- | --- | --- | --- |
| Impact frame | One inked frame for the caster, 0.06 s, with a dark outline version for "Fewer flashes". Never twice within a second | Stamp | Hundred-hit, Deadline, Promotion, opener, scroll |
| Broken floor | Slabs in three sets, tilted rim, branching cracks, in the colour and material of the floor below. Also for walls | Stamp | Going up, Deadline, Promotion, crash of the dinosaur |
| Ink splash | Jet, crown and drops with comic bands, plus wet marks that dry and flake | Stamp | Hundred-hit, Swap, scroll |
| Dust and steam | A lit, heavy roll along the floor with a clear direction, and small puffs for breath and steam | Stamp | All but Ctrl+Z |
| Energy ribbon | Core, torn strands and edge scraps on a curve, scrolling along it, can rip | Overtime | Deadline, Swap, opener |
| Speed lines | Uneven ink wedges at the edge of the view, looking drawn by hand | Overtime | Hundred-hit, Going up |
| Paper debris | Meshes flat, curled, torn and crumpled, and a turning flipbook for far away | Overtime | All |
| Ink double | A copy of a body in its pose as a flat drawing. Dissolves, tears or runs | Swap | Hundred-hit, Ctrl+Z |
| View wipe | 0.08 s of ink across the view at a jump, or a soft fade | Swap | Ctrl+Z |
| Light knock | Light that jumps and decays in steps, and lamps of the room that dim | Stamp | All |

## Order

Every effect goes through the same loop: brief, picture that passes, grey version with the right times and server moments, art, recording in a dark and a bright place from both views, fresh eyes, two rounds of notes, phone. His first takes needed those two rounds as well.

1. **Stamp of approval and Overtime first.** The list already names them for the first round. The stamp tests the big hit, the floor, ink and impact frame. Overtime tests hands, ribbon and a long effect in the first person. Together they make 8 of the 10 shared pieces. Bubble wrap and the stapler come with them.
2. Swap shift, then Ctrl+Z. They share the ink double and the wipe.
3. Paper storm and Going up.
4. Hundred-hit shift and the letter opener, then the scroll. By then every piece they need is proven.
5. Fire drill, Final deadline, Promotion. They touch the whole map and need the most tests with four players.

## To decide

- **Budget.** The workflow allows 14 effect parts per place and nothing past 130 studs. Proposal: 14 per normal cast, 24 for Hundred-hit, Deadline, Promotion and Going up, 60 per place. The newest big cast wins and older ones lose their scraps first. The beam may be drawn to the end of the map. Measure on a phone before that is fixed.
- **Hundred-hit:** may the server really move the player six times, or does only the picture travel? The brief works with both. The second is safer for walls and for the stomach.
- **Promotion indoors:** grow only as high as the room allows, or not at all? **Lengths** that section 18 leaves open are guesses: hiding for 5.4 s, the lift for 5.4 s above, rain for 4.7 s.
