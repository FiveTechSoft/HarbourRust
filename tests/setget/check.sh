#!/bin/bash
# SETGET family gate: own oracle captures, trailing blanks stripped as in
# the family gates. Positive probes must equal the fresh oracle capture;
# rejection pins must fail compilation with the named message and leave no
# binary.
set -o pipefail
H=${1:-./hbc}; D=tests/setget; T=$(mktemp -d); fail=0
trap 'rm -rf "$T"' EXIT
for p in sg_acc sg_asg sg_pair sg_inh sg_meth2 sg_self sg_two sg_multi sg_def sgb3; do
  rm -f "$T/c" "$T/c.out"
  if "$H" "$D/$p.prg" "$T/c" >"$T/build.log" 2>&1 && timeout 10 "$T/c" </dev/null >"$T/raw" 2>&1 && sed 's/[ \t]*$//' "$T/raw" >"$T/c.out" && cmp -s "$T/c.out" "$D/$p.oracle"; then
    echo "PASS $p == oracle capture"
  else echo "FAIL $p"; fail=1; fi
done
for spec in \
  "sg_ro|has only an ACCESS route; writing it raises BASE/1005" \
  "sg_wo|has only an ASSIGN route; reading it raises BASE/1004" \
  "sg_meth|Harbour cannot link it" \
  "sg_chain|covered LIMIT (FD1)" \
  "sg_selfrw|covered LIMIT (FD1)" \
  "sg_comp|covered LIMIT (FD1)" \
  "sg_str|must be a string" \
  "sg_apar|with parameters is outside this increment" \
  "sgb2|from here raises a Harbour scope violation at run time (BASE/41" \
  "sgb4|trailing tokens after expression" \
  "sgb5p|which has a parameter without type evidence" \
  "sgb6|collides with a DATA of the same name (the oracle build accepts"; do
  p=${spec%%|*}; needle=${spec#*|}
  rm -f "$T/c"
  "$H" "$D/$p.prg" "$T/c" >"$T/reject.log" 2>&1; rc=$?
  if [ "$rc" -ne 0 ] && [ ! -e "$T/c" ] && grep -Fq "$needle" "$T/reject.log"; then
    echo "PASS $p keeps the named rejection"
  else echo "FAIL $p rc=$rc"; fail=1; fi
done
[ "$fail" -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
