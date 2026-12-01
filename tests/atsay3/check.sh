#!/bin/bash
# usage: bash tests/atsay3/check.sh ./hbc   (from the repo root)
# ATSAY3: Row()/Col()/MaxRow()/MaxCol()/SetPos()/DevPos() share the logical cursor of `?`/`??`/@ SAY (gtstd model).
# Comparison against fresh oracle captures after trailing-whitespace strip.
# neg/: a literal Chr() below 32 in @ SAY / ? / ?? text is a compile-time rejection (message pinned in .msg).
# collide/: a user FUNCTION named like a cursor call keeps its own calls (not renamed). The oracle REJECTS that redefinition; hbc accepts (pre-existing), expectation is hbc's own output.
# run/: SetPos/DevPos outside 0..23 x 0..79 is refused at run time (stderr message, exit code 0; no oracle expectation).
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
for f in collide/*.prg; do
  n=${f%.prg}
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  [ "$(cat $T/x.out)" = "$(cat $n.expect)" ] && echo "PASS $n user function of the same name wins (oracle rejects the redefinition; declared, not an oracle equality)" || { echo "FAIL $n"; fail=1; }
  rm -f $T/x $T/x.out
done
for f in run/*.prg; do
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null >$T/out 2>&1
  grep -qF -- 'hbc @ SAY emulation: SetPos/DevPos outside 0..23 x 0..79 is not modelled' $T/out && echo "PASS $f refused at run time" || { echo "FAIL $f"; fail=1; }
  rm -f $T/x $T/out
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
