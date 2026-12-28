# Map workflow

Use Draft Pro for environments. Read the installed skill, intake instructions, plan syntax, contract and relevant style notes. Check current asset IDs with `draft.bat assets`. Capture the approved brief and measurable acceptance criteria before editing. Use approved references. Resolve design questions with the owner before production.

## Validate before detailing

1. Define the experience in the first five seconds and the return trip. Draw a top-down plan showing landmarks, routes, objectives, hazard tells and extraction. Record avatar scale, camera clearance, spawn safety, minimum door widths and walking budget.
2. Greybox for 1–6 people. Measure approach distance and timing at the intended walk speed. Test group congestion, camera obstructions, sightlines, touch controls and accessible alternatives to colour cues. Check traversal in the actual Studio greybox before spending on detail.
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
