"""Dust with depth for the tornado, baked with Flare 2.0. Run `flare bake vfx/Tornado`, then the capsule stage script.

Both films are cold gas in 3D, lit by a low light from the left and by the sky. They are nearly grey, so that the particles give them
their colour, and the other big clouds use them too: the storm in the desert, the smoke of the volcano, the steam of the capsule.
"""
from flare.bake import output_dir
from flare.synth import gasfire as gf

out = output_dir()
COLD = dict(burn=0, heat=0, cool=0, chill=0, soot=0, expand=0, buoy=0, turb=0)
LIGHT = dict(key_from=(-0.86, 0.40, 0.52), sky_from=(-0.10, 1.0, 0.45), key_strength=1.5, sky_strength=1.4)
GREY = dict(dark="#57525a", key="#f2dfc6", crest="#fff6e6", sky="#8b93a4", thin="#d8c9b6", key_weight=0.72, sky_weight=0.50, thin_weight=0.35, edge=1.5)


def billow(seed, **gas):
    """A heap of dust that never comes to rest: dozens of lumps swell out of it, are blown round the back and tear off. Loops."""
    return gf.Fire((144, 144, 144), """fn source(q: vec3f, v: ptr<function, vec3f>, s: ptr<function, vec4f>) {
        let p = q - vec3f(0.0, 0.49, 0.0);
        let t = u.frame * 0.010;
        let n = nv(p * 4.6 + vec3f(t * 0.7, -t, u.seed * 7.3));
        let n2 = nv(p * 13.0 + vec3f(-t, -t * 1.6, u.seed * 3.1));
        let r = length(p / vec3f(0.215, 0.185, 0.215) + n * 0.95 + n2 * 0.75);
        let m = 1.0 - smoothstep(0.55, 0.95, r);
        (*s).z = max((*s).z, m * 1.1);
        let out = normalize(p + vec3f(0.0001, 0.0, 0.0));
        let round = vec3f(p.z, 0.0, -p.x) * 2.4;                 // the way the tornado turns
        *v = mix(*v, round + out * (0.9 + 1.5 * n2.y) + vec3f(0.0, 0.25, 0.0) + n2 * 0.9, 0.10 + 0.55 * m);
        (*s).z *= 1.0 - 0.3 * smoothstep(0.34, 0.47, length(p)); // nothing ever reaches the edge of the picture
    }""", seed=seed, **{**COLD, "curl": 0.15, "thin": 0.965, "drag": 0.97, **gas})


def puff(seed, **gas):
    """One kick of dust: it jumps up, rolls outwards and tears. Plays once."""
    return gf.Fire((160, 160, 160), """fn source(q: vec3f, v: ptr<function, vec3f>, s: ptr<function, vec4f>) {
        if (u.frame > 8.0) { return; }
        let p = q - vec3f(0.0, 0.36, 0.0);
        let n = nv(q * 7.0 + u.seed * 9.7);
        let n2 = nv(q * 17.0 + u.seed * 3.3);
        let r = length(p / vec3f(0.20, 0.12, 0.20) + n * 0.95 + n2 * 0.6);
        let m = 1.0 - smoothstep(0.4, 1.0, r);
        (*s).z = max((*s).z, m * 1.25);
        let out = normalize(p + vec3f(0.0, 0.05, 0.0));
        *v = mix(*v, out * (2.2 + 2.2 * n.y) + vec3f(0.0, 0.5, 0.0) + n * 1.2 + n2 * 1.1, m);
    }""", seed=seed, **{**COLD, "curl": 0.13, "thin": 0.988, "drag": 0.975, **gas})


gf.dye(gf.lit_reel(billow, seed=1, frames=64, every=3, warm=90, loop=16, k=0.15, look=dict(scale=0.80), **LIGHT), out / "Billow.png", cover=1.35, cover_gamma=1.15, soft=0.12, **GREY)
gf.dye(gf.lit_reel(puff, seed=2, frames=64, every=2, warm=3, k=0.17, look=dict(scale=0.84, foot=6.0), **LIGHT), out / "Puff.png", cover=1.35, cover_gamma=1.15, soft=0.14, die=36, **GREY)
