#!/bin/bash
# usage: bash tests/ctstr2/check.sh ./hbc   (from the repo root)
# CharList oracle-capture grid. c2.oracle is a fresh capture of the same
# program from the oracle binary (hbct linked as a library only; trailing
# blanks stripped like in every other gate).
# Pinned: CharList returns each distinct byte once in first-appearance order
# (case-sensitive, bytes 0 and 255 included, result at most 256 bytes),
# "" -> "", a NIL literal -> "", the result is an independent owned string.
# CharNoList and CharSList are named rejections (tests tct2_neg_*): the
# oracle result depends on stale memory from earlier calls (length and
# trailing bytes vary), so it is not reproducible. Non-string, non-NIL
# arguments and wrong arity are named rejections as well.
H=${1:-./hbc}; D=tests/ctstr2; T=$(mktemp -d); fail=0
for p in c2; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
