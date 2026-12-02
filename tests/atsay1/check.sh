#!/bin/bash
# usage: bash tests/atsay1/check.sh ./hbc   (from the repo root)
# Comparison ignores trailing newlines (captures are stored with exactly one, so no blank line at EOF).
# ATSAY1: `@ r,c SAY expr` on gtstd (strings, integers, floats, logicals) equals fresh oracle captures.
# neg/: forms kept as named rejections (mixing with ?/??, date SAY, malformed). (ATPIC1: the PICTURE and COLOR-literal forms moved to tests/atpic1 as oracle-equal positives.)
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
  $H $f $T/x >$T/c.log 2>&1 && { echo "FAIL $f accepted"; fail=1; } || { grep -qF -- "$(cat ${f%.prg}.msg)" $T/c.log && echo "PASS $f rejected with the pinned message" || { echo "FAIL $f message"; fail=1; }; }
done
for f in known/*.prg; do
  n=${f%.prg}
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null > $T/x.out 2>&1
  if cmp -s $T/x.out $n.declared && ! cmp -s $T/x.out $n.oracle; then echo "PASS $n differs from the oracle exactly as declared (one extra trailing newline)"; else echo "FAIL $n (declared mismatch changed)"; fail=1; fi
  rm -f $T/x $T/x.out
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
