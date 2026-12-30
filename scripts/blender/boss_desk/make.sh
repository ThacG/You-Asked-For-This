#!/usr/bin/env bash
# Build models and render them. BOSSDESK=<folder> changes where they go.
# Usage: make.sh all | make.sh build <file.py> [names] | make.sh view <out name> <spacing> <turn> <names>
#        make.sh sheet <out name> <columns> <Name[:turn]>...    like a concept sheet, to compare
#        make.sh blend <out name> <gap> <names>    one .blend to open with the Blender MCP
B="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"
R="$(cd "$(dirname "$0")/../../.." && pwd -W)"; M="${BOSSDESK:-$R/assets/.local/BossDesk}"; S="$R/scripts/blender/boss_desk"
mkdir -p "$M/logs" "$M/shots"
case $1 in
all) xargs -P 5 -L 1 bash "$0" build <<'JOBS'
capsules.py CapsuleStapler CapsuleClock Pad SignFrame
capsules.py CapsuleLunchbox CapsuleTape
capsules.py CapsuleGlobe Console Barrier
plaza.py Mug MugPool MugBalcony
places.py Bonsai Terminal FxGears
places.py PcDeck Monitor
places.py PencilShop RulerBridge MonitorRamp
places.py Drawer ShopRamp DrawerRamp
ground.py Coaster Mat Desk Lamp
ground.py WindowWall Ceiling BossChair
garden.py GardenBed PlazaTree Notice FxStaple FxSandwich FxBell FxRoll FxSnowman
props.py BooksCorner BooksCornerB BooksA BooksB BooksC BooksD BooksLow BooksLowB BooksHigh BooksHighB
props.py Keyboard Note1 Note2 Note3 Note4 NoteBig NoteBigLow Contract MousePad Pen Eraser Pencil Clip PushPin
props.py BigMug Phone Succulent Speaker PhotoFrame Trays Bench
props.py CafeRed CafeTeal CafeYellow LampPost Planter StringLights Drone Greeter
JOBS
;;
build) f=$2; shift 2; L="$M/logs/$(basename "$f" .py)$1.log"; "$B" -b --factory-startup -P "$S/$f" -- "$M/models" "$@" > "$L" 2>&1; grep -E "^MODEL|Error|File .*boss_desk" "$L";;
view) n=$2; s=$3; t=$4; shift 4; "$B" -b --factory-startup -P "$S/view.py" -- "$M/models" "$M/textures" "$M/shots/$n.png" "$s" "$t" "$@" > "$M/logs/view_$n.log" 2>&1; grep -E "Error" "$M/logs/view_$n.log";;
blend) n=$2; g=$3; shift 3; "$B" -b --factory-startup -P "$S/blend.py" -- "$M" "$M/$n.blend" "$g" "$@" > "$M/logs/blend_$n.log" 2>&1; grep -E "Error" "$M/logs/blend_$n.log"; ls "$M/$n.blend";;
sheet) n=$2; c=$3; shift 3; "$B" -b --factory-startup -P "$S/sheet.py" -- "$M" "$M/shots/$n.png" "$c" "$@" > "$M/logs/sheet_$n.log" 2>&1; grep -E "Error" "$M/logs/sheet_$n.log";;
esac
exit 0
