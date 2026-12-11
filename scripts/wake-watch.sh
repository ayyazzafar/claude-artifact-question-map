#!/bin/zsh
# Question Map cross-device wake watcher (v2.89). Run it INSIDE the Claude Code session that answers the map.
#
# Why: a "Send to Claude" comment only wakes the session on the computer whose Claude desktop app sent it.
# A map built with `build.py --wake-files` and installed as a desktop app (with the "full-access" permission)
# writes one small JSON file per waiting card to ~/.question-map/<MAP_ID>/waiting/ and removes it once the card
# is answered. This script notices new files and prints one line per file, which wakes the session:
#   MAP-WAKE <card id>: <question>
#   MAP-WAKE sent-<card id>-<n>: SENT: draft <n+1> ...   (the owner pressed "Mark sent" on that draft)
# It costs no tokens while idle and checks once a second.
#
# Usage:
#   wake-watch.sh <MAP_ID>          keep running; use it as a persistent Monitor in the session
#   wake-watch.sh --once <MAP_ID>   exit on the FIRST new file (run it with Bash run_in_background; the exit
#                                    re-invokes the session). Files already waiting at start are skipped, so
#                                    answer every pending card first, then start it again.
# MAP_ID is the folder name build.py printed (default: a slug of the map title). QM_WAKE_ROOT overrides ~/.question-map.
# A second copy for the same map prints "ALREADY-ARMED" and exits, so starting it twice is harmless.
set -u
ONCE=0; [[ "${1:-}" == "--once" ]] && { ONCE=1; shift; }
MAP_ID=${1:?usage: wake-watch.sh [--once] <MAP_ID>}
DIR=${QM_WAKE_ROOT:-$HOME/.question-map}/$MAP_ID/waiting
mkdir -p "$DIR"
ALIVE=$DIR/../watcher.alive; LOCK=$DIR/../watcher.pid
if [[ -f "$LOCK" ]] && kill -0 "$(cat "$LOCK" 2>/dev/null)" 2>/dev/null; then echo "ALREADY-ARMED"; exit 0; fi
echo $$ > "$LOCK"; trap 'rm -f "$LOCK"' EXIT
typeset -A seen
for f in "$DIR"/*.json(N); do seen[${f:t:r}]=1; done
echo "MAP-WAKE armed: watching $DIR (${#seen} waiting now)"
(( ONCE )) || for id in ${(k)seen}; do echo "MAP-WAKE $id: (was waiting when the watcher started)"; done
while true; do
  touch "$ALIVE"
  typeset -A now; now=()
  for f in "$DIR"/*.json(N); do
    id=${f:t:r}; now[$id]=1
    if [[ -z "${seen[$id]:-}" ]]; then
      seen[$id]=1
      q=$(python3 -c 'import json,sys
try: print(json.load(open(sys.argv[1])).get("q","").replace("\n"," ")[:200])
except Exception: print("")' "$f")
      echo "MAP-WAKE $id: $q"
      (( ONCE )) && exit 0
    fi
  done
  for id in ${(k)seen}; do [[ -z "${now[$id]:-}" ]] && unset "seen[$id]"; done
  python3 -c "import time; time.sleep(1)"   # plain `sleep` is blocked in some agent harnesses
done
