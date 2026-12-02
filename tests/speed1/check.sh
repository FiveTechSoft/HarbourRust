#!/bin/bash
# usage: bash tests/speed1/check.sh ./hbc   (from the repo root)
# SPEED1: the per-character control-character scan is skipped for a SAY text that is a literal without control characters or a numeric value. Positives: sp_*.prg equal a FRESH oracle capture, stripped (.oracle) and raw bytes (.raw). neg/: a control character (raw TAB in a literal, Chr(7) in a variable, a bad literal after a good SAY) still stops the program at run time with the pinned message (the oracle prints the character; its capture is neg/*.oracle, shown with cat -v).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/speed1; T=$(mktemp -d); fail=0
cd $D
for f in sp_*.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.raw; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat $n.oracle)" ] && cmp -s $T/x.raw $n.raw; then echo "PASS $n == oracle capture (stripped and raw)"; else echo "FAIL $n"; fail=1; fi
done
for f in neg/*.prg; do
  n=${f%.prg}
  rm -f $T/x; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.out 2>&1
  grep -qF -- "$(cat $n.msg)" $T/x.out && echo "PASS $f stops with the pinned message" || { echo "FAIL $f"; fail=1; }
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
