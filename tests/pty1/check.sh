#!/bin/bash
# usage: bash tests/pty1/check.sh [HBMK2]   (from the repo root; default /tmp/oracle-spec/bin/linux/gcc/hbmk2)
# PTY1 step 1: the fixtures of tests/ok are compiled with the Harbour oracle (default terminal driver, not -gtstd),
# run twice in a pseudo-terminal (tools/pty_run.py) and each final screen + exit code + files must be
# deterministic and equal the capture kept in the repo (.screen). hbc is NOT involved yet (no terminal model).
# Needs python3 with pyte. Set HBC=path to also compile each fixture with hbc and report (never fails the gate).
O=${1:-/tmp/oracle-spec/bin/linux/gcc/hbmk2}; D=tests/pty1/ok; T=$(mktemp -d); fail=0
for f in $D/*.prg; do n=$(basename $f .prg); cp $f $T/$n.prg
  if ! (cd $T && timeout 120 $O -q -w0 $n.prg -o$n >/dev/null 2>&1); then echo "FAIL compile $n"; fail=1; continue; fi
  a=$(python3 tools/pty_run.py $T/$n $D/$n.keys); b=$(python3 tools/pty_run.py $T/$n $D/$n.keys)
  if [ "$a" != "$b" ]; then echo "FAIL nondeterministic $n"; fail=1; continue; fi
  if [ "$a" = "$(cat $D/$n.screen)" ]; then echo "PASS $n == capture"; else echo "FAIL $n differs from capture"; fail=1; fi
done
rm -rf $T
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
