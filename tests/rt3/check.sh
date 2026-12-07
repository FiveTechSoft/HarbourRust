#!/bin/sh
# RT-3: a NIL operand in ++, --, conditions, builtins and string concatenation ends the program
# the way the oracle does: exit code 1, nothing on stdout, and on stderr a blank
# line, "Error BASE/<code>  Argument error: <op>" and one "Called from FN(line)"
# line per frame (two trailing spaces). Expected .err files are captures of the
# oracle (stdin fed one key so its error box closes).
set -e
HBC=${HBC:-./hbc}
D=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d); trap 'rm -rf $T' EXIT
for p in "$D"/o_*.prg; do
  m=$(basename $p .prg)
  $HBC "$p" $T/$m.bin >/dev/null
  set +e
  timeout 5 $T/$m.bin </dev/null >$T/$m.out 2>$T/$m.err
  rc=$?
  set -e
  [ $rc -eq 1 ] || { echo "$m RC $rc"; exit 1; }
  [ ! -s $T/$m.out ] || { echo "$m STDOUT NOT EMPTY"; exit 1; }
  cmp -s $T/$m.err "$D/$m.err" || { echo "$m STDERR MISMATCH"; exit 1; }
done
echo "rt3: ALL GREEN"
