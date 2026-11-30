#!/bin/bash
# usage: bash tests/ctstr5/check.sh ./hbc   (from the repo root)
# AtRepl oracle-capture grid (own synthetic program; c5.oracle is a fresh
# capture from the oracle binary, hbct linked as a library only; trailing
# blanks stripped like in every other gate).
# Pinned: AtRepl(search, text, repl [, n [, onlyNth [, ignore]]]).
# Matches are non-overlapping, scanned left to right from byte `ignore`
# (negative ignore, empty search, search longer than the rest: text returned
# unchanged). Mode false/NIL: the first n matches are replaced (n <= 0 or NIL:
# all). Mode true: only match number n is replaced (n > numbers of matches or
# n < 0: unchanged); n = 0 or NIL replaces the match with the largest start
# position, overlapping allowed (measured: "aaaaaa"/"aa" with ignore 1 or 3).
# Replacement may be empty or longer. Named rejections (tests/tct5_neg_*):
# non-string strings, non-integer count/ignore, non-logical mode, arity.
H=${1:-./hbc}; D=tests/ctstr5; T=$(mktemp -d); fail=0
for p in c5; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
