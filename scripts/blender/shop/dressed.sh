#!/usr/bin/env bash
# Build, bake and check the dressed older models of the shop, office and capsule. bash scripts/blender/shop/dressed.sh [build|bake]
cd "$(dirname "$0")/../../.." || exit 1
R="$(pwd -W 2>/dev/null || pwd)"; export BLENDER="C:/Program Files/Blender Foundation/Blender 5.2/blender.exe" PYTHONDONTWRITEBYTECODE=1
SHOP=(
 "goods.py Shelf ShelfBroken ShelfLow"
 "fixtures.py FreezerPeas FreezerPizza FridgeDrinks FridgeMeat ColdRack CounterBread CounterFish LaneOpen LaneShut Oven Rack LoadBoxes LoadWrap LoadDrums LoadCrates LoadSacks PalletBoxes PalletWrap DisplayBin DisplayCans"
 "rooms.py Lockers ServerRack Filing Safe Switchgear Sinks Generator Cubicle DeskSecurity DeskManager PalletJack"
 "extras.py Feed"
 "shell.py Cooler HighWindow FrameDoor FrameWide ExitDoor ExitWide DockGate Pillar"
)
OFFICE="OfficeDesk OfficeChair WaterCooler Copier"
HULL="HullStapler HullClock HullLunchbox HullTape HullGlobe"
names=(); for row in "${SHOP[@]}"; do names+=(${row#* }); done
if [ "$1" != bake ]; then
  for row in "${SHOP[@]}"; do BOSSDESK="$R/assets/.local/CapsuleRun/Shop" bash scripts/blender/boss_desk/make.sh build "../shop/${row%% *}" ${row#* }; done
  BOSSDESK="$R/assets/.local/CapsuleRun/Office" bash scripts/blender/boss_desk/make.sh build ../shop/office.py $OFFICE
  BOSSDESK="$R/assets/.local/CapsuleRun/Capsule" bash scripts/blender/boss_desk/make.sh build ../capsule/outside.py $HULL
fi
if [ "$1" != build ]; then
  python scripts/blender/shop/bake5.py Shop "${names[@]}" && python scripts/blender/shop/bake5.py Office $OFFICE && python scripts/blender/shop/bake5.py Capsule $HULL
  for s in Shop Office Capsule; do python scripts/materials/check_bake.py $s; done
fi
