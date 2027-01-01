#!/bin/bash
# Compare the program and DBF bytes with separately captured Harbour results.
# DBF bytes 1..3 carry the day of creation and are checked against today.
set -eu
H=$(realpath "$1"); D=$(dirname "$(realpath "$0")"); T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
for item in default explicit twice; do
    mkdir -p "$T/$item/files.v1"
    cp "$D/$item.prg" "$T/$item/"
    (
        cd "$T/$item"
        timeout 20 "$H" "$item.prg" run </dev/null >build.out 2>build.err
        timeout 10 ./run </dev/null >actual.out 2>actual.err
        test ! -s actual.err
        cmp actual.out "$D/expected/$item.out"
        python3 - "$D/expected" "$item" <<'PY'
from datetime import date
from pathlib import Path
import sys

expected = Path(sys.argv[1])
case = sys.argv[2]
entries = {p.name[len(case)+1:-4]: p for p in expected.glob(f'{case}-*.hex')}
outputs = {p.name: p for p in Path('files.v1').iterdir()}
assert entries.keys() == outputs.keys(), (entries.keys(), outputs.keys())
now = date.today()
stamp = bytes((now.year - 1900, now.month, now.day))
for name, ref in entries.items():
    b = outputs[name].read_bytes()
    expected_dbf = bytes.fromhex(ref.read_text())
    assert b[1:4] == stamp, (name, b[1:4].hex(), stamp.hex())
    assert b[:1] + bytes(3) + b[4:] == expected_dbf, name
PY
    )
    echo "PASS $item matches oracle stdout and DBF bytes (live header date checked)"
done
for item in number call; do
    if timeout 20 "$H" "$D/$item.prg" "$T/run-$item" </dev/null >"$T/$item.log" 2>&1; then
        echo "FAIL $item compiled"; exit 1
    fi
done
grep -Fq 'hb_FNameExtSetDef requires typed strings' "$T/number.log"
grep -Fq 'dbCreate file name requires a literal, a string variable or their concatenation' "$T/call.log"
(
    cd "$T"
    "$H" "$D/rows.prg" runrows
    ./runrows
    python3 - <<'PY'
from pathlib import Path
b=Path("sample.dbf").read_bytes()
assert len(b)==67 and b[32:36]==b"NAME" and b[43]==67 and b[48]==6 and b[-3:]==bytes([13,0,26])
PY
)
echo 'ALL GREEN'
