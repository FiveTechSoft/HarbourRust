#!/bin/bash
# usage: bash tests/classonly1/check.sh ./hbc   (from the repo root)
# CLASSONLY1: a unit that defines classes and methods but no function or procedure gets an empty synthetic Main.
# The oracle compiles and runs such a unit with exit code 0 and no output.
# ok/ compile, run with exit code 0 and equal the oracle capture (.oracle stripped, .raw as captured; both empty here).
H=${1:-./hbc}; D=tests/classonly1; T=$(mktemp -d); fail=0
for f in $D/ok/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1; then timeout 10 $T/b </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/out; rc=${PIPESTATUS[0]}
    if [ $rc -eq 0 ] && cmp -s $T/out $D/ok/$n.oracle; then echo "PASS ok $n == oracle capture, rc 0"; else echo "FAIL ok $n (rc=$rc)"; fail=1; fi
  else echo "FAIL ok $n (compile)"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
