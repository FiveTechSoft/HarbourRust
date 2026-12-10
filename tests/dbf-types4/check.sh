#!/bin/bash
# usage: bash tests/dbf-types4/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the table).
# TYPES-4 (DBF field type B, a raw little-endian IEEE double; dbCreate under DBFNTX normalizes the width
# to 8): read and write equal oracle captures (fixed display width 20 whatever the decimals, rounding half
# away from zero at the field decimals on display, 0 and -0.0 read Empty, values persist over reopen).
# Named rejections, where the oracle shows an error box and waits for a key (impossible under -gtstd):
# NIL or a non-numeric -> "type mismatch" (oracle: DBFNTX/1020), a B field whose width byte is not 8 is
# rejected at open (oracle: DBFNTX/1012 "Corruption detected" box). Declared gaps. Also declared: hbc
# reads B as a scaled numeric at the field decimals (the oracle keeps the raw double in the item), and a
# value whose magnitude times 10^decimals is out of int64 range displays as a plain double item in hbc
# instead of the oracle's width-20 digits/asterisks.
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-types4); T=$(mktemp -d); fail=0
for v in read write; do
  mkdir $T/w_$v; python3 $D/gen.py $T/w_$v >/dev/null; cp $D/$v.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on $v.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if cmp -s $T/w_$v/out.txt $D/expected/$v.txt; then echo "PASS types4 $v equals the oracle capture"; else echo "FAIL types4 $v"; diff $D/expected/$v.txt $T/w_$v/out.txt | head -6; fail=1; fi
done
mkdir $T/w_nil; python3 $D/gen.py $T/w_nil >/dev/null; cp $D/nil.prg $T/w_nil/
( cd $T/w_nil; $H --hbmk2 -q0 -gtstd -on nil.prg </dev/null >/dev/null 2>&1; timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if grep -q "type mismatch" $T/w_nil/out.txt && ! grep -q "^rc 0" $T/w_nil/out.txt; then echo "PASS types4 nil rejected by name"; else echo "FAIL types4 nil"; fail=1; fi
mkdir $T/w_bw; python3 $D/gen.py $T/w_bw >/dev/null; cp $D/badwidth.prg $T/w_bw/
python3 -c "
b=bytearray(open('$T/w_bw/bt.dbf','rb').read());b[80]=4
open('$T/w_bw/bb.dbf','wb').write(bytes(b))"
( cd $T/w_bw; $H --hbmk2 -q0 -gtstd -on badwidth.prg </dev/null >/dev/null 2>&1; timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if grep -q "width must be 8" $T/w_bw/out.txt && ! grep -q "^rc 0" $T/w_bw/out.txt; then echo "PASS types4 bad width rejected by name"; else echo "FAIL types4 badwidth"; fail=1; fi
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
