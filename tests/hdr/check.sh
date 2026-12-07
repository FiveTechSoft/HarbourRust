#!/bin/bash
# usage: bash tests/hdr/check.sh ./hbc   (from the repo root). Own fixtures only.
# Each fixture prints every constant of one builtin standard header; expected/<name>.txt was captured
# from the oracle build of the same fixture (the oracle's own include path). A copy of the compiler
# with no -I path must give the same bytes.
H=$(readlink -f ${1:-./hbc}); D=$(readlink -f tests/hdr); T=$(mktemp -d); fail=0
cd $T; cp $D/fix/*.prg .
for f in *.prg; do n=${f%.prg}
  $H --hbmk2 -q0 -gtstd -o$n $f </dev/null >/dev/null 2>&1
  if [ -x ./$n ] && ./$n </dev/null 2>&1 | cmp -s - $D/expected/$n.txt; then echo "PASS $n.ch constants equal the oracle capture"; else echo "FAIL $n"; fail=1; fi
done
# a header on the -I path wins over the builtin one
mkdir inc; printf '#define SC_NONE 777\n' > inc/setcurs.ch
printf '#include "setcurs.ch"\nPROCEDURE Main()\n   ? SC_NONE\n   RETURN\n' > w.prg
$H --hbmk2 -q0 -gtstd -Iinc -ow w.prg </dev/null >/dev/null 2>&1; [ "$(./w </dev/null | tr -d ' \n')" = "777" ] && echo "PASS a header on the -I path wins" || { echo "FAIL -I wins"; fail=1; }
# an unknown header is still a named error
printf '#include "nosuchheader.ch"\nPROCEDURE Main()\n   RETURN\n' > u.prg
$H --hbmk2 -q0 -gtstd -ou u.prg </dev/null 2>&1 | grep -q "cannot find include nosuchheader.ch" && echo "PASS unknown header still rejected" || { echo "FAIL unknown"; fail=1; }
[ $fail = 0 ] && echo "ALL GREEN" || echo "FAILURES"; exit $fail
