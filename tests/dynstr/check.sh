#!/bin/sh
# usage: check.sh HBC  (compiles each fixture and compares with the captured oracle output).
# *_err fixtures end in a runtime error: the oracle opens a dialog, hbc prints a plain error
# (registered failure-mode difference), so only the stdout lines before the error are compared
# (the first 4 lines) and a non-zero exit code is required.
HBC=${1:?hbc path}; here=$(cd "$(dirname "$0")" && pwd); fail=0; n=0; tmp=$(mktemp -d)
for f in "$here"/*.prg; do b=$(basename "$f" .prg); n=$((n+1))
  "$HBC" "$f" "$tmp/$b.bin" >/dev/null 2>&1 || { echo "COMPILEFAIL $b"; fail=1; continue; }
  "$tmp/$b.bin" </dev/null >"$tmp/$b.out" 2>/dev/null; rc=$?
  case $b in
    *_err) head -4 "$tmp/$b.out" >"$tmp/$b.cut"; mv "$tmp/$b.cut" "$tmp/$b.out"; [ $rc -ne 0 ] || { echo "RC0 $b"; fail=1; continue; } ;;
  esac
  if cmp -s "$tmp/$b.out" "$here/res/$b.txt"; then echo "EQUAL $b"; else echo "DIFF $b"; fail=1; fi
done
rm -rf "$tmp"; echo "fixtures=$n fail=$fail"; exit $fail
