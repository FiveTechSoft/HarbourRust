#!/bin/bash
# usage: bash tests/setcolor1/check.sh ./hbc   (from the repo root)
# SETCOLOR1: SetColor( cString ) is colour STATE on the gtstd console (no escape codes in the output, oracle probe a6): the call lowers to a small function in the compiler's subset.
# Every positive equals a FRESH oracle capture (trailing blanks stripped). neg/: a non-STATIC user SetColor is the oracle's link failure (multiple definition), named compile rejection, rc pinned in .rc.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/setcolor1; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.out; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out 2>/dev/null)" = "$(cat $n.oracle)" ] && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
done
for f in neg/*.prg; do
  $H $f $T/x >$T/c.log 2>&1; crc=$?
  [ "$crc" = "$(cat ${f%.prg}.rc)" ] && [ $crc -ne 0 ] && grep -qF -- "$(cat ${f%.prg}.msg)" $T/c.log && echo "PASS $f rejected with compile rc=$crc (pinned in .rc) and the pinned message" || { echo "FAIL $f (rc=$crc)"; fail=1; }
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
