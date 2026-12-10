#!/bin/bash
# usage: bash tests/dbf-types5/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the tables).
# TYPES-5 (DBF timestamp field: descriptor '@', which DBFNTX dbCreate writes for "T", and an authentic
# 'T' descriptor byte): open (width 8, decimals ignored), read as a timestamp cell (Julian day +
# milliseconds, two little-endian int32), display and ValType/Empty exactly like hb_DateTime, write from a
# timestamp or a Date (stored at midnight), blank = eight zero bytes, APPEND BLANK zero-fills it.
# Named rejections, where the oracle shows an error box and waits for a key (impossible under -gtstd):
# NIL -> "type mismatch" (oracle: DBFNTX/1020), width other than 8 rejected at open (oracle: DBFNTX/1012
# "Corruption detected" box). Declared gaps. Also declared: dbCreate does not exist in hbc, and an index
# whose key is a timestamp field is unprobed.
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-types5); T=$(mktemp -d); fail=0
for v in read write; do
  mkdir $T/w_$v; python3 $D/gen.py $T/w_$v >/dev/null; cp $D/$v.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on $v.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if cmp -s $T/w_$v/out.txt $D/expected/$v.txt; then echo "PASS types5 $v equals the oracle capture"; else echo "FAIL types5 $v"; diff $D/expected/$v.txt $T/w_$v/out.txt | head -6; fail=1; fi
done
mkdir $T/w_nil; python3 $D/gen.py $T/w_nil >/dev/null; cp $D/nil.prg $T/w_nil/
( cd $T/w_nil; $H --hbmk2 -q0 -gtstd -on nil.prg </dev/null >/dev/null 2>&1; timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if grep -q "type mismatch" $T/w_nil/out.txt && ! grep -q "^rc 0" $T/w_nil/out.txt; then echo "PASS types5 nil rejected by name"; else echo "FAIL types5 nil"; fail=1; fi
mkdir $T/w_bw; python3 $D/gen.py $T/w_bw >/dev/null; cp $D/badwidth.prg $T/w_bw/
python3 -c "
b=bytearray(open('$T/w_bw/tt.dbf','rb').read());b[48]=4
open('$T/w_bw/bb.dbf','wb').write(bytes(b))"
( cd $T/w_bw; $H --hbmk2 -q0 -gtstd -on badwidth.prg </dev/null >/dev/null 2>&1; timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if grep -q "width must be 8" $T/w_bw/out.txt && ! grep -q "^rc 0" $T/w_bw/out.txt; then echo "PASS types5 bad width rejected by name"; else echo "FAIL types5 badwidth"; fail=1; fi
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
