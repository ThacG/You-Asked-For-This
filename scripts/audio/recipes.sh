#!/bin/sh
# How the sounds of 31 December 2026 were put together from the ElevenLabs takes in assets/.local/Creatures/audio/takes. Run from the root of the repository:
#     sh scripts/audio/recipes.sh <out folder> [names]
# Nothing is overwritten, so give a new folder, listen, and copy what is good.
out=$1; shift; want=" $* "
a=assets/.local/Creatures/audio; t=$a/takes
mkdir -p "$out"
make() {
    name=$1; shift
    if [ "$want" != "  " ]; then case "$want" in *" $name "*) ;; *) return ;; esac; fi
    python scripts/audio/mix.py "$out/$name.mp3" "$@"
}
# again, because the old one did not pass
make CarBump "$t/CarBump_1.mp3 from=0.2 to=0.55 gain=-10" "$t/CarBump_3.mp3 at=0.3 to=0.7" loud=-17
make GravityOn "$t/GravityOn_2.mp3 to=1.3" "$a/LootThud.mp3 at=1.2 gain=2" loud=-20
make MonkeyChatter "$t/MonkeyChatter_3.mp3" loud=-22
make ProblemWhistle "$t/ProblemWhistle_3.mp3" loud=-19
make RabbitSqueak "$t/RabbitSqueak_1.mp3" loud=-22
make SaucerBeam "$t/SaucerBeam_1.mp3" loud=-18
make SkeletonSpot "$t/SkeletonSpot_2.mp3" "$a/SkeletonRattle.mp3 at=0.2 gain=-3" loud=-18
[ -f "$t/OrbHum_tones.mp3" ] || assets/.local/Tools/ears/venv/Scripts/python.exe scripts/audio/orb.py "$t/OrbHum_tones.mp3"
make OrbHum "$t/OrbHum_tones.mp3" loud=-25
# new: the tomb
make StoneGateOpen "$t/MirrorTurnLoop_1.mp3 to=2.3 fade=0.2" "$t/TombDoorBoom_1.mp3 to=0.8 at=2.15 gain=-1 fade=0.4" loud=-18
make MirrorTurnLoop "$t/MirrorTurnLoop_1.mp3 fade=0" seam=0.5 loud=-22
make LightLock "$t/SaucerBeam_2.mp3 to=0.6 gain=-8 fade=0.2" "$t/FindEpic_1.mp3 at=0.45 pitch=4" loud=-20
make TombDoorBoom "$a/StatueScrape.mp3 to=0.8 gain=-9" "$t/TombDoorBoom_1.mp3 at=0.6" loud=-15
# new: objectives
make CameraShutter "$t/CameraShutter_1.mp3 to=0.12" "$t/CameraShutter_1.mp3 to=0.2 at=0.09 pitch=2 gain=-3" loud=-22
make SnackCrunch "$t/SnackCrunch_1.mp3" "$a/DinosaurMunch.mp3 pitch=9 to=1.6 high=400 gain=-3 at=0.1" loud=-22
make MachineWake "$t/MachineWake_1.mp3" "$t/GravityOn_2.mp3 at=0.4 gain=-3" "$a/RobotBeep.mp3 at=1.9 gain=-3" loud=-22
[ -f "$out/ContractStamp.mp3" ] || cp "$t/ContractStamp_1.mp3" "$out/ContractStamp.mp3"          # the take as it is, trimmed it rated worse
# new: lobby and shop
make InviteKnock "$t/InviteKnock_1.mp3 to=0.62" "$a/CallBell.mp3 at=0.6 gain=-3" loud=-20
make PurchaseDone "$t/PurchaseDone_1.mp3" "$t/ContractStamp_1.mp3 from=0.12 at=0.85 gain=-2" loud=-20
make PurchaseDenied "$t/PurchaseDenied_1.mp3 to=0.2 fade=0.03 low=3000" "$t/PurchaseDenied_1.mp3 to=0.32 at=0.26 fade=0.06 low=3000 pitch=-3" loud=-22
# new: finds, each level longer and louder than the one before
make FindEpic "$t/FindEpic_1.mp3" loud=-20
make FindLegendary "$t/FindLegendary_1.mp3" loud=-18
make FindMythic "$t/FindMythic_1.mp3" "$t/FindEpic_1.mp3 at=0.5 gain=-5 pitch=-5" "$t/FindEpic_1.mp3 at=1.0 gain=-5" "$t/FindLegendary_1.mp3 at=0.35 gain=-5" long=3.6 loud=-17 hall=0.2
make MutationSparkle "$t/MutationSparkle_3.mp3" loud=-22
make DeeperLift "$t/DeeperLift_1.mp3 gain=-3" "$a/RobotRoll.mp3 pitch=-8 to=2.6 fade=0.4" "$a/CallBell.mp3 at=2.6 gain=-3" loud=-20
# second round
[ -f "$out/OfficeShift.mp3" ] || cp "$t/OfficeShift_6.mp3" "$out/OfficeShift.mp3"                # the take as it is, louder it rated worse
# new: the doppelganger and the brainrot
v="$t/DoubleTag_voice.mp3"
make DoubleTag "$v from=0.08 to=0.62" "$a/OrbPop.mp3 at=0.42 gain=-2 to=0.45 fade=0.15" loud=-20
make DoubleGiggle "$t/DoubleGiggle_3.mp3 pitch=-2 to=1.0" "$v from=3.8 to=4.4" "$v from=3.8 to=4.1 pitch=-5 at=0.95 gain=-3" loud=-20
# BrainrotSong: assets/.local/Tools/ears/venv/Scripts/python.exe scripts/audio/song.py BrainrotSong.mp3 takes/BrainrotSong_voice1.mp3

