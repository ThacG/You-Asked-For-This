"""The sky over the desert: a low sun, purple clouds lit from below, two rows of far mesas with a rock arch, and the wall of a sandstorm.

Six faces, worked out from the direction they are seen in, so they meet without a seam. Run `flare bake vfx/DesertSky`.
SUN has to be where Lighting puts the sun, see Desert in src/run/client/Weather.luau.
"""
from flare.bake import output_dir
from flare.synth import shader

out = output_dir()

# How Studio hangs the faces, tried out with labelled pictures: Ft is -Z, Lf is +X, Up has +X at the top of the picture.
FACES = dict(Ft="vec3f(a, b, -1.0)", Lf="vec3f(1.0, b, a)", Bk="vec3f(-a, b, 1.0)", Rt="vec3f(-1.0, b, -a)", Up="vec3f(b, 1.0, -a)", Dn="vec3f(-b, -1.0, -a)")
SUN = "normalize(vec3f(0.542, 0.208, 0.814))"

SKY = """
// A value that runs around the horizon without a seam. k picks another line.
fn around(way: vec2f, scale: f32, k: f32, n: i32) -> f32 { return fbm3(vec3f(way * scale, k), n); }

// How high a row of mesas reaches: flat tops, steep steps. Mostly gaps, so that each one is a shape of its own.
fn mesas(way: vec2f, scale: f32, k: f32, high: f32) -> f32 {
    let big = around(way, scale, k, 3);
    let step1 = smoothstep(0.535, 0.548, big);
    let step2 = smoothstep(0.585, 0.594, big + 0.02 * (around(way, scale * 6.0, k + 3.0, 3) - 0.5));
    let step3 = smoothstep(0.635, 0.642, big);
    let foot = smoothstep(0.42, 0.56, big);
    let rough = (around(way, scale * 22.0, k + 7.0, 4) - 0.5) * 0.10;
    return high * (0.20 * foot + 0.36 * step1 + 0.26 * step2 + 0.18 * step3 + rough * step1) ;
}

// Round billows of dust that melt into each other. xy: which way the surface leans, z: how far it bulges out.
fn billow(p: vec2f, k: f32) -> vec3f {
    let base = floor(p);
    var sum = vec3f(0.0);
    var all = 0.0001;
    for (var i = -1; i <= 1; i++) { for (var j = -1; j <= 1; j++) {
        let c = base + vec2f(f32(i), f32(j));
        let at = c + 0.5 + 0.8 * (vec2f(hash31(vec3f(c * 1.37, k)), hash31(vec3f(c * 1.91, k + 5.0))) - 0.5);
        let R = 0.60 + 0.45 * hash31(vec3f(c * 1.13, k + 9.0));
        let q = (p - at) / R;
        let z = max(0.0, 1.0 - dot(q, q));
        let w = pow(z, 3.0) * exp(5.0 * z);
        sum += vec3f(q, z) * w;
        all += w;
    }}
    return sum / all;
}

fn space(d: vec3f) -> vec3f {
    let sun = SUNDIR;
    let near = max(0.0, dot(d, sun));
    let flat2 = normalize(d.xz + vec2f(1e-5, 0.0));
    let toward = dot(flat2, normalize(sun.xz)) * 0.5 + 0.5; // 1 where the sun stands, 0 behind you
    let h = d.y / max(length(d.xz), 0.001); // height over the horizon, 1 is 45 degrees

    // The air: gold at the horizon near the sun, rose around it, deep violet above.
    let gold = mix(vec3f(0.86, 0.47, 0.42), vec3f(1.0, 0.66, 0.26), smoothstep(0.45, 1.0, toward));
    let rose = mix(vec3f(0.55, 0.33, 0.50), vec3f(0.90, 0.45, 0.36), smoothstep(0.35, 1.0, toward));
    let high = mix(vec3f(0.17, 0.14, 0.34), vec3f(0.30, 0.21, 0.42), toward);
    var c = mix(gold, rose, smoothstep(0.02, 0.24, h));
    c = mix(c, high, smoothstep(0.16, 0.95, h));
    c += vec3f(1.0, 0.62, 0.22) * (0.42 * pow(near, 14.0) + 0.5 * pow(near, 120.0));

    // Clouds lie on a flat ceiling, so they get narrow towards the horizon. Lit from below on the side of the sun.
    if (d.y > 0.02) {
        let p = d.xz / (d.y + 0.11);
        let w = vec2f(fbm3(vec3f(p * 0.55, 3.0), 4), fbm3(vec3f(p * 0.55, 9.0), 4)) - 0.5;
        let q = vec3f(p.x * 0.95 + w.x * 1.1, p.y * 1.5 + w.y * 1.1, 4.0);
        let thick = fbm3(q, 7);
        let lit = fbm3(q + vec3f(normalize(sun.xz) * 0.16, 0.0), 7);
        let cover = smoothstep(0.44, 0.60, thick) * smoothstep(0.03, 0.12, h);
        let edge = clamp((thick - lit) * 5.0 + 0.35, 0.0, 1.0);
        let shade = mix(vec3f(0.30, 0.20, 0.38), vec3f(0.44, 0.26, 0.40), toward);
        let glow = mix(vec3f(0.86, 0.42, 0.40), vec3f(1.0, 0.63, 0.30), smoothstep(0.4, 0.95, toward));
        let cloud = mix(shade, glow, edge * (0.45 + 0.55 * toward) * (1.0 - 0.45 * smoothstep(0.3, 1.2, h)));
        c = mix(c, cloud, cover * 0.9);
    }

    // The sun itself.
    let far = acos(clamp(dot(d, sun), -1.0, 1.0));
    c = mix(c, vec3f(1.0, 0.95, 0.76), 1.0 - smoothstep(0.034, 0.040, far));
    c += vec3f(1.0, 0.72, 0.34) * 0.55 * exp(-far / 0.075);

    // The storm: a wall of rolling dust to the right of the sun, darker at its foot.
    let mid = normalize(vec2f(-0.80, 0.60));
    let turn = atan2(flat2.x * mid.y - flat2.y * mid.x, dot(flat2, mid)); // radians from its middle
    let wall = 1.0 - smoothstep(0.75, 1.35, abs(turn));
    if (wall > 0.0) {
        let warp = vec2f(fbm3(vec3f(turn * 2.4, h * 2.4, 4.0), 6), fbm3(vec3f(turn * 2.4, h * 2.4, 14.0), 6)) - 0.5;
        let swirl = vec2f(fbm3(vec3f(turn * 15.0, h * 15.0, 24.0), 5), fbm3(vec3f(turn * 15.0, h * 15.0, 34.0), 5)) - 0.5;
        let at = vec2f(turn, h * 0.8) + warp * 0.30 + swirl * 0.055;
        let b1 = billow(at * 4.2, 1.0);
        let b2 = billow(at * 9.5 + 3.0, 2.0);
        let b3 = billow(at * 21.0 + 7.0, 3.0);
        let fine = fbm3(vec3f(at * 26.0, 8.0), 6) - 0.5;
        let lean = b1.xy * 0.62 + b2.xy * 0.34 + b3.xy * 0.13;
        let deep = b1.z * 0.55 + b2.z * 0.30 + b3.z * 0.15;
        let tops = wall * (0.52 + 0.10 * sin(turn * 2.3 + 0.7)) + 0.13 * (b1.z - 0.5) + 0.06 * (b2.z - 0.5) + 0.05 * fine - 0.03;
        let body = smoothstep(tops + 0.022, tops - 0.03, h);
        let light = clamp(0.40 + dot(lean, normalize(vec2f(0.6, 0.8))) * 0.62 + (deep - 0.5) * 0.55 + fine * 0.5 + (h - 0.25) * 0.35, 0.0, 1.0);
        var dust = mix(vec3f(0.37, 0.21, 0.20), vec3f(0.64, 0.37, 0.28), smoothstep(0.0, 0.55, light));
        dust = mix(dust, vec3f(0.97, 0.64, 0.42), smoothstep(0.5, 1.05, light) * (0.35 + 0.55 * toward));
        dust = mix(dust, vec3f(0.64, 0.38, 0.28), smoothstep(0.22, 0.0, h) * 0.85); // at the ground it is only haze
        c = mix(c, dust, body * smoothstep(0.0, 0.5, wall));
    }

    let ax = dot(flat2, normalize(vec2f(0.76, 0.65)));
    let ay = dot(flat2, normalize(vec2f(0.65, -0.76)));
    let room = 1.0 - smoothstep(0.90, 0.965, ax); // nothing stands in front of the arch or the sun

    // Two rows of mesas. The far one is blue with distance, the near one keeps its red and its bands of stone.
    let row2 = mesas(flat2, 5.0, 21.0, 0.095) * (1.0 - smoothstep(0.0, 0.3, wall));
    c = mix(c, mix(vec3f(0.47, 0.31, 0.46), gold, 0.32 + 0.25 * toward), smoothstep(row2 + 0.0015, row2 - 0.0015, h));
    let row1 = mesas(flat2, 3.4, 5.0, 0.165) * room;
    let bands = 0.5 + 0.5 * sin(h * 210.0 + 14.0 * around(flat2, 7.0, 2.0, 4));
    let cracks = 0.55 * around(flat2, 60.0, 31.0 + h * 9.0, 5) + 0.45 * around(flat2, 95.0, 11.0 + h * 90.0, 4); // down the face, and broken off across it
    let ledge = 5.0 + h * 14.0;
    let sunny = clamp((around(flat2 + 0.02 * normalize(sun.xz), 17.0, ledge, 4) - around(flat2, 17.0, ledge, 4)) * 4.0 + 0.45 + (cracks - 0.5) * 0.8, 0.0, 1.0);
    var rock = mix(vec3f(0.36, 0.17, 0.20), vec3f(0.80, 0.38, 0.24), sunny * (0.35 + 0.5 * toward));
    rock *= 0.93 + 0.07 * bands + 0.22 * (cracks - 0.5);
    rock = mix(rock, gold, 0.24 + 0.35 * smoothstep(0.05, 0.0, h));
    c = mix(c, rock, smoothstep(row1 + 0.001, row1 - 0.001, h));

    // One big arch, to steer by.
    if (ax > 0.5) {
        let u = ay / ax;
        let wob = (fbm3(vec3f(u * 40.0, h * 40.0, 2.0), 4) - 0.5) * 0.02;
        let outer = 0.150 - 1.1 * u * u - 26.0 * u * u * u * u + wob;
        let hole = length(vec2f((u + 0.01) / 0.150, (h - 0.012) / 0.092)) + wob * 6.0;
        let leg = step(abs(u), 0.26);
        let stone = smoothstep(outer + 0.0015, outer - 0.0015, h) * smoothstep(0.985, 1.015, hole) * leg;
        // Stone laid down in soft layers, worn round: lit from the side of the sun, dark under the span.
        let grain = fbm3(vec3f(u * 34.0, h * 46.0, 5.0), 5);
        let layer = 0.5 + 0.5 * sin(h * 260.0 + 5.0 * fbm3(vec3f(u * 9.0, h * 12.0, 8.0), 3));
        let under = smoothstep(0.0, 0.32, hole - 1.0);
        var rim = mix(vec3f(0.42, 0.20, 0.21), vec3f(0.90, 0.45, 0.27), clamp(0.50 - u * 2.2 + (grain - 0.5) * 1.5, 0.0, 1.0));
        rim *= (0.94 + 0.07 * layer) * (0.74 + 0.26 * under);
        rim = mix(rim, gold, 0.16 + 0.3 * smoothstep(0.05, 0.0, h));
        c = mix(c, rim, stone);
    }

    // Below the horizon only sand, in case somebody looks past the last hill.
    c = mix(c, mix(vec3f(0.72, 0.44, 0.28), gold, 0.35), smoothstep(0.002, -0.004, h));
    return c;
}

fn finishing(c: vec3f, uv: vec2f) -> vec4f {
    return vec4f(clamp(c + (hash21(uv * 4096.0) - 0.5) / 160.0, vec3f(0.0), vec3f(1.0)), 1.0);
}
"""

for face, ray in FACES.items():
    code = SKY.replace("SUNDIR", SUN) + f"""
fn shade(uv: vec2f, u: U) -> vec4f {{
    var c = vec3f(0.0);
    for (var i = 0; i < 4; i++) {{ // four looks per pixel, for clean edges on the mesas
        let o = (vec2f(f32(i % 2), f32(i / 2)) - 0.5) * 0.5 / u.res;
        let a = (uv.x + o.x) * 2.0 - 1.0;
        let b = 1.0 - (uv.y + o.y) * 2.0;
        c += space(normalize({ray}));
    }}
    return finishing(c * 0.25, uv);
}}"""
    shader.bake_shader(code, out / f"Desert{face}.png", size=1024, dilate_alpha=False)
