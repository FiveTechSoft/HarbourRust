#!/bin/bash
# usage: bash tests/pragma1/check.sh ./hbc   (from the repo root)
# PRAGMA1: `#pragma -b-` and `#pragma linenumber=on` are inert (oracle probes: ProcLine and all printed bytes equal; the pragma
# line still counts as a source line; case-insensitive; spaces around `=`; any position). Positives equal fresh Linux oracle captures.
# Named rejections: `linenumber=off` (the oracle accepts it and ProcLine becomes 0), `-b+` (the oracle accepts it; ProcLine equal
# in the probe but debug mode is not otherwise probed) and a bare `-b` (the oracle rejects it too, E0024 "Error in #pragma").
# rej/*.oracle holds the oracle's capture (empty for rej/b_bare: the oracle produces no executable).
H=${1:-./hbc}; D=tests/pragma1; T=$(mktemp -d); fail=0
for f in $D/pg_*.prg; do p=$(basename $f .prg)
  rm -f $T/c; $H $f $T/c >/dev/null 2>&1 && timeout 10 $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
ln_off #pragma `linenumber=off` is not in this PoC
b_on #pragma `-b+` is not in this PoC
b_bare #pragma `-b` is not in this PoC
LIST
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
