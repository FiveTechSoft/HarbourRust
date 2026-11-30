#!/bin/bash
# usage: bash tests/ctstr3/check.sh ./hbc   (from the repo root)
# NumToken oracle-capture grid (own synthetic program; c3.oracle is a fresh
# capture from the oracle binary, hbct linked as a library only; trailing
# blanks stripped like in every other gate).
# Pinned: default delimiter set (bytes 0 9 10 12 26 32 33 35 37 38 40-47 58
# 59 60 62 63 92 138 140, measured per byte), "" or NIL delimiters = default;
# skip width n: after a terminating delimiter up to n delimiters are
# consumed (n=1 every delimiter separates and empty tokens count; n<=0 or
# absent = unlimited, runs collapse); at the start up to n-1 delimiters are
# consumed first; a trailing delimiter run adds no token; NIL text -> 0.
# Named rejections (tests/tct3_neg_*): non-string text or delimiters,
# non-integer skip width, arity outside 1-3.
H=${1:-./hbc}; D=tests/ctstr3; T=$(mktemp -d); fail=0
for p in c3; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
