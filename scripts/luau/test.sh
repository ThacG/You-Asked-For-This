#!/bin/sh
# Every rule suite at the same time, in about a minute. LUNE is the path to lune when it is not installed.
cd "$(dirname "$0")/../.." || exit 1
out=$(mktemp -d); lune=${LUNE:-$([ -x assets/.local/tools/lune.exe ] && echo assets/.local/tools/lune.exe || echo lune)}
suites=${*:-$("$lune" run scripts/luau/test list)}
export lune out # a suite that says nothing never finished. The long ones first, and never more at once than the computer has room for
slow="^open-.*hunter-\|^dino\|^maze$\|^field-\|^places"
{ printf '%s\n' $suites | grep "$slow" | sort -r; printf '%s\n' $suites | grep -v "$slow"; } | xargs -P "${JOBS:-12}" -I{} sh -c '{ "$lune" run scripts/luau/test {} > "$out/{}" 2>&1 && grep -q "^== " "$out/{}"; } || echo {} >> "$out/.bad"'
for s in $suites; do cat "$out/$s"; done
if [ -f "$out/.bad" ]; then echo "BROKEN: $(tr '\n' ' ' < "$out/.bad")"; exit 1; fi; echo "ALL SUITES PASS"
