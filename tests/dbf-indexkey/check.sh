#!/usr/bin/env bash
# Run from the repository root: bash tests/dbf-indexkey/check.sh ./hbc
# keys/shadow/threads-homonym stdout: Harbour-compatible expected captures
# (keys and shadow measured on Harbour 694428e1, native -gtstd, same synthetic input).
# Every check is its own command under set -e, so each one fails the script alone.
set -euo pipefail
hbc=$(realpath "${1:-./hbc}")
here=$(realpath tests/dbf-indexkey)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

expect_rc() {
    local want=$1 got=$2 what=$3
    if [[ "$got" != "$want" ]]; then
        echo "FAIL $what: rc $got, expected $want" >&2
        exit 1
    fi
}
expect_file() {
    local want=$1 file=$2 what=$3
    if ! printf '%s' "$want" | cmp -s - "$file"; then
        echo "FAIL $what" >&2
        exit 1
    fi
}
expect_empty() {
    if [[ -s $1 ]]; then echo "FAIL $2: unexpected output" >&2; exit 1; fi
}
reject() {
    local fixture=$1 got=$2 message=$3
    expect_rc 6 "$got" "$fixture compile"
    expect_empty build.out "$fixture compile stdout"
    expect_file "$message" build.err "$fixture compile stderr"
    if [[ -e run ]]; then echo "FAIL $fixture: artifact exists" >&2; exit 1; fi
}
build() {
    local fixture=$1 rc=0
    "$hbc" --hbmk2 -q0 -gtstd -orun "$fixture.prg" > build.out 2> build.err || rc=$?
    echo "$rc"
}
run() {
    local rc=0
    timeout 10 ./run > actual.out 2> actual.err || rc=$?
    echo "$rc"
}

for fixture in keys shadow noarea closed cdx witharg threads threads-late threads-homonym; do
    mkdir "$work/$fixture"
    cd "$work/$fixture"
    python3 "$here/make_table.py"
    cp "$here/$fixture.prg" .
    built=$(build "$fixture")
    case "$fixture" in
        witharg)
            reject "$fixture" "$built" $'error: line 2: IndexKey() supports no arguments in this increment\n'
            ;;
        threads|threads-late)
            reject "$fixture" "$built" $'error: IndexKey() does not support programs that start threads: the DBF adapter state is unlocked\n'
            ;;
        *)
            expect_rc 0 "$built" "$fixture compile"
            ran=$(run)
            case "$fixture" in
                keys|shadow|threads-homonym)
                    expect_rc 0 "$ran" "$fixture run"
                    expect_empty actual.err "$fixture stderr"
                    diff -u "$here/expected/$fixture.txt" actual.out
                    ;;
                cdx)
                    expect_rc 1 "$ran" "$fixture run"
                    expect_file $'natural:[]\n' actual.out "$fixture stdout"
                    expect_file $'hbc: IndexKey() requires an active NTX order, not CDX\n' actual.err "$fixture stderr"
                    ;;
                *)
                    expect_rc 1 "$ran" "$fixture run"
                    expect_empty actual.out "$fixture stdout"
                    expect_file $'hbc: DBCMD/2001 ORDKEY: Workarea not in use\n' actual.err "$fixture stderr"
                    ;;
            esac
            ;;
    esac
    echo "PASS IndexKey $fixture"
done
cd "$work/noarea"
for target in windows macho macho-arm64; do
    compiled=0
    "$hbc" noarea.prg "$target.s" "--target=$target" > "$target.out" 2> "$target.err" || compiled=$?
    expect_rc 1 "$compiled" "$target rejection"
    expect_empty "$target.out" "$target rejection stdout"
    expect_file $'error: line 2: IndexKey() requires the native Linux DBF adapter\n' "$target.err" "$target rejection stderr"
    if [[ -e "$target.s" ]]; then echo "FAIL $target: artifact exists" >&2; exit 1; fi
    echo "PASS IndexKey rejected on $target"
done
