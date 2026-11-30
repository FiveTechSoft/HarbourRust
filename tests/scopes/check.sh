#!/bin/bash
# usage: bash tests/scopes/check.sh ./hbc   (from the repo root)
H=${1:-./hbc}; D=tests/scopes; T=$(mktemp -d); fail=0
$H $D/scopes_ok.prg $T/b >/dev/null 2>&1 && $T/b </dev/null > $T/b.out 2>&1; cmp -s $T/b.out $D/scopes_ok.oracle && echo "PASS scopes_ok == oracle capture" || { echo "FAIL scopes_ok"; fail=1; }
$H $D/super_protected.prg $T/sp >/dev/null 2>&1 && $T/sp </dev/null > $T/sp.out 2>&1; cmp -s $T/sp.out $D/super_protected.oracle && echo "PASS super_protected (::Super:Pm() on a PROTECTED parent method) == oracle capture" || { echo "FAIL super_protected"; fail=1; }
for t in super_two_levels super_case_mixed super_outofclass; do
  $H $D/$t.prg $T/x >/dev/null 2>&1 && $T/x </dev/null > $T/x.out 2>&1; cmp -s $T/x.out $D/$t.oracle && echo "PASS $t == oracle capture" || { echo "FAIL $t"; fail=1; }
done
while read f pat; do
  msg=$($H $D/rej/$f.prg $T/r 2>&1 >/dev/null); rc=$?
  if [ $rc -ne 0 ] && echo "$msg" | grep -q -- "$pat"; then echo "PASS reject $f"; else echo "FAIL reject $f (rc=$rc): $msg"; fail=1; fi
done <<'LIST'
hid_out access to HIDDEN member `hid`
hid_out_set access to HIDDEN member `hid`
pro_out access to PROTECTED member `pro`
hid_sub access to HIDDEN member `hid`
hid_meth_sub access to HIDDEN member `hm`
ro_out assignment to READONLY member `a`
ro_func assignment to READONLY member `a`
hid_func access to HIDDEN member `hid`
redecl redeclares a parent member
super_hidden access to HIDDEN member `hm`
w_compound assignment to READONLY member `a`
h_compound access to HIDDEN member `h`
w_incr expression ++/-- requires a variable l
w_incr_expr expression ++/-- requires a variable l
w_block_set statement not in the subset
w_if_expr missing )
w_paren_set missing )
order_func_after access to HIDDEN member `h`
order_func_before access to HIDDEN member `h`
ro_as_numeric with other clause
ro_readonly_init class member line not in the subset
ro_list expected comma-separated DATA names
ro_inherited assignment to READONLY member `a`
two_classes dynamic message has no method
prot_other_obj has no member `peek`
cls_hidden access to HIDDEN member `hm`
super_hidden_grand access to HIDDEN member `hm`
super_super parent has no member `super`
super_nocolons undefined variable `super`
anc_ro_stmt has no member `a`
anc_hid_stmt has no member `a`
anc_hid_read access to HIDDEN member `hid`
unrelated_x has no member `x`
anc_own_class has no member `a`
super_hidden_ooc access to HIDDEN member `hm`
LIST
[ $fail -eq 0 ] && echo "ALL GREEN" || { echo "SOME FAILED"; exit 1; }
