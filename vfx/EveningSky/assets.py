"""Three evening skies over open land: Dusk with a big moon for the graveyard, Harvest with the sun on the hills for the farm, Golden with
haze over green hills for the jungle.

Six faces each, worked out from the direction they are seen in, so they meet without a seam. Run `flare bake vfx/EveningSky`.
SUN has to be where Lighting puts the sun, see Graveyard in src/run/client/Weather.luau.
"""
from flare.bake import output_dir
from flare.synth import shader

out = output_dir()

# How Studio hangs the faces, see vfx/DesertSky/assets.py.
FACES = dict(Ft="vec3f(a, b, -1.0)", Lf="vec3f(1.0, b, a)", Bk="vec3f(-a, b, 1.0)", Rt="vec3f(-1.0, b, -a)", Up="vec3f(b, 1.0, -a)", Dn="vec3f(-b, -1.0, -a)")
SUN = "normalize(vec3f(-0.972, 0.2066, 0.1132))"
MOON = "normalize(vec3f(-0.62, 0.40, 0.76))"
LOOKS = {
    "Dusk": dict(LOW1="vec3f(0.72, 0.36, 0.48)", LOW2="vec3f(1.0, 0.50, 0.22)", MID1="vec3f(0.45, 0.24, 0.50)", MID2="vec3f(0.82, 0.32, 0.42)",
                 TOP1="vec3f(0.15, 0.10, 0.29)", TOP2="vec3f(0.27, 0.15, 0.39)", LIT="vec3f(1.0, 0.52, 0.40)", SHADE="vec3f(0.30, 0.17, 0.40)", FAR="vec3f(0.42, 0.24, 0.46)", NEAR="vec3f(0.20, 0.13, 0.28)",
                 DISC="0.0", SHINE="1.0", STARS="1.0"),
    "Harvest": dict(LOW1="vec3f(0.80, 0.46, 0.54)", LOW2="vec3f(1.0, 0.64, 0.28)", MID1="vec3f(0.55, 0.33, 0.58)", MID2="vec3f(0.96, 0.44, 0.42)",
                    TOP1="vec3f(0.24, 0.19, 0.44)", TOP2="vec3f(0.38, 0.25, 0.52)", LIT="vec3f(1.0, 0.64, 0.46)", SHADE="vec3f(0.44, 0.26, 0.50)", FAR="vec3f(0.50, 0.32, 0.52)", NEAR="vec3f(0.27, 0.20, 0.34)",
                    DISC="1.0", SHINE="0.0", STARS="0.25"),
    "Golden": dict(LOW1="vec3f(0.90, 0.80, 0.56)", LOW2="vec3f(1.0, 0.80, 0.42)", MID1="vec3f(0.70, 0.76, 0.66)", MID2="vec3f(1.0, 0.76, 0.50)",
                   TOP1="vec3f(0.34, 0.54, 0.64)", TOP2="vec3f(0.60, 0.66, 0.64)", LIT="vec3f(1.0, 0.91, 0.70)", SHADE="vec3f(0.72, 0.64, 0.56)", FAR="vec3f(0.60, 0.68, 0.46)", NEAR="vec3f(0.22, 0.36, 0.20)",
                   DISC="1.0", SHINE="0.0", STARS="0.0"),
}

