#!/bin/sh
# DBC-1: dbCreate with a literal file name and literal field rows writes the DBF
# header the oracle writes. Compared: program output (.res) and the produced file
# from byte 5 on (the first four bytes hold the version and the day's date; the
# version byte is checked on its own). Expected files are hex dumps of oracle captures.
set -e
HBC=${HBC:-./hbc}
I1=${I1:-/tmp/oracle-spec/include}
D=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d); trap 'rm -rf $T' EXIT
for m in h1 h2 h3; do
  mkdir $T/$m
  $HBC -I "$I1" "$D/$m.prg" $T/$m/$m.bin >/dev/null
  (cd $T/$m && timeout 5 ./$m.bin </dev/null > $m.out)
  cmp -s $T/$m/$m.out $D/$m.res || { echo "$m OUTPUT MISMATCH"; exit 1; }
  for x in $D/${m}_*.hex; do
    b=$(basename $x .hex); b=${b#${m}_}
    f=$T/$m/$b.dbf
    [ "$(head -c1 $f | od -An -tx1 | tr -d ' ')" = "03" ] || { echo "$m $b VERSION MISMATCH"; exit 1; }
    tail -c +5 $f | od -An -tx1 -v | cmp -s - $x || { echo "$m $b FILE MISMATCH"; exit 1; }
  done
done
for n in n1 n2; do
  if $HBC -I "$I1" "$D/$n.prg" $T/$n.bin >/dev/null 2>&1; then
    echo "$n should have been rejected"; exit 1
  fi
done
echo "dbc1: ALL GREEN"
