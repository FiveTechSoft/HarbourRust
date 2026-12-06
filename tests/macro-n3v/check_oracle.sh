#!/bin/bash
# usage: ORACLE_HBMK2=/path/hbmk2 tests/macro-n3v/check_oracle.sh  (re-captures every ok/*.prg with the oracle, -gtstd, and compares to ok/*.out)
H=$(realpath "$ORACLE_HBMK2"); cd "$(dirname "$0")/ok" || exit 2
T=$(mktemp -d); fail=0; n=0
for p in *.prg; do b=${p%.prg}; n=$((n+1)); mkdir "$T/$b"; cp "$p" "$T/$b/case.prg"
  ( cd "$T/$b" && PATH="$(dirname "$H"):$PATH" timeout 60 "$H" case.prg -gtstd -oc.bin >b.log 2>&1 && timeout 10 ./c.bin </dev/null >act 2>&1; echo $? > rc )
  if [ "$(cat "$T/$b/rc")" != 0 ] || ! cmp -s "$T/$b/act" "$b.out"; then echo "FAIL $b"; fail=$((fail+1)); else echo "PASS $b"; fi
done
rm -rf "$T"; echo "$((n-fail)) / $n passed"; [ $fail -eq 0 ]
