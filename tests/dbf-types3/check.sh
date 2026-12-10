#!/bin/bash
# usage: bash tests/dbf-types3/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the table).
# TYPES-3 (DBF field type I of width 8, little-endian int64 scaled by 10^decimals): read and write equal
# oracle captures (this is the on-disk form the reference implementation writes for a Currency field under
# DBFNTX: dbCreate("Y") stores type byte 'I', width 8, decimals 4; empty reads 0 with Empty() true, width-25
# display with decimals 4, writes truncate toward zero with no decimals and round half away from zero with
# decimals, values persist over reopen). Named rejections, where the oracle shows an error box and waits for
# a key (impossible under -gtstd): outside int64 -> "encoding rejected" (oracle: DBFNTX/1021), NIL ->
# "type mismatch" (oracle: DBFNTX/1020), an I field whose width byte is not 4 or 8 is rejected at open
# (declared gap: the oracle opens other widths, e.g. 12, with its own fallback semantics). A true 'Y'
# descriptor byte (0x59) stays rejected at open: its write path needs a currency item hbc does not have, and
# the oracle itself fails REPLACE with a plain double there (DBFNTX/1020).
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-types3); T=$(mktemp -d); fail=0
for v in read write; do
  mkdir $T/w_$v; python3 $D/gen.py $T/w_$v >/dev/null; cp $D/$v.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on $v.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if cmp -s $T/w_$v/out.txt $D/expected/$v.txt; then echo "PASS types3 $v equals the oracle capture"; else echo "FAIL types3 $v"; diff $D/expected/$v.txt $T/w_$v/out.txt | head -6; fail=1; fi
done
mkdir $T/w_ovf; python3 $D/gen.py $T/w_ovf >/dev/null; cp $D/ovf.prg $T/w_ovf/
( cd $T/w_ovf; $H --hbmk2 -q0 -gtstd -on ovf.prg </dev/null >/dev/null 2>&1; timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if grep -q "encoding rejected" $T/w_ovf/out.txt && ! grep -q "^rc 0" $T/w_ovf/out.txt; then echo "PASS types3 ovf rejected by name"; else echo "FAIL types3 ovf"; fail=1; fi
mkdir $T/w_nil; python3 $D/gen.py $T/w_nil >/dev/null; cp $D/nil.prg $T/w_nil/
( cd $T/w_nil; $H --hbmk2 -q0 -gtstd -on nil.prg </dev/null >/dev/null 2>&1; timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if grep -q "type mismatch" $T/w_nil/out.txt && ! grep -q "^rc 0" $T/w_nil/out.txt; then echo "PASS types3 nil rejected by name"; else echo "FAIL types3 nil"; fail=1; fi
mkdir $T/w_bw; python3 $D/gen.py $T/w_bw >/dev/null; cp $D/badwidth.prg $T/w_bw/
python3 -c "
b=bytearray(open('$T/w_bw/yt.dbf','rb').read());b[80]=5
open('$T/w_bw/yb.dbf','wb').write(bytes(b))"
( cd $T/w_bw; $H --hbmk2 -q0 -gtstd -on badwidth.prg </dev/null >/dev/null 2>&1; timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if grep -q "width must be 4" $T/w_bw/out.txt && ! grep -q "^rc 0" $T/w_bw/out.txt; then echo "PASS types3 bad width rejected by name"; else echo "FAIL types3 badwidth"; fail=1; fi
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
