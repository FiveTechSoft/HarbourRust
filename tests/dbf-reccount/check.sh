#!/bin/bash
# usage: bash tests/dbf-reccount/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the table).
# RECCOUNT-1 (RecCount() builtin): equals the oracle capture - the physical record count of the current
# workarea like LastRec() (deleted rows included), 0 with no workarea open and after dbCloseArea (the
   # oracle returns 0 there; hbc's LastRec keeps its named failure), 0 on an empty table.
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-reccount); T=$(mktemp -d); fail=0
mkdir $T/w_r; python3 $D/gen.py $T/w_r >/dev/null; cp $D/read.prg $T/w_r/
( cd $T/w_r; $H --hbmk2 -q0 -gtstd -on read.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if cmp -s $T/w_r/out.txt $D/expected/read.txt; then echo "PASS reccount read equals the oracle capture"; else echo "FAIL reccount read"; diff $D/expected/read.txt $T/w_r/out.txt | head -6; fail=1; fi
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
