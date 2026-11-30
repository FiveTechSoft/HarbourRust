#!/bin/bash
# usage: bash tests/fd1/check.sh ./hbc   (from the repo root)
# FD1: a DATA member read in + - * with an integer, outside a Dyn-aware consumer, dies at run time when the
# member holds a float. ok/ programs must equal the oracle capture. rej/ programs are pinned named rejections:
# if one of them starts compiling the check FAILS on purpose (lifting the rule needs the real implementation,
# FD2, and a conscious move of the program to ok/).
H=${1:-./hbc}; D=tests/fd1; T=$(mktemp -d); fail=0
for f in $D/ok/*.prg; do n=$(basename $f .prg)
  if $H $f $T/b >/dev/null 2>&1 && timeout 5 $T/b </dev/null > $T/b.out 2>&1 && cmp -s $T/b.out $D/ok/$n.oracle; then echo "PASS ok $n == oracle capture"; else echo "FAIL ok $n"; fail=1; fi
done
for f in $D/rej/*.prg; do n=$(basename $f .prg)
  msg=$($H $f $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q "(FD1)"; then echo "PASS reject $n (FD1)"
  elif [ $rc -eq 0 ]; then
    if timeout 5 $T/r </dev/null 2>&1 | cmp -s - $D/rej/$n.oracle; then echo "FAIL $n compiles now and equals the oracle: FD1 rule lifted; move it to ok/ consciously"; else echo "FAIL $n compiles but does NOT equal the oracle (silent failure)"; fi; fail=1
  else echo "FAIL reject $n (rc=$rc): $msg"; fail=1; fi
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
