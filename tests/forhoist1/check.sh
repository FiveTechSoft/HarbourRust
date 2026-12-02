#!/bin/bash
# usage: bash tests/forhoist1/check.sh ./hbc   (from the repo root)
# FORHOIST1: FOR loops with a constant limit whose limit build is hoisted in front of the loop head by src/loopreg.rs hoist_limit; each output equals a FRESH oracle capture (stripped .oracle and raw .raw).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/forhoist1; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.raw; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat $n.oracle)" ] && cmp -s $T/x.raw $n.raw; then echo "PASS $n == oracle capture (stripped and raw)"; else echo "FAIL $n"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
