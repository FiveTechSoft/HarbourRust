#!/bin/bash
# usage: bash tests/gr1/check.sh ./hbc   (from the repo root)
# PadL truncation against the oracle binary (own synthetic program; p1.oracle
# is a fresh capture, trailing blanks stripped like in every other gate).
# Pinned: when the text is at least as long as the width, PadL keeps the
# LEADING width bytes (PadL("Hello", 3) is "Hel"), with and without a fill
# argument; width <= 0 gives the empty string; a shorter text is padded on the
# left (default space, explicit empty fill = NUL). PadR and PadC are in the
# grid as controls and were already equal to the oracle.
H=${1:-./hbc}; D=tests/gr1; T=$(mktemp -d); fail=0
for p in p1; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
