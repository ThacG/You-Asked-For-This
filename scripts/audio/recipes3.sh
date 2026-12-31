#!/bin/sh
# Third round, 31 December 2026: second tries for sounds below 8 and first sounds for the snow, party, hotel and farm things. Takes are in
# assets/.local/Creatures/audio/round3/takes. Run from the root of the repository, into a new folder:  sh scripts/audio/recipes3.sh <out folder> [names]
# In mix.py low= keeps what is below and high= what is above. toy.py and grains.py made the takes without a number.
out=$1; shift; want=" $* "
a=assets/.local/Creatures/audio; o=$a/takes; t=$a/round3/takes
mkdir -p "$out"
make() {
    name=$1; shift
    if [ "$want" != "  " ]; then case "$want" in *" $name "*) ;; *) return ;; esac; fi
    python scripts/audio/mix.py "$out/$name.mp3" "$@" &
}
# ---- second tries
make GooseHonk "$t/GooseHonk_3.mp3 from=0.27 to=0.6" "$t/GooseHonk_3.mp3 from=0.65 to=1.12 at=0.52 gain=2" loud=-17
make GooseHiss "$o/GooseHiss_5.mp3 to=0.62 above=6000 by=-5 fade=0.2" "$o/GooseHonk_8.mp3 from=1.9 to=2.34 pitch=-8 high=220 low=600 trem=34 gain=-8 at=0.03 fade=0.2" loud=-22
v=$t/AlienChatter_3.mp3
make AlienChatter "$t/AlienChatter_4.mp3" loud=-20
make DustTrickle "$t/DustTrickle_4.mp3 from=0.3 to=1.25 high=800 low=7000 fade=0.3" "$t/DustTrickle_1.mp3 from=0.25 to=1.2 high=1500 low=7000 at=0.75 fade=0.3" "$t/DustTrickle_2.mp3 from=0.15 to=0.45 at=1.2 gain=-7" loud=-24
p=$t/GraveThinks_3.mp3
make GraveThinks "$p from=0.12 to=0.85 at=0.3 fade=0.35" "$p from=0.12 to=0.85 pitch=2 at=1.3 fade=0.35" "$p from=0.12 to=1.1 pitch=4 at=2.3 fade=0.5" "$o/MutationSparkle_3.mp3 at=2.45 gain=-10 fade=0.3" long=3.3 hall=0.15 loud=-22
q=$t/PenguinHonk_3.mp3
make PenguinHonk "$t/PenguinHonk_4.mp3 from=0.28 to=0.72 pitch=-2" "$t/PenguinHonk_4.mp3 from=0.45 to=0.72 pitch=1 at=0.5" loud=-20
make ScorpionNest "$t/ScorpionNest_claws.mp3 high=3000" "$t/ScorpionNest_claws.mp3 pitch=6 high=3000 at=0.4 gain=-4 from=0.3" "$o/DustTrickle_1.mp3 high=1500 gain=-14" long=2.3 loud=-20
h=$o/PowerHum_1.mp3; c="$o/PowerClunk_2.mp3 from=0.01 to=0.14 fade=0.05"; k="$o/PowerClunk_1.mp3 from=0.05 to=0.25 fade=0.08"; l="$a/LockerDoor.mp3 to=0.25 pitch=5 gain=-8"
make ShopPowerCut "$h from=0.3 to=1.45 low=1500 gain=-4 fade=0.03" "$h from=1.45 to=1.85 low=1200 at=1.15 gain=-8 fade=0.03" "$h from=1.85 to=2.25 low=900 at=1.55 gain=-12 fade=0.03" "$h from=2.25 to=2.65 low=600 at=1.95 gain=-16 fade=0.03" "$h from=2.65 to=3.1 low=350 at=2.35 gain=-19 fade=0.2" "$k at=0.6 gain=-2" "$c pitch=2 at=1.15" "$l at=1.2" "$c pitch=-3 at=1.55 gain=-2" "$l at=1.6" "$c at=1.95 gain=-3" "$l at=2.0" "$c pitch=-5 at=2.35 gain=-4" "$l at=2.4" "$k pitch=-4 at=2.85 gain=1" long=3.5 hall=0.2 loud=-20
make SandPourLoop "$o/SandPourLoop_9.mp3 above=4000 by=-9 fade=0" "$t/SandPourLoop_2.mp3 low=4000 high=500 gain=-3 fade=0" long=8 seam=0.4 loud=-26
make RoomGraveyard "$t/RoomGraveyard_2.mp3 low=2500 fade=0" "$t/ColdWind_1.mp3 low=900 gain=-3 fade=0" "$t/RoomGraveyard_1.mp3 from=10.0 to=10.25 pitch=3 at=6.0 gain=-8 fade=0.06" "$t/RoomGraveyard_1.mp3 from=10.0 to=10.4 pitch=3 at=6.6 gain=-8 fade=0.2" long=20 floor=65 seam=1.5 loud=-29
make RoomCavern "$t/RoomCavern_1.mp3 to=13.6 fade=0.5" "$t/RoomCavern_1.mp3 from=1 to=8 at=13 fade=0.5" "$t/ColdWind_1.mp3 low=300 gain=-9 fade=1" "$t/ColdWind_2.mp3 low=300 at=7 gain=-9 fade=1" "$t/ColdWind_1.mp3 low=300 at=13 gain=-9 fade=0.5" "$t/SnowMelt_1.mp3 from=0.55 to=0.9 at=3.6 gain=-7" "$t/SnowMelt_1.mp3 from=0.55 to=0.9 pitch=-4 at=10.4 gain=-9" "$t/SnowMelt_1.mp3 from=0.55 to=0.9 pitch=3 at=16.2 gain=-9" long=20 floor=65 hall=0.25 seam=0.5 loud=-27
make Room "$t/Room_2.mp3 low=1200 fade=0" "$a/RoomCity.mp3 low=500 gain=-12 fade=0" "$a/OfficeHum.mp3 low=1500 gain=-13 fade=0" floor=65 long=20 seam=1.5 loud=-33
# ---- first sounds
make SnowRollLoop "$t/SnowRollLoop_3.mp3 low=3000 fade=0" "$t/SnowRollLoop_1.mp3 pitch=-4 low=1200 gain=-6 fade=0" long=4 floor=60 seam=0.4 loud=-22
make SnowBurst "$t/SnowBurst_3.mp3 from=0.07 to=0.6 fade=0.2" "$t/SnowRollLoop_1.mp3 from=3.0 to=3.45 high=700 at=0.06 gain=-6 fade=0.25" loud=-18
make SnowMelt "$t/GooseHiss_3.mp3 from=0.15 to=0.55 high=2000 low=8000 gain=-11 fade=0.25" "$t/SnowMelt_1.mp3 from=0.15 to=1.2 at=0.25 fade=0.15" long=1.5 loud=-22
make CapybaraHum "$t/CapybaraHum_2.mp3 from=0.1 to=1.55 fade=0.25" "$t/CapybaraHum_nose.mp3 at=1.45 gain=-12" loud=-20
make CapybaraMunch "$t/CapybaraMunch_1.mp3 from=0.15 to=0.45" "$t/CapybaraMunch_1.mp3 from=0.67 to=0.9 at=0.36" "$t/CapybaraMunch_3.mp3 from=0.18 to=0.45 at=0.72" "$t/CapybaraMunch_1.mp3 from=1.15 to=1.35 at=1.08" loud=-21
make TigerGrowl "$t/TigerGrowl_1.mp3" loud=-19
make TigerPurr "$t/TigerPurr_3.mp3 above=150 by=6 fade=0" floor=55 seam=0.4 loud=-23
make PinataBonk "$o/InviteKnock_1.mp3 from=0.45 to=0.62 pitch=-3 fade=0.08" "$t/PinataBonk_2.mp3 from=0.27 to=0.55 high=500 gain=-3 at=0.03" "$t/PinataBurst_sweets.mp3 from=0.3 to=0.65 high=1500 at=0.14 gain=-9 fade=0.15" loud=-18
make PinataBurst "$t/PinataBurst_3.mp3 from=0.19 to=0.5 fade=0.1" "$o/InviteKnock_1.mp3 from=0.45 to=0.6 pitch=-7 gain=-3" "$t/PinataBurst_sweets.mp3 high=900 low=7000 at=0.18 gain=-2 fade=0.4" "$t/PinataBurst_1.mp3 from=0.6 to=1.3 at=0.5 gain=-10 fade=0.2" loud=-18
make SweetPick "$t/SweetPick_2.mp3 from=0.05 to=0.3 low=7000 gain=-6 fade=0.05" "$a/OrbPop.mp3 pitch=7 to=0.3 at=0.2 fade=0.12" loud=-22
make RainbowEnd "$a/MachineWake.mp3 from=0.4 to=1.3 gain=-7 fade=0.3" "$t/RainbowEnd_1.mp3 at=0.55 glide=3" "$t/RainbowEnd_1.mp3 pitch=7 at=1.25 gain=-2 fade=0.3" "$t/RainbowEnd_3.mp3 pitch=12 at=1.75 gain=-7 fade=0.3" "$o/MutationSparkle_3.mp3 at=1.9 gain=-9 fade=0.3" long=3.2 hall=0.15 loud=-19
make RibbonTug "$t/RibbonTug_1.mp3 from=0.07 to=0.55 low=4000 glide=5 fade=0.08" "$a/RabbitSqueak.mp3 from=0.23 to=0.42 pitch=2 at=0.47 gain=-5" loud=-22
make TagYou "$t/TagYou_notes.mp3" loud=-20
make CrowCaw "$t/CrowCaw_3.mp3 from=0.02 to=1.85" loud=-21
make TeacherWhistle "$t/TeacherWhistle_3.mp3 from=0.02 to=0.55 fade=0.04" loud=-20
make GateCreak "$t/GateCreak_2.mp3 from=0.3 to=2.3 fade=0.1" "$t/GateCreak_1.mp3 from=0.2 to=1.9 at=0.1 gain=-7" loud=-18
make LiftBell "$t/LiftBell_3.mp3 fade=0.6" "$t/LiftBell_3.mp3 pitch=-12 gain=-12 fade=0.6" long=2.0 loud=-21
make LiftGate "$t/LiftGate_rattle.mp3 high=600 low=7000 pitch=-3 to=0.8 fade=0.05" "$t/LiftGate_1.mp3 from=0.94 to=1.12 pitch=-3 at=0.82" loud=-20
make LiftMusic "$t/LiftMusic_2.mp3 fade=0" loop=1 loud=-25
make DoorKnock "$o/InviteKnock_1.mp3 to=0.62" long=0.9 loud=-20
make GuestCough "$t/GuestCough_1.mp3 from=0.08 to=0.9 low=2200 fade=0.1" loud=-22
k=$t/IceCrack_2.mp3
make IceCrack "$k from=0.57 to=0.7 pitch=1 high=500 gain=-7" "$k from=0.79 to=0.93 pitch=3 high=500 at=0.45 gain=-5" "$t/IceCrack_1.mp3 from=0.98 to=1.09 pitch=5 high=500 at=0.8 gain=-4" "$t/IceCrack_3.mp3 from=1.11 to=1.22 pitch=6 high=500 at=1.05 gain=-2" "$k from=0.57 to=0.7 pitch=8 high=500 at=1.24 gain=-1" "$t/IceCrack_1.mp3 from=1.17 to=1.3 pitch=9 high=500 at=1.38" "$a/IceFreeze.mp3 high=2000 to=1.6 gain=-14 fade=0.3" long=1.65 loud=-19
make IceGiveWay "$t/IceCrack_1.mp3 from=1.15 to=1.3 high=300" "$a/ProblemSplash.mp3 at=0.1 gain=1" "$t/IceGiveWay_2.mp3 from=0.03 to=0.6 low=900 at=0.06 gain=-7 fade=0.2" "$t/SnowMelt_1.mp3 from=0.55 to=1.0 at=0.8 gain=-9" long=1.6 loud=-18
make ColdWind "$t/ColdWind_3.mp3 fade=0" floor=60 seam=1.0 loud=-29
make RoomFarm "$t/RoomFarm_3.mp3 fade=0" "$t/RoomFarm_2.mp3 high=300 low=6000 gain=-10 fade=0" long=8 seam=1.0 loud=-28
wait
