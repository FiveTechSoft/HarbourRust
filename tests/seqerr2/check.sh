#!/bin/bash
# usage: bash tests/seqerr2/check.sh ./hbc   (from the repo root)
# SEQERR2: runtime errors of LEN/AADD/ASIZE on a NIL casilla, SWITCH on a NIL casilla, FOR EACH over a NIL casilla, a non-logical Dyn condition (integer, NIL) and a NIL casilla passed as a borrowed array argument are catchable inside BEGIN SEQUENCE as in the oracle. h_* output equals a FRESH oracle capture (stripped .oracle and raw .raw). n_* pin the behaviour outside a sequence: rc 1, no continuation (the oracle shows an error dialog and waits for input, headless rc 124: no capture possible).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/seqerr2; T=$(mktemp -d); fail=0
cd $D
for f in h_*.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.raw; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat $n.oracle)" ] && cmp -s $T/x.raw $n.raw; then echo "PASS $n == oracle capture (stripped and raw)"; else echo "FAIL $n"; fail=1; fi
done
for f in n_*.prg; do
  n=${f%.prg}
  rm -f $T/x; $H $f $T/x >/dev/null 2>&1; timeout 20 $T/x </dev/null > $T/x.raw 2>&1; rc=$?
  if [ $rc -eq 1 ] && ! grep -q '^no error\|^after' $T/x.raw; then echo "PASS $n outside a sequence: rc 1, no continuation"; else echo "FAIL $n rc=$rc"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
