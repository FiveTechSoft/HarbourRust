#!/bin/bash
# usage: bash tests/seqerr3/check.sh ./hbc   (from the repo root)
# SEQERR3 (RT-3: outside a sequence the ELF target ends in the oracle error format on stderr, other targets keep the Limit text): a non-string Dyn value reaching Upper, Lower, AllTrim, Left, SubStr or CToD is a catchable error inside BEGIN SEQUENCE, as in the oracle (h_*: output equals a FRESH oracle capture, stripped .oracle and raw .raw). n_*: outside a sequence the named Limit stop is unchanged (rc 1, message starts with Limit:, no continuation; the oracle shows an error dialog there, headless rc 124). The dynamic-send case (message not found, 1004) is tests/dyndisp not_found_recover.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/seqerr3; T=$(mktemp -d); fail=0
cd $D
for f in h_*.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.raw; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat $n.oracle)" ] && cmp -s $T/x.raw $n.raw; then echo "PASS $n == oracle capture (stripped and raw)"; else echo "FAIL $n"; fail=1; fi
done
for f in n_*.prg; do
  n=${f%.prg}
  rm -f $T/x; $H $f $T/x >/dev/null 2>&1; timeout 20 $T/x </dev/null > $T/x.raw 2>&1; rc=$?
  if [ $rc -eq 1 ] && (grep -q 'Limit: ' $T/x.raw || grep -q '^Error BASE/' $T/x.raw) && ! grep -q '^no error\|^after' $T/x.raw; then echo "PASS $n outside a sequence: rc 1, no continuation"; else echo "FAIL $n rc=$rc"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
