#!/bin/bash
# usage: bash tests/scopes/check.sh ./hbc   (from the repo root)
H=${1:-./hbc}; D=tests/scopes; T=$(mktemp -d); fail=0
$H $D/scopes_ok.prg $T/b >/dev/null 2>&1 && $T/b </dev/null > $T/b.out 2>&1; cmp -s $T/b.out $D/scopes_ok.oracle && echo "PASS scopes_ok == oracle capture" || { echo "FAIL scopes_ok"; fail=1; }
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
hid_out access to HIDDEN member `hid`
hid_out_set access to HIDDEN member `hid`
pro_out access to PROTECTED member `pro`
hid_sub access to HIDDEN member `hid`
hid_meth_sub access to HIDDEN member `hm`
ro_out assignment to READONLY member `a`
ro_func assignment to READONLY member `a`
hid_func access to HIDDEN member `hid`
redecl redeclares a parent member
LIST
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
