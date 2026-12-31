#!/usr/bin/env bash
# look.sh [samples] <camera>...   pictures of the hall in assets/.local/CapsuleRun/Offices/shots, see view.py
cd "$(dirname "$0")"; O="$(cd ../../.. && pwd -W)/assets/.local/CapsuleRun/Offices"; mkdir -p "$O/optix"
OPTIX_CACHE_PATH="$O/optix" "/c/Program Files/Blender Foundation/Blender 5.2/blender.exe" -b --factory-startup -t 6 -P view.py -- "$O" "$O/shots" "$@" 2>&1 | grep -E "^VIEW|Error|line [0-9]+"
