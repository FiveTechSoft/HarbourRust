#!/bin/bash
# usage: bash tests/threadstatic/check.sh ./hbc   (from the repo root)
# THREAD STATIC is a named rejection: the oracle accepts it and gives each
# thread its own copy; this compiler has no per-thread statics, so a plain
# STATIC would be a silent miscompile in programs with threads.
# Each rej/*.oracle is a capture of the oracle running the same program.
H=${1:-./hbc}; D=tests/threadstatic; T=$(mktemp -d); fail=0
for p in ctl_static thread_assign; do
  $H $D/$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null 2>&1 | sed 's/[ \t]*$//' > $T/c.out; cmp -s $T/c.out $D/$p.oracle && echo "PASS $p == oracle capture" || { echo "FAIL $p"; fail=1; }
done
for f in module module_lower in_function mixed_case_list; do
  [ -s $D/rej/$f.oracle ] || { echo "FAIL rej/$f has no oracle capture"; fail=1; continue; }
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "THREAD STATIC is not supported"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
