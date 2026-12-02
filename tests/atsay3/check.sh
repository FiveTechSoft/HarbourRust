#!/bin/bash
# usage: bash tests/atsay3/check.sh ./hbc   (from the repo root)
# ATSAY3: Row()/Col()/MaxRow()/MaxCol()/SetPos()/DevPos() share the logical cursor of `?`/`??`/@ SAY (gtstd model).
# Comparison against fresh oracle captures after trailing-whitespace strip.
# neg/: a literal Chr() below 32 in @ SAY / ? / ?? text is a compile-time rejection (message pinned in .msg).
# (ATSAY4b: collide/ and neg/objrow_say moved to tests/atsay4: a user FUNCTION named like a cursor call is now rejected as the oracle does; a METHOD of that name no longer blocks Row()/Col() and the case equals the oracle.)
# run/: SetPos/DevPos with a negative row or column is refused at run time (stderr message, exit code 0; CURSOR1 moved the out-of-range-high cases to tests/cursor1 as oracle-equal positives).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/atsay3; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out)" = "$(cat $n.oracle)" ] && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
  rm -f $T/x $T/x.out
done
for f in neg/*.prg; do
  $H $f $T/x >$T/c.log 2>&1 && { echo "FAIL $f accepted"; fail=1; } || { grep -qF -- "$(cat ${f%.prg}.msg)" $T/c.log && echo "PASS $f rejected with the pinned message" || { echo "FAIL $f message"; fail=1; }; }
done
for f in run/*.prg; do
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null >$T/out 2>&1
  grep -qF -- 'hbc @ SAY emulation: SetPos/DevPos with a negative row or column is not modelled' $T/out && echo "PASS $f refused at run time" || { echo "FAIL $f"; fail=1; }
  rm -f $T/x $T/out
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
