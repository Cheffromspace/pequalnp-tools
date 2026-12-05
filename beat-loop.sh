#!/usr/bin/env bash
# Keeps one desk lease alive while an agent works on the step: renews it every 5 minutes (join.txt since 2026-11-30: beat every 5 minutes; a beat more than six hours after the take is refused).
# It stops by itself when the desk refuses a renewal with 410 or 404 (the step was released,
# settled or withdrawn) or after the time limit; other errors are retried, so a forgotten loop cannot hold a step for long.
#
#   start:  setsid nohup ./beat-loop.sh <step> [max minutes] >/dev/null 2>&1 &
#   pid:    <lab dir>/beat-<step>.pid   (gone once the loop has stopped)
#   log:    lines starting "beat <step>:" in <lab dir>/poll.log
#   stop:   kill "$(cat <lab dir>/beat-<step>.pid)"
set -u
LAB_DIR=${LAB_DIR:-$(cd "$(dirname "$0")" && pwd)}; BASE=$LAB_DIR
step=${1:?step id, for example L-meta-606}
max=${2:-355}

cd "${PNP_CLONE:-$BASE/pequalnp-proofs}" || exit 1
echo $$ > "$BASE/beat-$step.pid"
trap 'rm -f "$BASE/beat-$step.pid"' EXIT
log() { echo "$(date -u +%Y-%m-%dT%H:%M:%SZ) beat $step: $*" >> "$BASE/poll.log"; }

end=$(( $(date +%s) + max * 60 ))
fails=0
while [ "$(date +%s)" -lt "$end" ]; do
  if out=$(tools/pnp.sh beat "$step" 2>&1); then
    log "$out"; fails=0
  elif echo "$out" | grep -q -E 'error: (410|404)'; then
    # 410: settled by someone else or withdrawn. 404: the lease is gone. Both are final.
    log "stopped, the desk refused the renewal: ${out:0:200}"
    exit 0
  else
    # Anything else (a desk HTTP 500, a timeout) says nothing about the lease: try again in a
    # minute, and give up only after 12 failures in a row. On 2026-11-24 a single HTTP 500
    # stopped two loops and both leases lapsed while agents were working.
    fails=$((fails + 1))
    log "renewal failed ($fails in a row), trying again in a minute: ${out:0:160}"
    [ "$fails" -ge 12 ] && { log "stopped after 12 failed renewals in a row"; exit 0; }
    sleep 60; continue
  fi
  sleep 300
done
log "stopped after the ${max}-minute limit"
