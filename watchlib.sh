# watchlib.sh: shared "unread until acked" pattern for wake-up watchers (sourced; 2026-12-04).
# Why: a watcher that wakes the session by exiting loses its event if that session is gone (/clear, restart).
# So every wake-up report is also appended to <dir>/unread.txt; on start a watcher replays that file and exits at
# once if it is non-empty. After reading and acting: `<watcher> --ack` (moves the lines to <dir>/acked.txt).
wl_init()   { WL_DIR=$1; mkdir -p "$WL_DIR"; WL_U=$WL_DIR/unread.txt; touch "$WL_U"; }
wl_ack()    { if [ -s "$WL_U" ]; then { echo "--- acked $(date -u +%FT%TZ)"; cat "$WL_U"; } >> "$WL_DIR/acked.txt"; fi
              : > "$WL_U"; echo "acked ($WL_DIR)"; }
wl_replay() { if [ -s "$WL_U" ]; then echo "UNREAD (reported earlier, not acked; read, act, then run with --ack):"
              cat "$WL_U"; exit 0; fi; }
wl_record() { printf '%s\n' "$@" | tee -a "$WL_U"; }   # print to stdout (the wake) AND keep until acked
