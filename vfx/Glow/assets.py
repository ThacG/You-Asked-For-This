"""Haze around things that glow, baked with Flare 2.0. Run `flare bake vfx/Glow`, then the capsule stage script.

Thin torn sheets of mist that drift and fold, nearly white, so that the particle gives them the colour of the light they hang in. Loops.
"""
from flare.bake import output_dir
from flare.synth import gasfire as gf

COLD = dict(burn=0, heat=0, cool=0, chill=0, soot=0, expand=0, buoy=0, turb=0)


def haze(seed, **gas):
    return gf.Fire((144, 144, 144), """fn source(q: vec3f, v: ptr<function, vec3f>, s: ptr<function, vec4f>) {
        let p = q - vec3f(0.0, 0.50, 0.0);
        let t = u.frame * 0.006;
        let n = nv(p * vec3f(3.4, 7.0, 3.4) + vec3f(t, -t * 0.7, u.seed * 7.3));
        let n2 = nv(p * 9.0 + vec3f(-t, t, u.seed * 3.1));
        let inside = 1.0 - smoothstep(0.16, 0.42, length(p * vec3f(1.0, 1.5, 1.0) + n * 0.12));
        let sheet = 1.0 - smoothstep(0.0, 0.07, abs(n.x + n2.y * 0.30));         // where the noise crosses zero a thin skin hangs
        (*s).z = max((*s).z, sheet * inside * 0.50);
        let round = vec3f(p.z, 0.0, -p.x) * 1.6;
        *v = mix(*v, round + n * 1.1 + vec3f(0.0, 0.18, 0.0), 0.06);
        (*s).z *= 1.0 - 0.35 * smoothstep(0.34, 0.47, length(p));                 // nothing ever reaches the edge of the picture
    }""", seed=seed, **{**COLD, "curl": 0.05, "thin": 0.90, "drag": 0.985, **gas})


reel = gf.lit_reel(haze, seed=3, frames=64, every=4, warm=120, loop=18, k=0.10, look=dict(scale=0.95), key_from=(0.0, -0.7, 0.7), sky_from=(0.0, 1.0, 0.3), key_strength=1.6, sky_strength=1.2)
gf.dye(reel, output_dir()/"Haze.png", dark="#8f97a8", key="#ffffff", crest="#ffffff", sky="#d6dcea", thin="#ffffff", key_weight=0.8, sky_weight=0.5, thin_weight=0.5, edge=1.2, cover=1.6, cover_gamma=1.5, soft=0.10)
