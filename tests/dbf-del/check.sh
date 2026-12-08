#!/bin/bash
# usage: bash tests/dbf-del/check.sh ./hbc   (from the repo root). Own fixtures only (gen.py writes the tables).
# walk.prg runs over five tables, goto.prg and cmd.prg over table dd; each output is compared with
# expected/<program>_<table>.txt, captured from the oracle build of the same program and table.
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/dbf-del); T=$(mktemp -d); fail=0
( cd $T; python3 $D/gen.py )
run() { # program table
  w=$T/w_$1_$2; mkdir $w; cp $T/$2.dbf $w/t.dbf; cp $D/$1.prg $w/
  ( cd $w; $H --hbmk2 -q0 -gtstd -on $1.prg </dev/null >/dev/null 2>&1; [ -x ./n ] && timeout 10 ./n </dev/null > out.txt 2>&1 )
  if cmp -s $w/out.txt $D/expected/$1_$2.txt; then echo "PASS $1 over $2 equals the oracle capture"; else echo "FAIL $1 over $2"; fail=1; fi
}
for t in dd de da d1 dz; do run walk $t; done
run goto dd; run cmd dd
# SET DELETED outside a DBF program and on the Windows target is rejected by name
printf 'PROCEDURE Main()\n   SET DELETED ON\n   RETURN\n' > $T/n1.prg
$H $T/n1.prg $T/n1.bin 2>&1 | grep -q "SET DELETED is supported" && echo "PASS SET DELETED without a DBF open rejected by name" || { echo "FAIL n1"; fail=1; }
cp $D/cmd.prg $T/n2.prg; cp $T/dd.dbf $T/t.dbf
( cd $T; $H n2.prg n2.bin --target=windows 2>&1 | grep -q "SET DELETED is supported" ) && echo "PASS SET DELETED on the Windows target rejected by name" || { echo "FAIL n2"; fail=1; }
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
