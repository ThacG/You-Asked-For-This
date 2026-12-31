# Capsule run effects

Thac's words: "cool vfx with flare".

**Picture:** the storyboard [Concept_FX_CapsuleRun_A](../../assets/previews/Concept_FX_CapsuleRun_A.png).

**Story:** a dinosaur in a guard's uniform means it. It snorts, runs with sparks at its claws and does not notice the wall in time. The shop answers like a cartoon and then slowly, honestly: dust sinks, cracks stay, stars circle.

These effects belong to moments the game already has. The server decides the moment, every client draws it. Nothing here changes health, speed or the camera of another player.

| Moment | What a player sees | Size next to an avatar | Length |
| --- | --- | --- | --- |
| Dinosaur winds up, the warning | One curl of steam from each nostril, breath, dust kicked back by each foot | Curls head high, dust to the knee | 1 s |
| Dinosaur charges | Two clouds per heavy step that stay behind as a trail, low wide sparks from its claws | 2 × the avatar's height | While it charges |
| Charge hits a wall, 0 s | A yellow comic star, torn flash. Nothing stands in front of them. | Star 2.5 × the avatar's height | 0.26 s |
| The same, 0–1.3 s | Five real lumps and eleven chips fly back, cracks in the floor and in the wall. Eight clouds of dust roll away over the floor, sideways and back past the monster. | Clouds as high as the avatar, 24 studs wide together | 1.3 s |
| The same, after 0.35 s | Thin dust creeps on over the floor. Five uneven stars around its head, two draw their orbit. | Above its head | Cracks 6 s, stars while stunned |
| Roar | Breath cone and dust shaken from the floor | 2 × the avatar's height | 0.9 s |
| Chicken startled or caught | It kicks off a puff of dust, feathers burst out, brake and sink, three stay on the floor | As big as the bird | 3 s, floor 5 s |
| Power cut | Each lamp pours sparks, white and hot in the middle and orange at the ends. A spray hops across the floor and lights it warm. Two weaker spills follow. | Sparks fall to the floor | 2.4 s each |
| Chicken aboard | Mint ring and stars at the capsule's floor | Waist high | 1.2 s |
| Lamps over a wet floor | A long streak of light in the puddles | Room length | Always |
| Wet floor under dust or sparks | It goes matt for as long as they lie on it, then the reflections fade back in. A see-through floor would be drawn over them. | The floor of that room | 2 to 3 s |
| Dinosaur's head torch | A soft beam, warm while it looks around, red while it attacks | 58 studs | Always |
| Cold rooms | Low mist | Ankle high | Always |
| Film, the rift | A torn, glowing hole into space | Taller than the capsule | 1.7 s |
| Capsule doors and launch | Clouds of steam pushed outwards from both sides of the frame, half a door high first, then at the feet | Door high | 1.6 s |
| Campfire in the forest | Three or four painted tongues, sparks, a circle on the floor that shows where hunters cannot go | 6 studs, circle 28 across | 20 s |

Colour roles: dust is neutral, sparks and stars warm yellow, success mint. Red stays with the warning lane on the floor.

Limits: at most 14 effect parts alive at once, nothing drawn past 130 studs, no camera takeover. "Less motion" halves the particles, "Fewer flashes" drops the flash and the light and makes the star pale.

How to trigger: play the capsule run with the new shop.
