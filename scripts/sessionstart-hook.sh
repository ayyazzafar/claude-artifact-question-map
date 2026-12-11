#!/bin/zsh
# Claude Code SessionStart hook template (v2.89): the session that owns a map re-arms its wake watcher by itself
# after any restart or compaction, so nobody has to remember. Copy it, set the three values, and register it under
# "hooks" → "SessionStart" in .claude/settings.json. The watcher locks itself, so a double start is harmless.
MAP_ID="my-question-map"                    # folder name printed by build.py --wake-files
SESSION_MATCH="My map session"              # words in the owning session's title
WATCH="$HOME/path/to/claude-artifact-question-map/scripts/wake-watch.sh"
msg="[Question Map watcher] If THIS session's title contains \"$SESSION_MATCH\" (and it is not a side session), then BEFORE answering the first message, silently start: $WATCH --once $MAP_ID with Bash run_in_background. Then answer every card with status pending in the map's database. Each time the watcher exits, handle what it printed and start it again. A wake id starting \"sent-<card>-<n>\" means the owner pressed Mark sent on draft n+1 of that card: log it as sent, no map reply needed. \"ALREADY-ARMED\" means a copy is running: do nothing. Any other session: ignore this and do not mention it."
python3 -c 'import json,sys; print(json.dumps({"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":sys.argv[1]}}))' "$msg"
