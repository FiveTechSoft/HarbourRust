#!/bin/bash
# Check oracle captures and non-destructive failures. Optional strace covers I/O faults.
set -eu
H=$(realpath "$1"); D=$(dirname "$(realpath "$0")"); T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
cd "$T"
mkdir sub.v1
for v in create empty read append replace delete recall memo default samepath; do
    timeout 20 "$H" "$D/$v.prg" "$v.run" </dev/null >"$v.build.out" 2>"$v.build.err" || { cat "$v.build.err"; exit 1; }
done
python3 - "$D/expected" <<'PY'
from pathlib import Path
import sys
refs = Path(sys.argv[1])
for n in ('pinned.dbf', 'pinned.dbt'):
    Path(n).write_bytes(bytes.fromhex((refs / (n + '.hex')).read_text()))
PY
cp pinned.dbf baseline.dbf; cp pinned.dbt baseline.dbt
test_failure() {
    local expected=$1 rc=0
    shift
    timeout 10 "$@" </dev/null >failure.out 2>failure.err || rc=$?
    test "$rc" = 1 || { cat failure.err; return 1; }
    grep -Fq "$expected" failure.err || { cat failure.err; return 1; }
}
for v in append replace delete recall memo; do
    test_failure 'four-byte memo pointer' "./$v.run"
    cmp pinned.dbf baseline.dbf; cmp pinned.dbt baseline.dbt
    printf 'PASS %s did not modify DBF or DBT\n' "$v"
done
timeout 10 ./read.run </dev/null >read.out 2>read.err
cmp read.out "$D/expected/read.out"; test ! -s read.err
mkdir sub.v1/newtab.dbt
test_failure 'auxiliary creation failed' ./create.run
test ! -e sub.v1/newtab.custom; test -d sub.v1/newtab.dbt
rmdir sub.v1/newtab.dbt
printf 'previous table must stay intact\n' >sub.v1/newtab.custom
cp sub.v1/newtab.custom baseline-custom
test_failure 'table creation failed' ./create.run
cmp sub.v1/newtab.custom baseline-custom; test ! -e sub.v1/newtab.dbt
rm sub.v1/newtab.custom
timeout 10 ./create.run </dev/null >create.out 2>create.err
test ! -s create.err; test ! -s create.out
python3 - "$D/expected" <<'PY'
from datetime import datetime, timezone
from pathlib import Path
import sys
refs = Path(sys.argv[1]); work = Path('sub.v1')
b = (work / 'newtab.custom').read_bytes()
day = datetime.now(timezone.utc).date()
assert b[1:4] == bytes((day.year - 1900, day.month, day.day))
assert b[:1] + bytes(3) + b[4:] == bytes.fromhex((refs / 'newtab.dbf.hex').read_text())
assert (work / 'newtab.dbt').read_bytes() == bytes.fromhex((refs / 'newtab.dbt.hex').read_text())
PY
timeout 10 ./empty.run </dev/null >empty.out 2>empty.err
cmp empty.out "$D/expected/empty.out"; test ! -s empty.err
cp sub.v1/newtab.custom saved.dbf; cp sub.v1/newtab.dbt saved.dbt
test_failure 'auxiliary creation failed' ./create.run
cmp sub.v1/newtab.custom saved.dbf; cmp sub.v1/newtab.dbt saved.dbt
test_failure 'DBF and memo paths must differ' ./samepath.run
test ! -e sub.v1/same.dbt
timeout 10 ./default.run </dev/null >default.out 2>default.err
test ! -s default.err; test ! -s default.out
test -f sub.v1/default.dbf
cmp sub.v1/default.dbt sub.v1/newtab.dbt
printf 'PASS creation and reads match Harbour; existing paths preserved\n'
if [ "${HBC_MEMO_FAULT_TESTS:-0}" = 1 ]; then
    command -v strace
    rm sub.v1/newtab.custom sub.v1/newtab.dbt
    strace -e trace=open,close,write -o counts.trace ./create.run </dev/null
    counts=$(awk '/^close\(/ { closes++ } /^write\(/ { writes++ } END { print writes ":" closes }' counts.trace)
    rm sub.v1/newtab.custom sub.v1/newtab.dbt
    test_failure 'table creation failed' strace -o fault.trace -e "inject=write:error=EIO:when=${counts%:*}" ./create.run
    grep -q 'EIO.*INJECTED' fault.trace
    test ! -e sub.v1/newtab.custom; test ! -e sub.v1/newtab.dbt
    test_failure 'table creation failed' strace -o fault.trace -e "inject=close:error=EIO:when=${counts#*:}" ./create.run
    grep -q 'EIO.*INJECTED' fault.trace
    test ! -e sub.v1/newtab.custom; test ! -e sub.v1/newtab.dbt
    test_failure 'auxiliary creation failed' strace -o fault.trace -e 'inject=write:error=EIO:when=1' ./create.run
    test ! -e sub.v1/newtab.custom; test ! -e sub.v1/newtab.dbt
    printf 'PASS injected DBF write/close and DBT write failures leave no file behind\n'
fi
printf 'ALL GREEN\n'
