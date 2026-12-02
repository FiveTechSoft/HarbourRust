#!/bin/bash
# usage: bash tests/cursor1/check.sh ./hbc   (from the repo root)
# CURSOR1: SetPos/DevPos with row > 23 and/or column > 79 (stacked on ATSAY4d). Every positive equals a FRESH oracle capture (gtstd, trailing blanks stripped).
# Modelled from stable oracle behaviour only: output clamps to row 23 / column 79; Row()/Col() read back the RAW values until the next write.
# rt/: DECLARED LIMIT, SetPos/DevPos with a negative row or column stays a loud runtime refusal (message pinned per .msg, run rc pinned per .rc). The oracle output for those shapes is odd (negative row prints nothing at all, negative column prints Row()=1 or Row()=23); captured as .oracle for the record, not modelled.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/cursor1; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.out; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out 2>/dev/null)" = "$(cat $n.oracle)" ] && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
done
for f in rt/*.prg; do
  rc=255; : > $T/x.out; rm -f $T/x
  $H $f $T/x >/dev/null 2>&1 && { timeout 20 $T/x </dev/null > $T/x.out 2>&1; rc=$?; }
  [ "$rc" = "$(cat ${f%.prg}.rc)" ] && grep -qF -- "$(cat ${f%.prg}.msg)" $T/x.out && echo "PASS $f declared limit, loud refusal with the pinned message, run rc=$rc (pinned in .rc)" || { echo "FAIL $f (rc=$rc)"; fail=1; }
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
