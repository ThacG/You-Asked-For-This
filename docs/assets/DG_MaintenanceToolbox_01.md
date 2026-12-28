# DG_MaintenanceToolbox_01

Revision 1 · DoubleG Studio · Original design, generated with Roblox Asset Studio 0.8.3 using Codex. Supporting floor prop for Dispatch HQ. Uploaded to the studio group on 29 December 2026.

## Specification

| Item | Value |
| --- | --- |
| Size | 3 × 1.5 × 1.5 studs |
| Geometry | 1,516 triangles, one mesh, ceiling 2,000 |
| Maps | Colour, normal, roughness, metalness and emissive at 1024 × 1024 |
| Palette | Charcoal case, warm ivory lid, hazard yellow corners, mint status light |
| Quality | 7.3/10. Suitable as a supporting asset, below the production target of 8. |

## Review

The reference sheet, sculpt and maps came from one standard-quality build. Showcase ran from the Text to 3D plugin in the private lab with all five maps applied. Size measured 3 × 1.5 × 1.5 studs. The silhouette, clasps, handle and warning stripes read clearly.

- The folder check fails one rule. The prop category expects a grip near one end, and this handle is deliberately central. Every other check passes.
- Blender previews overexpose the ivory lid. Studio lighting shows it correctly.
- The emissive light shifts from mint towards cyan. Correct this before using it as a safety cue.
- The held preview clips the hand into the lid. Fix the grip before making it a carried item.

## Variants and pivot

The plugin exports the single-mesh original, with its pivot at the handle. A separate local Blender copy splits it into ToolboxCase (692 triangles, floor pivot) and ToolboxLid (824 triangles, hinge pivot) for an opening version. That copy is in the ignored assets/.local folder and has not been uploaded. Use a simple box for collision.

## Roblox assets

All are owned by the studio group.

| Asset | ID |
| --- | --- |
| Model | 90522074642755 |
| Mesh | 82256780211699 |
| Colour | 98028626212925 |
| Normal | 137570566850125 |
| Roughness | 130032303990884 |
| Metalness | 124375046215902 |
| Emissive | 84546350854069 |

Checked through Studio MCP in the private lab: 1,516 triangles, 1,888 vertices, 3 × 1.5 × 1.5 studs. The model loads and renders correctly. Average pixel values of the colour, emissive, roughness and metalness images match the local maps. The normal map loads, but its pixels were not compared.

The front faces −Z. Collision is on with Default fidelity, so switch to Box before placing it. The mesh is briefly white while textures load. The exported model is in ReplicatedStorage/Assets of the saved lab file only. It is not in the game yet.
