#!/bin/bash
# usage: bash tests/transform1/check.sh ./hbc   (from the repo root)
# Transform() numeric/string/date/logical layout grids measured against the
# oracle. Each *.oracle is a fresh oracle capture of the same program
# (trailing blanks stripped like in every other gate).
# grid_num: 1203 calls, 28 values x 43 pictures (integer/decimal/comma/$/*/
#   #/@Z/@B/@(/@)/@C/@X/@E/@R bodies and literals).
# grid_dyn: the same realistic pictures on Dyn-typed variables (runtime type
#   path), 80 calls.
# grid_lj: @L zero-padding, sign at the left edge, also for * and $ fills and
#   the @ZL/@LZ/@LB/@LC/@L(/@LX combinations, 272 calls.
# grid_misc: strings, logicals and dates through realistic pictures.
# gaps: DECLARED gaps. Degenerate bodies only: @Z on an exact zero with
#   literal-laden bodies ("@Z 0"), "@L"/"@L0" without digit slots (oracle
#   zero-fills the default-width string), strings under @Z, and logicals with
#   a literal-only picture ("N", "9"). gaps.ours pins the current output so
#   any change is noticed; every line differs from the oracle capture.
H=${1:-./hbc}; D=tests/transform1; T=$(mktemp -d); fail=0
for p in grid_num grid_dyn grid_lj grid_misc; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
$H $D/gaps.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
if cmp -s $T/c.out $D/gaps.ours && ! cmp -s $D/gaps.ours $D/gaps.oracle; then echo "PASS gaps (declared gaps pinned)"; else echo "FAIL gaps"; fail=1; fi
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