# In mix.py low= keeps what is below and high= what is above.
# second round of 31 December, after the advice of Codex
E=assets/.local/Tools/ears/venv/Scripts/python.exe
grain() { [ -f "$t/$1" ] || { n=$1; shift; $E scripts/audio/grains.py "$t/$n" "$@"; }; }
v="$t/PenguinHonk_old.mp3"                                                                        # the old finished one, its leading silence cut off
make PenguinHonk "$v from=0.34 to=0.69 pitch=-4" "$t/PenguinHonk_3.mp3 from=0.03 to=0.3 pitch=-9 low=1200 trem=38 gain=-8" "$t/PenguinHonk_3.mp3 from=0.52 to=0.69 pitch=-3 at=0.48 gain=-2 fade=0.08" loud=-21
grain ScorpionNest_taps.mp3 1.8 110 swarm $t/ScorpionNest_2.mp3 $t/ScorpionNest_3.mp3 $t/ScorpionNest_8.mp3
grain ScorpionNest_shells.mp3 1.07 40 swarm $t/ScorpionNest_2.mp3 $t/ScorpionNest_7.mp3
make ScorpionNest "$t/ScorpionNest_taps.mp3 high=1200 low=7000 fade=0.1" "$t/ScorpionNest_shells.mp3 pitch=-9 high=500 low=2200 gain=-5" "$t/ScorpionNest_3.mp3 from=0.38 to=1.7 high=900 low=4000 gain=-13 fade=0.3" loud=-21
h="$t/PowerHum_1.mp3"; c="$t/PowerClunk_2.mp3 from=0.01 to=0.14 pitch=6 fade=0.05"; l="$t/PowerLamp_1.mp3 high=1500 fade=0.05"
make ShopPowerCut "$h low=140 to=2.75 gain=-7 fade=0.1" "$h high=140 low=330 to=2.3 gain=-9 fade=0.06" "$h high=330 low=800 to=1.9 gain=-11 fade=0.06" "$h high=800 low=2500 to=1.4 gain=-12 fade=0.06" "$h high=2500 to=1.05 gain=-15 fade=0.06" \
    "$t/PowerClunk_1.mp3 from=0.05 to=0.25 fade=0.08 at=0.55 gain=-3" \
    "$c at=1.05 gain=-2" "$l at=1.07 to=0.25 gain=-6" "$c at=1.4 gain=-3" "$l at=1.42 to=0.3 gain=-8" "$c at=1.9 gain=-4" "$l at=1.92 to=0.25 gain=-10" "$c at=2.3 gain=-5" "$l at=2.32 to=0.3 gain=-12" "$c at=2.75 gain=-6" "$l at=2.77 to=0.22 gain=-14" \
    "$h low=420 from=1.0 to=3.6 at=2.4 glide=-14 gain=-12 fade=0.9" "$c at=3.6 gain=-7" long=4.0 loud=-20
