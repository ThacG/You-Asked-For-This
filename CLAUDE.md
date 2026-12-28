# Claude Code entry point

@AGENTS.md
@docs/ai/HANDOVER.md

AGENTS.md is the canonical instruction file for every agent. Follow it in full and put shared rules there, never here. Read docs/ai/CURRENT_STATE.md before substantial work, and docs/ai/TOOLCHAIN.md before using a production tool.

## Claude Code only

- Roblox_Studio MCP is registered at local scope for this folder and blender MCP at user scope. Reload the VS Code window if their tools are missing.
- Keep project knowledge in the repository. Private Claude memory is invisible to Codex.
