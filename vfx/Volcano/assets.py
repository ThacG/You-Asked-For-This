"""The foot of the column of ash, baked with Flare 2.0. Run `flare bake vfx/Volcano`, then the capsule stage script.

Cold heavy gas that is lit from below by the lava. Higher up the grey billow of vfx/Tornado takes over, in dark colours.
"""
from flare.bake import output_dir
from flare.synth import gasfire as gf

COLD = dict(burn=0, heat=0, cool=0, chill=0, soot=0, expand=0, buoy=0, turb=0)


def ash(seed, **gas):
    """A fat heap that boils upwards and folds over itself. Loops."""
    return gf.Fire((144, 144, 144), """fn source(q: vec3f, v: ptr<function, vec3f>, s: ptr<function, vec4f>) {
        let p = q - vec3f(0.0, 0.44, 0.0);
        let t = u.frame * 0.008;
        let n = nv(p * 4.2 + vec3f(t * 0.5, -t * 1.6, u.seed * 7.3));
        let n2 = nv(p * 12.0 + vec3f(-t, -t * 2.2, u.seed * 3.1));
        let r = length(p / vec3f(0.23, 0.19, 0.23) + n * 0.9 + n2 * 0.7);
        let m = 1.0 - smoothstep(0.55, 0.95, r);
        (*s).z = max((*s).z, m * 1.2);
        let out = normalize(p + vec3f(0.0001, 0.0, 0.0));
        *v = mix(*v, out * (0.7 + 1.3 * n2.y) + vec3f(0.0, 0.35, 0.0) + n2 * 1.0, 0.10 + 0.55 * m);
        (*s).z *= 1.0 - 0.3 * smoothstep(0.34, 0.47, length(p));
    }""", seed=seed, **{**COLD, "curl": 0.15, "thin": 0.965, "drag": 0.97, **gas})


reel = gf.lit_reel(ash, seed=4, frames=64, every=3, warm=90, loop=16, k=0.2, look=dict(scale=0.90),
                   key_from=(-0.25, -1.0, 0.55), sky_from=(-0.5, 1.0, 0.4), key_strength=1.7, sky_strength=1.0)
gf.dye(reel, output_dir()/"Ash.png", dark="#2a2430", key="#ff6a1c", crest="#ffc46a", sky="#6f5f7c", thin="#ff7a30", key_weight=0.95, sky_weight=0.5, thin_weight=0.3, edge=1.7,
       cover=1.4, cover_gamma=1.1, soft=0.12)
