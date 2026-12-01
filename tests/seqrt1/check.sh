#!/bin/bash
# usage: bash tests/seqrt1/check.sh ./hbc   (from the repo root)
# SEQRT1: plain BEGIN SEQUENCE (no WITH) catches Break() only. A runtime error inside it is NOT caught: it goes to the
# error block, i.e. fatal unless an enclosing BEGIN SEQUENCE WITH {|x| Break(x)} / TRY is active, in which case Break(x)
# unwinds to the INNERMOST sequence (plain or not) - oracle sq_nested_with / sq_cross_func. Before this package the plain
# form jumped to RECOVER on every runtime error (silent divergence).
# neg/*: no oracle expectation exists (the oracle opens an error dialog and hangs headless, rc=124: labelled OBSERVATION in
# neg/OBSERVATION.txt). Ours must exit 1, not print "rec", and name the error (stdout in this build).
# NOT covered: 1/0 inside a sequence (oracle prints 0 and continues, a separate declared zero-divisor divergence);
# ErrorBlock()/handlers other than {|x| Break(x)} stay named rejections (SEQWITH1).
H=${1:-./hbc}; D=tests/seqrt1; T=$(mktemp -d); fail=0
for f in $D/sq_*.prg; do p=$(basename $f .prg)
  rm -f $T/c; $H $f $T/c >/dev/null 2>&1 && timeout 10 $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
for f in $D/neg/*.prg; do p=$(basename $f .prg)
  rm -f $T/c; $H $f $T/c >/dev/null 2>&1 || { echo "FAIL compile $p"; fail=1; continue; }
  timeout 10 $T/c </dev/null >$T/o 2>$T/e; rc=$?
  if [ $rc -eq 1 ] && grep -q '^start$' $T/o && ! grep -q 'rec' $T/o && cat $T/o $T/e | grep -q 'Bound error'; then echo "PASS neg $p (fatal, not caught)"; else echo "FAIL neg $p rc=$rc"; fail=1; fi
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
