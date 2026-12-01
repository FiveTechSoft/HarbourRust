#!/bin/bash
# usage: bash tests/atsay2/check.sh ./hbc   (from the repo root)
# Comparison ignores trailing newlines (captures are stored with exactly one, so no blank line at EOF).
# ATSAY2: `?`/`??` items share the @ SAY cursor (24-row buffer, scroll at row 23, one logical cursor).
# ATSAY1 behaviour is unchanged. neg/: QOut/OutStd calls, bare ??, date items, empty item stay rejected with the mixing message.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/atsay2; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out)" = "$(cat $n.oracle)" ] && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
  rm -f $T/x $T/x.out
done
for f in neg/*.prg; do
  $H $f $T/x >$T/c.log 2>&1 && { echo "FAIL $f accepted"; fail=1; } || { grep -q 'error: .*\(mixed with\|dynamic value\|statement not in\)' $T/c.log && echo "PASS $f rejected" || { echo "FAIL $f message"; fail=1; }; }
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
