#!/bin/bash
# usage: bash tests/atsay4/check.sh ./hbc   (from the repo root)
# ATSAY4: DevOut, DispOut, DispOutAt, PRow, PCol on the shared gtstd cursor (same model as @ SAY), plus the Col() clamp at 80 after text that crosses col 80.
# Every positive equals a FRESH oracle capture. neg/: arities the oracle prints nothing for (or COLOR arguments) and a date argument stay named compile rejections.
# rt/: DECLARED LIMITS (message pinned per .msg): DevPos/SetPos outside 0..23 x 0..79 (oracle does not clip: prints the column and wraps, s1/s2 captured), and a 12-digit integer item (Str() width limit shared with ? and @ SAY since ATSAY2b): loud runtime stop, rc != 0, oracle prints the number.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/atsay4; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.out; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out 2>/dev/null)" = "$(cat $n.oracle)" ] && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
done
for f in neg/*.prg; do
  $H $f $T/x >$T/c.log 2>&1; crc=$?
  [ "$crc" = "$(cat ${f%.prg}.rc)" ] && [ $crc -ne 0 ] && grep -qF -- "$(cat ${f%.prg}.msg)" $T/c.log && echo "PASS $f rejected with compile rc=$crc (pinned in .rc) and the pinned message" || { echo "FAIL $f (rc=$crc, expected $(cat ${f%.prg}.rc))"; fail=1; }
done
for f in rt/*.prg; do
  rc=255; : > $T/x.out; rm -f $T/x
  $H $f $T/x >/dev/null 2>&1 && { timeout 20 $T/x </dev/null > $T/x.out 2>&1; rc=$?; }
  [ "$rc" = "$(cat ${f%.prg}.rc)" ] && grep -qF -- "$(cat ${f%.prg}.msg)" $T/x.out && echo "PASS $f declared limit, loud refusal with the pinned message and run rc=$rc (pinned in .rc; ATSAY runtime refusals exit 0 as in ATSAY2b, Str() width exits 1)" || { echo "FAIL $f (rc=$rc)"; fail=1; }
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
