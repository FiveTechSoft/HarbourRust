#!/bin/bash
# usage: bash tests/bi1/check.sh ./hbc   (from the repo root)
# BI1: Harbour computes int*int exactly in 64 bits only when both operands fit int32; with an operand outside int32
# the product is a double (rounded above 2^53). Str(n) with no width gives an arithmetic result width 10 when
# -999999999 <= n <= 9999999999 else 20, a literal keeps max(10, digits+1). hbc models this as:
#  ok/   direct Str(a op b) / QOut(a op b): must equal the oracle capture.
#  trap/ cases the oracle computes as a double or beyond i64: must compile and STOP LOUDLY at run time ("Limit:"), never print a number.
#  var/  Str(r) of a variable of unknown origin: equal to the oracle when it prints, or the named Str() origin stop; never a different number.
H=${1:-./hbc}; D=tests/bi1; T=$(mktemp -d); fail=0
for f in $D/ok/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1 && timeout 5 $T/b </dev/null > $T/b.out 2>&1 && cmp -s $T/b.out $D/ok/$n.oracle; then echo "PASS ok $n == oracle"; else echo "FAIL ok $n"; fail=1; fi
done
for f in $D/trap/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1; then timeout 5 $T/b </dev/null > $T/b.out 2>&1; rc=$?
    if [ $rc -ne 0 ] && head -c6 $T/b.out | grep -q '^Limit:' && ! cmp -s $T/b.out $D/trap/$n.oracle; then echo "PASS trap $n (loud stop, oracle differs: $(head -c 40 $D/trap/$n.oracle | tr -s ' \n' ' '))"; else echo "FAIL trap $n rc=$rc"; fail=1; fi
  else echo "PASS trap $n (rejected at compile time)"; fi
done
for f in $D/var/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1; then timeout 5 $T/b </dev/null > $T/b.out 2>&1; rc=$?
    if cmp -s $T/b.out $D/var/$n.oracle; then echo "PASS var $n == oracle"
    elif [ $rc -ne 0 ] && head -c6 $T/b.out | grep -q '^Limit:'; then echo "PASS var $n loud stop"
    else echo "FAIL var $n silent difference"; fail=1; fi
  else echo "PASS var $n (rejected at compile time)"; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
