#!/bin/sh
# Invoked by Claude Code. Never print parser diagnostics or save the raw status line.
exec 2>/dev/null
set -o pipefail
umask 077
case ${1-} in
    '') printf 'Claude Code\n' ;;
    --silent) ;;
    *) exit 1 ;;
esac

case ${HOME-} in /*) ;; *) exit 1 ;; esac
directory="$HOME/Library/Application Support/LLM-UsageStatus"
for path in "$HOME/Library" "$HOME/Library/Application Support" "$directory"; do
    [ ! -L "$path" ] || exit 1
done
/bin/mkdir -p "$directory" || exit 1
[ -w "$directory" ] && cd "$directory" && /bin/chmod 700 . || exit 1
target=claude-status.json
[ ! -L "$target" ] && { [ ! -e "$target" ] || [ -f "$target" ]; } || exit 1

temporary=
trap '[ -z "$temporary" ] || /bin/rm -f "$temporary"' EXIT
trap 'exit 1' HUP INT TERM
temporary=$(/usr/bin/mktemp .claude-status.XXXXXXXX) || exit 1

# Read one byte beyond 1 MiB to reject truncated input even with trailing whitespace.
# Rebuild each object from numbers only. An empty set clears a previous session.
/usr/bin/head -c 1048577 | /usr/bin/jq -Rsec '
    def window($key; $duration):
        .[$key] as $w |
        if ($w | type) == "object"
           and ($w.used_percentage | type) == "number"
           and $w.used_percentage >= 0 and $w.used_percentage <= 100
           and ($w.resets_at | type) == "number"
           and $w.resets_at > now and $w.resets_at <= now + $duration + 300
        then {($key): {used_percentage: ($w.used_percentage + 0), resets_at: ($w.resets_at + 0)}}
        else {} end;
    select(utf8bytelength <= 1048576) | fromjson | objects |
    (.rate_limits | if type == "object" then . else {} end) |
    {rate_limits: (window("five_hour"; 18000) + window("seven_day"; 604800))}
' >"$temporary" || exit 1

# Serialize only publication, never the potentially slow stdin read. A directory
# descriptor releases its lock on exit, even if the script is interrupted.
exec 8<.
/usr/bin/lockf -t 1 8 || exit 1
if [ -e "$target" ]; then
    [ ! -L "$target" ] && [ -f "$target" ] || exit 1
    # Rename preserves creation time. Compare starts, not completion times.
    published=$(/usr/bin/stat -f %FB "$target") || exit 1
    started=$(/usr/bin/stat -f %FB "$temporary") || exit 1
    /usr/bin/jq -ne --argjson old "$published" --argjson new "$started" \
        '$old <= $new' >/dev/null || exit 0
fi
/bin/mv -f "$temporary" "$target" || exit 1
temporary=
