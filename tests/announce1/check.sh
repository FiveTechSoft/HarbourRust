#!/bin/bash
# usage: bash tests/announce1/check.sh ./hbc   (from the repo root)
# ANNOUNCE1: file-scope `ANNOUNCE <name>` is accepted and inert (oracle captures of every positive program).
# neg/: forms the oracle rejects too (no name, comma list, digit-led name, trailing ;) stay rejected here.
# announce_in_proc.prg: the oracle ACCEPTS ANNOUNCE inside a procedure body; here it stays a named rejection
# (declared limit; oracle capture kept in announce_in_proc.oracle).
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/announce1; T=$(mktemp -d); fail=0
cd $D
for f in *.prg; do
  n=${f%.prg}
  if [ $n = announce_in_proc ]; then
    $H $f $T/x >$T/c.log 2>&1 && { echo "FAIL $n accepted (declared limit changed)"; fail=1; } || { grep -q 'statement not in the subset' $T/c.log && echo "PASS $n rejected (declared limit)" || { echo "FAIL $n message"; fail=1; }; }
    continue
  fi
  $H $f $T/x >/dev/null 2>&1 && $T/x </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/x.out
  cmp -s $T/x.out $n.oracle && echo "PASS $n == oracle capture" || { echo "FAIL $n"; fail=1; }
  rm -f $T/x $T/x.out
done
for f in neg/*.prg; do
  $H $f $T/x >$T/c.log 2>&1 && { echo "FAIL $f accepted"; fail=1; } || { grep -q 'statement not in the subset' $T/c.log && echo "PASS $f rejected (oracle rejects too)" || { echo "FAIL $f message"; fail=1; }; }
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
