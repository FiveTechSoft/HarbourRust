#!/bin/bash
# usage: bash tests/dbf-types1/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the table).
# TYPES-1 (DBF field type F / Float): read and write equal oracle captures over the same generated table
# (F stores right-justified decimal text like N; an empty field reads 0; ValType is N). The overflow case
# is hbc behaviour, not an oracle capture: the oracle shows a DBFNTX/1021 error box and waits for a key
# (impossible under -gtstd), while hbc writes asterisks by its D6 xBase convention; asserted on the file bytes.
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-types1); T=$(mktemp -d); fail=0
for v in read write; do
  mkdir $T/w_$v; python3 $D/gen.py $T/w_$v >/dev/null; cp $D/$v.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on $v.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if cmp -s $T/w_$v/out.txt $D/expected/$v.txt; then echo "PASS types1 $v equals the oracle capture"; else echo "FAIL types1 $v"; diff $D/expected/$v.txt $T/w_$v/out.txt | head -5; fail=1; fi
done
mkdir $T/w_ovf; python3 $D/gen.py $T/w_ovf >/dev/null; cp $D/ovf.prg $T/w_ovf/
( cd $T/w_ovf; $H --hbmk2 -q0 -gtstd -on ovf.prg </dev/null >/dev/null 2>&1; timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if grep -q "^rc 0" $T/w_ovf/out.txt && grep -q '\*\*\*\*\*\*\*\*\*\*' $T/w_ovf/ft.dbf; then echo "PASS types1 ovf writes asterisks (hbc D6 convention; oracle shows DBFNTX/1021, declared gap)"; else echo "FAIL types1 ovf"; fail=1; fi
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
