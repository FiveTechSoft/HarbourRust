#!/bin/bash
# usage: bash tests/setui1/check.sh ./hbc   (from the repo root)
# SETUI1: SET WRAP/SCOREBOARD/CONFIRM/DELIMITERS/BELL/INTENSITY/ESCAPE/CURSOR ON|OFF are accepted as no-ops (their readers are all rejected and gtstd output is unchanged).
# Every positive equals a FRESH oracle capture (trailing blanks stripped). neg/: any other operand (a variable, TO <n>) stays a named compile rejection with the rc pinned in .rc.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/setui1; T=$(mktemp -d); fail=0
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
