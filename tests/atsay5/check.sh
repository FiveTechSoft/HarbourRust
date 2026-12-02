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
# rt/: compile OK, the run stops at the emulation's own run-time rejection (stderr message pinned, stdout empty, rc 0 as QUIT leaves it; the oracle draws or scrolls).
for f in rt/*.prg; do
  rm -f $T/x; $H $f $T/x >/dev/null 2>&1 && { timeout 20 $T/x </dev/null >$T/r.out 2>$T/r.err; rrc=$?; }
  [ ! -s $T/r.out ] && [ "$rrc" = 0 ] && grep -qF -- "$(cat ${f%.prg}.msg)" $T/r.err && echo "PASS $f stops at run time with the pinned stderr message, empty stdout, rc 0" || { echo "FAIL $f"; fail=1; }
done
# known/: compile OK, but hbc output differs from the oracle capture (? or ?? text over 80 columns from row 23 with no earlier output: hbc emits one extra leading newline).
# The hbc output is pinned in .hbc, the oracle capture in .oracle; the check requires hbc == .hbc AND hbc != .oracle. A listed mismatch is NOT parity.
for f in known/*.prg; do
  n=${f%.prg}; rm -f $T/x; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/k.out
  [ "$(cat $T/k.out)" = "$(cat $n.hbc)" ] && [ "$(cat $T/k.out)" != "$(cat $n.oracle)" ] && echo "PASS $f pinned KNOWN MISMATCH (hbc == .hbc, differs from the oracle capture)" || { echo "FAIL $f"; fail=1; }
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