SKY = """
// A value that runs around the horizon without a seam. k picks another line.
fn around(way: vec2f, scale: f32, k: f32, n: i32) -> f32 { return fbm3(vec3f(way * scale, k), n); }

fn space(d: vec3f) -> vec3f {
    let sun = SUNDIR;
    let flat2 = normalize(d.xz + vec2f(1e-5, 0.0));
    let toward = dot(flat2, normalize(sun.xz)) * 0.5 + 0.5; // 1 where the sun goes down, 0 behind you
    let h = d.y / max(length(d.xz), 0.001); // height over the horizon, 1 is 45 degrees
    let low = vec3f(sun.x, sun.y * 0.45, sun.z); // the glow sits on the hills
    let near = max(0.0, dot(d, normalize(low)));

    // The air: orange at the horizon, pink over it, violet above.
    let side = smoothstep(0.30, 1.0, toward);
    var c = mix(mix(LOW1, LOW2, side), mix(MID1, MID2, side), smoothstep(0.03, 0.30, h));
    c = mix(c, mix(TOP1, TOP2, toward), smoothstep(0.18, 1.05, h));
    c += LOW2 * (0.30 * pow(near, 10.0) + 0.32 * pow(near, 60.0));

    // The first stars, only high up and away from the glow.
    let cell = floor(d * 170.0);
    let spark = hash31(cell);
    let star = step(0.9965, spark) * smoothstep(0.55, 0.1, length(fract(d * 170.0) - 0.5));
    c += vec3f(0.9, 0.85, 1.0) * star * smoothstep(0.45, 1.3, h) * (1.0 - 0.8 * toward) * STARS;

    // The moon, with its grey seas and a wide pale ring of haze.
    let moon = MOONDIR;
    let off = acos(clamp(dot(d, moon), -1.0, 1.0));
    let R = 0.074;
    let face = 1.0 - smoothstep(R - 0.0015, R + 0.0015, off);
    let seas = smoothstep(0.44, 0.62, fbm3(d * 17.0 + vec3f(3.0, 1.0, 7.0), 5));
    let pits = fbm3(d * 60.0, 4) - 0.5;
    let ball = sqrt(max(0.0, 1.0 - (off / R) * (off / R)));
    let disc = mix(vec3f(1.0, 0.90, 0.70), vec3f(0.86, 0.68, 0.55), seas * 0.75) * (0.80 + 0.24 * ball + 0.16 * pits);
    c += vec3f(1.0, 0.74, 0.56) * (0.30 * exp(-off / 0.07) + 0.12 * exp(-off / 0.24)) * SHINE;
    c = mix(c, disc, face * SHINE);

    // Long thin clouds on a flat ceiling, lit from below by the last light.
    if (d.y > 0.012) {
        let p = d.xz / (d.y + 0.10);
        let along = normalize(vec2f(-sun.z, sun.x)); // they lie across the glow
        let q = vec2f(dot(p, along) * 0.42, dot(p, normalize(sun.xz)) * 1.25);
        let w = vec2f(fbm3(vec3f(q * 0.8, 3.0), 4), fbm3(vec3f(q * 0.8, 9.0), 4)) - 0.5;
        let at = vec3f(q + w * vec2f(1.1, 0.75), 4.0);
        let thick = fbm3(at, 7);
        let lit = fbm3(at + vec3f(0.0, 0.17, 0.0), 7);
        let fine = fbm3(at * vec3f(3.1, 5.2, 1.0) + 11.0, 5) - 0.5;
        let cover = smoothstep(0.47, 0.63, thick + 0.10 * fine) * smoothstep(0.012, 0.07, h) * (1.0 - 0.55 * smoothstep(0.7, 1.7, h));
        let edge = clamp((thick - lit) * 5.0 + 0.42 + fine * 0.7, 0.0, 1.0);
        let cloud = mix(SHADE, LIT, edge * (0.30 + 0.70 * toward) * (1.0 - 0.5 * smoothstep(0.3, 1.3, h)));
        c = mix(c, cloud, cover * mix(0.86, 0.45, face * SHINE));
    }

    // The sun of the earlier hour, half behind the hills.
    let far = acos(clamp(dot(d, normalize(low)), -1.0, 1.0));
    c = mix(c, vec3f(1.0, 0.93, 0.66), (1.0 - smoothstep(0.052, 0.057, far)) * DISC);
    c += vec3f(1.0, 0.66, 0.30) * 0.5 * exp(-far / 0.09) * DISC;

    // Three rows of far hills, each darker, the last one with trees on it.
    let row3 = 0.022 + 0.085 * smoothstep(0.30, 0.78, around(flat2, 1.7, 21.0, 4));
    c = mix(c, mix(FAR, LOW2, 0.34 * side + 0.10), smoothstep(row3 + 0.0015, row3 - 0.0015, h));
    let row2 = 0.010 + 0.070 * smoothstep(0.32, 0.76, around(flat2, 2.6, 5.0, 4));
    c = mix(c, mix(mix(FAR, NEAR, 0.55), LOW2, 0.20 * side), smoothstep(row2 + 0.0012, row2 - 0.0012, h));
    let woods = pow(around(flat2, 90.0, 31.0, 3), 1.4) * 0.020 * smoothstep(0.44, 0.60, around(flat2, 7.0, 12.0, 3));
    let row1 = 0.004 + 0.040 * smoothstep(0.34, 0.74, around(flat2, 3.7, 44.0, 4)) + woods;
    let ground = mix(NEAR, LOW2, 0.07 * side);
    c = mix(c, ground, smoothstep(row1 + 0.001, row1 - 0.001, h));

    // Mist in the valleys, and nothing but that below the horizon.
    c = mix(c, mix(FAR, LOW1, 0.45), 0.55 * smoothstep(0.050, 0.0, h));
    return c;
}

fn finishing(c: vec3f, uv: vec2f) -> vec4f {
    return vec4f(clamp(c + (hash21(uv * 4096.0) - 0.5) / 160.0, vec3f(0.0), vec3f(1.0)), 1.0);
}
"""

for name, tones in LOOKS.items():
    sky = SKY.replace("SUNDIR", SUN).replace("MOONDIR", MOON)
    for key, value in tones.items():
        sky = sky.replace(key, value)
    for face, ray in FACES.items():
        code = sky + f"""
fn shade(uv: vec2f, u: U) -> vec4f {{
    var c = vec3f(0.0);
    for (var i = 0; i < 4; i++) {{
        let o = (vec2f(f32(i % 2), f32(i / 2)) - 0.5) * 0.5 / u.res;
        let a = (uv.x + o.x) * 2.0 - 1.0;
        let b = 1.0 - (uv.y + o.y) * 2.0;
        c += space(normalize({ray}));
    }}
    return finishing(c * 0.25, uv);
}}"""
        shader.bake_shader(code, out / f"{name}{face}.png", size=1024, dilate_alpha=False)
