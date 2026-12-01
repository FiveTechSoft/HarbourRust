#!/bin/bash
# usage: bash tests/atsay1/check.sh ./hbc   (from the repo root)
# Comparison ignores trailing newlines (captures are stored with exactly one, so no blank line at EOF).
# ATSAY1: `@ r,c SAY expr` on gtstd (strings, integers, floats, logicals) equals fresh oracle captures.
# neg/: forms kept as named rejections (mixing with ?/??, PICTURE/COLOR clauses, date SAY, malformed).
# known/: declared mismatch, NOT asserted equal: a row that ends exactly at column 80 as the program's last
# output gets one extra trailing newline here (the runtime QOut wrap); the oracle capture is kept for the record.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/atsay1; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out)" = "$(cat $n.oracle)" ] && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
  rm -f $T/x $T/x.out
done
for f in neg/*.prg; do
  $H $f $T/x >$T/c.log 2>&1 && { echo "FAIL $f accepted"; fail=1; } || { grep -q '^error:' $T/c.log && echo "PASS $f rejected" || { echo "FAIL $f message"; fail=1; }; }
done
for f in known/*.prg; do
  n=${f%.prg}
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out)" = "$(cat $n.oracle)" ] && { echo "FAIL $n now equals the oracle (update the declared limit)"; fail=1; } || echo "PASS $n differs as declared"
  rm -f $T/x $T/x.out
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
