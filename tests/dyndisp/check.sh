#!/bin/bash
# usage: bash tests/dyndisp/check.sh ./hbc   (from the repo root)
# o:&name(args) on a receiver of a declared class: dyndisp_basic equals the oracle capture; every other form is a named loud
# rejection (compile time) or the loud runtime stop "dynamic message not resolved" (oracle behaviour: rej/*.oracle).
H=${1:-./hbc}; D=tests/dyndisp; T=$(mktemp -d); fail=0
for p in dyndisp_basic dyndisp_expr dyndisp_self; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && timeout 10 $T/c </dev/null > $T/c.out 2>&1; cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
impure_name must be a variable, a string literal
no_candidate has no method taking 3 argument
missing_arg has no method taking 0 argument
mixed_types return different types
nonstring_name must be a string
arity_more has no method taking 2 argument
assign dynamic-send assignment
codeblock_capture codeblock captures are not in this increment
codeblock_param needs a receiver of a declared class
foreach_expr iterates a variable or a function result
colon_self expected a member name after
LIST
for f in not_found_runtime name_spaces name_empty; do
  $H $D/rej/$f.prg $T/s >/dev/null 2>&1 || { echo "FAIL stop $f (compile)"; fail=1; continue; }
  timeout 10 $T/s </dev/null > $T/s.out 2> $T/s.err; rc=$?
  if [ $rc -ne 0 ] && grep -q 'dynamic message not resolved' $T/s.err && ! grep -q 'not reached\|after\|recovered' $T/s.out; then echo "PASS loud stop $f (oracle: catchable error 1004)"; else echo "FAIL stop $f (rc=$rc)"; fail=1; fi
done
# inside BEGIN SEQUENCE the unresolved message is caught, as in the oracle (SEQERR3)
$H $D/rej/not_found_recover.prg $T/s >/dev/null 2>&1 && timeout 10 $T/s </dev/null > $T/s.out 2>&1; cmp -s $T/s.out $D/rej/not_found_recover.oracle && echo "PASS not_found_recover caught == oracle capture" || { echo "FAIL not_found_recover"; fail=1; }
# output printed before the runtime stop must reach stdout (not lost in a buffer)
$H $D/rej/not_found_runtime.prg $T/s >/dev/null 2>&1 && timeout 10 $T/s </dev/null > $T/s.out 2>/dev/null; grep -q before $T/s.out && echo "PASS output before the stop is flushed" || { echo "FAIL flush before stop"; fail=1; }
# windows / macho / macho-arm64 reject the dynamic send at compile time (the stop is a Linux runtime stop)
for t in windows macho macho-arm64 llvm; do
  if [ $t = llvm ]; then msg=$($H $D/dyndisp_basic.prg $T/w --experimental-llvm 2>&1 >/dev/null); rc=$?; else msg=$($H $D/dyndisp_basic.prg $T/w --target=$t 2>&1 >/dev/null); rc=$?; fi
  if [ $rc -ne 0 ] && echo "$msg" | grep -q 'only supported on the Linux target'; then echo "PASS target $t rejects"; else echo "FAIL target $t (rc=$rc): $msg"; fail=1; fi
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
