#!/bin/bash
# usage: bash tests/pragma2/check.sh ./hbc   (from the repo root)
# PRAGMA2: pragma switches measured inert on the oracle: -w0..-w3, -v-, -a-, -z- (inner spaces accepted), DYNAMICMEMVAR /
# DEBUGINFO / TRACEPRAGMAS / PREPROCESSING = on|off, EXITSEVERITY and TEXTHIDDEN = 0..10, RECURSELEVEL = 1..1000,
# WARNINGLEVEL = 0..3, ESCAPEDSTRINGS=off. Positives equal fresh Linux oracle captures (compiled from inside the test dir).
# Named rejections: ESCAPEDSTRINGS=on (the oracle accepts it and string escapes change), -l- and linenumber=off (the oracle
# accepts them and ProcLine is 0), and values the oracle ITSELF rejects (-w4, bare -w, RECURSELEVEL=0, WARNINGLEVEL=4,
# EXITSEVERITY=-1, DEBUGINFO=1, TRACEPRAGMAS=1; empty rej/*.oracle = no executable). Values outside the tested ranges are
# rejected too (untested, not claimed). Only the shapes above were probed. PRAGMA2b: leading zeros follow the oracle (value
# semantics: EXITSEVERITY=0010, RECURSELEVEL=0001 accepted, RECURSELEVEL=00 / WARNINGLEVEL=004 rejected); upper-case -W1 -V- -A- captured;
# pg_ranges captures every declared range point. The oracle accepts wider ranges (EXITSEVERITY 11/100, TEXTHIDDEN up to 1000,
# RECURSELEVEL up to 10000 were probed) that stay rejected here: a narrower acceptance, never a false accept.
H=$(realpath ${1:-./hbc}); D=$(pwd)/tests/pragma2; T=$(mktemp -d); fail=0
for f in $D/pg_*.prg; do p=$(basename $f .prg)
  rm -f $T/c; ( cd $D && $H $(basename $f) $T/c >/dev/null 2>&1 ) && timeout 10 $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -qF -- "$pat" && echo "$msg" | grep -q "accepted inert pragmas: -es<N>, -b-, linenumber=on, -w0..-w3"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
esc_on #pragma `ESCAPEDSTRINGS=on` is not in this PoC
w4 #pragma `-w4` is not in this PoC
w_bare #pragma `-w` is not in this PoC
rec0 #pragma `RECURSELEVEL=0` is not in this PoC
wl4 #pragma `WARNINGLEVEL=4` is not in this PoC
exit_neg #pragma `EXITSEVERITY=-1` is not in this PoC
dbg_1 #pragma `DEBUGINFO=1` is not in this PoC
tp_1 #pragma `TRACEPRAGMAS=1` is not in this PoC
ln_dash #pragma `-l-` is not in this PoC
ln_off2 #pragma `LINENUMBER=off` is not in this PoC
rec00 #pragma `RECURSELEVEL=00` is not in this PoC
wl004 #pragma `WARNINGLEVEL=004` is not in this PoC
plus1 #pragma `EXITSEVERITY=+1` is not in this PoC
LIST
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
