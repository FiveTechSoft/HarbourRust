#!/bin/bash
# usage: bash tests/classvar/check.sh ./hbc   (from the repo root)
H=${1:-./hbc}; D=tests/classvar; T=$(mktemp -d); fail=0
$H $D/classvar_basic.prg $T/b >/dev/null 2>&1 && $T/b </dev/null > $T/b.out 2>&1; cmp -s $T/b.out $D/classvar_basic.oracle && echo "PASS classvar_basic == oracle capture" || { echo "FAIL classvar_basic"; fail=1; }
for p in collide block msgvar; do
  $H $D/classvar_$p.prg $T/c >/dev/null 2>&1 && $T/c </dev/null > $T/c.out 2>&1; cmp -s $T/c.out $D/classvar_$p.oracle && echo "PASS classvar_$p == oracle capture" || { echo "FAIL classvar_$p"; fail=1; }
done
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
hier which has a subclass
list only in this increment
recv_lacks must be declared as
hidden scope/READONLY/SHARED/AS clauses
name_clash shares its name with an identifier
other_class_name has no member `total`
recv_nil must be declared as
recv_if must be declared as
recv_block code block parameter
after_method outside a method
proc_after must be declared as
data_list shares its name with an identifier
access_clash shares its name with an identifier
new_nil must return Self
init_call INIT must be a literal
paren_call has no member `n`
macro_rewrite macro (&)
multi_parent has a subclass
decl_chain must be declared as
decl_plus must be declared as
hidden_cv scope would be lost
inherit_new inherits; its New
LIST
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
