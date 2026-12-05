#!/usr/bin/env bash
# stale-scan.sh: read-only. Lists desk units that are offerable or held now while a proof file for them is already on
# upstream main (the L-meta-123812 / L-gct-126 shape, Discussion 141458). Uses the GitHub tree API (one call) and the
# public desk file; no fetch of the clone, no desk actions.
#   usage: ./stale-scan.sh            prints "STALE <unit> offerable=<b> held=<b> files=<names>" per hit, then "stale-scan: <n> hits"
#   Known cases already reported are skipped if listed in stale-known.txt (one unit id per line).
set -u
LAB_DIR=${LAB_DIR:-$(cd "$(dirname "$0")" && pwd)}; ROOT=$LAB_DIR; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
if [ -n "${DESK_FILE:-}" ]; then cp "$DESK_FILE" "$T/desk.json"; else   # DESK_FILE: test input
  curl -sS -m 60 -o "$T/desk.json" https://data.pequalnp.com/data/desk/gaps.json || { echo "stale-scan: desk fetch failed"; exit 1; }; fi
gh api "repos/open-goat/pequalnp-proofs/git/trees/main:lean/PEqualNP/Outside" -q '.tree[].path' > "$T/main.txt" 2>/dev/null
[ -s "$T/main.txt" ] || { echo "stale-scan: main tree unreadable"; exit 1; }
touch $ROOT/stale-known.txt
python3 -I - "$T/desk.json" "$T/main.txt" $ROOT/stale-known.txt <<'PY'
import json,re,sys
D=json.load(open(sys.argv[1]))['gaps']; known=set(l.strip() for l in open(sys.argv[3]) if l.strip())
M={}
for f in open(sys.argv[2]):
    m=re.match(r'[LV]_([a-z]+)_(\d+)(__k\d+)?\.lean$',f.strip())
    if m: M.setdefault(f'L-{m.group(1)}-{m.group(2)}',[]).append(f.strip())
n=0
for g in D:
    u=g['id']
    if u in known or u not in M or not (g.get('offerable_now') or g.get('held_now')): continue
    print(f"STALE {u} offerable={g.get('offerable_now')} held={g.get('held_now')} files={','.join(M[u])}"); n+=1
print(f"stale-scan: {n} hits")
PY
