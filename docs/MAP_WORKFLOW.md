# Map workflow

## The order, for every map

Set by Thac on 30 December 2026. The lobby was made this way and it shows.

1. **Brief.** The idea, the first five seconds, landmarks, what players do there, what only this place has, and how many floors it should have.
2. **Concept picture.** One picture of the whole place, see [who draws](#who-draws). Give it the [lobby concept](../assets/previews/Lobby_Concept_v4A.png) as the style. Save it as assets/previews/Concept_Place_A.png, with the name of the place. Rate it with the [quality gate](QUALITY_GATE.md), draw it again with the named changes until it passes, and send it to Thac.
3. **Model sheet.** One picture of all models of the place, drawn with the concept as its reference, each one alone and from the front side. It is rated and drawn again the same way.
4. **Models** in Blender, one after the other beside the sheet. See the [asset pipeline](ASSET_PIPELINE.md).
5. **Draft Pro.** Compose the place with the finished models until its stills match the concept from the same camera. For generated maps, compose each part, such as a market or a crash site, as its own Draft plan. The generator then shuffles these parts, so every seed looks composed.
6. **Studio.** Light, sky, ground, effects and sound, again beside the concept from the same camera.
7. **Play** it, fix it, and keep the best capture beside the concept in assets/previews.

A map is only finished when somebody who sees both pictures says it is the same place, and when it has passed the [quality gate](QUALITY_GATE.md). Until then only Studio offers it.

## Who draws

Set by Thac on 30 December 2026, for every AI and every kind of concept art.

| Order | Drawing AI | How | Cost |
| ---: | --- | --- | --- |
| 1 | Nano Banana 3, on Thac's Google plan through Antigravity | `python scripts/art/draw.py <new file.jpg> "<words>" --ref <picture to follow>`. `--check` says whether it is ready. | Part of the plan |
| 2 | Sunburst 2.6 on ElevenLabs | Its image tool with gpt-image-2.6-sunburst | About 132 credits a picture |
| 3 | Codex, on the ChatGPT plan | Its built-in image tool, one picture at a time. Look at `python scripts/codex_usage.py` first. | Part of the plan |

- Google is never paid for single pictures: no API key, no AI credits, no overages. That is Thac's rule. The tool asks Google's Antigravity program (agy) on Thac's computer, which is signed in with their account.
- Google's servers are often full for a while. Then nothing was drawn, and the tool waits and asks again by itself. Pictures come as JPG, 1344 pixels wide.
- Google's plan has a weekly limit. It is used up until about 6 January 2027. Use it for drawings only, never for looking at or listening to many files.
- Go to the next one when Antigravity is not signed in, the plan's limit is reached or it still fails after all tries. Never repeat a paid drawing just to retry it.
- When a picture failed its rating three times, the next AI on the list may try.
- Codex does not let anybody choose or see its image model. Its program asks for gpt-image-2, and the pictures only carry the stamp "ChatGPT, gpt-image". That is why Sunburst runs through ElevenLabs.
- Capsule_Docked.jpg shows a player's name, so it is never sent to anybody.

## Draft Pro

Use Draft Pro for environments. Read the installed skill, intake instructions, plan syntax, contract and relevant style notes. Check current asset IDs with `draft.bat assets`. Capture the approved brief and measurable acceptance criteria before editing. Use approved references. Resolve design questions with the owner before production.

## Validate before detailing

1. Define the experience in the first five seconds and the return trip. Draw a top-down plan showing landmarks, routes, objectives, hazard tells and extraction. Record avatar scale, camera clearance, spawn safety, minimum door widths and walking budget.
2. Greybox for 1–4 people. Measure approach distance and timing at the intended walk speed. Test group congestion, camera obstructions, sightlines, touch controls and accessible alternatives to colour cues. Check traversal in the actual Studio greybox before spending on detail.
3. Build reusable modular walls, trim and lights. Use standalone Asset Studio for individual props. Use Blender for precise assemblies, moving parts and collision work. Import approved geometry into Draft for composition. Inspect scale and axis conversion separately from Roblox asset publication.
4. Dress the validated space with props, jokes and visual cues. Add lighting, VFX and ambience. Profile, playtest and capture normal player views for review. Keep floor geometry, test results and approved versions identifiable.

## Safe Windows test loop

Work on a local copy of the project plan. Use the installed launcher. In the example, the 23.16-stud segment runs from the spawn eye to the control mount.

```powershell
.\draft.bat check $plan
.\draft.bat sightlines $plan --segment "0,4.5,10:7.5,3.75,-11.9"
.\draft.bat inspect $plan --cams approach,controls --sheet
.\draft.bat export $plan
```

Export only a new map. Review the generated import and execute in the designated private Edit session with a target guard. Confirm the resulting hierarchy and counts. For an existing selection, use `draft.bat pull $copy --selection --script`. Review and run the local instruction on that selection. Preserve the baseline, validate edits and use `draft.bat apply $copy --script` on the same place. Review the change counts. Do not replace a pulled map with an export or allow deletions implicitly. Stop only a Draft server you started. Avoid including local broker links or proprietary scripts in commits.

The [test plan](../tests/elevator/draft.json) is a scale fixture. Draft coordinates are studs, Y up, north −Z. Mesh placement in Draft does not automatically produce persistent Studio meshes. Do not accept placeholder boxes as verified imports.
