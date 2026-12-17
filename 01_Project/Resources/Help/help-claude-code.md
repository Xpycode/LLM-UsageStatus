# Claude Code

After Claude Code replies on this Mac, reopen the panel. Each available gauge shows the percentage left for its 5-hour or 7-day window. Expand the section for reset countdowns. A gauge disappears at its reset until Claude Code reports the new window.

**Upgrading from 0.4.0?** The HUD no longer reads Claude credentials from Keychain or contacts Claude's usage service. The status line supplies no separate Fable allowance, so that gauge is gone. If you previously relied on the service alone, use the optional setup below to get gauges again. Earlier history stays on this Mac.

## How recent are the numbers?

The snapshot time tells you when the file was saved. A timer can rewrite the same numbers while Claude Code is idle. Opening the panel rereads the file without requesting a server update. Activity on other devices may be missing until your next local response. The HUD cannot distinguish Claude accounts.

Several sessions can write to the same file. If an idle session saves no limits, **Previous limits** shows the last reading the HUD saw, with its original save time. Each gauge disappears at its reset. A new reading with even one active gauge replaces the entire previous reading.

**Account unverified** means the previous reading could belong to another account. When switching accounts, turn Claude Code off in HUD Settings to clear the saved display. Turn it back on after the new account has supplied a reading. This preserves usage history and leaves the status line files alone.

Without a usable reading, look for a waiting message or estimated sessions and tokens from the last seven days of local logs. These totals cannot tell you how much allowance remains.

## If you use Nudge

If Nudge already saves Claude Code's status line, **leave your setup alone**. The HUD can read that file automatically. Nudge controls its own file format and may save the full input, including private project details. Avoid sharing it.

To find the folders in Finder, run this in Terminal and paste the relevant output line into Go to Folder. Some folders may be absent until first use. The first folder holds the optional capture file, the second is Nudge's folder and the third is Claude Code's default settings folder.

```sh
printf '%s\n' "$HOME/Library/Application Support/LLM-UsageStatus" "$HOME/Library/Application Support/Nudge" "$HOME/.claude"
```

The HUD looks for `claude-status.json` in the first two folders in that order. The first file with any valid, unexpired window wins, even if the other has more windows. The HUD never combines files.

## Optional setup without Nudge

Use a build that includes `/Applications/LLM-UsageStatus.app/Contents/Resources/capture.sh`. The 0.4.0 release lacks this helper. Adjust the quoted path if the app is elsewhere. The helper uses macOS tools including `/usr/bin/jq` and saves only usage percentages and reset times in a private file. The HUD never edits your settings.

Back up `$HOME/.claude/settings.json` and any status line script you plan to edit in a private location. Choose **one** method.

### No existing status line

Add the following top-level `statusLine` entry to `settings.json` in the third folder. Keep other settings intact. For a new file, use the whole example. Keep the escaped quotes around the path.

```json
{
  "statusLine": {
    "type": "command",
    "command": "/bin/sh \"/Applications/LLM-UsageStatus.app/Contents/Resources/capture.sh\""
  }
}
```

The terminal status line will say **Claude Code**.

### Keep your existing shell status line

Leave the configured command alone. If your script already reads the JSON into a shell variable such as `input`, insert this block just after that read, before the original display code. Substitute the actual variable name. Keep the original display and exit logic. If the script reads standard input directly without saving it, skip this example. Reading it twice would leave the display code with no data.

```sh
(
  helper="/Applications/LLM-UsageStatus.app/Contents/Resources/capture.sh"
  if [ -r "$helper" ]; then
    printf '%s' "$input" | /bin/sh "$helper" --silent >/dev/null 2>&1
  fi
) || :
```

Start a new Claude Code session, check your terminal display and reopen the panel after a reply. If no gauges appear, check the helper path and whether the first folder contains a recently saved `claude-status.json`. Claude Code may omit limits for your plan or session. See [Claude Code's status line reference](https://code.claude.com/docs/en/statusline).

## Stop capture or switch back to Nudge

Turning Claude Code off in HUD Settings stops HUD reads. Claude Code still runs its own status line, even with the HUD closed.

1. Remove only the added `statusLine` entry or shell block. Use the backup to restore the previous setup, keeping any later edits. Do this before moving or uninstalling the app.
2. Close sessions still running the old command. Start a new session and check that your original terminal display is back.
3. Move only `$HOME/Library/Application Support/LLM-UsageStatus/claude-status.json` to the Trash. An old file can take priority until its last reset. Leave Nudge's file and the HUD's history alone.
4. Reopen the panel with Claude Code enabled to use Nudge or local estimates.
