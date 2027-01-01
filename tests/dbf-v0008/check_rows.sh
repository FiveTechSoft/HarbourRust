#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
{
 echo '.globl hrdbf_build_rows,hrdbf_build_rows_mode,hrdbf_build_dyn_rows,hrdbf_app_createwin_path'
 cat src/dbf_rows.s src/dbf_create_windows.s
} > "$tmp/rows.s"
gcc -no-pie -Wl,-z,noexecstack -Iruntime "$tmp/rows.s" tests/dbf-v0008/check_rows.c runtime/hrdbf.c -o "$tmp/check"
"$tmp/check"
