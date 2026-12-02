#!/bin/bash
# usage: bash tests/fuzz68/check.sh ./hbc   (from the repo root)
# FUZZ68: on the gtstd console the "output column" of a row sits at the last non-blank cell that was emitted: a later write on the same row at or after it continues the line, and a write that starts before it but leaves those cells unchanged also continues from there; only a changed cell before it repaints the row (own probes s4, u1..u6, v1..v5, x1..x6 through the pinned oracle).
# Every program equals a FRESH oracle capture (trailing blanks stripped).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/fuzz68; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.out; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out 2>/dev/null)" = "$(cat $n.oracle)" ] && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
