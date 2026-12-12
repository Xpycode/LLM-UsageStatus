#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
scratch=$(mktemp -d /tmp/llm-capture.XXXXXX)
trap 'rm -rf "$scratch"' EXIT
export HOME="$scratch/Disposable Home"
helper="$scratch/App Resources/capture.sh"
directory="$HOME/Library/Application Support/LLM-UsageStatus"
snapshot="$directory/claude-status.json"
mkdir -p "$HOME" "$(dirname "$helper")"
cp 01_Project/Resources/ClaudeStatus/capture.sh "$helper"

now=$(date +%s)
hour=$((now + 3600))
week=$((now + 432000))
input='{"private":"SENTINEL","rate_limits":{"five_hour":{"used_percentage":20,"resets_at":'$hour',"private":"SENTINEL"},"seven_day":{"used_percentage":65,"resets_at":'$week'},"other":"SENTINEL"}}'
expected='{"rate_limits":{"five_hour":{"used_percentage":20,"resets_at":'$hour'},"seven_day":{"used_percentage":65,"resets_at":'$week'}}}'
check_snapshot() {
    /usr/bin/jq -se --argjson expected "$1" '. == [$expected]' "$snapshot" >/dev/null
    [[ $(stat -f %Lp "$directory") == 700 && $(stat -f %Lp "$snapshot") == 600 ]]
    [[ -z $(find "$directory" -name '.claude-status.*') ]]
}

printf '%s' "$input" | /bin/sh "$helper" >"$scratch/out" 2>"$scratch/err"
printf 'Claude Code\n' | cmp - "$scratch/out"
[[ ! -s "$scratch/err" ]]
check_snapshot "$expected"

# A renderer that already holds its input must keep its exact output and exit status.
renderer() {
    local input
    input=$(cat)
    if [ -r "$helper" ]; then
        printf '%s' "$input" | /bin/sh "$helper" --silent >/dev/null 2>&1 || :
    fi
    printf '\033[32mClaude\033[0m\nsecond line  '
    return 17
}
check_renderer() {
    local result=0
    printf '%s' "$input" | renderer >"$scratch/out" 2>"$scratch/err" || result=$?
    [[ $result == 17 && ! -s "$scratch/err" ]]
    cmp "$scratch/original" "$scratch/out"
}
printf '\033[32mClaude\033[0m\nsecond line  ' >"$scratch/original"
rm "$snapshot"
helper="$scratch/missing" check_renderer
[[ ! -e "$snapshot" ]]
check_renderer
check_snapshot "$expected"

chmod 500 "$directory"
write_status=0
printf '{}' | /bin/sh "$helper" --silent >"$scratch/out" 2>"$scratch/err" || write_status=$?
[[ $write_status != 0 && ! -s "$scratch/out" && ! -s "$scratch/err" ]]
check_renderer
chmod 700 "$directory"
check_snapshot "$expected"

for bad in 'true' '"20"' '101' '-1' 'null' '{}'; do
    printf '{"rate_limits":{"five_hour":{"used_percentage":%s,"resets_at":%s},"seven_day":{"used_percentage":100,"resets_at":%s}}}' "$bad" "$hour" "$week" |
        /bin/sh "$helper" --silent >"$scratch/out" 2>"$scratch/err"
    [[ ! -s "$scratch/out" && ! -s "$scratch/err" ]]
    check_snapshot '{"rate_limits":{"seven_day":{"used_percentage":100,"resets_at":'$week'}}}'
done
for bad in "$now" "$week" "${hour}000" '"123"' 'false'; do
    printf '{"rate_limits":{"five_hour":{"used_percentage":0,"resets_at":%s}}}' "$bad" |
        /bin/sh "$helper" --silent
    check_snapshot '{"rate_limits":{}}'
done
printf '{}' | /bin/sh "$helper" --silent
check_snapshot '{"rate_limits":{}}'

for bad in '{"SENTINEL":' "$input{}" '[]'; do
    if printf '%s' "$bad" | /bin/sh "$helper" --silent >"$scratch/out" 2>"$scratch/err"; then exit 1; fi
    [[ ! -s "$scratch/out" && ! -s "$scratch/err" ]]
    check_snapshot '{"rate_limits":{}}'
done
if printf '%-1048577s' "$input" | /bin/sh "$helper" --silent; then exit 1; fi
check_snapshot '{"rate_limits":{}}'
printf '%-1048576s' "$input" | /bin/sh "$helper" --silent
check_snapshot "$expected"

# Hold a writer mid-input, let other invocations publish, then interrupt it.
mkfifo "$scratch/pipe"
/bin/sh "$helper" --silent <"$scratch/pipe" &
blocked=$!
exec 3>"$scratch/pipe"
printf '{"private":"SENTINEL"}' >&3
writers=()
for i in {1..8}; do
    printf '%s' "$input" | /bin/sh "$helper" --silent 3>&- &
    writers+=("$!")
done
for writer in "${writers[@]}"; do wait "$writer"; done
[[ -n $(find "$directory" -name '.claude-status.*') ]]
if grep -q SENTINEL "$directory"/.claude-status.*; then exit 1; fi
kill -TERM "$blocked"
exec 3>&-
if wait "$blocked" 2>/dev/null; then exit 1; fi
check_snapshot "$expected"

# An older invocation can finish normally after a new session cleared the limits.
/bin/sh "$helper" --silent <"$scratch/pipe" &
delayed=$!
exec 3>"$scratch/pipe"
printf '%s' "$input" >&3
for i in {1..100}; do
    [[ -n $(find "$directory" -name '.claude-status.*') ]] && break
    sleep 0.02
done
[[ -n $(find "$directory" -name '.claude-status.*') ]]
printf '{}' | /bin/sh "$helper" --silent 3>&-
/usr/bin/jq -e '. == {"rate_limits":{}}' "$snapshot" >/dev/null
exec 3>&-
wait "$delayed"
check_snapshot '{"rate_limits":{}}'
printf '%s' "$input" | /bin/sh "$helper" --silent

mv "$snapshot" "$scratch/unchanged"
ln -s "$scratch/unchanged" "$snapshot"
if printf '{}' | /bin/sh "$helper" --silent; then exit 1; fi
[[ -L "$snapshot" ]]
rm "$snapshot"
mv "$scratch/unchanged" "$snapshot"
mv "$directory" "$scratch/saved"
ln -s "$scratch/saved" "$directory"
if printf '{}' | /bin/sh "$helper" --silent; then exit 1; fi
rm "$directory"
mv "$scratch/saved" "$directory"
check_snapshot "$expected"
echo 'Claude capture checks passed'
