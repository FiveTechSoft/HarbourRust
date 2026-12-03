#!/bin/bash
# usage: bash tests/seqerr1/check.sh ./hbc   (from the repo root)
# SEQERR1: the mixed-type comparison error (==, !=, =, <, <=, >, >=; int vs string, both orders) is catchable inside BEGIN SEQUENCE, as in the oracle. h_* output equals a FRESH oracle capture (stripped .oracle and raw .raw). n_outside pins the behaviour OUTSIDE a sequence: clean exit rc 1 with the message on output (the oracle draws an error dialog and waits for input, so no oracle capture exists; rc 124 headless).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/seqerr1; T=$(mktemp -d); fail=0
cd $D
for f in h_*.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.raw; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat $n.oracle)" ] && cmp -s $T/x.raw $n.raw; then echo "PASS $n == oracle capture (stripped and raw)"; else echo "FAIL $n"; fail=1; fi
done
rm -f $T/x; $H n_outside.prg $T/x >/dev/null 2>&1; timeout 20 $T/x </dev/null > $T/x.raw 2>&1; rc=$?
if [ $rc -eq 1 ] && grep -q '^Argument error: ==' $T/x.raw && ! grep -q '^after' $T/x.raw; then echo "PASS n_outside rc 1, message, no continuation"; else echo "FAIL n_outside rc=$rc"; fail=1; fi
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
