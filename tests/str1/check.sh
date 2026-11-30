#!/bin/bash
# usage: bash tests/str1/check.sh ./hbc   (from the repo root)
# Str(n, 1, d) with d >= 1: a given width of 1 leaves no room for the
# decimal point; the oracle prints the rounded integer digit (Str(1.5,1,1)
# = "2", Str(-0.4,1,1) = "0"), this compiler printed "*". Each *.oracle is a
# fresh oracle capture of the same program. grid_s1: 1770 Str/StrZero/hb_NToS
# calls on 30 values; grid_s2: widths 1..2 by decimals 0..9 on 28 values;
# grid_s3: variable/expression arguments (static int, double, Dyn-like).
H=${1:-./hbc}; D=tests/str1; T=$(mktemp -d); fail=0
for p in grid_s1 grid_s2 grid_s3; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
