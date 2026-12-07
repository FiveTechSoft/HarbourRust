#!/bin/sh
# TOK-2: member-slot array stores, SETGET, METHOD Class:Name header, inline
# member assignment value, skipped message arguments, chained literal array
# stores. Each program must compile and equal the fresh oracle capture (.res).
set -e
HBC=${HBC:-./hbc}
I1=${I1:-/tmp/oracle-spec/include}
D=$(dirname "$0")
T=$(mktemp -d); trap 'rm -rf $T' EXIT
for m in i2 c1 s1 m1 o4 o6 g1 k2; do
  $HBC -I "$I1" "$D/$m.prg" $T/$m.bin >/dev/null
  timeout 5 $T/$m.bin </dev/null > $T/$m.out
  cmp -s $T/$m.out $D/$m.res || { echo "$m MISMATCH"; exit 1; }
done
echo "tok2: ALL GREEN"
