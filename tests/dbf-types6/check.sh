#!/bin/bash
# usage: bash tests/dbf-types6/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the tables).
# TYPES-6 (timestamp Dyn-cell comparisons): Dyn-Dyn between two timestamp fields (all six operators),
# mixed timestamp/Date in both orders ('=' and ordering compare by DAY; '==' is exact and a mix is .F.),
# NIL equality (.F., no error), hb_IsTimestamp/hb_IsDateTime on a field cell, and a static timestamp vs
# Date mix in a program with no DBF at all. All positives equal fresh oracle captures. Declared: a
# timestamp compared with a number or string keeps hbc's named type error (the oracle shows a catchable
# BASE/1073-family error, no headless capture); Transform of a timestamp cell stays the generic Dyn path.
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-types6); T=$(mktemp -d); fail=0
for v in ord mixed exact staticmix niltypes; do
  mkdir $T/w_$v; python3 $D/gen.py $T/w_$v >/dev/null; cp $D/$v.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on $v.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if cmp -s $T/w_$v/out.txt $D/expected/$v.txt; then echo "PASS types6 $v equals the oracle capture"; else echo "FAIL types6 $v"; diff $D/expected/$v.txt $T/w_$v/out.txt | head -6; fail=1; fi
done
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
