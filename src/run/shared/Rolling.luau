--!strict
-- The football: numbers that the server rolls it with and that clients show. How it rolls is in src/run/server/Rolling.
local Rolling = {}

Rolling.Body = 1.5 -- how much room it needs to every side, in studs
Rolling.Reach = 9 -- a kick by the prompt
Rolling.Touch = 3.2 -- a kick by walking into it
Rolling.Walking = 3 -- somebody slower than this only stands beside it
Rolling.Again = 0.6 -- seconds between two kicks of one player
Rolling.Kick, Rolling.Sprint, Rolling.Walk = 44, 36, 22 -- speed after a kick: the prompt, running into it, walking into it
Rolling.Most = 70
Rolling.Friction = 14 -- studs per second lost each second
Rolling.Slope = 80 -- how hard a slope pulls
Rolling.Bounce = 0.6 -- of its speed left after a wall
Rolling.Corner = 4 -- seconds in a corner until a kick lifts it out
Rolling.Lost = 20 -- seconds without any way to the capsule until it is back where it started
Rolling.Air, Rolling.High, Rolling.Hop = 0.7, 6, 12 -- a lifting kick: seconds, how high, how far
Rolling.Loud, Rolling.Thud = 75, 45 -- how far a kick and a bounce are heard

return Rolling
