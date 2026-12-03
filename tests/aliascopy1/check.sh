#!/bin/bash
# usage: bash tests/aliascopy1/check.sh ./hbc   (from the repo root)
# ALIASCOPY1: Harbour shares an array between `b := a` and `a`; this compiler copies fixed-size arrays. A whole-array
# copy that is followed by an element write to either name (or to a name copied from or to them) is a named rejection.
# ok/    compile and equal the oracle capture (trailing whitespace stripped per line): read-only use of the copy,
#        and element writes that happen BEFORE the copy.
# named/ rejected with the pinned message fragment. The oracle accepts every one of them; its capture is kept next to
#        the program (.oracle stripped, .raw as captured). n_conservative_* print the same under a copy, so their
#        rejection is a declared over-rejection of the check (it does not follow runtime order).
H=${1:-./hbc}; D=tests/aliascopy1; T=$(mktemp -d); fail=0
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
