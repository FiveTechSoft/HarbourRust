#!/bin/bash
# usage: bash tests/aeval2/check.sh ./hbc   (from the repo root)
# AEVAL2b (C2): the AEval hoist (any non-variable first argument goes into a hidden local) is pinned per form.
# Positive: parenthesized variable equals the oracle capture (the literal forms are manifest t1422).
# Every other form is a NAMED compile rejection; each rej/*.oracle is the oracle's own (accepting) capture, so a rejection here
# is a declared gap, not an oracle rejection. rej/call is the manifest t1415 program: its message is pinned here with the capture.
# rej/*.rc records the oracle's hbmk2 compile rc and the probe's run rc (timeout 5, stdin /dev/null). For string, nil, sum, int,
# datascalar and litidx the oracle COMPILES (hbmk2_rc=0) and the program then hangs headless (run_rc=124): a runtime error
# dialog, a labelled observation and not an expectation; their empty .oracle is that timeout, NOT 'compiles and prints nothing'.
# Known wording limit: rej/string reports the hidden local's internal name in the message (rejected either way).
H=${1:-./hbc}; D=tests/aeval2; T=$(mktemp -d); fail=0
p=ae_paren
$H $D/$p.prg $T/c >/dev/null 2>&1 && timeout 10 $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
call codeblock arguments must be integers
str codeblock arguments must be integers
logical codeblock arguments must be integers
macro codeblock arguments must be integers
nil codeblock arguments must be integers
datascalar codeblock arguments must be integers
dataarr DATA `a` holding an array is not in this increment
idx cannot extract the subarray
iif branches must share a scalar type
litidx trailing tokens after expression
mixed array elements cannot mix integers and arrays
nested `len` expects an array
int `len` expects an array
sum `len` expects an array
string is not an array
LIST
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
