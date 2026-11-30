#!/bin/bash
# usage: bash tests/classvar/check.sh ./hbc   (from the repo root)
H=${1:-./hbc}; D=tests/classvar; T=$(mktemp -d); fail=0
$H $D/classvar_basic.prg $T/b >/dev/null 2>&1 && $T/b </dev/null > $T/b.out 2>&1; cmp -s $T/b.out $D/classvar_basic.oracle && echo "PASS classvar_basic == oracle capture" || { echo "FAIL classvar_basic"; fail=1; }
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
hier which has a subclass
list only in this increment
recv_lacks must be a local assigned only from
hidden scope/READONLY/SHARED clauses
name_clash shares its name with a DATA or METHOD
other_class_name has no member `total`
LIST
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
