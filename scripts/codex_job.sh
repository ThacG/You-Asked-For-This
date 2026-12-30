#!/bin/sh
# Runs one Codex job by the rules in docs/ai/TEAMWORK.md: never two at once, medium reasoning, standard speed, no connected accounts.
#   sh scripts/codex_job.sh <worktree> <brief.txt> <folder for log and reply>              a new job
#   sh scripts/codex_job.sh <worktree> <brief.txt> <folder> <session number>               goes on with a stopped one
#   EFFORT=high in front, only for a genuinely complex problem
# The last 20% of the 5 hours belong to rating sounds and music (scripts/quality/judge.py). A job does not start below 30% and is stopped at 20%.
set -e
tree="$1" brief="$2" out="$3" session="$4"
[ -d "$tree" ] && [ -f "$brief" ] && [ -d "$out" ] || { sed -n 3,5p "$0"; exit 2; }
running=$(powershell.exe -NoProfile -Command "@(Get-CimInstance Win32_Process -Filter \"Name='codex.exe'\" | Where-Object { \$_.CommandLine -match ' exec ' }).Count" | tr -d '\r')
[ "$running" = 0 ] || { echo "A Codex job is already running. Only one at a time."; exit 3; }
left=$(python "$(dirname "$0")/codex_usage.py")
echo "$left"
keep=20
now=$(python "$(dirname "$0")/codex_usage.py" left | tr -d '\r')
[ "$now" -ge $((keep+10)) ] || { echo "Only $now% left. $keep% are kept for rating sounds, so wait for the reset."; exit 4; }
usage=$(cd "$(dirname "$0")" && pwd)/codex_usage.py
brief=$(cd "$(dirname "$brief")" && pwd)/$(basename "$brief")
out=$(cd "$out" && pwd)
# The helper works on an older copy of the project. The rules in it are always the newest ones.
git -C "$tree" checkout "$(git rev-parse HEAD)" -- AGENTS.md docs/QUALITY_GATE.md docs/ASSET_PIPELINE.md docs/MAP_WORKFLOW.md docs/ART_DIRECTION.md docs/ADDING_CONTENT.md docs/ai/TEAMWORK.md docs/ai/DECISIONS.md scripts/quality
cd "$tree"
codex exec -s workspace-write --disable apps --disable plugins --disable browser_use --disable browser_use_external --disable computer_use \
	-c 'mcp_servers.Roblox_Studio.enabled=false' -c 'mcp_servers.blender.enabled=false' -c 'mcp_servers.penui.enabled=false' -c 'mcp_servers.forge-mcp.enabled=false' -c 'mcp_servers.node_repl.enabled=false' \
	-c "model_reasoning_effort=\"${EFFORT:-medium}\"" -c 'service_tier="default"' \
	-o "$(cygpath -w "$out")\\reply.txt" ${session:+resume "$session"} - < "$brief" > "$out/job.log" 2>&1 &
job=$!
while kill -0 $job 2>/dev/null; do
	sleep 45
	now=$(python "$usage" left 2>/dev/null | tr -d '\r') || continue
	[ "${now:-100}" -gt $keep ] || { kill $job 2>/dev/null && echo "Stopped at $now% to keep the rest for sounds. Go on with the session number after the reset."; }
done
wait $job || echo "stopped: $?"
grep -m1 -i "session id" "$out/job.log" || true
tail -c 1500 "$out/job.log"
