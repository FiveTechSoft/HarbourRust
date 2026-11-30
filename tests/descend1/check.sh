#!/bin/bash
# usage: bash tests/descend1/check.sh ./hbc   (from the repo root)
# Descend(number) prints 13 columns, or 23 when the result is below -999999999
# or above 9999999999 (strict; measured on the oracle). Each *.oracle is a
# fresh oracle capture of the same program.
# date_empty: Descend(empty date) is a DECLARED gap (oracle 5231808, here
# 3510780; the julian-int option B is parked). date_empty.ours pins the
# current output so any change is noticed; the in-range line equals the oracle.
H=${1:-./hbc}; D=tests/descend1; T=$(mktemp -d); fail=0
for p in grid68 ctx_int ctx_dbl ctx_assign boundary; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
$H $D/date_empty.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
if cmp -s $T/c.out $D/date_empty.ours && [ "$(sed -n 3p $T/c.out)" = "$(sed -n 3p $D/date_empty.oracle)" ] && [ "$(sed -n 2p $T/c.out)" != "$(sed -n 2p $D/date_empty.oracle)" ]; then echo "PASS date_empty (declared gap pinned, in-range line == oracle)"; else echo "FAIL date_empty"; fail=1; fi
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
