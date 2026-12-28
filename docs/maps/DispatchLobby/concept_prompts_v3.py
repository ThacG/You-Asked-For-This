"""Prompts for the version 3 lobby: several room capsules, no lift.

Usage: python concept_prompts_v3.py <draft install> <output folder> [A B C D]
Draws through Draft's Codex image route, using the signed-in subscription. Existing images are kept.
"""
import pathlib
import sys

COMMON = """Create exactly ONE landscape 1536x1024 illustrated environment concept painting for the LOBBY of an original Roblox co-op comedy game. Players accept absurd jobs such as catching a chicken loose in a supermarket. Single full-bleed illustration. No panels, borders, captions, logos or watermark.

HOW THE LOBBY WORKS, this must be obvious from the picture: many players roam one shared social space. Around it stand SEVERAL separate room capsules. A player steps onto the glowing pad of a free capsule to create a room, sets the number of players and friends-only or public on a small control console, friends step in, then the host starts and the capsule launches that group into the real game.
- Show at least five capsules, spread around the space, each on its own numbered glowing launch pad with a wide open doorway big enough for six characters and a clear walking route to it.
- Show different states at the same time: one empty and inviting, one filling with players, one with its door sealing for departure, and one blasting off spectacularly.
- A big floating sign above each capsule shows only a player count: "0/6", "2/6", "4/6" or "6/6".
- There is NO lift, NO elevator and no single central doorway.

CAPSULE DESIGN is the star. Every capsule has a bold, funny, instantly recognisable silhouette, layered mechanical detail, unusual proportions, personality, stickers, dents and glowing parts. Players should argue over which one to ride. NOT plain cylinders, NOT smooth white pods, NOT identical copies.

QUALITY: spectacular key art with a strong focal point, dramatic light and colour contrast, atmosphere, depth in foreground, middle ground and far background, rich environmental storytelling and energy. Hand-painted digital illustration with confident brushwork. NOT a 3D render, NOT an empty box room, NOT an office, NOT generic cyberpunk.
Shapes stay chunky and stylised so the place could be built in Roblox. Characters are blocky Roblox-style avatars with varied outfits, small in frame, waving, running, dancing and queueing.
COLOUR: a rich saturated scene. Mint glow means a capsule is safe to board, warm yellow is hazard and company colour, and electric blue is used for holograms.
Original design. No existing brands, games or characters.
"""

TAKES = {
    "A": """TAKE A, THE CAPSULE MACHINE. A gigantic retro gachapon capsule machine, tall as a building, towers over a round plaza. Its glass dome is packed with huge colourful two-tone capsule balls, and a spiral chute rolls them down onto the launch pads around the plaza. Each ball pops open like a toy capsule to become a room, with a different interior and add-ons: chicken wings and a beak, dinosaur spikes, shark teeth, a propeller hat, a crown of traffic cones. A giant crank is being turned by a worker robot. One full ball is being fired out of a launch tube in a burst of confetti and smoke. Evening, thousands of warm bulbs, festival mood.""",
    "B": """TAKE B, THE SCRAPYARD LAUNCHPAD. A wild rocket hangar where the company built its launch capsules from whatever it had. The capsules are a rocket-powered shopping trolley with a bubble dome, a giant toaster with two glowing launch slots, a patched-up submarine with legs, a huge egg in a mechanical nest with a chicken cockpit, and a vending machine strapped to boosters. Sparks, cranes, cables, fuel hoses, patched hull plates, painted mascots and warning stripes everywhere. The hangar roof is open to a huge sunset sky with smoke trails from earlier launches. Heroic adventure mood, slightly unsafe.""",
    "C": """TAKE C, THE SKY DOCK. An open-air floating island station high above the clouds at golden hour. Curving wooden and metal piers reach out to separate floating pads, where fantastic flying capsules are moored: a whale-shaped airship pod, a jet-powered hot-air balloon with a diving bell cabin, a giant beetle with mechanical wings, a rubber duck with rocket engines, and a teapot with propellers. In the centre is a lively plaza with a food stall, a cosmetics shop, a huge tree strung with lanterns and a leaderboard shaped like a windmill. Distant floating islands hint at missions: a tiny supermarket, a smoking volcano, a dinosaur silhouette. Bright, magical, inviting and adventurous.""",
    "D": """TAKE D, THE MONSTER DEPOT. An underground neon-lit night station in a colossal cavern, where the ride to work is alive. Each room capsule is carried by a friendly giant mechanical creature resting on its pad: a frog whose open glowing mouth is the doorway, a snail with a glass passenger shell, a crab holding a cabin in its claws, a chicken robot with a cabin in its belly, and an anglerfish whose lure lights the pad. The frog is leaping away through a swirling mint portal in the cavern roof with a full crew. Glowing mushrooms, food carts, hanging signs, stairs, steam and puddle reflections. Mysterious, slightly scary, very funny, unforgettable.""",
}


def main():
    sys.path.insert(0, sys.argv[1])
    from mapstudio import cli_image

    out = pathlib.Path(sys.argv[2])
    failed = False
    for key in sys.argv[3:] or TAKES:
        target = out / f"Lobby_Concept_v3{key}.png"
        if target.exists():
            print(key, "already exists", flush=True)
            continue
        ok, why = cli_image._codex_image(
            cli_image.find_cli_tool("codex"), COMMON + "\n" + TAKES[key], target, timeout=400
        )
        print(key, "ok" if ok else why, flush=True)
        if not ok:
            failed = True
            break
    return failed


if __name__ == "__main__":
    raise SystemExit(main())