make Room "$t/Room_8.mp3 fade=0" "$t/Room_7.mp3 high=150 low=400 gain=-7 fade=0" floor=65 seam=1.5 loud=-38
v="$t/AlienChatter_old.mp3"                                                                       # the old finished one, in three phrases with breaths
make AlienChatter "$v to=0.41 fade=0.02" "$v from=0.41 to=1.02 at=0.52" "$v from=1.02 at=1.24 fade=0.11" "$v to=0.2 pitch=-12 low=700 gain=-12" "$v from=0.41 to=1.02 at=0.52 pitch=-0.6 gain=-12" \
    "$t/ScorpionNest_2.mp3 from=1.2 to=1.27 high=900 low=5000 pitch=-5 at=0.44 gain=-7" "$t/ScorpionNest_2.mp3 from=1.2 to=1.27 high=900 low=5000 pitch=2 at=1.16 gain=-7" long=1.8 loud=-20
grain SandPourLoop_pebbles.mp3 6.7 14 stream $t/DustTrickle_1.mp3 $t/DustTrickle_2.mp3
s="$t/SandPourLoop_9.mp3"
make SandPourLoop "$s above=6000 by=-7 fade=0" "$s high=1000 low=4000 gain=-4 fade=0" "$t/SandPourLoop_pebbles.mp3 pitch=-3 high=600 low=5000 gain=-8 fade=0" seam=0.4 loud=-26
make GooseHonk "$t/GooseHonk_10.mp3 from=1.03 to=1.6 pitch=-3" "$t/GooseHonk_10.mp3 from=0.1 to=0.65 pitch=-4 glide=-2 at=0.83 gain=2" \
    "$t/GooseHonk_8.mp3 from=1.87 to=2.1 pitch=-14 low=350 trem=31 gain=-9" "$t/GooseHonk_8.mp3 from=1.87 to=2.1 pitch=-15 low=350 trem=29 gain=-7 at=0.83" loud=-17
make GooseHiss "$t/GooseHiss_5.mp3 to=0.06 gain=2 fade=0.02" "$t/GooseHiss_5.mp3 from=0.04 to=0.62 above=6000 by=-5 fade=0.2" "$t/GooseHonk_8.mp3 from=1.9 to=2.34 pitch=-8 high=220 low=600 trem=34 gain=-8 at=0.03 fade=0.2" loud=-22
# first sounds of the cavern and the graveyard
make RoomCavern "$t/RoomCavern_1.mp3 fade=0" floor=60 seam=1.5 loud=-27
make RoomGraveyard "$t/RoomGraveyard_1.mp3 fade=0" floor=60 seam=1.5 loud=-29
make CeilingCreak "$t/CeilingCreak_1.mp3 from=0.06 to=0.95 fade=0.15" "$t/CeilingCreak_3.mp3 from=0.14 to=1.1 pitch=-2 gain=-4 fade=0.15" loud=-20
make CeilingRumble "$t/CeilingRumble_1.mp3 from=0.1 fade=0.6" "$t/CeilingRumble_3.mp3 from=0.02 pitch=-5 gain=-7 fade=0.6" long=2.6 sub=0.2 loud=-16
make DustTrickle "$t/DustTrickle_2.mp3 from=0.06 fade=0.35" loud=-26
make StoneFall "$t/StoneFall_2.mp3 fade=0.3" "$t/StoneFall_1.mp3 at=0.12 gain=-7 fade=0.3" "$a/SmashWall.mp3 pitch=-4 gain=-5 at=0.02 fade=0.3" long=1.5 loud=-16
make GraveThinks "$t/GraveThinks_2.mp3 from=0.18 fade=0.3" "$t/GraveThinks_1.mp3 at=1.0 glide=4 gain=-4 fade=0.2" "$t/MutationSparkle_3.mp3 at=2.1 gain=-9 fade=0.3" long=3.0 loud=-22
make GraveBell "$t/GraveBell_2.mp3 from=0.06 fade=0.7" loud=-18
