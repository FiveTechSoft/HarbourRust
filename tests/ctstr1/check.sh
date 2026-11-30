#!/bin/bash
# usage: bash tests/ctstr1/check.sh ./hbc   (from the repo root)
# AsciiSum / CharNot oracle-capture grid. c1.oracle is a fresh capture of
# the same program from the oracle binary (hbct linked as a library only;
# trailing blanks stripped like in every other gate).
# Pinned: AsciiSum sums each byte as a SIGNED char (Chr(255) counts -1,
# Chr(128) counts -128), AsciiSum("") == 0, AsciiSum(NIL) == 0 (literal NIL
# only), result is numeric; CharNot is the bytewise complement, same length,
# an independent copy, empty in -> empty out.
# Not covered (named rejections, tests tct1_neg_*): non-string non-NIL args
# to AsciiSum, any non-string arg to CharNot (the oracle returns NIL),
# wrong arity.
H=${1:-./hbc}; D=tests/ctstr1; T=$(mktemp -d); fail=0
for p in c1; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
