#!/bin/bash
# usage: bash tests/dyndisp/check.sh ./hbc   (from the repo root)
# o:&name(args) on a receiver of a declared class: dyndisp_basic equals the oracle capture; every other form is a named loud
# rejection (compile time) or the loud runtime stop "dynamic message not resolved" (oracle behaviour: rej/*.oracle).
H=${1:-./hbc}; D=tests/dyndisp; T=$(mktemp -d); fail=0
$H $D/dyndisp_basic.prg $T/c >/dev/null 2>&1 && timeout 10 $T/c </dev/null > $T/c.out 2>&1; cmp -s $T/c.out $D/dyndisp_basic.oracle && echo "PASS dyndisp_basic == oracle capture" || { echo "FAIL dyndisp_basic"; fail=1; }
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
impure_name must be a variable, a string literal
no_candidate has no method taking 3 argument
missing_arg has no method taking 0 argument
mixed_types return different types
nonstring_name must be a string
assign dynamic-send assignment
LIST
for f in not_found_runtime not_found_recover; do
  $H $D/rej/$f.prg $T/s >/dev/null 2>&1 || { echo "FAIL stop $f (compile)"; fail=1; continue; }
  timeout 10 $T/s </dev/null > $T/s.out 2> $T/s.err; rc=$?
  if [ $rc -ne 0 ] && grep -q 'dynamic message not resolved' $T/s.err && ! grep -q 'not reached\|after\|recovered' $T/s.out; then echo "PASS loud stop $f (oracle: catchable error 1004)"; else echo "FAIL stop $f (rc=$rc)"; fail=1; fi
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
