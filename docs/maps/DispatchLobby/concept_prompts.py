"""Prompts for the illustrated Dispatch HQ lobby concepts.

Usage: python concept_prompts.py <draft install> <output folder> [A B C D E]
Draws through Draft's Codex image route, using the signed-in subscription. Existing images are kept.
"""
import pathlib
import sys

COMMON = """Create exactly ONE landscape 1536x1024 painted environment concept illustration for an original Roblox co-op comedy game for 1 to 6 players. Single full-bleed image. No panels, captions, logos or watermark. The only readable text is what is listed below.

SETTING: the headquarters lobby of "Dispatch HQ", a proud, cheerful company from a cool retro-future that fulfils absurd contracts and has badly underestimated the danger. It must feel like a real, busy, lived-in workplace with layers of detail: a foreground, a rich middle ground and deep background, several floor levels, overhead machinery, and small jokes to discover. NOT a plain box room, NOT empty, NOT symmetrical office stock art.

SHARED LANDMARKS, all must appear:
- A colossal industrial lift with thick bevelled charcoal doors, a glowing mint safety frame, exposed cables, counterweights and gears. It is the biggest shape and the clear focal point.
- A wide mechanical split-flap board above the lift, clearly reading "CATCH THE CHICKEN".
- Clear pneumatic tubes with brass collars carrying yellow capsules from a request counter to the board.
- A raised walkway or mezzanine reached by broad stairs, and at least two side areas opening off the main hall. One side area is closed by a big yellow and charcoal striped roller shutter, clearly space reserved for later.
- Five or six blocky Roblox-style employees in work overalls and yellow hard hats, small in frame, for scale and humour.
- A wide uncluttered walking route from the foreground to the lift.

FUTURISTIC LAYER: advanced technology with a chunky, tactile, retro-future personality. Floating holographic job tickets and wayfinding arrows, glowing floor guide lines, small hovering courier drones, magnetic capsule rails beside the glass tubes, sleek curved panels with crisp light seams, large curved displays, helpful round-bodied robots. It should look cool and aspirational, then funny on a second look. NOT generic cyberpunk, no neon city, no purple and pink lighting, no sterile white spaceship corridor.

STYLE: polished stylised semi-low-poly game art with painterly lighting, chunky exaggerated proportions, soft bevels, big readable shapes and confident silhouettes. It should look buildable in Roblox. NOT photorealistic, no noisy texture.
PALETTE: charcoal #20262D and grey #64717C structure, warm ivory #EFE6D2 panels, mint #65F5BE reserved for the lift, hazard yellow #FFCA38 for capsules and warnings, blue #398AFF for signs, screens and holograms. Warm wood, brass and plants as small accents. Red only as one tiny warning light.
Original design. No existing brands or characters.
"""

TAKES = {
    "A": """TAKE A, THE GRAND ATRIUM. Wide eye-level view from just inside the entrance of a tall three-storey company atrium with a skylight. A curved reception desk stands off to one side. Balconies wrap the hall, with office windows and tiny workers behind them. The lift tower rises through every floor to the skylight. Left side area: a cheerful staff shop with uniforms and hats on stands. Right side area: the request counter. Hanging banners, retro floor inlay leading to the lift, and a giant framed "EMPLOYEE OF THE MONTH" portrait of a very smug chicken. Mood: bright morning, optimistic, grand and slightly ridiculous.""",
    "B": """TAKE B, THE REQUEST MACHINE. Three-quarter view of a warm mechanical sorting hall where the pneumatic tubes ARE the architecture. Dozens of tubes loop overhead into a huge brass and charcoal sorting machine built around the lift, with hoppers, conveyor belts, stamping arms, dials and an overflowing pile of yellow capsules. Workers on gantries try to keep up and one is being carried off by a conveyor. The request counter in the foreground has a long queue rope and a slot labelled "ASK NICELY". Mood: cosy amber machine light with a mint glow from the lift, joyful chaos, clever and busy but with a readable route.""",
    "C": """TAKE C, THE SHAFT. Dramatic low-angle view inside a round hall built around an enormous vertical lift shaft that plunges far below and rises out of sight. A broad ring-shaped floor with railings and a solid bridge leads to the lift. Mezzanine rings above hold a break room, lockers and a dispatch control booth with glowing blue screens. Strange evidence of past contracts is on display: a dinosaur footprint through a floor panel, a rattling crate stamped "DO NOT FEED", a shopping trolley stuck in a wall, giant claw marks patched with cheerful yellow tape. Mood: evening shift, warm pools of lamplight against cool shaft depth, exciting and a little ominous but still funny.""",
    "D": """TAKE D, THE LAUNCH BAY. The lobby is a sleek futuristic departure terminal and the lift is a colossal armoured launch capsule held in a ring of magnetic clamps and curved robotic arms, with a mint energy ring around its open door. A wide illuminated boarding bridge leads to it. Tiered waiting decks curve around the bay with holographic departure cards, a raised glass mission control booth, equipment lockers that unfold from the wall and a robot handing out hard hats. A drone struggles to carry a crate stamped "DO NOT FEED". Behind glass, spare lift capsules wait on a giant rotating carousel, one badly chewed. Mood: cool blue-grey dawn light, warm ivory interior glow, the thrill of a rocket launch run by an office.""",
    "E": """TAKE E, THE LIVING HQ. A futuristic headquarters that rearranges itself. Huge modular rooms on rails and robotic gantries slide and dock around a tall central lift core like a giant three-dimensional puzzle: a staff shop pod, a lounge pod, a trophy pod and one empty shuttered pod. The core is wrapped in glass tubes and magnetic rails carrying glowing yellow capsules. On the main floor a holographic contract table projects a small floating model of a supermarket with a tiny chicken running through it. One room pod has docked sideways with a worker still calmly sitting at the desk. Mood: bright, inventive, energetic, full of motion while the main floor stays calm and easy to read.""",
}


def main():
    sys.path.insert(0, sys.argv[1])
    from mapstudio import cli_image

    out = pathlib.Path(sys.argv[2])
    failed = False
    for key in sys.argv[3:] or TAKES:
        target = out / f"DispatchLobby_Concept_v2{key}.png"
        if target.exists():
            print(key, "already exists", flush=True)
            continue
        ok, why = cli_image._codex_image(
            cli_image.find_cli_tool("codex"), COMMON + "\n" + TAKES[key], target, timeout=280
        )
        print(key, "ok" if ok else why, flush=True)
        if not ok:
            failed = True
            break
    return failed


if __name__ == "__main__":
    raise SystemExit(main())
