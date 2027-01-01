#!/bin/sh
# Run on x86-64 Linux with GCC. Check the Linux embedded layout before use.
set -eu
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Both native adapters use the real C layout. The C gate exercises the
# SysV metadata pair ABI and multiple areas without a hard-coded stride.
cp generated/hrdbf_linux.s "$tmp/meta.s"
gcc -no-pie -Iruntime "$tmp/meta.s" tests/dbf-v0008/check_metadata.c -o "$tmp/check"
"$tmp/check"
