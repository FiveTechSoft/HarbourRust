#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
{
  printf '.data\n'
  for name in hrcom_error hrcom_api_VariantTimeToSystemTime hrcom_api_VarR8FromCy hrcom_api_VarR8FromDec; do
    printf '.globl %s\n%s: .quad 0\n' "$name" "$name"
  done
  printf '.text\n.globl hrcom_from_variant\n'
  sed -n '/^hrcom_from_variant:/,/^# CreateObject/{ /^# CreateObject/d; p; }' src/hrcom_win.s
} > "$tmp/variant.s"
gcc -Wall -Wextra -Werror -O0 -g -no-pie tests/com-native/mock_variant.c "$tmp/variant.s" -lm -Wl,-z,noexecstack -o "$tmp/check"
"$tmp/check"
