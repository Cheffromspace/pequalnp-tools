#!/usr/bin/env bash
# Waits for the desk to reopen without spending tokens: asks the desk's read-only step endpoint
# every 10 minutes whether an open unit still answers "paused", and exits (waking the session)
# when it does not. It takes nothing from the desk.
#
#   start:  run as a background shell of the session, so its exit notifies:  ./watch-desk.sh
#   once:   ./watch-desk.sh --once     (print the state now and exit)
#   pid:    <lab dir>/watch-desk.pid     stop:  kill "$(cat watch-desk.pid)"
#   log:    lines starting "desk:" in poll.log
set -u
LAB_DIR=${LAB_DIR:-$(cd "$(dirname "$0")" && pwd)}; BASE=$LAB_DIR
GAPS=$BASE/audit/snap/gaps.json
log() { echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) desk: $*" >> "$BASE/poll.log"; }
state_now() {
  # try a few open units: one of them may have been settled since the desk file was fetched
  for id in $(python3 -I -c 'import json,sys
print(" ".join(x["id"] for x in json.load(open(sys.argv[1]))["gaps"] if "statement" in x and not x.get("pr_open"))[:400])' "$GAPS" | tr ' ' '\n' | head -5); do
    s=$(curl -sS -m 20 -G https://pequalnp.com/desk/step --data-urlencode "gap=$id" | python3 -I -c 'import json,re,sys
try: print(re.sub(r"[^a-z_]", "", str(json.load(sys.stdin).get("state", "")))[:20] or "unknown")
except Exception: print("unknown")')
    case "$s" in not_open|pr_open|reserved|held|taken) sleep 3; continue ;; esac; [ "$s" = __never__ ] && { sleep 3; continue; }
    echo "$s"; return
  done
  echo unknown
}
if [ "${1:-}" = --once ]; then state_now; exit 0; fi
echo $$ > "$BASE/watch-desk.pid"; trap 'rm -f "$BASE/watch-desk.pid"' EXIT
log "watching for the desk to reopen"
while :; do
  s=$(state_now)
  case "$s" in
    paused|unknown) sleep 600 ;;
    *) log "state is now $s"; echo "DESK OPEN (a unit answers: $s)"; exit 0 ;;
  esac
done
