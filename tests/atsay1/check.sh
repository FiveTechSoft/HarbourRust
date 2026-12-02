#!/bin/bash
# usage: bash tests/atsay1/check.sh ./hbc   (from the repo root)
# Comparison ignores trailing newlines (captures are stored with exactly one, so no blank line at EOF).
# ATSAY1: `@ r,c SAY expr` on gtstd (strings, integers, floats, logicals) equals fresh oracle captures.
# neg/: forms kept as named rejections (mixing with ?/??, date SAY, malformed). (ATPIC1: the PICTURE and COLOR-literal forms moved to tests/atpic1 as oracle-equal positives.)
# ATPIC2c: the former known/ declared mismatch (a row that ends exactly at column 80 as the program's last output got one extra trailing newline) is fixed; full_row_empty and full_row_last are now oracle-equal positives.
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
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
