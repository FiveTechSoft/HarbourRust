#!/bin/bash
# usage: bash tests/cursor1/check.sh ./hbc   (from the repo root)
# CURSOR1: SetPos/DevPos with row > 23 and/or column > 79 (stacked on ATSAY4d). Every positive equals a FRESH oracle capture (gtstd, trailing blanks stripped).
# Modelled from stable oracle behaviour only: output clamps to row 23 / column 79; Row()/Col() read back the RAW values until the next write.
# s1/s2 (moved from atsay4 rt/): DevPos(0,90) / SetPos(2,90) then ? Col(): the oracle prints the RAW column (90) and `?` still starts its line at col 0, so the next DevOut char lands right after the 10-wide number and Row()/Col() then read 1 11 / 3 11. The old ATSAY4 comment "oracle does not clip: prints the column and wraps" described only the Col() readback (nothing wraps there); it was imprecise, not the opposite of the clamp: the clamp (row 23 / col 79) concerns the char of a positioned write (?? / DevOut right after the move, grid m_*). Fresh recapture of s1/s2 on 2026-12-02 is byte-identical to the committed .oracle.
# r_*: IN-RANGE SetPos(23,79) / SetPos(22,79) with several `?` / `??` in a row, with and without earlier output, equal to fresh oracle captures.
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
