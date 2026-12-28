# DoubleG Elevator Interaction Test

This is an isolated tool rehearsal for an unpublished Baseplate. Nothing in this directory is mapped by default.project.json. The scripts require Studio, PlaceId zero and a Workspace/DG_ImportTests folder with the string attribute Lab set to DG_Elevator_Local. Never put the fixture in a production place.

## Run the existing local rehearsal

On the authoring workstation open the ignored assets/.local/DG/DG_Elevator_Lab.rbxlx file. Keep the supermarket Rojo server disconnected from it. Use Play with R15, walk to the right-hand mount and use the prompt within four studs. The actor aligns to a test stance. The display changes from 04 to 05, doors open and everything resets. Move away to cancel. The server script's numeric Cooldown attribute controls the post-reset delay in seconds. The client's ReducedEffects player attribute suppresses the moving seams and large wave.

## Reassemble on a licensed workstation

The private place, generated runtime, paid tools, local content and transient IDs are excluded. A fresh checkout contains the test sources only.

1. Follow [setup](../../docs/DEVELOPMENT_SETUP.md). Make a separate local Baseplate and the marked folder. Build a copy of draft.json via the [map workflow](../../docs/MAP_WORKFLOW.md). Move the verified Draft_DGDispatch folder into DG_ImportTests. Preserve Pieces/Mount, LDoor and RDoor. The mount is at (7.5, 3.75, −12.25). The two doors are five studs wide each. The test uses a five-stud gauge and a clear approach.
2. Import the real panel with each button separate. Parent the Panel model to DG_ImportTests, with the housing pivot at (7.5, 3.75, −11.99) and the face toward +Z. Floor_04 and Indicator_04 are required. Check a four-stud cube beside it. Place the toolbox clear of the route. See [asset pipeline](../../docs/ASSET_PIPELINE.md).
3. The verified local alternative used Blender FBX reimport and transformed each metre-space vertex (x, y, z) to (x, z, −y) / 0.28. Convert UVs to (u, 1−v), preserve corner normals, recenter each mesh and retain its original pivot offset. The lab uses file-backed local mesh previews because object-backed edit meshes lost their content in Play. Stage the originals in the current Studio content directory under DG_Elevator_Local and use local mesh and base-colour URIs. Check again after Studio updates. These are local previews only.
4. Build DGPress.json with [Anim Studio](../../docs/ANIMATION_WORKFLOW.md). Place the resulting KeyframeSequence under DG_ImportTests as DGPress. The local test registers a temporary animation and uses ButtonPress for visual telemetry only.
5. Use the local Flare project DispatchAuthorised and [its timing brief](../../docs/VFX_WORKFLOW.md). Bake and install the preview into this private file. Disable the built-in cast key. The client invokes ReplicatedStorage/FlareVFX/DispatchAuthorised/Effect with a timed folder when the server confirms contact. Avoid placing vendor runtime files in Git.
6. Add Dispatch.server.luau as a Script in ServerScriptService and Dispatch.client.luau as a LocalScript in StarterPlayerScripts. Name each DGDispatchLab. LabRequest is a server-only BindableFunction for exercising the same lock as the prompt. There is no client request remote in the test harness.
7. Rehearse [QA](../../docs/QA.md) including a real two-client run. Never publish the local preview file.
