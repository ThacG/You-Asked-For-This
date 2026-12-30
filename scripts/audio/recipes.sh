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
make SandPourLoop "$t/SandPourLoop_1.mp3 fade=0" "$t/SandPourLoop_1.mp3 fade=0 from=2.5" "$t/SandPourLoop_1.mp3 fade=0 to=2.5 at=2.4" long=4.8 seam=0.6 loud=-26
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
# new: the goose, after what Codex said about the first one: two honks with air between them, the second lower and louder, and a short hiss that starts at once
make GooseHonk "$t/GooseHonk_10.mp3 from=1.03 to=1.6 pitch=-3" "$t/GooseHonk_10.mp3 from=0.1 to=0.65 pitch=-4 at=0.62 gain=2" "$t/GooseHonk_8.mp3 from=1.87 to=2.4 pitch=-4 gain=-9" "$t/GooseHonk_8.mp3 from=0.03 to=0.5 pitch=-5 gain=-7 at=0.62" loud=-17
make GooseHiss "$t/GooseHiss_3.mp3 from=1.02 to=1.8 high=350 fade=0.25" "$a/OrbPop.mp3 to=0.08 gain=-12" loud=-22
