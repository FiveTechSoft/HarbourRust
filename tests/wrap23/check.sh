#!/bin/bash
# usage: bash tests/wrap23/check.sh ./hbc   (from the repo root)
# WRAP23: ? / ?? text that reaches column 80 on the bottom row (23) with no earlier output starts one line earlier in the oracle, because the wrap scrolls before the row is flushed (own probes a*, b*, c*, e* through the pinned oracle). Every program equals a FRESH oracle capture (trailing blanks and trailing newlines stripped, as everywhere).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/wrap23; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.out; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out 2>/dev/null)" = "$(cat $n.oracle)" ] && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
