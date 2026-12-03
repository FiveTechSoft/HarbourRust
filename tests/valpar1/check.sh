#!/bin/bash
# usage: bash tests/valpar1/check.sh ./hbc   (from the repo root)
# VALPAR1: a non-string Dyn value reaching Right, hb_base64Decode or hb_DiskSpace
# yields the oracle value (empty string, empty string, current-directory measure);
# every h_* fixture output equals a FRESH oracle capture (stripped .oracle and raw
# .raw). hb_DiskSpace prints the ValType/sign classification because the live
# filesystem number itself is not stable between runs.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/valpar1; T=$(mktemp -d); fail=0
cd $D
for f in h_*.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.raw; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat $n.oracle)" ] && cmp -s $T/x.raw $n.raw; then echo "PASS $n == oracle capture (stripped and raw)"; else echo "FAIL $n"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
