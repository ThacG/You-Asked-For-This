"""The two films of fire, baked with Flare 2.0. Run `flare bake vfx/Fire`, then the capsule stage script.

Fire.png is a flame that stands and loops: campfire, torches, braziers, burning furniture. Breath.png is one ball of burning gas that opens
and rolls: the dragon's breath. It is filmed only as long as it still burns, so the end of the breath is fire and not smoke.
"""
from flare.bake import output_dir
from flare.synth import gasfire as gf

WARM = gf.heat("#5a0f08", "#d8330c", "#ff7a14", "#ffb52e", "#ffe98a")
gf.bake("flame", output_dir()/"Fire.png", seed=5, ramp=WARM, loop=14, every=2, wide=0.19, buoy=0.07, curl=0.04, turb=0.03, gain=1.3, look=dict(scale=0.9, tall=1.1))
gf.bake("fireball", output_dir()/"Breath.png", seed=5, ramp=WARM, warm=30, every=1, gain=1.05)
