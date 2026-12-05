#!/usr/bin/env bash
# Watches our pull requests on open-goat/pequalnp-proofs (the numbers in our-prs.txt, one per line, read again
# every round, so newly added numbers are picked up). Asks GitHub every 5
# minutes with one query. It logs every change, and EXITS (waking the session) only when one of
# ours is MERGED, is CLOSED, or gets a verdict other than ACCEPTED (REJECTED or FAULT needs a
# look). An ACCEPTED verdict is logged and the watch goes on: the merge is what shows as checked.
#
#   run:  ./watch-pr.sh        (background shell)
#   log:  lines starting "pr:" in <lab dir>/poll.log
#   pid:  <lab dir>/watch-pr.pid
#   Changeovers (2026-12-04): it wakes on EVERY round, the first included, for any state that is not OPEN+none/ACCEPTED
#   or MERGED and is not yet acked, so a verdict that lands while no session listens wakes the next one at once.
#   After handling it:  ./watch-pr.sh --ack   (records the current such states in prwatch/acked.txt).
set -u
LAB_DIR=${LAB_DIR:-$(cd "$(dirname "$0")" && pwd)}; BASE=$LAB_DIR
echo $$ > "$BASE/watch-pr.pid"; trap 'rm -f "$BASE/watch-pr.pid"' EXIT
log() { echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) pr: $*" >> "$BASE/poll.log"; }
declare -A SEEN
touch "$BASE/our-prs.txt" "$BASE/merged-prs.txt"; mkdir -p "$BASE/prwatch"; ACK=$BASE/prwatch/acked.txt; touch "$ACK"
snap() {   # prints "<number> <STATE> <last verdict word or none>"
  local q="query { repository(owner: \"open-goat\", name: \"pequalnp-proofs\") {" p
  for p in $(sort -u "$BASE/our-prs.txt"); do q="$q p$p: pullRequest(number: $p) { state comments(last: 1) { nodes { body } } }"; done
  q="$q } }"
  gh api graphql -f query="$q" --jq '.data.repository | to_entries[] | "\(.key[1:]) \(.value.state) \((.value.comments.nodes[0].body // "") | (capture("\\*\\*(?<v>ACCEPTED|REJECTED|FAULT)") | .v) // "none")"' 2>/dev/null
}
if [ "${1:-}" = --ack ]; then
  snap | while read -r p state verdict; do case "$state $verdict" in "OPEN ACCEPTED"|"OPEN none"|MERGED*|" ") ;;
    *) grep -qxF "$p $state $verdict" "$ACK" || { echo "$p $state $verdict" >> "$ACK"; echo "acked #$p $state $verdict"; } ;; esac; done
  exit 0; fi
first=1
end=$(( $(date +%s) + ${WATCH_HOURS:-24} * 3600 ))
while [ "$(date +%s)" -lt "$end" ]; do
  wake=""
  while read -r p state verdict; do
    [ -n "$p" ] || continue
    now="$state $verdict"
    if [ "${SEEN[$p]:-}" != "$now" ]; then
      [ "$first" = 1 ] || log "#$p: ${SEEN[$p]:-new} -> $now"
      case "$now" in
        "OPEN ACCEPTED"|"OPEN none") ;;
        MERGED*) # logged above; move it off the watch list and carry on (no wake)
          echo "$p" >> "$BASE/merged-prs.txt"
          grep -vx "$p" "$BASE/our-prs.txt" > "$BASE/our-prs.tmp" && cat "$BASE/our-prs.tmp" > "$BASE/our-prs.txt"; rm -f "$BASE/our-prs.tmp" ;;
        *) grep -qxF "$p $now" "$ACK" || wake="$wake #$p:$state/$verdict" ;;
      esac
      SEEN[$p]=$now
    fi
  done <<< "$(snap)"
  if [ "$first" = 1 ]; then first=0; log "watching $(sort -u "$BASE/our-prs.txt" | tr '\n' ' ')"; fi
  if [ -n "$wake" ]; then log "waking for:$wake"; echo "CHANGED:$wake"; for p in "${!SEEN[@]}"; do echo "#$p ${SEEN[$p]}"; done | sort; exit 0; fi
  sleep 300
done
echo "watch ended after ${WATCH_HOURS:-24} hours"
