#!/bin/sh
# Checks the code and packs it for Studio: sh scripts/publish/pack.sh run|lobby|tutorial
# Prints the name of the pack, such as C271. It lies where Studio finds rbxasset://textures/doubleg_run/C271.rbxmx, and older ones are removed.
cd "$(dirname "$0")/../.." || exit 1
case $1 in run) l=C ;; lobby) l=L ;; tutorial) l=T ;; *) echo "run, lobby or tutorial?"; exit 1 ;; esac
out="$(cygpath -u "$(python scripts/studio_folder.py)")"
assets/.local/tools/lune.exe run scripts/luau/compile || exit 1
~/.rokit/tool-storage/kampfkarren/selene/0.32.0/selene.exe --config "$TEMP/selene.toml" src/run src/common src/lobby src/tutorial 2>&1 | tail -4
n=$(($(ls "$out" | sed -n "s/^$l\([0-9]*\)\.rbxmx$/\1/p" | sort -n | tail -1) + 1))
~/.rokit/tool-storage/rojo-rbx/rojo/7.7.0/rojo.exe build "scripts/publish/$1.project.json" -o "$(cygpath -w "$out/$l$n.rbxmx")" >/dev/null || exit 1
for old in "$out/$l"[0-9]*.rbxmx; do [ "$old" = "$out/$l$n.rbxmx" ] || rm -f "$old"; done
echo "$l$n"
