#!/bin/bash
# usage: bash tests/opt1/check.sh ./hbc   (from the repo root)
# OPT1: corner cases of the gtstd output-column model (a later write on the row that starts before the output column, with an unchanged prefix and a blank or non-blank tail; blank-only writes; clipped writes at column 79). They pin that the cached-RTrim version of the SAY row-put helper changes nothing. Every program equals a FRESH oracle capture (trailing blanks and trailing newlines stripped, as everywhere).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/opt1; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.out; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out 2>/dev/null)" = "$(cat $n.oracle)" ] && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
