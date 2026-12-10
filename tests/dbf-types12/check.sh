#!/bin/bash
# A modification stamp is readable but record mutations must leave the DBF intact.
set -eu
H=$(realpath "$1"); D=$(dirname "$(realpath "$0")"); T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
cd "$T"
python3 "$D/gen.py" "$D/expected/made.hex"
cp pinned.dbf before.dbf
compile() {
    timeout 20 "$H" "$D/$1.prg" "$1.run" </dev/null >"$1.build.out" 2>"$1.build.err" || { cat "$1.build.err"; exit 1; }
}
for item in create read; do
    compile "$item"
    timeout 10 "./$item.run" </dev/null >"$item.out" 2>"$item.err"
    test ! -s "$item.err"
    cmp "$item.out" "$D/expected/$item.out"
done
python3 - "$D/expected/made.hex" <<'PY'
from datetime import datetime, timezone
from pathlib import Path
import sys

b = Path('made.dbf').read_bytes()
now = datetime.now(timezone.utc).date()
assert b[1:4] == bytes((now.year - 1900, now.month, now.day)), b[1:4]
assert b[:1] + bytes(3) + b[4:] == bytes.fromhex(Path(sys.argv[1]).read_text())
PY
cmp pinned.dbf before.dbf
for item in append replace delete recall stamp; do
    compile "$item"
    rc=0
    timeout 10 "./$item.run" </dev/null >"$item.out" 2>"$item.err" || rc=$?
    test "$rc" = 1
    grep -Fq 'DBF record mutation on a table with a modification stamp' "$item.err"
    cmp pinned.dbf before.dbf
    printf 'PASS %s rejected before changing the DBF\n' "$item"
done
printf 'ALL GREEN\n'
