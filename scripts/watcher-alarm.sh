#!/bin/zsh
# Optional macOS reminder (v2.89): if a map question is waiting but the session's watcher is down (its alive marker
# is older than 90 s, e.g. after a restart), show a notification "open the session and say hi". At most one per
# 20 minutes. Zero Claude tokens. Run it every 60 s from launchd (example plist in PLAYBOOK.md).
# Usage: watcher-alarm.sh <MAP_ID> ["Session name"]
MAP_ID=${1:?usage: watcher-alarm.sh <MAP_ID> [session name]}; NAME=${2:-the map\'s Claude session}
M=${QM_WAKE_ROOT:-$HOME/.question-map}/$MAP_ID
STAMP=$M/alarm.last; now=$(date +%s)
age(){ [[ -f "$1" ]] && echo $(( now - $(stat -f %m "$1") )) || echo 999999; }
w=("$M"/waiting/*.json(N))
(( ${#w} )) || exit 0
(( $(age "$M/watcher.alive") > 90 )) || exit 0
(( $(age "$STAMP") < 1200 )) && exit 0
touch "$STAMP"
osascript -e "display notification \"A map question is waiting. Open ${NAME} and say hi.\" with title \"Question Map watcher is off\" sound name \"Glass\""
