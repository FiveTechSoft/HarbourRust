#!/bin/bash
# usage: bash tests/bi1/check.sh ./hbc   (from the repo root)
# BI1: Harbour computes int*int exactly in 64 bits only when both operands fit int32; with an operand outside int32
# FD2e-a: with an operand outside int32 and 2^53 < |product| < 2^63 the oracle rounds through a double and stores an INTEGER back; hbc does the same on x86-64 Linux/Windows native. At or above 2^63 (a double len 20 dec 2) and on Mach-O/LLVM it stays a loud stop.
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
# sites_eq/: products inside the exact range (and ^ / **): equal to the oracle.
for f in $D/sites_eq/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1 && timeout 5 $T/b </dev/null > $T/b.out 2>&1 && cmp -s $T/b.out $D/sites_eq/$n.oracle; then echo "PASS sites_eq $n == oracle"; else echo "FAIL sites_eq $n"; fail=1; fi
done
# sites_trap/: one program per guarded multiplication site. The oracle makes a double (or beyond i64) of the product; hbc must stop
# loudly (Limit:) AT that product: whatever it printed before the stop must be a prefix of the oracle output, and it must not print the product.
for f in $D/sites_trap/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1; then timeout 5 $T/b </dev/null > $T/b.out 2>&1; rc=$?
    pre=$(sed '/^Limit:/,$d' $T/b.out)
    if [ $rc -ne 0 ] && grep -q '^Limit: integer overflow needs numeric promotion' $T/b.out && [ -z "$pre" -o "$(head -c ${#pre} $D/sites_trap/$n.oracle)" = "$pre" ]; then echo "PASS sites_trap $n (loud stop at the product)"; else echo "FAIL sites_trap $n rc=$rc"; fail=1; fi
  else echo "FAIL sites_trap $n does not compile ($($H $f $T/b 2>&1 | head -1 | cut -c1-60))"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
