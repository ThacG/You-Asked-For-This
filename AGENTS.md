# DoubleG Studio · You Asked For This!

Thac and Mint's original Roblox co-op game serves 1–4 players. A capsule carries the crew from one absurd contract to the next. Players explore, finish an objective, evade hazards and get back to the capsule before closing. Preserve the tension, workplace comedy, cooperative rules and existing mechanics unless asked to change them.

## Start here

- Inspect Git status, branch, remotes, local changes and applicable instructions first. Read [progress](docs/ai/CURRENT_STATE.md), [game rules](docs/GAME_RULES.md) (keep them true whenever a rule changes), [design](docs/DESIGN.md), [architecture and setup](docs/DEVELOPMENT_SETUP.md), [assets](docs/ASSETS.md) and affected source before substantial changes. Separate plans from shipped behavior.
- Codex and Claude Code alternate on this project and this file is canonical for both. Start each session with the [handover](docs/ai/HANDOVER.md) and check the actual repository against it. Before finishing meaningful work, update the handover, [current state](docs/ai/CURRENT_STATE.md) and [tasks](docs/ai/TASKS.md). Record lasting choices in [decisions](docs/ai/DECISIONS.md). See [project context](docs/ai/PROJECT_CONTEXT.md) and [toolchain](docs/ai/TOOLCHAIN.md).
- Extend existing systems and preserve the other agent's work and configuration. Verify inherited claims and never repeat a completed generation. Both agents may work at the same time: the lead owns the main folder, Studio and Blender, the helper gets its own worktree, branch and list of files.
- Claude Code is the primary developer. **It always uses Codex when there is usage left (Thac, 31 December 2026)**, also in a Studio run and without asking, for large, independent tasks and following [working together](docs/ai/TEAMWORK.md):
  - At most one Codex run is active at any time, pictures included. Check the usage left with `python scripts/codex_usage.py` before each one.
  - gpt-6.3-astra at medium reasoning and standard speed. High reasoning is only for genuinely complex problems.
  - Combine related tasks into one session and give it only the context it needs. Do trivial fixes, documentation and routine testing yourself.
  - The last 20% of the five hours belong to rating sounds and music. scripts/codex_job.sh keeps them free. Codex rates first with scripts/quality/judge.py, Antigravity is the fallback.
  - At the usage limit, note the reset time and keep working. The stopped work may be picked up automatically after the reset, one job at a time.
  - Every quality gate and check in this file applies to delegated work too.
- Finish the tasks Thac gave, then stop and report. Do not go on to other things from the plan, or run around the clock, unless Thac says so. Asking is fine. (Thac, 30 December 2026)
- Work independently within scope. Reuse working systems, diagnose failures, try safe alternatives and continue independent work. Report material assumptions, evidence, blockers and the smallest manual step left. Keep docs and progress current, including tools, verified work, open tasks and next milestone.
- Read the installed skill and relevant local guide before using any purchased tool. Discover paths at run time and confirm syntax with local help. Prefer the following tools when suitable. Explain unavailable capabilities and fallbacks. Use native Luau, UI, lighting or tweens when simpler. Greybox layouts freely during validation. Explain limitations before substituting primitive Parts for a finished custom model.

## Production tools

| Tool | Default responsibility |
| --- | --- |
| Draft Pro | Whole maps, lobby architecture, buildings, interiors, modular levels, supported terrain planning, routes, sightlines, composition, generated asset placement, inspection and iteration |
| Standalone Roblox Asset Studio | First choice for individual stylised meshes, collectibles, furniture, interactive props, weapons, industrial equipment, decorations, trees, rocks, creatures, monsters and static character forms where supported. Preserve Draft's bundled fallback and dependencies. |
| Blender MCP | Precision and hero work, vehicles, mechanical details, separating moving components, correcting generated assets, custom characters, retopology, UVs, textures, skinning, rigging, optimisation, VFX meshes and renders |
| Roblox Anim Studio | Compatible rig animation for characters and NPCs, idles, locomotion, carrying, combat, paired interactions, supported creatures, cinematics, markers, previews and lint |
| Flare | Procedural textures, animated meshes, particles, environmental, ability, teleport, spawn, objective and hazard effects, cinematic transitions, capsule and marker-synced VFX |
| ElevenLabs | All music, voice lines and sound effects. Generation spends account credits. Check for an existing result first and avoid batches without a request. |
| Roblox Studio MCP | Identify the exact place, inspect and configure instances, verify imports, integrate gameplay, playtest, inspect Output and capture evidence |
| Rojo | Reproducible Git-managed source sync. Verify the running project before serving. Avoid duplicate servers. Keep manual Workspace content outside the default mapping. |

