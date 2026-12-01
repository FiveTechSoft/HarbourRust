#!/bin/bash
# usage: bash tests/dynrecv/check.sh ./hbc   (from the repo root)
# Front (b): a local assigned objects of unrelated classes keeps a tagged (Dyn) slot and dispatches by the runtime class.
# Positives equal the oracle capture. Kept limits are named compile rejections; each has an oracle capture of the
# oracle's own (accepting) behaviour, so the rejection is a declared limit, not a claim about Harbour.
H=${1:-./hbc}; D=tests/dynrecv; T=$(mktemp -d); fail=0
for f in $D/dynrecv_*.prg; do p=$(basename $f .prg)
  $H $f $T/c >/dev/null 2>&1 && timeout 10 $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out; cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
scalar reassigning it to a non-object value is not in this increment
chain on a Dyn value
args B1 dynamic message arguments require
retv B1 Dyn arithmetic/comparison is outside scope
virt B1 Dyn arithmetic/comparison is outside scope
LIST
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
