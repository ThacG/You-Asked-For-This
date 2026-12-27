# Blender to Roblox

Keep editable art under `assets/`. Rojo syncs only the three source trees in `default.project.json`. Import approved artwork separately in a private Studio test place. Publishing requires explicit approval.

## Connect a Windows workstation

The tested combination is Blender 5.2 LTS, Node 26, npm 11 and Rust Blender MCP 0.7.0. The [upstream installer](https://github.com/EL4CTEO/rust-blender-mcp#install) requires Blender 4.2+ and the npm package requires Node 18+. Use a supported Node release. Rust and Cargo are optional.

1. Launch Blender once to initialize the profile. Save work and exit Blender before installing. Back up user preferences. If multiple versions are installed, pass the intended executable with `--blender` on install and doctor.
2. Run in native PowerShell under the same user as VS Code.

```powershell
npm.cmd install -g @el4cteo/rust-blender-mcp@0.7.0
rust-blender-mcp.cmd install
rust-blender-mcp.cmd doctor
```

3. Start Blender normally. In a 3D Viewport press N and open MCP. Check the PID against a fresh doctor run. Expect the extension, native bridge and a live ping. Installation enables automatic startup.
4. Back up `config.toml` under `CODEX_HOME` (default `~/.codex`). In [Codex MCP settings](https://developers.openai.com/codex/mcp/), add the following table once. Replace the placeholder with the absolute native executable printed by install. Use TOML single quotes for Windows paths. Optionally append `"--blender"` and the quoted Blender executable path to the argument list.

```toml
[mcp_servers.blender]
command = '<native executable from install>'
args = ["--exec", "guarded"]
startup_timeout_sec = 30
tool_timeout_sec = 300
```

5. Run `codex mcp list` and `codex mcp get blender`. In VS Code run **Developer: Reload Window** from the Command Palette, then start a new Codex thread. Ask Codex to list Blender sessions and use the Blender scene tool to report the camera, frame and object names. Compare with the Outliner. Keep the default local socket, guarded execution and no TCP listener. Treat file writes and scene changes as real edits.

### Diagnose a failed check

- Missing executable or DLL — repeat the versioned install and extension installation together. Use the installer-reported executable directly in Codex. Check for a stale path after upgrades.
- No instance — check the active Blender version and enabled add-on in Preferences. Restart normally after saving. Run doctor outside WSL. Do not open firewall ports.
- Wrong scene — select the intended PID with the session tool and inspect the scene before editing. Never discard changes to recover a connection.
- Missing tools — confirm VS Code and the CLI use the same profile and config. Reload the window after config changes. For long renders use the render tool's start and status actions.
- For a reproducible test use a separate clean window. Create a beveled blue cube and sphere, stage a camera and lights, capture the viewport, then render a small PNG. Export only the two meshes to a temporary FBX with `verify_reimport` enabled. Compare mesh, triangle and material counts. Restore the clean startup scene only in that test window.

## Organize a handoff

| Path | Contents |
| --- | --- |
| `assets/blender/{props,environments,characters,animations,vfx}/` | Editable sources grouped by type, including VFX meshes |
| `assets/fbx/` | Reviewed exports, grouped by asset ID |
| `assets/textures/` and `assets/materials/` | Relative image paths and shared shader libraries |
| `assets/previews/` | Approved review images. Put scratch renders in ignored `drafts/` |
| `scripts/blender/` | Reusable, reviewed automation with relative paths |
| `docs/assets/` | One Markdown [asset card](ASSETS.md) per ID |

Use a stable PascalCase ID such as `CheckoutBell` for the source, mesh, FBX and card. Use suffixes such as `_BaseColor`, `_Normal`, `_LOD1` and `_Idle` for variants. Record ticket, revision, author, licensing, budgets and approved IDs on the card. Keep mint for extraction, red for danger and yellow for objectives. Reinforce each cue with silhouette or motion.

Before staging binaries, check `git lfs version`, team storage limits and clone support. Agree on LFS patterns for large sources, images and FBX files and commit .gitattributes before adding those files. Keep generated duplicates and test files out of Git. Store personal settings in ignored `assets/.local/`.

## Export and validate

1. Record target dimensions in studs and the intended floor, hinge or grip pivot. Start with a 2-unit calibration cube and a forward marker. Use Blender Z up, export FBX with -Z forward and Y up, and select FBX Unit Scale under Apply Scalings. Compare with a 2-stud Studio part and check the marker faces local -Z. Adjust import scale once and record the working preset. Avoid compensating in both tools.
2. Apply rotation and scale on static meshes. Check outward normals, UVs and the triangulated silhouette. Use simple collision proxies and keep server hazard checks independent. Keep ordinary meshes below the [Roblox geometry limit](https://create.roblox.com/docs/art/modeling/specifications) of 20,000 triangles each. Set much smaller budgets for repeated props. Check separate avatar and accessory rules before rigging.
3. Bake procedural shaders. Start with shared 512 px maps for small props and 1024 px for prominent pieces. Use sRGB for colour and non-colour data for normal, roughness and metalness maps. Check SurfaceAppearance maps in Studio. Follow [Roblox FBX settings](https://create.roblox.com/docs/art/modeling/export-requirements) for embedded textures. Keep original maps alongside the source in the asset tree.
4. Export selected meshes only, excluding guides, cameras and lights. For rigged assets include the armature, disable leaf bones and bake only intended clips. Check root motion, looping and reset. Re-import to verify counts, then inspect dimensions, pivot, shading, orientation, collision and mobile readability in Studio. Record results on the card before requesting approval.

## Workstation defaults to try

Model in Solid mode, use Material Preview for spot checks and instance repeated pieces. On supported NVIDIA cards select OptiX under Preferences → System → Cycles Render Devices, then GPU Compute on the preview scene. Try 16–32 samples with denoising for drafts and 64–128 for review. Use CUDA if OptiX fails. Monitor available VRAM with `nvidia-smi`, limit viewport textures to 1K–2K when needed and reduce subdivision before lowering output resolution. Profile the assembled floor on mobile separately.
