#!/bin/bash
# usage: ORACLE_SRC=<path of the Harbour tree> bash tests/unitparity2/check.sh ./hbc   (from the repo root)
# UNITPARITY2: one call per program (own harness code) into numtxten, dectobin, elapmil and gcd-style units, each inside BEGIN SEQUENCE. h_*: compiles and output equals the stored oracle capture (stripped .oracle and raw .raw). n_*: named compile-time rejection of the call shape (rc 1, no binary, first error line starts with the prefix stored in rejects.txt). l_elapmil_15: compiles; at run time hbc stops with the named limit (rc 1, "Limit: Dyn string slice") where the oracle catches the error (.raw keeps the oracle capture). Unit sources are NOT in this repo: ORACLE_SRC must name the tree; without it the check stops with rc 2 and claims nothing.
if [ -z "$ORACLE_SRC" ] || [ ! -d "$ORACLE_SRC" ]; then echo "ORACLE_SRC not set or not a directory: UNITPARITY2 NOT RUN"; exit 2; fi
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/unitparity2; T=$(mktemp -d); fail=0
cd $D
while read b dir; do
  rm -f $T/x $T/x.raw; $H h_$b.prg $T/x -I "$ORACLE_SRC/$dir" -I "$ORACLE_SRC/include" >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1
  s=$(sed 's/[ \t]*$//' $T/x.raw 2>/dev/null)
  if [ "$s" = "$(cat h_$b.oracle)" ] && cmp -s $T/x.raw h_$b.raw; then echo "PASS $b == oracle capture (stripped and raw)"; else echo "FAIL $b"; fail=1; fi
done < cases.txt
while IFS='|' read head msg; do
  b=${head%% *}; dir=${head#* }; dir=${dir% }; msg=${msg# }
  rm -f $T/x; m=$($H n_$b.prg $T/x -I "$ORACLE_SRC/${dir}" -I "$ORACLE_SRC/include" 2>&1); rc=$?
  if [ $rc -eq 1 ] && [ ! -e $T/x ] && echo "$m" | head -1 | grep -qF -- "$msg"; then echo "PASS $b rejected (rc 1, named message)"; else echo "FAIL $b rc=$rc"; fail=1; fi
done < rejects.txt
rm -f $T/x $T/x.raw; $H l_elapmil_15.prg $T/x -I "$ORACLE_SRC/contrib/hbnf" -I "$ORACLE_SRC/include" >/dev/null 2>&1 && timeout 20 $T/x </dev/null > $T/x.raw 2>&1; rc=$?
if [ $rc -eq 1 ] && grep -q '^Limit: Dyn string slice' $T/x.raw && grep -q "15 ERR" l_elapmil_15.oracle; then echo "PASS l_elapmil_15 named limit (rc 1), oracle catches (15 ERR)"; else echo "FAIL l_elapmil_15 rc=$rc"; fail=1; fi
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
