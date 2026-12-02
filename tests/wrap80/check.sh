#!/bin/bash
# usage: bash tests/wrap80/check.sh ./hbc   (from the repo root)
# WRAP80: a ? whose first row is exactly 80 columns leaves the cursor wrapped to the next row (own probes through the pinned oracle, 119 programs: 7 start positions x 17 follow-ups). Two checks per program: (1) equals a FRESH oracle capture (.oracle: trailing blanks and trailing newlines stripped, as everywhere); (2) the RAW bytes equal the raw oracle capture (.raw), so the trailing newline is pinned too.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/wrap80; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.raw; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat $n.oracle)" ] && cmp -s $T/x.raw $n.raw; then echo "PASS $n == oracle capture (stripped and raw)"; else echo "FAIL $n"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
