#!/usr/bin/env bash
# math-watch.sh [hours]: token-free watcher of AI-math repos (2026-12-04).
# Every H hours (default 4) reads the latest commit of each repo below via gh api; exits (waking the
# session) when one changed since the last recorded sha, printing the repo, new sha, top-level entries
# and keyword hits (permanent, circuit, GCT, ...) in the changed files list. State: mathwatch/state.tsv.
# Stop file: mathwatch/STOP. Read-only: never clones, never writes outside mathwatch/.
# Changeovers: reports are also kept in mathwatch/unread.txt and replayed on start until  ./math-watch.sh --ack  (watchlib.sh).
cd "$(dirname "$0")"; . ./watchlib.sh; wl_init mathwatch
[ "${1:-}" = --ack ] && { wl_ack; exit 0; }
wl_replay
H=${1:-4}; S=mathwatch/state.tsv; touch "$S"
REPOS="openai/math anthropics/formal-math"
KW='permanent|determinant|circuit|gct|geometric.complexity|vnp|boolean|monotone|rectangle|pigeonhole|resolution|tensor|matching|lower.bound'
while true; do
  [ -f mathwatch/STOP ] && { echo "MATHWATCH stopped"; exit 0; }
  hit=0
  for r in $REPOS; do
    sha=$(gh api "repos/$r/commits" -X GET -f per_page=1 --jq '.[0].sha' 2>/dev/null) || continue
    [ -z "$sha" ] && continue
    old=$(awk -v r="$r" '$1==r{print $2}' "$S")
    if [ -z "$old" ]; then echo -e "$r\t$sha" >> "$S"; continue; fi
    if [ "$sha" != "$old" ]; then
      hit=1
      { echo "MATHWATCH $r $old -> $sha"
      gh api "repos/$r/compare/$old...$sha" --jq '.commits[].commit.message' 2>/dev/null | head -20 | sed 's/^/  msg: /'
      gh api "repos/$r/compare/$old...$sha" --jq '.files[].filename' 2>/dev/null > mathwatch/last-files.txt
      echo "  files changed: $(wc -l < mathwatch/last-files.txt)"
      grep -i -E "$KW" mathwatch/last-files.txt | head -20 | sed 's/^/  kw: /'; } | tee -a "$WL_U"
      awk -v r="$r" -v s="$sha" 'BEGIN{OFS="\t"} $1==r{$2=s} {print}' "$S" > "$S.tmp" && mv "$S.tmp" "$S"
    fi
  done
  [ $hit = 1 ] && exit 0
  sleep $((H*3600))
done
