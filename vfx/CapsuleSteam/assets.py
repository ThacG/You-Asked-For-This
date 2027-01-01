"""The cloud the capsule starts on, baked with Flare 2.0. Run `flare bake vfx/CapsuleSteam`, then the capsule stage script.

The same kick of dust as Puff.png of vfx/Tornado, but the engines light it amber from below and the night makes its top cool. Plays once.
Landing and doors use Puff.png itself.
"""
from flare.bake import output_dir
from flare.synth import gasfire as gf

COLD = dict(burn=0, heat=0, cool=0, chill=0, soot=0, expand=0, buoy=0, turb=0)


def cloud(seed, **gas):
    return gf.Fire((160, 160, 160), """fn source(q: vec3f, v: ptr<function, vec3f>, s: ptr<function, vec4f>) {
        if (u.frame > 8.0) { return; }
        let p = q - vec3f(0.0, 0.38, 0.0);
        let n = nv(q * 6.0 + u.seed * 9.7);
        let n2 = nv(q * 15.0 + u.seed * 3.3);
        let r = length(p / vec3f(0.19, 0.14, 0.19) + n * 0.9 + n2 * 0.5);
        let m = 1.0 - smoothstep(0.4, 1.0, r);
        (*s).z = max((*s).z, m * 1.3);
        let out = normalize(p + vec3f(0.0, 0.05, 0.0));
        *v = mix(*v, out * (2.0 + 2.0 * n.y) + vec3f(0.0, 0.5, 0.0) + n * 1.2 + n2 * 0.9, m);
    }""", seed=seed, **{**COLD, "curl": 0.12, "thin": 0.989, "drag": 0.975, **gas})


reel = gf.lit_reel(cloud, seed=6, frames=64, every=2, warm=3, k=0.17, look=dict(scale=0.86, foot=4.0), key_from=(0.15, -1.0, 0.5), sky_from=(-0.4, 1.0, 0.4), key_strength=1.7, sky_strength=1.3)
gf.dye(reel, output_dir()/"Blast.png", dark="#6c6074", key="#ffa04c", crest="#ffcf88", sky="#cbc4da", thin="#ffc48a", key_weight=0.85, sky_weight=0.62, thin_weight=0.22, edge=1.5, cover=1.35, cover_gamma=1.15, soft=0.14, die=34)