## Visual and production gates

- **Picture first, always.** Every map, model, creature, effect and screen starts from concept art and is then built to match it. **Who draws:** Nano Banana 3 on Thac's Google account first (`python scripts/art/draw.py`), then gpt-image-2.6-sunburst on ElevenLabs, then Codex. See [who draws](docs/MAP_WORKFLOW.md#who-draws). A place gets one picture of the whole place and one sheet of its models, both in the style of the [lobby concept](assets/previews/Lobby_Concept_v4A.png). **The picture is rated too** with the [quality gate](docs/QUALITY_GATE.md). If it fails, say what is weak and what has to change, draw it again and rate it again. Nothing is built after a picture that has not passed, or from a written list alone. Compare captures from the same view with the picture and keep improving until they hold up beside it.
- Follow [art direction](docs/ART_DIRECTION.md). Use chunky industrial silhouettes, intentional bevels, retro technology, readable warnings, corporate jokes and environmental clues. Mint signals safety, success and extraction, yellow objectives, red immediate danger and blue information. Pair colour with shape, text, sound or movement.
- **The game is for all ages, always (Thac, 30 December 2026).** Aim for a Roblox rating of Mild, never above Moderate, so that Kids and Select accounts can play. Follow [all ages](docs/ALL_AGES.md) for every word, model, picture, sound, monster and mechanic.
- **Nothing below its target goes into the game.** Rate every concept picture, model, place, finished screen, effect, animation, sound and piece of music with the [quality gate](docs/QUALITY_GATE.md), and do it again until it passes. The stage scripts and the word list are locked by it. Never raise a mark to get something through.
- **Everything on a map can break, and monsters come in every size (Thac, 31 December 2026).** Props, walls, roofs, pillars, rocks and houses can be destroyed or knocked about by something strong enough. Only the ground, the invisible edge of the map and a small area around the capsule stay. Monsters go from small to bigger than the kaiju, and the bigger they are, the more they break.
- **Every word has a difficulty from 1 to 10, and it sets the pay (Thac, 31 December 2026).** Every place, monster, problem and objective gets one when it is added, and so does everything there is to catch. An extremely hard contract pays far more than an easy one. Nothing goes into the game without its number. See [game rules](docs/GAME_RULES.md) and [adding content](docs/ADDING_CONTENT.md).
- Maps and models have to be recognised at first glance and look realistic: true proportions, real materials with wear, landmarks that say where you are. Every place, monster, target and problem has something of its own. Places that are open in real life, such as a beach or a desert, are open ground without walls and are still generated from a seed.
- Follow [map workflow](docs/MAP_WORKFLOW.md) and compose maps in Draft Pro, also the parts that generated maps are put together from. Start from the approved brief and concept, player experience, top-down routes, landmarks, objectives and avatar scale. Validate the greybox in Studio for traversal, sightlines, camera collision, multiplayer spacing, mobile and accessibility before detailing. Then assemble reusable modules, props, storytelling, lighting, effects and ambience. Optimise, playtest and review captures.
- Follow [asset pipeline](docs/ASSET_PIPELINE.md) for every substantial mesh. Plan dimensions in studs, budget, pivots, collision and moving parts. Use supplied art and inspect important references before sculpting. Run one Asset Studio Blender build at a time with authenticated Codex, standard quality by default. Check the Library for an existing result first. Export stays with Thac or Mint. Avoid batches without an explicit request. Preserve successful versions and limit paid refinements to one or two. Inspect previews and reports yourself. **Triangle limits for every agent, set by Thac on 30 December 2026: 20,000 for a landmark that stands there once, 8,000 for a normal model, creatures included, and 3,000 for small things that repeat.** Use them where they show, in the outline and in soft bevels. Asset Studio itself stops at 2,000 for a prop, 3,500 for a creature and 5,000 for an environment piece. Target 8/10 for production, 9 for heroes. Six is prototype only, seven supporting.
- **Rust Blender MCP for every Blender model.** Look at it from every side and measure it there, then fix it in its script and look again, as set out in the [asset pipeline](docs/ASSET_PIPELINE.md). The script stays the source.
- Preserve editable sources and meaningful names. Apply appropriate transforms, inspect topology, shading, normals, UVs and texture use. Simplify, share materials, separate collision and interactive parts. Check materials and SurfaceAppearance in Studio beside an avatar. Blender shaders need explicit verification. Treat generated creatures as static until rigging, weights and deformation are verified.
- Follow [animation](docs/ANIMATION_WORKFLOW.md). Verify purpose, rig, anticipation, weight, momentum, easing, foot contact, clipping, recovery, transitions, loops and markers. Use TweenService for doors and buttons. Synchronise sound and Flare on a shared timeline or markers. Server gameplay must never depend on client markers.
- Follow the [Story Method](https://flare.klerbuilds.com/guides/story-method/) as set out in the [VFX workflow](docs/VFX_WORKFLOW.md). Every important effect gets its story, colour jobs and timed beats in a BRIEF.md before anything is built, and is built with Flare. Read the silhouette at normal speed. Avoid particle spam, excessive bloom, constant shake and unnecessary camera control. Support reduced effects.

## UI workflow

- Every screen follows the 14 steps in [UI style](docs/art/UI_STYLE.md#how-a-screen-is-made). The roblox-art-director skill (`~/.claude/skills/roblox-art-director/SKILL.md`, a plain text guide that Codex reads there too) leads the design. The gate judges the result, the skill never replaces it.
- PhotoCraft makes our own layered artwork, through scripts/art/photocraft.py or its MCP server. Roblox makes everything that works: labels, buttons, chosen states and movement stay native and editable. Never flatten a screen into one picture. Artwork is uploaded only under the existing approval rules.
- Draw the screen first and rate it with `kind=screen` in the [quality gate](docs/QUALITY_GATE.md). Build after it has passed. Screens of one family may share one base picture that has passed, so name that picture instead of drawing the same thing again.
- Use penui for ready-made pieces that fit the chosen design, and Roblox Studio MCP to place and test. Draft Pro is for maps only.
- Follow [UI style](docs/art/UI_STYLE.md). Adapt penui pieces to our style and do not mix unrelated packs.
- Search and preview for free first. Before any metered call, check usage, tell Thac the expected cost and wait for approval.
- Keep UI visuals separate from game logic. The server decides contracts, rewards and currency.
- Save finished UI in the repository through the existing Rojo structure. Never leave the only copy in Studio.
- Support phone, tablet and desktop, with touch, mouse and gamepad input.
- Do not upload assets, buy a plan or use penui's paid image generation without approval. Concept art follows [who draws](docs/MAP_WORKFLOW.md#who-draws). Never expose API keys.
- Only one agent works on a screen at a time.

## Code and evidence

- Keep the server authoritative for match state, objectives, extraction, contracts, currency, purchases, inventory ownership, damage and rewards. Validate every remote's caller, input, state, distance, rate and cooldown. Clients handle input, UI, camera, animation and presentation.
- Prefer modular typed Luau where compatible. Avoid duplicate systems, mutable globals, runaway loops and needless per-frame work. Disconnect events and cancel tasks, tweens and effects on interruption. Rounds must reset repeatedly.
- Design for mobile, desktop and multiple players. Profile instances, triangles, texture memory, draw calls, particles, physics, collision, animation, network, streaming, script time and leaks. Simplify distant assets and cull offscreen effects where practical. Back performance claims with measurements.
- Label work as implemented, statically validated, runtime tested, manually verified or production-ready.
- Follow [QA](docs/QA.md). Run relevant tests, syntax and available static checks. Inspect Output, Play mode, multiplayer and touch where possible. Check cancellation, reset, regressions and visual evidence. Never invent imports, IDs, results, captures or FPS. State missing coverage.
- Use a separate private place for experiments. Verify instance, file, place ID and mode before any Studio edit. Guard unfinished code with RunService:IsStudio() and isolate it from the prototype. Protect unsaved work in Studio and Blender.

## Git, credentials and licensing

Use the existing GitHub Desktop clone. Preserve all unrelated work. Branch substantial work under feature/, fix/, assets/, animation/, vfx/, map/ or chore/. Review staged files, make meaningful commits and push only with authorisation. Git LFS covers the patterns in .gitattributes. Agree any new patterns before adding other large binaries. Never force push, rewrite unrelated history, delete unrelated files or merge to main without permission.

Keep paid tools, installers, vendor source and skills, dependencies, activation records, tokens, payment data, caches and machine configuration out of Git. Respect each licence. Use local paths and environment settings. Never ask for secrets in chat or print them. Keep Gumroad, Roblox, Discord, OpenAI, Railway and Supabase credentials private. Never use bot keys, production credentials or unapproved paid APIs for generation. Obtain explicit approval before changing production access, activation ownership, security or publishing settings, uploading assets or publishing games or animations. Never copy vendor documentation into this repo.
