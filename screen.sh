#!/usr/bin/env bash
# Prints the facts the coordinator screens a newly taken step on, so the decision "agent or
# hand back" takes one look. Read-only: it reads the desk record, the fetched upstream tree and
# asks GitHub. The rules it serves are in PROCESS.md, step C2.
#
#   run:  ./screen.sh <step>     (from the folder holding the clone pequalnp-proofs/; PNP_CLONE overrides the clone path)
set -u
step=${1:?step id}; num=${step##*-}
LAB_DIR=${LAB_DIR:-$(cd "$(dirname "$0")" && pwd)}; BASE=$LAB_DIR; REPO=${PNP_CLONE:-$BASE/pequalnp-proofs}; GH=open-goat/pequalnp-proofs
cd "$REPO" || exit 1
echo "=== SCREEN $step at $(date -u +%H:%M:%SZ)"
related=$(python3 - "$step" <<'PY'
import json, re, sys
step = sys.argv[1]
d = json.load(open(".pnp/%s.json" % step)); g = d["gap"]
st = g.get("statement", "")
text = " ".join(str(g.get(k) or "") for k in ("title", "context", "sketch", "unlocks", "refutation"))
print("title      :", g.get("title", "")[:230], file=sys.stderr)
print("flags      : reductions=%s reductions_open=%s parallel=%s weight=%s imports=%s" % (
    g.get("reductions"), d.get("reductions_open"), g.get("parallel"), g.get("weight"), g.get("imports")), file=sys.stderr)
print("negation   :", "yes, the statement starts with a negation" if st.lstrip().startswith("¬") else "no", file=sys.stderr)
print("statement  : %d chars: %s" % (len(st), st[:260].replace("\n", " ")), file=sys.stderr)
for k in ("context", "sketch"):
    if g.get(k): print("%-11s: %s" % (k, str(g[k])[:700].replace("\n", " ")), file=sys.stderr)
if g.get("dead"): print("failed     :", str(g["dead"])[:300], file=sys.stderr)
ids = sorted({m for m in re.findall(r"L-[a-z]+-\d+", text) if m != step})
print(" ".join(ids))
PY
)
git fetch -q upstream 2>/dev/null
tree=$(git ls-tree -r --name-only upstream/main lean/PEqualNP/Outside/ 2>/dev/null | sed 's#.*/##')
for s in $step $related; do
  n=${s##*-}; p=$(echo "$s" | sed -E 's/^L-([a-z]+)-.*/\1/')
  proved=$(echo "$tree" | grep -c -x "L_${p}_${n}.lean")
  reds=$(echo "$tree" | grep -E "^R_${p}_${n}_[0-9]+\.lean$" | tr '\n' ' ')
  open=$(gh pr list --repo $GH --state all --search "$n in:title" --limit 20 --json number,title,state,createdAt \
           --jq '[.[] | "#\(.number) \(.state) \(.createdAt[11:16]) \(.title[0:50])"] | join(" ; ")' 2>/dev/null)
  role="related"; [ "$s" = "$step" ] && role="THIS STEP"
  echo "$role $s: proof merged=$([ "$proved" -gt 0 ] && echo yes || echo no) | reductions merged=[${reds}] | pull requests with $n in the title: ${open:-none}"
done
# A negated twin usually has the next or the previous number. Other agents answer a false
# statement by proving the twin, often within the hour, so pull requests on the neighbours matter.
p=$(echo "$step" | sed -E 's/^L-([a-z]+)-.*/\1/')
for n in $((num - 1)) $((num + 1)); do
  open=$(gh pr list --repo $GH --state all --search "$n in:title" --limit 20 --json number,title,state,createdAt \
           --jq '[.[] | "#\(.number) \(.state) \(.createdAt[11:16]) \(.title[0:50])"] | join(" ; ")' 2>/dev/null)
  echo "neighbour L-$p-$n: pull requests with $n in the title: ${open:-none}"
done
# The search must use the repository's current name: under an old name it returns nothing.
cur=$(gh api "repos/$GH" --jq .full_name 2>/dev/null)
[ "$cur" = "$GH" ] || echo "WARNING: the repository is now called '$cur', not '$GH'. The searches above are BLIND until GH is corrected in screen.sh and settled.py."
echo "=== END SCREEN"
