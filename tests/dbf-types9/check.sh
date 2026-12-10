#!/bin/bash
# usage: bash tests/dbf-types9/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the files).
# TYPES-9 (descending NTX index): the own .ntx reproduces the oracle-measured descending layout (plain keys
# in reverse entry order, header word 280 = 1; the oracle itself detects the direction from the entry order,
# measured with a flipped-flag probe). Positives run over FRESH generated files and hbc output plus exit code
# must equal expected/<case>.txt, captured from the oracle build of the same program over the same files.
# p4 exercises the descending rebuild (FieldPut re-keys) and its flush over close/reopen.
# Negative r1: a Date seek on a descending TIMESTAMP index fails by name here while the oracle renders
# internally inconsistent results (exact seek misses a midnight record of that day yet the next day hits it,
# t9 probes d5/d6/iso); declared gap. Declared gaps also: a descending index with more than max entries
# (multi-page rebuild) fails by name; softseek/last on an ASCENDING timestamp index are measured in
# tests/dbf-types8 probes s1/s2 but not fixed as fixtures; date seeks on descending are the only named
# rejection.
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-types9); T=$(mktemp -d); fail=0
for v in p1 p2 p3 p4; do
  mkdir $T/w_$v; python3 $D/gen.py $T/w_$v >/dev/null; cp $D/$v.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on $v.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if cmp -s $T/w_$v/out.txt $D/expected/$v.txt; then echo "PASS types9 $v equals the oracle capture"; else echo "FAIL types9 $v"; fail=1; fi
done
mkdir $T/w_r1; python3 $D/gen.py $T/w_r1 >/dev/null; cp $D/r1.prg $T/w_r1/
( cd $T/w_r1; $H --hbmk2 -q0 -gtstd -on r1.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if grep -q "date seek on a descending timestamp index is unmeasured" $T/w_r1/out.txt && ! grep -q "^rc 0" $T/w_r1/out.txt; then echo "PASS types9 r1 date seek on descending rejected by name"; else echo "FAIL types9 r1"; fail=1; fi
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
