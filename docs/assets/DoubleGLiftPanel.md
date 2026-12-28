# DoubleGLiftPanel

Revision 1 · DoubleG Studio · Created by Codex in Blender 5.2 via MCP. Original geometry and artwork with rasterized Arial Bold and Arial Narrow Bold labels. No ticket or published asset IDs assigned.

## Placement and interaction

The wall mount measures 360 × 800 × 100 mm including the alarm cap. At a project scale of 0.28 m per stud, target 1.29 studs wide, 2.86 high and 0.36 deep. The housing origin sits at the center of the rear mounting surface. The front points toward Blender −Y. The FBX uses −Z forward, Y up and FBX Unit Scale.

Keep the 11 meshes separate. Floor_01 through Floor_06, Door_Open, Door_Close and Emergency have individual pivots. For a press, move a cap 3 mm toward the wall and return it to its original position. Use a simple box for wall collision and disable collision on the caps. No collision proxy, clips, scripts or additional LODs are included.

Indicator_04 and the illuminated fourth button show a fixed example state. For changing floors, replace the display artwork and selected key state at runtime.

## Files and checks

- [Packed Blender source](../../assets/blender/props/DoubleGLiftPanel.blend) includes the hidden studio rig for rendering.
- [Triangulated FBX](../../assets/fbx/DoubleGLiftPanel.fbx) contains only the panel. The shared 2048 × 2048 atlas uses overlapping UVs for repeated material swatches. Base color, metalness and roughness are embedded. All four [texture maps](../../assets/textures/) are available separately, including the emissive mask for the blue lighting.
- [Cycles preview](../../assets/previews/DoubleGLiftPanel.png) and [reimported FBX wireframe](../../assets/previews/DoubleGLiftPanel_Wireframe.png).

The FBX round trip preserved 7,072 triangles, 11 watertight meshes and one material. The housing accounts for 3,992 triangles, the indicator 44, the six floor caps 2,664, the door controls 120 and the alarm 252. Each mesh passed a 5,000-triangle budget check. The packed source reopened with no missing images.

Studio scale, orientation, surface maps, glow and mobile readability still need in-engine review. No upload or publication performed.
