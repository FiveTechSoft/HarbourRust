#!/bin/bash
# usage: bash tests/wrap80b/check.sh ./hbc   (from the repo root)
# WRAP80b: the screen cursor model after CLS and a pending wrap (pw_*, cls_*, lead_*, p_*: positives equal a FRESH oracle capture, stripped (.oracle) and raw (.raw)); neg/: a CLS that is not provably harmless in a plain-output program is refused at compile time with the pinned message (the oracle capture of each is neg/*.oracle).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/wrap80b; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.raw; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat $n.oracle)" ] && cmp -s $T/x.raw $n.raw; then echo "PASS $n == oracle capture (stripped and raw)"; else echo "FAIL $n"; fail=1; fi
done
for f in neg/*.prg; do
  n=${f%.prg}
  if $H $f $T/y > $T/y.out 2>&1; then echo "FAIL $f compiled"; fail=1; elif grep -qF -- "$(cat $n.msg)" $T/y.out; then echo "PASS $f refused at compile time with the pinned message"; else echo "FAIL $f message"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
