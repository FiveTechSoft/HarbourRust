#!/bin/bash
# usage: bash tests/perf1/check.sh ./hbc   (from the repo root)
# PERF1: programs whose binary-operator code (left operand parked in rcx, right operand loaded into rax:rdx) is shortened by the peephole rule R7; each output equals a FRESH oracle capture (stripped .oracle and raw .raw).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/perf1; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  rm -f $T/x $T/x.raw; $H $f $T/x >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat $n.oracle)" ] && cmp -s $T/x.raw $n.raw; then echo "PASS $n == oracle capture (stripped and raw)"; else echo "FAIL $n"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
