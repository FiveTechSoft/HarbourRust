#!/bin/bash
# usage: bash tests/dbf-types7/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the files).
# TYPES-7 (Transform of a timestamp value): each positive runs over a FRESH generated table (or a static
# hb_DateTime) and hbc output plus exit code must equal expected/<case>.txt, captured from the oracle build
# of the same program. Negatives: a non-literal/'@'-not-@D picture is a compile-time named rejection, and a
# Dyn cell that is not tag 17 is a runtime named failure (the oracle renders both; declared gaps).
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-types7); T=$(mktemp -d); fail=0
for v in p1 p2 p3 p4 p5 p8 p9; do
  mkdir $T/w_$v; python3 $D/gen.py $T/w_$v >/dev/null; cp $D/$v.prg $T/w_$v/
  ( cd $T/w_$v; $H --hbmk2 -q0 -gtstd -on $v.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
  if cmp -s $T/w_$v/out.txt $D/expected/$v.txt; then echo "PASS types7 $v equals the oracle capture"; else echo "FAIL types7 $v"; fail=1; fi
done
if $H --hbmk2 -q0 -gtstd -on $D/r1.prg 2>&1 | grep -q "literal picture with no '@' (default rendering) or a leading @D"; then echo "PASS types7 r1 picture rejected by name"; else echo "FAIL types7 r1"; fail=1; fi
mkdir $T/w_r2; python3 $D/gen.py $T/w_r2 >/dev/null; python3 - <<'PY' $T/w_r2
import struct,sys
h=bytearray(65); h[0]=3; h[1],h[2],h[3]=26,12,10
struct.pack_into('<I',h,4,1); struct.pack_into('<HH',h,8,65,6)
f=bytearray(32); f[0:1]=b"N"; f[11]=ord('N'); f[16]=5
h[32:64]=f; h[64]=0x0D
open(sys.argv[1]+"/w2.dbf","wb").write(bytes(h)+b" "+b"  42 "+b"\x1a")
PY
cp $D/r2.prg $T/w_r2/
( cd $T/w_r2; $H --hbmk2 -q0 -gtstd -on r2.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1; echo "rc $?" >> out.txt )
if grep -q "Transform of this Dyn cell is measured only for a timestamp field value" $T/w_r2/out.txt && ! grep -q "^rc 0" $T/w_r2/out.txt; then echo "PASS types7 r2 non-timestamp Dyn rejected by name"; else echo "FAIL types7 r2"; fail=1; fi
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
