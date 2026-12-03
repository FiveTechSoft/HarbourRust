#!/bin/bash
# usage: bash tests/stmt1/check.sh ./hbc   (from the repo root)
# STMT1: a statement call may pass `@a[i]` (element of a 1-D integer array) by reference; the element is
# copied to a hidden local, borrowed by the call and written back. Also pins statement forms that already worked
# (call statements, skipped arguments, 3-parameter codeblocks).
# ok/    compile and equal the oracle capture (trailing whitespace stripped per line).
# named/ declared limits: rejected with the pinned message prefix. The oracle accepts every one of them;
#        its capture is kept next to the program (.oracle stripped, .raw as captured).
H=${1:-./hbc}; D=tests/stmt1; T=$(mktemp -d); fail=0
for f in $D/ok/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1 && timeout 10 $T/b </dev/null 2>&1 | sed 's/[ \t]*$//' | cmp -s - $D/ok/$n.oracle; then echo "PASS ok $n == oracle capture"; else echo "FAIL ok $n"; fail=1; fi
done
for f in $D/named/*.prg; do n=$(basename $f .prg)
  msg=$($H $f $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -qF "$(cat $D/named/$n.tag)"; then echo "PASS named $n"
  else echo "FAIL named $n (rc=$rc): $msg"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
