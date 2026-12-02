#!/bin/bash
# usage: bash tests/atsay5/check.sh ./hbc   (from the repo root)
# ATPIC2: @ r,c TO r2,c2 [DOUBLE] [COLOR "lit"], @ r,c CLEAR TO r2,c2, @ r,c,r2,c2 BOX s on the gtstd console, sharing the cursor model of @ SAY.
# Every positive equals a FRESH oracle capture (trailing blanks stripped). neg/: forms the oracle rejects (TO+BOX syntax error), a first row of 23 or more (the oracle scrolls),
# and multi-item ? / ?? in a program with boxes (the oracle repaints a damaged row once per item) stay named compile rejections with the rc pinned in .rc.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/atsay5; T=$(mktemp -d); fail=0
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
