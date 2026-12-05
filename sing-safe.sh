#!/usr/bin/env bash
# sing-safe.sh: run one Singular input file and REFUSE results Singular silently corrupted (2026-12-04).
# Why (LEARNINGS.md, 2026-12-04): Singular (a) drops a generator that uses an undeclared ring variable, printing "? ... is not
# defined", and still exits 0, so a RESULT can come from a sub-ideal; (b) evaluates `(1)/2` as int division = 0, printing
# "// ** int division with `/`". Neither shows in the exit code. A check that has never been seen to fail proves nothing,
# so --selftest proves this wrapper catches both, and tells a unit ideal from a non-unit one, before you trust a batch.
#
# usage:  ./sing-safe.sh FILE.sing [timeout_s=600] [mem=8G]     -> Singular output, then one last line:
#           SINGSAFE OK <file>            exit 0  (no warning lines; read the file's own RESULT line)
#           SINGSAFE VOID <file> <why>    exit 3  (warning/error lines found: do not use the RESULT; see the listed lines)
#           SINGSAFE TIMEOUT <file>       exit 124
#           SINGSAFE FAIL <file> rc=<n>   exit 4
#         ./sing-safe.sh --selftest      -> runs 4 tiny cases; exit 0 only if all behave as expected (run before a batch)
# Each run is in its own systemd scope (MemoryMax, no swap) with a timeout (memory rule in LEARNINGS.md).
S=${SINGULAR:-Singular}   # path to the Singular binary (default: Singular on PATH)
BAD='^[[:space:]]*\?|// \*\*|error occurred|is not defined|int division'

run() {   # run FILE TIMEOUT MEM -> prints output + verdict line, returns exit code
  local f=$1 to=${2:-600} mem=${3:-8G} out rc
  [ -f "$f" ] || { echo "SINGSAFE FAIL $f rc=nofile"; return 4; }
  out=$(systemd-run --user --scope -p MemoryMax=$mem -p MemorySwapMax=0 --quiet timeout "$to" "$S" -q "$f" 2>&1); rc=$?
  printf '%s\n' "$out"
  if [ $rc -eq 124 ]; then echo "SINGSAFE TIMEOUT $f"; return 124; fi
  local hits; hits=$(printf '%s\n' "$out" | grep -E "$BAD" | head -5)
  if [ -n "$hits" ]; then
    echo "SINGSAFE VOID $f $(printf '%s' "$hits" | head -1 | tr -s ' ' | cut -c1-120)"; return 3; fi
  if [ $rc -ne 0 ]; then echo "SINGSAFE FAIL $f rc=$rc"; return 4; fi
  echo "SINGSAFE OK $f"; return 0
}

selftest() {
  local d; d=$(mktemp -d); local ok=1
  printf 'ring r=0,(x,y),dp;\nideal I=x,x-1;\nideal G=std(I);\nprint("RESULT G1="+string(G[1]));\nquit;\n' > $d/unit.sing
  printf 'ring r=0,(x,y),dp;\nideal I=x*y;\nideal G=std(I);\nprint("RESULT G1="+string(G[1]));\nquit;\n' > $d/nonunit.sing
  printf 'ring r=0,(x,y),dp;\nideal I=x*y,z-1;\nideal G=std(I);\nprint("RESULT G1="+string(G[1]));\nquit;\n' > $d/undeclared.sing
  printf 'ring r=0,(x,y),dp;\nideal I=(1)/2*x-1, x-2;\nideal G=std(I);\nprint("RESULT G1="+string(G[1]));\nquit;\n' > $d/intdiv.sing
  o=$(run $d/unit.sing 60 1G);       echo "$o" | grep -q 'RESULT G1=1$' && echo "$o" | grep -q 'SINGSAFE OK'   || { echo "selftest: unit case wrong";       ok=0; }
  o=$(run $d/nonunit.sing 60 1G);    echo "$o" | grep -q 'RESULT G1=xy' && echo "$o" | grep -q 'SINGSAFE OK'  || { echo "selftest: non-unit case wrong";   ok=0; }
  o=$(run $d/undeclared.sing 60 1G); echo "$o" | grep -q 'SINGSAFE VOID'                                       || { echo "selftest: undeclared var NOT caught"; ok=0; }
  o=$(run $d/intdiv.sing 60 1G);     echo "$o" | grep -q 'SINGSAFE VOID'                                       || { echo "selftest: (1)/2 NOT caught";     ok=0; }
  rm -rf "$d"
  [ $ok = 1 ] && { echo "SINGSAFE SELFTEST PASS (unit, non-unit, undeclared variable, int division)"; return 0; }
  echo "SINGSAFE SELFTEST FAIL"; return 1
}

case "${1:-}" in
  --selftest) selftest ;;
  ""|-h|--help) sed -n 2,16p "$0" ;;
  *) run "$@" ;;
esac
