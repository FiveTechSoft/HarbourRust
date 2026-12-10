#!/bin/bash
# usage: bash tests/dbf-types8/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the files).
# TYPES-8 (timestamp-key NTX index): the own .ntx reproduces the oracle-measured layout (17-byte ASCII key
# "YYYYMMDDhhmmssfff", blank = 17 '0' bytes). Each positive runs over FRESH generated files and hbc output
# plus exit code must equal expected/<case>.txt, captured from the oracle build of the same program over the
# same generated files. Declared gaps: native index creation (INDEX ON) is still absent (fixtures open a
# pre-built .ntx), DESCENDING is unprobed, CDX timestamp keys are out of scope, softseek/last on a timestamp
# key are unprobed, and a timestamp cell sought on a character index is unprobed.
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-types8); T=$(mktemp -d); fail=0
for v in p1 p2 p3 p4 p5; do
  mkdir $T/w_$v; python3 $D/gen.py $T/w_$v >/dev/null; cp $D/$v.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on $v.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if cmp -s $T/w_$v/out.txt $D/expected/$v.txt; then echo "PASS types8 $v equals the oracle capture"; else echo "FAIL types8 $v"; fail=1; fi
done
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
