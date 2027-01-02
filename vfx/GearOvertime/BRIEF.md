# Overtime

Ability 1 of the [effect plan](../../docs/plans/ABILITY_EFFECTS.md). Second version, 2 January 2027. The first one, two punched paper tapes, was the oldest effect and the weakest at 8.9. Its picture (Concept_Effect_GearOvertime_A.png) shows the old story. The picture of this version is [Concept_Effect_GearOvertime_B.png](../../assets/previews/Concept_Effect_GearOvertime_B.png), drawn on 3 January 2027.

**Story.** The clock says five. You punch in anyway, and the midnight oil catches fire on your back. You run on it, and it burns like a working night does: warm at first, then golden, and the last hour burns blue, because the last hour always burns hottest. Then the oil is gone, and you are a candle that somebody blew out.

**Feelings.** A deep breath, a kick in the back, joy, more joy, far too much, and a very long sigh.

**Format.** 0.35 s, then 6 to 8 s of running and 3 to 4 s of panting, attached to one avatar. The mane is up to 12 studs long in the first hour and 20 in the last, a little more in the jump. The runner keeps camera and controls.

**Colour jobs.** Amber is the oil that burns. Midnight indigo is the night it eats: the cooling track, the dark tongues in the own view, and from outside only a hint behind the fire. **Blue is saved for the last hour** and is seen nowhere before. Pale grey is what is left: breath and the smoke of the wick. White only at the roots. No red, nobody is warned.

Seconds from the moment the speed comes. `end` is when it goes.

| Seconds | Beat | What happens |
| --- | --- | --- |
| −0.35 | Trigger | The card goes into a brass punch clock, which is knocked shut. Sparks to one side. |
| −0.20 | Buildup | Light is drawn out of the room in curved threads, into the back. The view is drawn in and gets darker. |
| −0.08 | Held breath | Nothing moves. Between the shoulders stands one small flame, like on a candle. |
| 0 HIT | The break | The mane is there in 0.09 s and far too long, and whips back. A crown of uneven flames bursts out round the feet, some flat over the floor and some standing up. One short light. The body throws itself forward. |
| 0 to a third | First hour, amber | One body of flame streams back from shoulders, neck and back and tapers to a point like a comet: about 24 locks, each of a few broad tongues. Low flames dance on the last 7 studs of the track, the highest at the heel. Tips tear off as small flames. At every step fire kicks up at the heel. A burning track cools down behind, from amber to night. |
| a third | Second hour, gold | Everything draws in for 0.12 s, then jumps. A smaller crown. The mane is longer and golden. |
| end − 2 | Last hour, BLUE | The same once more, and the strongest. The saved colour, the longest mane. Instead of a crown a ring of low flames runs along round the feet for a second. |
| end − 0.8 | It sputters | The mane gasps: short, long, shorter, nearly out, once more. |
| end | Blown out | The locks let go of the back, stay where they were and go out from their tips. A cloud of grey. |
| end to pant | The wick | The body hangs forward. Smoke winds up from the head, and steam comes with every breath, slower each time. |
| pant − 1.5 to − 0.6 | One last flame | On top of the head a tiny amber flame lights again. It thinks about it. Pff. |

**What you see of yourself.** The card pumps in your fist, and fire streams off it. Flames lick in from the lower corners and the sides. Streaks of light rush by at real distances, so that they get faster the nearer they are. The crown runs out on the floor in front of you. The last little flame sits on the tip of your nose. The middle of the view always stays free. **What others see.** A dark runner, bent forward, in front of a burning mane, with a track behind that says where they ran.

**How the fire is made.** No flat sheet and no model: each lock is a Beam with two ends and a bend of its own, and a picture. The own view has three pictures of 9 to 16 slim tongues (OverLockA to C), the mane that others see three of its own (OverFlameA to C): two to four broad tongues that swing like an S, with open gaps, a bright line inside and loose drops behind the tips. A lock takes the next one when it is shortest, twelve times a second at most, as if it were drawn by hand. Colour comes from the Beam, so that it can change while it burns. Tips follow later than roots, so the mane bends when the runner turns, and it stands up when they slow down.

**Somebody comes later.** Everything hangs on the attributes OverFrom, OverUntil and PantUntil, so the effect starts in the middle.

**The mane from outside.** Fire is the mass. Of seven locks four are wide fire (bright root, orange tip), two are its short near-white heart and one is a dark accent: at most 56 % as long, half transparent, orange at the root and pushed behind the fire. All tips lean to one axis and none hangs to the ground, or it reads as wings. Fire is hardly additive (LightEmission 0.2): additive fire is see-through, and whatever is dark and opaque then takes over. A wave runs along every lock from the root to the tip, and both ends bend the same way, which is an S. The hours differ in length (amber is 60 % of blue), width, brightness and light. On the own body, seen with another camera, 16 wider locks do the work of 24.

**Reduced.** Less motion: half the locks, no crown, no streaks, no push of the view, no darkness. The fire sways instead of flickering, and the colours change softly. Fewer flashes: no light that jumps, no flicker. Weak devices: half the locks and streaks.

**Ends early.** The attributes go, and the folder goes with them. View, colours and poses are given back.

**Budget.** Everything is made once at the start and used again. Others see at most 24 locks, 14 of the crown, 10 torn tips, 6 at the heels, 9 low flames, 10 pieces of track and 2 of smoke, never more than 85 beams at once, and from 60 studs on every second lock. The runner sees 11 locks and 14 streaks instead of the mane. One light, about 55 particles. Not measured on a device yet.

**Sounds.** OtPunch −0.35, OtInhale −0.20, OtGo 0, OtSurge (8.7) at both jumps, the second one a little higher and louder, OtTick every 0.25 s in the last two seconds, OtSnuff (8.2), a flame that is blown out, at the end and, small and high, for the last little flame, OtPant with every breath. OtRip was made for paper and is no longer used. OtSurge and OtSnuff wait in Pack18 for their upload, until then FireLight and OtRip stand in.

**Looking at it without Studio.** `lune run vfx/GearStamp/film overtime-side out.json [calm] [dark]` plays the real scripts in a small pretend world, and `python vfx/GearStamp/look.py out.json out.png` draws the moments. That shows place, size and timing, not the light and finish of Studio. `overtime-own` is what the runner sees.
