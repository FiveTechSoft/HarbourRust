#!/bin/bash
# usage: bash tests/dbf-valtype/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the table).
# VALTYPE-1 (ValType of a DBF field by bare name): equals the oracle capture - a memo field reports "M"
# (it used to report "C" from its string cell), the numeric family reports "N", character "C", and the
  # multi-argument print list keeps each field's own letter. Declared gap: the alias-> form keeps the
  # cell classification (a memo read through ALIAS->NOTE still reports "C").
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-valtype); T=$(mktemp -d); fail=0
mkdir $T/w_r; python3 $D/gen.py $T/w_r >/dev/null; cp $D/read.prg $T/w_r/
( cd $T/w_r; $H --hbmk2 -q0 -gtstd -on read.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if cmp -s $T/w_r/out.txt $D/expected/read.txt; then echo "PASS valtype read equals the oracle capture"; else echo "FAIL valtype read"; diff $D/expected/read.txt $T/w_r/out.txt | head -6; fail=1; fi
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
