#!/bin/bash
# usage: bash tests/nomain1/check.sh ./hbc   (from the repo root)
# NOMAIN1: a program with no Main starts its FIRST function or procedure (INIT/EXIT skipped, Main wins wherever it is defined). h_* output equals a FRESH oracle capture (stripped .oracle and raw .raw). n_* are named rejections (rc 1, message starts "error: no main function"); their .raw is the oracle capture of what Harbour does, kept as evidence.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/nomain1; T=$(mktemp -d); fail=0
cd $D
for f in h_*.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.raw; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat $n.oracle)" ] && cmp -s $T/x.raw $n.raw; then echo "PASS $n == oracle capture (stripped and raw)"; else echo "FAIL $n"; fail=1; fi
done
for f in n_*.prg; do
  n=${f%.prg}
  rm -f $T/x; m=$($H $f $T/x 2>&1); rc=$?
  if [ $rc -eq 1 ] && [ ! -e $T/x ] && echo "$m" | grep -q '^error: no main function'; then echo "PASS $n rejected (rc 1, named message)"; else echo "FAIL $n"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
