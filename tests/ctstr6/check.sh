#!/bin/bash
# usage: bash tests/ctstr6/check.sh ./hbc   (from the repo root)
# StrDiff oracle-capture grid (own synthetic program; c6.oracle is a fresh
# capture from the oracle binary, hbct linked as a library only; trailing
# blanks stripped like in every other gate).
# Pinned: StrDiff(t1, t2 [, replace [, delete [, insert]]]) is the weighted
# edit distance turning t1 into t2 (case-sensitive bytes); NIL or absent
# weights are replace 3, delete 6, insert 1. A 1500-case random sweep of
# weights 0..7 over strings of up to 4 bytes matched a standard
# dynamic-programming model with 0 mismatches before the fixture was fixed.
# Not modelled: an empty text (the reference program crashes with a signal)
# and a negative weight: an empty text literal is a named compile error,
# a run-time empty text or negative weight stops the program with a message
# on stderr and exit code 1 (checked below; not an oracle-equal result).
# Named rejections (tests/tct6_neg_*): non-string texts, non-integer weights,
# arity outside 2-5.
H=${1:-./hbc}; D=tests/ctstr6; T=$(mktemp -d); fail=0
for p in c6; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
for p in stop neg_weight; do
  $H $D/$p.prg $T/s >/dev/null 2>&1 && { $T/s </dev/null >$T/s.out 2>$T/s.err; rc=$?; }
  if [ "$rc" = 1 ] && grep -q '^before$' $T/s.out && ! grep -q after $T/s.out && grep -q 'StrDiff: empty text or negative weight' $T/s.err; then echo "PASS $p runtime stop"; else echo "FAIL $p runtime stop"; fail=1; fi
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
