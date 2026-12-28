# Animation workflow

Read the installed anim-studio skill, direct guide, DSL reference and buyer guide. Check the local launcher with `anim.cmd doctor` and command help. Verify the intended rig, proportions, prop grip, gameplay events, timeline and interrupt conditions first.

- Use standard builds for R6 or R15 gameplay, props, markers, paired actions, interaction timing and integration. Keep original move JSON. For the lab, build [DGPress](../tests/elevator/DGPress.json) with `anim.cmd build $move --out $privateOutput`. Its authored contact is frame 19 at 30 Hz. The server independently times the press.
- Direct authoring is a separate solo block R15 take. Use `anim.cmd direct $score --out $newTake` with a fresh directory. Keep gameplay metadata in the standard workflow. Use Blender for unsupported rigs.
- Review KeyframeSequence, lint, contact sheet and video at normal speed. Check anticipation, weight transfer, momentum, easing, hand alignment, foot contact, joint limits, clothing clearance, recovery, transitions, cancellation and loops. Match recorded markers to VFX and sound. Never award progress or damage from a client marker.
- In Studio, verify the companion and Anim Studio panel on the correct rig. Preview locally from the plugin or a validated KeyframeSequence. Temporary sequence IDs are session-only. Check both default and scaled avatars. Use TweenService for simple mechanical motion.
- Publish only with explicit approval. Keep the editable input, maps of markers and approved IDs. Document the tested rig and any limitations on its card.
