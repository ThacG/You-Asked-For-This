# Going up

An ability of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Picture: assets/previews/Concept_Effect_GearLift_A.png.

**Story.** Somebody pressed the button three floors down. The building delivers the lift anyway, straight through the floor, with everybody who happens to stand there on its roof.

**Feelings.** Ding. Hm? Knock, knock, KNOCK. Oh no. WHOOOSH. Hop. And now the monsters look up.

**Format.** 0.7 s until it comes, 0.9 s up, then 6.3, 6.8 or 7.3 s, 1 s down. The deck is 9 studs wide and 8 deep, 16, 20 or 24 high, lower under a low ceiling and smaller in a narrow place. Who comes later finds it standing, from one part in GearWorld.

| Seconds | Beat | What happens |
| --- | --- | --- |
| 0 | Trigger | A brass button pops out of the floor and is trodden down. A yellow and black frame shows where the lift will be. |
| 0.2, 0.42, 0.5 | Buildup | Three knocks from below, each harder than the last. The tiles jump, dust shoots out of the joints. |
| 0.62 | Held breath | The tiles lie flat again. |
| 0.70 HIT | Break | The deck shoots up with the floor on its back. The cabin comes up under it, then the scissors open between them. Plates burst up, a ring of dust rolls out, the lamp flickers on. |
| 1.0 to 1.9 | The floor slides off | Nine tiles go over the right edge one after the other, tumble and lie there. |
| 1.6 | Stop | It stops too hard. Everybody hops, the gates rattle open. The lamp swings, and with it the pattern of the gates on floor and ceiling. |
| The end, 1 s | Back | It sinks, jerks, sinks. Dust from the joints. The last tile is pushed back on, crooked. |
| When something large comes | Knocked over | It shakes for 1.6 s, then it falls in 0.45 s. |

**Colour jobs.** Worn ivory and brass are the lift, yellow and black is where you may stand, warm orange light is its lamp. Dust and tiles take the colour of the floor.

**You see** the ceiling come closer, the number of the floor over the dial, and the pattern of the gate above you. Never a wall in your face. **Others see** a cage on folding arms, lit from inside, which everybody in the hall can find.

**The pattern.** LiftLight is calculated, not drawn: every ray goes from the lamp through the lattice to the floor, so the diamonds get longer and softer the farther away they land.

**Riding.** GearRules.lift says how high the deck is at any moment. Every client moves its own body by it and has its own floor up there, see GearController. The server lets loot ride along and keeps a solid floor there while the lift stands. Other people arrive on a screen a little late, so for whoever only watches the deck waits a tenth of a second too.

**Reduced.** One knock, no dust, no plates, no hop, no swinging lamp, no rattling.

**Budget.** 51 parts with four pairs of arms 55, about 90 particles, no beams, one light.

**Sounds.** GuDing 0.04, GuBump 0.2, 0.42 and 0.5, silence from 0.62, GuBurst and GuMusic 0.70, GuTile where tiles land, GuStop 1.6, GuDown with the end, GuTile when it is closed.
