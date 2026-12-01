#!/bin/bash
# usage: bash tests/seqwith1/check.sh ./hbc   (from the repo root)
# SEQWITH1: BEGIN SEQUENCE WITH <block>: the block is the ERROR HANDLER (oracle: it runs with the error object, its return value
# is the substitute result when it does not Break). Before this package any WITH block was silently dropped (false accept:
# the handler's side effects never ran). Only {|x| Break(x)} (what TRY lowers to) is accepted; positives equal the oracle.
# rej/h_break (handler with side effect then Break), h_value (handler returns a substitute value), h_noerr (side-effect handler,
# no error raised) and h_norecover are named rejections, the oracle accepts all of them; their .oracle holds its capture.
# rej/w_norecover: `{|x| Break(x)}` without RECOVER stays the pre-existing named rejection.
# NOT covered, declared (OBSERVATION, error-dialog derived): plain BEGIN SEQUENCE without WITH around a runtime error (1/0)
# jumps to RECOVER here; the oracle with the default error handler prints 0 and continues (stdin /dev/null). Real Harbour
# BEGIN SEQUENCE catches only Break(); hbc's TRY-style catch of runtime errors there is a separate divergence, not changed here.
H=${1:-./hbc}; D=tests/seqwith1; T=$(mktemp -d); fail=0
for f in $D/sq_*.prg; do p=$(basename $f .prg)
  rm -f $T/c; $H $f $T/c >/dev/null 2>&1 && timeout 10 $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out
  cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
h_break WITH <block> other than
h_value WITH <block> other than
h_noerr WITH <block> other than
h_norecover WITH <block> other than
w_norecover WITH without `recover`
LIST
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
