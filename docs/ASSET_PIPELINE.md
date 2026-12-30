# Individual assets

Read [art direction](ART_DIRECTION.md), [handoff](ASSETS.md) and the locally installed asset-studio skill and buyer guide before building. Standalone Roblox Asset Studio takes priority. Keep Draft's bundled copy intact for fallback. Use Draft for placement and Blender MCP for hero details, precision, separation, repairs, topology, UVs and rigging.

## Every model goes through the Blender MCP

The Python file in scripts/blender is the source and stays in Git. Shaping, looking and measuring happen through rust-blender-mcp, never only in a render script:

1. Launch your own headless instance with `session` and pass its number on every call. Leave the windows that are already open alone.
2. Build with `make.sh build`, then `make.sh blend <out> <gap> <names>` and open that file with `file`.
3. `look` from the front, the side, at an angle and from behind, beside the concept sheet. Floating parts show from the side first.
4. `measure` with action check and profile game: triangles, open edges, flipped normals. The warning about faces without area in UV space belongs to the palette and goes away with the baked surfaces.
5. Fix it in the script, build and look again. Try a value out with `exec` when that is quicker, then write it into the script.
6. Rate it with the [quality gate](QUALITY_GATE.md). Below the target, back to step 5.
7. Close your own instance at the end.

Soft forms such as bones, stones and faces come from scripts/blender/boss_desk/sculpt.py. `touch` finds the surface, so that teeth and eyes sit on it.

## From brief to mesh

**Picture first.** No model is built without a picture of it. Use the model sheet of its place, see [map workflow](MAP_WORKFLOW.md), or draw one for it with Codex, or with ElevenLabs when Codex is at its limit. Rate the picture before you build after it, and have it drawn again with the named changes until it passes the [quality gate](QUALITY_GATE.md). Put the render beside the picture and correct shape, proportion, colour and wear until they match. Soft bevels, smooth shading with weighted normals and painted or photographed surfaces are what separates our lobby from plain low poly.

1. Write a card with the asset name, gameplay purpose, category, dimensions in studs, visual style, palette, supplied references, moving pieces, interactions, collision and target triangles. Reuse approved art and existing generations. Check rights.
2. Inspect `asset.bat doctor`, `asset.bat models` and command help first. Use signed-in Codex for the reference, sculpt and review where available. No bot keys, Railway credentials or extra paid routes. Run one Blender build at a time. Keep variants and batches opt-in.
3. Use the reference workflow for significant assets. Pass user images via supported `--user-ref` arguments. Compare the sheet to approved art before sculpting. Fix a bad reference first. A good sheet and a poor mesh call for a targeted sculpt note or Blender correction.
4. Use standard quality for prototypes. Reserve full quality for approved final work where the cost is justified. Preserve the last successful version. Limit automatic subscription-consuming refinements to one or two per requested asset. Use reskin for colours only.
5. Inspect status, gate, score, dimensions and triangles in asset.json, then read critic.json and validation findings. View ref.png, comparison sheets, multiple angles and texture maps. Check scale, proportion, silhouette, stretching, separations and material consistency. Run the folder check. An automated pass is only a minimum.
6. Check UVs, normals, transforms and pivot locations in Blender. Reuse materials, check albedo, normal, roughness, metalness and optional emission. Budget texture memory. Separate moving parts and give them meaningful pivots. Keep simple collision proxies independent. Preserve editable sources and document intentional UV reuse.

**Our limits:** 20,000 triangles for a landmark that stands there once, 8,000 for a normal model, creatures included, and 3,000 for small things that repeat. Roblox takes at most 20,000 per mesh. A whole view should stay below about 1,000,000, so measure it in Studio. The [quality gate](QUALITY_GATE.md) checks the limits per model.

Asset Studio has lower ceilings of its own. A model that needs more is built in Blender:

| Purpose | 0.8.3 category | Its ceiling |
| --- | --- | ---: |
| Prop, tool, collectible or weapon | weapon | 2,000 |
| Creature or monster | creature | 3,500 |
| Grounded scenery, furniture, tree or rock | environment | 5,000 |

Use lower targets for repeats. Choose cartoon, low-poly, studded or realistic deliberately. DoubleG defaults to stylised semi-low-poly. The vendor gate starts at 6/10. Internally, 6 is prototype only, 7 can support the scene, 8 is the production target and 9 the hero target. Inspect every candidate yourself.

## Windows example

From the standalone installation, after checking help, use the approved brief in the local variables below. Never run both the all-in-one make route and a split build for the same result.

```powershell
.\asset.bat ref $brief --name $name --category weapon --style low-poly
# Review ref.png before the next command. Choose a supported Codex model from models.
.\asset.bat sculpt $name --category weapon --sculptor $model
.\asset.bat check "assets\$name"
```

For a fast single invocation the supported alternative is `asset.bat make`. Check the generated low.fbx, Body.mesh and maps locally. Keep build logs, vendor presets, caches and pairing data private.

## Studio and publishing

In the intended private Studio window, use Text to 3D → Library → Refresh → Showcase. Selecting a finished asset in the Library starts its Showcase. An agent can open the plugin by enabling its PluginGuiService widget through Studio MCP. Never press Export or read the Settings fields. Compare against R15 and the room. Verify scale, orientation, contact with the ground, pivot, collision, shading, camera and repeated cost via MCP. A successful local preview proves only that preview path.

The CLI has no upload command. Export in the plugin is a separate creator action. Obtain explicit approval for the owner, destination and assets before any upload. The owner supplies credentials privately in the appropriate UI. Never ask for a key in chat. Verify resulting assets and SurfaceAppearance in Studio and record real IDs only after review.

## Creatures

Treat generated creatures as single static meshes until proven otherwise. For an original chicken, dinosaur or enemy, inspect proportion and topology, refine in Blender and separate rigid parts or build a skeleton. Weight-paint as needed, test deformation and verify rig compatibility. Use Anim Studio for supported rigs and Blender for custom skeletons. Integrate in Studio, implement server-owned gameplay separately and test movement, attacks, collisions, resets and multiplayer.
