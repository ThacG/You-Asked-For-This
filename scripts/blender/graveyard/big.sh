#!/bin/sh
# A large picture of finished models: sh big.sh <out.jpg> <columns> Name:turn:height ...
cd "$(dirname "$0")"; out=$1; cols=$2; shift 2; T="$(dirname "$out")"
sed 's/cols\*W\*56/cols*W*150/;s/rows\*H\*56/rows*H*150/' ../boss_desk/sheet.py > "$T/_big.py"
"C:/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup -P "$T/_big.py" -- "$(cygpath -am ../../../assets/.local/CapsuleRun/Graveyard)" "$T/_big.png" $cols "$@" > /dev/null 2>&1
python -c "
import cv2,sys
i=cv2.imread(sys.argv[1]+'/_big.png',-1);a=i[...,3:]/255;cv2.imwrite(sys.argv[2],(i[...,:3]*a+200*(1-a)).astype('uint8'),[cv2.IMWRITE_JPEG_QUALITY,88])" "$T" "$out"
