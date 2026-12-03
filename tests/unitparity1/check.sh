#!/bin/bash
# usage: ORACLE_SRC=<path of the Harbour tree> bash tests/unitparity1/check.sh ./hbc   (from the repo root)
# UNITPARITY1: each h_* harness (own code) does #include of one library unit from the Harbour tree and calls its entry with real arguments inside BEGIN SEQUENCE. The unit sources are NOT in this repo: ORACLE_SRC must point to the tree. units.txt gives the directory of each unit inside it. Output must equal the stored oracle capture (stripped .oracle and raw .raw), taken from the oracle binary on the same harness. Without ORACLE_SRC the check stops with rc 2 and does not claim a pass.
if [ -z "$ORACLE_SRC" ] || [ ! -d "$ORACLE_SRC" ]; then echo "ORACLE_SRC not set or not a directory: UNITPARITY1 NOT RUN"; exit 2; fi
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/unitparity1; T=$(mktemp -d); fail=0
cd $D
while read u dir; do
  rm -f $T/x $T/x.raw; $H h_$u.prg $T/x -I "$ORACLE_SRC/$dir" -I "$ORACLE_SRC/include" >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat h_$u.oracle)" ] && cmp -s $T/x.raw h_$u.raw; then echo "PASS $u == oracle capture (stripped and raw)"; else echo "FAIL $u"; fail=1; fi
done < units.txt
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
