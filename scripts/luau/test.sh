#!/bin/sh
# Every rule suite at the same time, in about a minute. LUNE is the path to lune when it is not installed.
cd "$(dirname "$0")/../.." || exit 1
out=$(mktemp -d); lune=${LUNE:-$([ -x assets/.local/tools/lune.exe ] && echo assets/.local/tools/lune.exe || echo lune)}
suites=${*:-$("$lune" run scripts/luau/test list)}
for s in $suites; do ("$lune" run scripts/luau/test "$s" > "$out/$s" 2>&1 || echo "$s" >> "$out/.bad") & done; wait
for s in $suites; do cat "$out/$s"; done
if [ -f "$out/.bad" ]; then echo "BROKEN: $(tr '\n' ' ' < "$out/.bad")"; exit 1; fi; echo "ALL SUITES PASS"
