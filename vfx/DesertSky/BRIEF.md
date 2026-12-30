# Desert sky

The sky over the open desert, after [Concept_Desert_A](../../assets/previews/Concept_Desert_A.png): a low sun, purple clouds lit from below, far mesas, a rock arch to steer by and the wall of a sandstorm that comes closer.

Six seamless faces, painted by assets.py. Run `flare bake vfx/DesertSky`, then the capsule stage script.

- The sun is part of the picture. Clock and latitude of Desert in src/run/client/Weather.luau put the light in the same place. Change both together.
- The storm in play is thick air and dust on top of this, see OpenActs and Weather.
- When it gets dark, a night clock turns the picture black.
